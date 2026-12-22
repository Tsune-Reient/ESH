"""Minimal Matroska reader: pulls text subtitle tracks straight out of a file.

Uses the Cues index when it covers the subtitle tracks (a few thousand tiny reads,
done in a fraction of a second) and falls back to walking cluster headers otherwise.
"""
import io
import os
import struct
import zlib

from .subs import SubLine, clean_ass, clean_markup, finish

ID_EBML, ID_SEGMENT, ID_SEEKHEAD, ID_SEEK = 0x1A45DFA3, 0x18538067, 0x114D9B74, 0x4DBB
ID_SEEKID, ID_SEEKPOS, ID_INFO, ID_TSSCALE = 0x53AB, 0x53AC, 0x1549A966, 0x2AD7B1
ID_TRACKS, ID_TRACKENTRY, ID_TRACKNUM, ID_TRACKTYPE = 0x1654AE6B, 0xAE, 0xD7, 0x83
ID_CODECID, ID_NAME, ID_LANG, ID_LANGBCP = 0x86, 0x536E, 0x22B59C, 0x22B59D
ID_CONTENTENCODINGS, ID_CONTENTENCODING, ID_CONTENTCOMP = 0x6D80, 0x6240, 0x5034
ID_COMPALGO, ID_COMPSETTINGS = 0x4254, 0x4255
ID_CUES, ID_CUEPOINT, ID_CUETRACKPOS, ID_CUETRACK = 0x1C53BB6B, 0xBB, 0xB7, 0xF7
ID_CUECLUSTERPOS, ID_CUERELPOS = 0xF1, 0xF0
ID_CLUSTER, ID_TIMESTAMP, ID_SIMPLEBLOCK, ID_BLOCKGROUP = 0x1F43B675, 0xE7, 0xA3, 0xA0
ID_BLOCK, ID_BLOCKDURATION = 0xA1, 0x9B
ID_TAGS, ID_CHAPTERS, ID_ATTACHMENTS = 0x1254C367, 0x1043A770, 0x1941A469
_LEVEL1 = {ID_CLUSTER, ID_CUES, ID_SEEKHEAD, ID_INFO, ID_TRACKS, ID_TAGS, ID_CHAPTERS, ID_ATTACHMENTS}


class MkvTrack:
    def __init__(self):
        self.number = 0
        self.codec = ""
        self.lang = "eng"
        self.name = ""
        self.comp_algo = -1          # -1 none, 0 zlib, 3 header stripping
        self.comp_settings = None
        self.is_text = False
        self.lines = None            # None for image based tracks


def is_matroska(path):
    try:
        with open(path, "rb") as f:
            return f.read(4) == b"\x1a\x45\xdf\xa3"
    except OSError:
        return False


# ---- EBML primitives ----------------------------------------------------------------------

def _read_id(f):
    b = f.read(1)
    if not b:
        return None
    b = b[0]
    if b & 0x80:
        n = 1
    elif b & 0x40:
        n = 2
    elif b & 0x20:
        n = 3
    elif b & 0x10:
        n = 4
    else:
        return None
    v = b
    if n > 1:
        rest = f.read(n - 1)
        if len(rest) < n - 1:
            return None
        for c in rest:
            v = (v << 8) | c
    return v


def _read_vint(f):
    """Variable length integer. Returns None on failure, -1 for 'unknown size'."""
    b = f.read(1)
    if not b:
        return None
    b = b[0]
    n, mask = 1, 0x80
    while n <= 8 and not (b & mask):
        mask >>= 1
        n += 1
    if n > 8:
        return None
    v = b & (mask - 1)
    all_ones = v == mask - 1
    if n > 1:
        rest = f.read(n - 1)
        if len(rest) < n - 1:
            return None
        for c in rest:
            if c != 0xFF:
                all_ones = False
            v = (v << 8) | c
    return -1 if all_ones else v


def _read_uint(f, size):
    b = f.read(min(size, 8))
    if len(b) < min(size, 8):
        raise EOFError
    return int.from_bytes(b, "big") if b else 0


def _read_bytes(f, size):
    if size < 0 or size > 512 * 1024 * 1024:
        raise IOError("element too large")
    b = f.read(size)
    if len(b) < size:
        raise EOFError
    return b


def _read_string(f, size):
    b = _read_bytes(f, size)
    i = b.find(b"\0")
    return (b if i < 0 else b[:i]).decode("utf-8", "replace")


