"""Subtitle text parsing: SRT / WebVTT / ASS / SSA, plus helpers shared by the MKV reader."""
import html
import locale
import os
import re

_ASS_TAG = re.compile(r"\{[^}]*\}")
_ASS_DRAW = re.compile(r"\{[^}]*\\p[1-9][^}]*\}")
_HTML_TAG = re.compile(r"</?[a-zA-Z][^>]*>|<\d+:\d\d[^>]*>")
_TIMING = re.compile(
    r"^\s*(?:(\d+):)?(\d{1,2}):(\d{1,2})[.,](\d{1,3})\s*-->\s*(?:(\d+):)?(\d{1,2}):(\d{1,2})[.,](\d{1,3})")


class SubLine:
    __slots__ = ("start", "end", "text", "parts")

    def __init__(self, start, end, text):
        self.start = start
        self.end = end          # None until finish() fills it in
        self.text = text        # lines separated by \n
        p = text.split("\n")
        if len(p) > 4:          # what the list draws: at most 4 rows
            p = p[:3] + [" ".join(p[3:])]
        self.parts = p


def _tidy(s):
    if "\n" not in s and "\r" not in s:
        return s.strip()
    return "\n".join(t for t in (x.strip() for x in s.split("\n")) if t)


def clean_ass(raw):
    """Plain text of an ASS event, or None when it is a drawing / empty."""
    if "{" in raw:
        if _ASS_DRAW.search(raw):
            return None
        raw = _ASS_TAG.sub("", raw)
    if "\\" in raw:
        raw = raw.replace("\\N", "\n").replace("\\n", " ").replace("\\h", " ")
    raw = _tidy(raw)
    return raw or None


def clean_markup(raw):
    """Plain text of an SRT / WebVTT cue, or None when empty."""
    if "{" in raw:
        raw = _ASS_TAG.sub("", raw)
    if "<" in raw:
        raw = _HTML_TAG.sub("", raw)
    if "&" in raw:
        raw = html.unescape(raw)
    raw = _tidy(raw.replace("\u00a0", " "))
    return raw or None


def finish(lines):
    """Sort, fill in missing end times, merge repeated lines (typesetting produces lots)."""
    srt = sorted(lines, key=lambda l: l.start)
    n = len(srt)
    for i, l in enumerate(srt):
        if l.end is None or l.end < l.start:
            end = l.start + 5
            for j in range(i + 1, n):
                if srt[j].start > l.start:
                    end = min(end, srt[j].start)
                    break
            l.end = end
    res = []
    for l in srt:
        merged = False
        for k in range(len(res) - 1, max(-1, len(res) - 9), -1):
            p = res[k]
            if p.end >= l.start - 0.05 and p.text == l.text:
                if l.end > p.end:
                    p.end = l.end
                merged = True
                break
        if not merged:
            res.append(l)
    return res


# ---- decoding -------------------------------------------------------------------------

def decode(b, codepage=None):
    """Bytes -> str. BOM first, then UTF-8, then mpv's sub-codepage, then the system code page."""
    if b[:3] == b"\xef\xbb\xbf":
        return b[3:].decode("utf-8", "replace")
    if b[:2] == b"\xff\xfe":
        return b[2:].decode("utf-16-le", "replace")
    if b[:2] == b"\xfe\xff":
        return b[2:].decode("utf-16-be", "replace")
    try:
        return b.decode("utf-8")
    except UnicodeDecodeError:
        pass
    tried = []
    if codepage:
        cp = codepage.lstrip("+")
        if ":" in cp:               # "enca:ru:cp1251" style -> last part is the fallback
            cp = cp.split(":")[-1]
        tried.append(cp)
    tried.append(locale.getpreferredencoding(False) or "cp1252")
    tried.append("cp1252")
    for enc in tried:
        if not enc or enc.lower().replace("-", "") in ("utf8", "auto"):
            continue
        try:
            return b.decode(enc)
        except (UnicodeDecodeError, LookupError):
            continue
    return b.decode("utf-8", "replace")


def read_text(path, codepage=None):
    with open(path, "rb") as f:
        return decode(f.read(), codepage)


def can_parse(path):
    return os.path.splitext(path)[1].lower() in (".srt", ".ass", ".ssa", ".vtt")


def parse_file(path, codepage=None):
    text = read_text(path, codepage)
    ext = os.path.splitext(path)[1].lower()
    if ext in (".ass", ".ssa"):
        return parse_ass(text)
    return parse_srt_like(text)


# ---- formats --------------------------------------------------------------------------

def _clock(h, m, s, frac):
    v = 0.0
    if h:
        v += int(h) * 3600.0
    v += int(m) * 60.0 + int(s)
    v += float("0." + frac)
    return v


def parse_srt_like(text):
    """SubRip and WebVTT."""
    res = []
    lines = text.replace("\r\n", "\n").replace("\r", "\n").split("\n")
    i, n = 0, len(lines)
    while i < n:
        m = _TIMING.match(lines[i])
        i += 1
        if not m:
            continue
        g = m.groups()
        start = _clock(g[0], g[1], g[2], g[3])
        end = _clock(g[4], g[5], g[6], g[7])
        buf = []
        while i < n and lines[i].strip() and not _TIMING.match(lines[i]):
            buf.append(lines[i])
            i += 1
        t = clean_markup("\n".join(buf))
        if t is not None:
            res.append(SubLine(start, end, t))
    return finish(res)


def _ass_time(s):
    v = 0.0
    for x in s.strip().split(":"):
        try:
            v = v * 60 + float(x)
        except ValueError:
            return None
    return v


def parse_ass(text):
    res = []
    in_events = False
    i_start, i_end, i_text, count = 1, 2, 9, 10
    for raw in text.split("\n"):
        line = raw.rstrip("\r")
        if not line:
            continue
        if line[0] == "[":
            in_events = line.strip().lower() == "[events]"
            continue
        if not in_events:
            continue
        low = line[:9].lower()
        if low.startswith("format:"):
            f = line[7:].split(",")
            count = len(f)
            for k, name in enumerate(x.strip().lower() for x in f):
                if name == "start":
                    i_start = k
                elif name == "end":
                    i_end = k
                elif name == "text":
                    i_text = k
            continue
        if not low.startswith("dialogue:"):
            continue
        v = line[9:].split(",", count - 1)
        if len(v) <= max(i_text, i_end, i_start):
            continue
        s, e = _ass_time(v[i_start]), _ass_time(v[i_end])
        if s is None:
            continue
        t = clean_ass(v[i_text])
        if t is not None:
            res.append(SubLine(s, e, t))
    return finish(res)
