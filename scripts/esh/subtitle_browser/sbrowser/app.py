"""Subtitle Browser window: follows mpv over JSON IPC and shows the lines in a pywebview window.

This file is the back end: it talks to mpv, reads the subtitle tracks (Matroska directly, text files, or
ffmpeg) and keeps the window's settings. The window itself (ui.html: list, search, columns, pane) is HTML
and JavaScript; the two talk through pywebview: the page calls the methods of Api, and this file calls the
page's `app.*` functions with run_js.
"""
import argparse
import json
import os
import queue
import shutil
import subprocess
import sys
import threading

from . import __version__
from . import intl, mkv, subs
from .ipc import IS_WINDOWS, MpvIpc

WM_NAME = "subtitle_browser"                  # Wayland app-id / X11 class (stable, for window rules)
IS_NIRI = bool(os.environ.get("NIRI_SOCKET"))
IS_MAC = sys.platform == "darwin"
THEME_PROPERTY = "user-data/esh/browser-theme"   # the palette, published by modules/subtitle_browser.lua
OPTIONS_PROPERTY = "user-data/esh/browser-options"   # {auto_second, codes}, published the same way

IMAGE_CODECS = {"hdmv_pgs_subtitle", "dvd_subtitle", "dvb_subtitle", "xsub", "dvb_teletext"}
CODEC_NAMES = {"subrip": "SRT", "ass": "ASS", "webvtt": "VTT", "mov_text": "MP4 text",
               "hdmv_pgs_subtitle": "PGS", "dvd_subtitle": "VobSub"}
OBSERVED = ["working-directory", "sub-delay", "media-title", "path", "track-list", "sid",
            "secondary-sid", "time-pos", "sub-start", THEME_PROPERTY, OPTIONS_PROPERTY]
IMAGE_NOTE = "image-based subtitles — there is no text to list"


class Track:
    def __init__(self, key):
        self.key = key
        self.id = 0
        self.lang = ""
        self.title = ""
        self.codec = ""
        self.ext_file = None
        self.external = False
        self.image = False
        self.loading = False
        self.live = False
        self.ff_index = -1
        self.src_id = -1
        self.order = 0
        self.lines = None
        self.note = None

    @property
    def label(self):
        s = self.lang or "und"
        if self.title:
            s += " · " + self.title
        return s

    def to_json(self):
        """What the page knows of a track (its lines are fetched apart, by key)."""
        return {"key": self.key, "id": self.id, "label": self.label, "hide": self.lang + "|" + self.title,
                "codec": CODEC_NAMES.get(self.codec, self.codec), "loading": self.loading, "live": self.live,
                "note": self.note, "count": -1 if self.lines is None else len(self.lines)}


def settings_path():
    home = os.path.expanduser("~")
    if IS_WINDOWS:
        base = os.environ.get("APPDATA") or home
    elif IS_MAC:
        base = os.path.join(home, "Library", "Application Support")
    else:
        base = os.environ.get("XDG_CONFIG_HOME") or os.path.join(home, ".config")
    return os.path.join(base, "subtitle_browser", "settings.json")


def num(v, default):
    return v if isinstance(v, (int, float)) and not isinstance(v, bool) else default


class Api:
    """What the page may call (window.pywebview.api.*). Only methods: pywebview exposes every public attribute."""

    def __init__(self, app):
        self._app = app

    def ready(self):
        return self._app.page_ready()

    def lines(self, key):
        t = self._app.cache.get(key)
        return [[l.start, l.end, l.text] for l in t.lines] if t is not None and t.lines else []

    def seek(self, start):
        target = max(0.0, num(start, 0.0) + self._app.sub_delay)
        self._app.ipc.command("seek", "%.3f" % target, "absolute+exact")

    def show_in_player(self, track_id):
        self._app.ipc.command("set_property", "sid", int(num(track_id, 0)))

    def pause(self):
        self._app.ipc.command("cycle", "pause")

    def save(self, changes):
        if isinstance(changes, dict):
            self._app.settings.update(changes)
            self._app.schedule_save()

    def on_top(self, value):
        self._app.set_on_top(bool(value))

    def error(self, text):
        _err("subtitle browser page: %s" % text)        # (a script error of the page: mpv's log shows it on exit)

    def copy(self, text):
        # mpv's own clipboard (every system mpv runs on); a page may not write the clipboard everywhere
        if isinstance(text, str) and text:
            self._app.ipc.command("set_property", "clipboard/text", text)