def _for_each_child(f, end, handler):
    while f.tell() < end:
        eid = _read_id(f)
        if eid is None:
            break
        size = _read_vint(f)
        if size is None:
            break
        data = f.tell()
        if size < 0 or data + size > end:
            break
        handler(eid, size, f)
        f.seek(data + size)


def _for_each_child_bytes(payload, handler):
    _for_each_child(io.BytesIO(payload), len(payload), handler)


# ---- reader -------------------------------------------------------------------------------

class MkvReader:
    def __init__(self, f, progress=None):
        self.f = f
        f.seek(0, os.SEEK_END)
        self.length = f.tell()
        f.seek(0)
        self.seg_start = 0
        self.seg_end = self.length
        self.scale = 1000000.0
        self.subs = []
        self.text_by_num = {}
        self.cues = []               # (track, cluster, rel)
        self.progress = progress

    @staticmethod
    def read_subtitles(path, progress=None):
        """All subtitle tracks of the file in file order (image based ones have lines == None)."""
        with open(path, "rb") as f:
            r = MkvReader(f, progress)
            try:
                r._run()
            except (EOFError, IOError, ValueError, struct.error):
                pass
        for t in r.subs:
            if t.lines is not None:
                t.lines = finish(t.lines)
        return r.subs

    # -- header ----

    def _run(self):
        f = self.f
        eid = _read_id(f)
        size = _read_vint(f)
        if eid != ID_EBML or size is None or size < 0:
            return
        f.seek(size, os.SEEK_CUR)
        eid = _read_id(f)
        size = _read_vint(f)
        if eid != ID_SEGMENT or size is None:
            return
        self.seg_start = f.tell()
        self.seg_end = self.length if size < 0 else min(self.length, self.seg_start + size)

        pos_tracks = pos_cues = pos_info = -1
        first_cluster = -1
        got_tracks = got_cues = got_info = False

        while f.tell() < self.seg_end:
            p = f.tell()
            eid = _read_id(f)
            size = _read_vint(f) if eid is not None else None
            if eid is None or size is None:
                break
            d = f.tell()
            if eid == ID_CLUSTER:
                first_cluster = p
                break
            if size < 0:
                break
            if eid == ID_SEEKHEAD:
                targets = []

                def on_seek_head(sid, ssize, s):
                    if sid != ID_SEEK:
                        return
                    box = {"target": 0, "pos": -1}

                    def on_seek(cid, csize, cs):
                        if cid == ID_SEEKID:
                            box["target"] = _read_uint(cs, csize)
                        elif cid == ID_SEEKPOS:
                            box["pos"] = _read_uint(cs, csize)
                    _for_each_child(s, s.tell() + ssize, on_seek)
                    targets.append((box["target"], box["pos"]))
                _for_each_child_bytes(_read_bytes(f, size), on_seek_head)
                for target, pos in targets:
                    if target == ID_TRACKS:
                        pos_tracks = pos
                    elif target == ID_CUES:
                        pos_cues = pos
                    elif target == ID_INFO:
                        pos_info = pos
            elif eid == ID_INFO:
                self._parse_info(_read_bytes(f, size))
                got_info = True
            elif eid == ID_TRACKS:
                self._parse_tracks(_read_bytes(f, size))
                got_tracks = True
            elif eid == ID_CUES:
                self._parse_cues(_read_bytes(f, size))
                got_cues = True
            f.seek(d + size)

        if not got_info:
            buf = self._load_at(pos_info, ID_INFO)
            if buf is not None:
                self._parse_info(buf)
        if not got_tracks:
            buf = self._load_at(pos_tracks, ID_TRACKS)
            if buf is not None:
                self._parse_tracks(buf)
        if not self.text_by_num:
            return
        if not got_cues:
            buf = self._load_at(pos_cues, ID_CUES)
            if buf is not None:
                self._parse_cues(buf)

        refs = [c for c in self.cues if c[0] in self.text_by_num]
        if refs:
            self._cue_extract(refs)
        elif first_cluster >= 0:
            self._linear_scan(first_cluster)

    def _load_at(self, pos, expect):
        f = self.f
        if pos < 0 or self.seg_start + pos >= self.length:
            return None
        f.seek(self.seg_start + pos)
        eid = _read_id(f)
        if eid != expect:
            return None
        size = _read_vint(f)
        if size is None or size < 0:
            return None
        return _read_bytes(f, size)

    def _parse_info(self, payload):
        def h(eid, size, s):
            if eid == ID_TSSCALE:
                v = _read_uint(s, size)
                if v > 0:
                    self.scale = float(v)
        _for_each_child_bytes(payload, h)

    def _parse_tracks(self, payload):
        def on_entry(eid, size, s):
            if eid != ID_TRACKENTRY:
                return
            t = MkvTrack()
            st = {"type": 0, "bcp": None}

            def on_field(cid, csize, cs):
                if cid == ID_TRACKNUM:
                    t.number = _read_uint(cs, csize)
                elif cid == ID_TRACKTYPE:
                    st["type"] = _read_uint(cs, csize)
                elif cid == ID_CODECID:
                    t.codec = _read_string(cs, csize)
                elif cid == ID_NAME:
                    t.name = _read_string(cs, csize)
                elif cid == ID_LANG:
                    t.lang = _read_string(cs, csize)
                elif cid == ID_LANGBCP:
                    st["bcp"] = _read_string(cs, csize)
                elif cid == ID_CONTENTENCODINGS:
                    def on_enc(eid2, esize, es):
                        if eid2 != ID_CONTENTENCODING:
                            return

                        def on_comp(xid, xsize, xs):
                            if xid != ID_CONTENTCOMP:
                                return
                            t.comp_algo = 0

                            def on_comp_field(yid, ysize, ys):
                                if yid == ID_COMPALGO:
                                    t.comp_algo = _read_uint(ys, ysize)
                                elif yid == ID_COMPSETTINGS:
                                    t.comp_settings = _read_bytes(ys, ysize)
                            _for_each_child(xs, xs.tell() + xsize, on_comp_field)
                        _for_each_child(es, es.tell() + esize, on_comp)
                    _for_each_child(cs, cs.tell() + csize, on_enc)
            _for_each_child(s, s.tell() + size, on_field)

            if st["type"] != 0x11:
                return
            if st["bcp"]:
                t.lang = st["bcp"]
            t.is_text = (t.codec.startswith("S_TEXT/") or t.codec.startswith("D_WEBVTT/")
                         or t.codec in ("S_ASS", "S_SSA"))
            if t.is_text:
                t.lines = []
                self.text_by_num[t.number] = t
            self.subs.append(t)
        _for_each_child_bytes(payload, on_entry)

    def _parse_cues(self, payload):
        def on_point(eid, size, s):
            if eid != ID_CUEPOINT:
                return

            def on_pos(cid, csize, cs):
                if cid != ID_CUETRACKPOS:
                    return
                c = {"t": -1, "c": -1, "r": -1}

                def on_f(xid, xsize, xs):
                    if xid == ID_CUETRACK:
                        c["t"] = _read_uint(xs, xsize)
                    elif xid == ID_CUECLUSTERPOS:
                        c["c"] = _read_uint(xs, xsize)
                    elif xid == ID_CUERELPOS:
                        c["r"] = _read_uint(xs, xsize)
                _for_each_child(cs, cs.tell() + csize, on_f)
                if c["t"] >= 0 and c["c"] >= 0:
                    self.cues.append((c["t"], c["c"], c["r"]))
            _for_each_child(s, s.tell() + size, on_pos)
        _for_each_child_bytes(payload, on_point)

    # -- clusters ----

    def _cue_extract(self, refs):
        f = self.f
        groups = {}
        for track, cluster, rel in refs:
            groups.setdefault(cluster, set()).add(rel)
        keys = sorted(groups)
        total = len(keys)
        for done, key in enumerate(keys):
            if self.progress and (done & 63) == 0:
                self.progress((done + 1) * 100 // total)
            pos = self.seg_start + key
            if pos >= self.length:
                continue
            f.seek(pos)
            eid = _read_id(f)
            if eid != ID_CLUSTER:
                continue
            size = _read_vint(f)
            if size is None:
                continue
            d = f.tell()
            end = -1 if size < 0 else min(self.length, d + size)
            rels = sorted(groups[key])
            ok = False
            if rels[0] >= 0:
                counts = {t: len(t.lines) for t in self.text_by_num.values()}
                ok = self._direct(d, rels)
                if not ok:
                    for t, n in counts.items():
                        del t.lines[n:]
            if not ok:
                f.seek(d)
                self._walk_cluster(end)

    def _direct(self, d, rels):
        """Reads exactly the blocks the index points at."""
        f = self.f
        ts = -1
        f.seek(d)
        for _ in range(16):
            eid = _read_id(f)
            size = _read_vint(f) if eid is not None else None
            if eid is None or size is None or size < 0:
                return False
            if eid == ID_TIMESTAMP:
                ts = _read_uint(f, size)
                break
            if eid in (ID_SIMPLEBLOCK, ID_BLOCKGROUP):
                return False
            f.seek(size, os.SEEK_CUR)
        if ts < 0:
            return False
        for rel in rels:
            f.seek(d + rel)
            eid = _read_id(f)
            size = _read_vint(f) if eid is not None else None
            if eid is None or size is None or size < 0:
                return False
            if eid not in (ID_SIMPLEBLOCK, ID_BLOCKGROUP):
                return False
            self._process_block_element(eid, size, ts)
        return True

    def _walk_cluster(self, end):
        """Walks the element headers of the cluster the stream is positioned in."""
        f = self.f
        ts = 0
        while True:
            p = f.tell()
            if 0 <= end <= p:
                break
            eid = _read_id(f)
            size = _read_vint(f) if eid is not None else None
            if eid is None or size is None:
                f.seek(self.length)
                break
            if end < 0 and eid in _LEVEL1:
                f.seek(p)
                break
            if size < 0:
                f.seek(self.length)
                break
            d = f.tell()
            if eid == ID_TIMESTAMP:
                ts = _read_uint(f, size)
            elif eid in (ID_SIMPLEBLOCK, ID_BLOCKGROUP):
                self._process_block_element(eid, size, ts)
            f.seek(d + size)

    def _linear_scan(self, pos):
        f = self.f
        f.seek(pos)
        n = 0
        span = max(1, self.seg_end - self.seg_start)
        while f.tell() < self.seg_end:
            eid = _read_id(f)
            size = _read_vint(f) if eid is not None else None
            if eid is None or size is None:
                break
            if eid == ID_CLUSTER:
                if self.progress and (n & 63) == 0:
                    self.progress(int((f.tell() - self.seg_start) * 100 / span))
                n += 1
                self._walk_cluster(-1 if size < 0 else min(self.seg_end, f.tell() + size))
            else:
                if size < 0:
                    break
                f.seek(size, os.SEEK_CUR)

    def _process_block_element(self, eid, size, cluster_ts):
        """Stream is positioned at the payload of a SimpleBlock or BlockGroup."""
        f = self.f
        d = f.tell()
        if eid == ID_SIMPLEBLOCK:
            self._read_block(size, cluster_ts)
            return
        end = d + size
        line = None
        dur = -1
        seen_block = False
        while f.tell() < end:
            cid = _read_id(f)
            csize = _read_vint(f) if cid is not None else None
            if cid is None or csize is None or csize < 0:
                break
            cd = f.tell()
            if cid == ID_BLOCK:
                seen_block = True
                line = self._read_block(csize, cluster_ts)
                if line is None:
                    return              # not a subtitle track: skip the whole group
            elif cid == ID_BLOCKDURATION:
                dur = _read_uint(f, csize)
            elif not seen_block and csize > 64:
                return
            f.seek(cd + csize)
        if line is not None and dur >= 0:
            line.end = line.start + dur * self.scale / 1e9

    def _read_block(self, size, cluster_ts):
        f = self.f
        d = f.tell()
        num = _read_vint(f)
        if num is None:
            return None
        t = self.text_by_num.get(num)
        if t is None:
            return None
        hdr = f.read(3)
        if len(hdr) < 3:
            return None
        rel = struct.unpack(">h", hdr[:2])[0]
        length = size - (f.tell() - d)
        if length <= 0 or length > 4 * 1024 * 1024:
            return None
        data = _read_bytes(f, length)
        text = _decode(t, data)
        if text is None:
            return None
        line = SubLine((cluster_ts + rel) * self.scale / 1e9, None, text)
        t.lines.append(line)
        return line


def _decode(t, data):
    try:
        if t.comp_algo == 0 and len(data) > 2:
            data = zlib.decompress(data)
        elif t.comp_algo == 3 and t.comp_settings is not None:
            data = t.comp_settings + data
        elif t.comp_algo > 0 and t.comp_algo != 3:
            return None
    except zlib.error:
        return None
    s = data.decode("utf-8", "replace").rstrip("\0")
    if t.codec.endswith("ASS") or t.codec.endswith("SSA"):
        # ReadOrder, Layer, Style, Name, MarginL, MarginR, MarginV, Effect, Text
        f = s.split(",", 8)
        return clean_ass(f[8]) if len(f) == 9 else None
    if t.codec.startswith("D_WEBVTT/"):
        f = s.split("\n", 2)          # identifier \n settings \n text
        s = f[2] if len(f) == 3 else ""
    return clean_markup(s)