class App:
    def __init__(self, ipc_path, palette):
        import webview
        self.webview = webview
        self.q = queue.Queue()
        self.ipc = MpvIpc(lambda kind, payload: self.q.put((kind, payload)))
        if not self.ipc.connect(ipc_path, 6.0):
            raise ConnectionError("could not connect to mpv at " + ipc_path)
        self.palette = palette if isinstance(palette, dict) else {}
        self.options = {}
        self.settings_file = settings_path()
        self.settings = self._load_settings()
        self._save_timer = None
        self._ready = threading.Event()
        self._closing = False

        # mpv state
        self.sub_delay = 0.0
        self.time_pos = None
        self.sid = 0
        self.secondary_sid = 0
        self.path = None
        self.working_dir = ""
        self.raw_tracks = None
        self.codepage = None

        # tracks
        self.tracks = []
        self.cache = {}
        self.cache_path = None
        self.ffmpeg = None
        self.ffmpeg_searched = False
        self.load_percent = -1
        self._reload_timer = None

        s = self.settings
        w, h = int(num(s.get("w"), 0)), int(num(s.get("h"), 0))
        with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "ui.html"), "r", encoding="utf-8") as f:
            html = f.read()
        self.window = webview.create_window(
            "Subtitle Browser", html=html, js_api=Api(self),
            width=w if w >= 320 else 640, height=h if h >= 240 else 640,
            x=s["x"] if isinstance(s.get("x"), int) else None, y=s["y"] if isinstance(s.get("y"), int) else None,
            min_size=(320, 240), on_top=bool(s.get("top")) and not IS_NIRI,
            background_color=self.palette.get("PANEL") or "#212125", text_select=True)
        ev = self.window.events
        ev.resized += self._on_resized
        ev.moved += self._on_moved
        ev.closing += self._on_closing

    # ---- settings ------------------------------------------------------------------------

    def _load_settings(self):
        try:
            with open(self.settings_file, "r", encoding="utf-8") as f:
                d = json.load(f)
            return d if isinstance(d, dict) else {}
        except (OSError, ValueError):
            return {}

    def schedule_save(self):
        """mpv kills this process when it exits, so settings are saved shortly after each change."""
        if self._save_timer is not None:
            self._save_timer.cancel()
        self._save_timer = threading.Timer(1.0, self._save_settings)
        self._save_timer.daemon = True
        self._save_timer.start()

    def _save_settings(self):
        try:
            os.makedirs(os.path.dirname(self.settings_file), exist_ok=True)
            tmp = self.settings_file + ".tmp"
            with open(tmp, "w", encoding="utf-8") as f:
                json.dump(self.settings, f, indent=1)
            os.replace(tmp, self.settings_file)
        except OSError:
            pass

    def _on_resized(self, width, height):
        self.settings["w"], self.settings["h"] = int(width), int(height)
        self.schedule_save()

    def _on_moved(self, x, y):
        self.settings["x"], self.settings["y"] = int(x), int(y)
        self.schedule_save()

    def _on_closing(self):
        self._closing = True
        self._save_settings()

    def set_on_top(self, value):
        self.settings["top"] = value
        self.schedule_save()
        if not IS_NIRI:
            self.window.on_top = value

    # ---- the page ------------------------------------------------------------------------------

    def page_ready(self):
        """The page has loaded: everything it needs to start. The pushes begin after this."""
        self._ready.set()
        self.q.put(("task", self.push_tracks))
        return {"settings": self.settings, "palette": self.palette, "options": self.options, "texts": intl.texts(),
                "niri": IS_NIRI, "mac": IS_MAC, "time": self.sub_time()}

    def push(self, name, *args):
        if self._ready.is_set() and not self._closing:
            try:
                # (run_js exists from pywebview 5.4; older versions only have evaluate_js)
                run = getattr(self.window, "run_js", None) or self.window.evaluate_js
                run("app.%s(%s)" % (name, ",".join(json.dumps(a) for a in args)))
            except Exception:                                       # noqa: BLE001 (the window is going away)
                pass

    def push_tracks(self):
        self.push("tracks", {"tracks": [t.to_json() for t in self.tracks], "sid": self.sid,
                             "ssid": self.secondary_sid, "playing": bool(self.path), "percent": self.load_percent})

    def sub_time(self):
        return None if self.time_pos is None else self.time_pos - self.sub_delay

    # ---- event loop (a thread of its own: webview.start owns the main one) ---------------------

    def _loop(self):
        while True:
            items = []
            try:
                items.append(self.q.get(timeout=0.25))
                while len(items) < 400:
                    items.append(self.q.get_nowait())
            except queue.Empty:
                pass
            time_dirty = False
            for kind, payload in items:
                if kind == "event":
                    time_dirty = self.on_event(payload) or time_dirty
                elif kind == "reply":
                    cb, data = payload
                    cb(data)
                elif kind == "task":
                    payload()
                elif kind == "closed":
                    self.close_window()
                    return
            if time_dirty:                                          # (one push for a batch of time changes)
                self.push("time", self.sub_time())

    def on_event(self, m):
        """Handles one mpv event; True when the time changed."""
        ev = m.get("event")
        if ev == "client-message":
            args = m.get("args") or []
            if len(args) >= 2 and args[0] == "subtitle-browser-window":
                if args[1] == "close":
                    self.close_window()
                elif args[1] == "show":
                    self.window.restore()
                    self.window.show()
            return False
        if ev != "property-change":
            return False
        name, data = m.get("name"), m.get("data")
        if name == "time-pos":
            self.time_pos = num(data, None)
            return True
        if name == "sub-delay":
            self.sub_delay = num(data, 0.0)
            return True
        if name == "working-directory":
            self.working_dir = data if isinstance(data, str) else ""
        elif name == "media-title":
            title = data if isinstance(data, str) else ""
            self.window.set_title("Subtitle Browser — " + title if title else "Subtitle Browser")
        elif name == "path":
            self.path = data if isinstance(data, str) else None
            self._schedule_reload()
        elif name == "track-list":
            self.raw_tracks = data if isinstance(data, list) else None
            self._schedule_reload()
        elif name in ("sid", "secondary-sid"):
            if name == "sid":
                self.sid = int(num(data, 0))
            else:
                self.secondary_sid = int(num(data, 0))
            self.push_tracks()
        elif name == "sub-start":
            if data is not None:
                self.live_capture(num(data, None))
        elif name == THEME_PROPERTY and isinstance(data, dict):
            self.palette = data
            self.push("theme", data)
        elif name == OPTIONS_PROPERTY and isinstance(data, dict):
            self.options = data
            self.push("options", data)
        return False

    def close_window(self):
        if not self._closing:
            self._closing = True
            self._save_settings()
            try:
                self.window.destroy()
            except Exception:                                       # noqa: BLE001
                pass

    def _schedule_reload(self):
        if self._reload_timer is not None:
            self._reload_timer.cancel()
        self._reload_timer = threading.Timer(0.12, lambda: self.q.put(("task", self.reload)))
        self._reload_timer.daemon = True
        self._reload_timer.start()

    def run(self):
        self.ipc.start()
        for i, p in enumerate(OBSERVED):
            self.ipc.observe(i + 1, p)
        self.ipc.get_property("sub-codepage", lambda d: setattr(self, "codepage", d if isinstance(d, str) else None))
        threading.Thread(target=self._loop, name="mpv-events", daemon=True).start()
        gui = None
        if sys.platform.startswith("linux") and not os.environ.get("PYWEBVIEW_GUI"):
            try:
                from gi.repository import GLib
                GLib.set_prgname(WM_NAME)                         # the Wayland app-id (for window rules)
                gui = "gtk"
            except (ImportError, ValueError):
                gui = None                                        # (pywebview tries Qt then)
        self.webview.start(gui=gui, private_mode=True)
        self._closing = True
        self.ipc.close()

    # ---- tracks --------------------------------------------------------------------------------------

    def full_path(self, p):
        if not p or "://" in p:
            return p
        try:
            return p if os.path.isabs(p) else os.path.normpath(os.path.join(self.working_dir, p))
        except (TypeError, ValueError):
            return p

    def reload(self):
        media = self.full_path(self.path) or ""
        if media != self.cache_path:
            self.cache.clear()
            self.cache_path = media
        res, need = [], []
        order = 0
        if self.raw_tracks and media:
            for d in self.raw_tracks:
                if not isinstance(d, dict) or d.get("type") != "sub":
                    continue
                ext = bool(d.get("external"))
                tid = int(num(d.get("id"), 0))
                ext_file = self.full_path(d.get("external-filename") or "") if ext else None
                my_order = -1 if ext else order
                if not ext:
                    order += 1
                key = ("ext:%s" % ext_file) if ext else ("int:%d" % tid)
                t = self.cache.get(key)
                if t is None:
                    t = self.cache[key] = Track(key)
                    t.external = ext
                    t.ext_file = ext_file
                    t.codec = d.get("codec") or ""
                    t.image = t.codec in IMAGE_CODECS
                    t.ff_index = int(num(d.get("ff-index"), -1))
                    t.src_id = int(num(d.get("src-id"), -1))
                    if t.image:
                        t.note = intl.tr(IMAGE_NOTE)
                    else:
                        need.append(t)
                t.id = tid
                t.order = my_order
                t.lang = d.get("lang") or ""
                t.title = d.get("title") or ""
                if ext and not t.title and ext_file:
                    t.title = os.path.basename(ext_file)
                res.append(t)
        self.tracks = res
        if need:
            for t in need:
                t.loading = True
            threading.Thread(target=self._load_worker, args=(need, media, order), name="sub-loader", daemon=True).start()
        self.push_tracks()

    def _load_worker(self, need, media, internal_count):
        internals = []
        for t in need:
            if not t.external:
                internals.append(t)
                continue
            lines, note = None, None
            try:
                f = t.ext_file
                if f and "://" not in f and os.path.isfile(f):
                    lines = subs.parse_file(f, self.codepage) if subs.can_parse(f) else self.ffmpeg_extract(f, 0)
            except Exception as ex:                                 # noqa: BLE001
                note = intl.tr("could not read the subtitle file: %s") % ex
            self._done(t, lines, note)
        if internals:
            try:
                self._load_internal(internals, media, internal_count)
            except Exception:                                       # noqa: BLE001
                for t in internals:
                    if t.loading:
                        self._done(t, None, None)

    def _load_internal(self, internals, media, internal_count):
        local = bool(media) and "://" not in media and os.path.isfile(media)
        left = list(internals)
        if local and mkv.is_matroska(media):
            try:
                mk = mkv.MkvReader.read_subtitles(media, lambda p: self.q.put(("task", lambda: self._set_percent(p))))
            except Exception:                                       # noqa: BLE001 (a damaged file: ffmpeg may read it)
                mk = []
            self.q.put(("task", lambda: self._set_percent(-1)))
            by_number = all(t.src_id >= 0 and any(m.number == t.src_id for m in mk) for t in internals)
            for t in internals:
                m = None
                if by_number:
                    m = next(x for x in mk if x.number == t.src_id)
                elif len(mk) == internal_count and 0 <= t.order < len(mk):
                    m = mk[t.order]
                if m is None:
                    continue
                left.remove(t)
                self._done(t, m.lines, intl.tr(IMAGE_NOTE) if m.lines is None else None)
        for t in left:
            lines = None
            if t.ff_index >= 0 and media:
                try:
                    lines = self.ffmpeg_extract(media, t.ff_index)
                except Exception:                                   # noqa: BLE001
                    lines = None
            self._done(t, lines, None)

    def _set_percent(self, p):
        if p != self.load_percent:
            self.load_percent = p
            self.push_tracks()

    def find_ffmpeg(self):
        if not self.ffmpeg_searched:
            self.ffmpeg_searched = True
            here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
            local = os.path.join(here, "ffmpeg.exe" if IS_WINDOWS else "ffmpeg")
            self.ffmpeg = local if os.path.isfile(local) else shutil.which("ffmpeg")
        return self.ffmpeg

    def ffmpeg_extract(self, file, stream_index):
        """Optional fallback for containers this program cannot read itself (needs ffmpeg)."""
        exe = self.find_ffmpeg()
        if not exe:
            return None
        kw = {"creationflags": 0x08000000} if IS_WINDOWS else {}
        p = subprocess.run([exe, "-nostdin", "-v", "error", "-i", file, "-map", "0:%d" % stream_index,
                            "-f", "srt", "-"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=300, **kw)
        out = p.stdout.decode("utf-8", "replace")
        return subs.parse_srt_like(out) if out.strip() else None

    def _done(self, t, lines, note):
        self.q.put(("task", lambda: self._done_ui(t, lines, note)))

    def _done_ui(self, t, lines, note):
        t.loading = False
        if lines is not None:
            t.lines = lines
        elif note is None:
            # nothing could pre-read this track: collect lines while they are played
            t.live = True
            t.lines = []
            t.note = intl.tr("lines are collected as they are played (this file's embedded subtitles cannot be read in advance)")
        else:
            t.note = note
        if t in self.tracks:
            self.push_tracks()

    def live_capture(self, start):
        if start is None:
            return
        t = next((x for x in self.tracks if x.id == self.sid), None)
        if t is None or not t.live:
            return

        def got_text(text):
            def got_end(end):
                s = subs.clean_markup(text) if isinstance(text, str) and text else None
                if not s or any(abs(l.start - start) < 0.01 and l.text == s for l in t.lines):
                    return
                i = 0
                while i < len(t.lines) and t.lines[i].start <= start:
                    i += 1
                t.lines.insert(i, subs.SubLine(start, num(end, start + 3), s))
                self.push_tracks()                               # (the count changed: the page fetches the lines)
            self.ipc.get_property("sub-end", got_end)
        self.ipc.get_property("sub-text", got_text)


def _err(msg):
    # pythonw (Windows, no console) may have no stderr at all
    if sys.stderr is not None:
        try:
            sys.stderr.write(msg + "\n")
        except OSError:
            pass


def main(argv):
    ap = argparse.ArgumentParser(description="Subtitle Browser for mpv")
    ap.add_argument("--ipc", "--pipe", dest="ipc", required=True, help="mpv input-ipc-server path")
    ap.add_argument("--theme", default="", help="palette as JSON (from ESH's menu look)")
    ap.add_argument("--lang", default="en", help="language of the texts (ESH's intl/<code>.json)")
    ap.add_argument("--version", action="version", version=__version__)
    args = ap.parse_args(argv)
    intl.load(args.lang)
    try:
        palette = json.loads(args.theme) if args.theme else {}
    except ValueError:
        palette = {}
    try:
        app = App(args.ipc, palette)
    except ConnectionError as e:
        _err(str(e))
        return 2
    try:
        app.run()
    except Exception as e:                                          # noqa: BLE001 (no GUI backend, no display)
        _err("cannot open the window: %s" % e)
        return 4
    return 0
