"""Client for mpv's JSON IPC (unix socket on Linux/macOS, named pipe on Windows).

All callbacks are delivered through `sink(kind, payload)` from the reader thread; the UI
puts them on a queue and handles them on its own thread.
"""
import json
import socket
import sys
import threading
import time

IS_WINDOWS = sys.platform.startswith("win")

if IS_WINDOWS:
    import ctypes
    from ctypes import wintypes

    _k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    _k32.CreateFileW.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.DWORD, wintypes.LPVOID,
                                 wintypes.DWORD, wintypes.DWORD, wintypes.HANDLE]
    _k32.CreateFileW.restype = wintypes.HANDLE
    _k32.ReadFile.argtypes = [wintypes.HANDLE, wintypes.LPVOID, wintypes.DWORD,
                              ctypes.POINTER(wintypes.DWORD), wintypes.LPVOID]
    _k32.ReadFile.restype = wintypes.BOOL
    _k32.WriteFile.argtypes = [wintypes.HANDLE, wintypes.LPCVOID, wintypes.DWORD,
                               ctypes.POINTER(wintypes.DWORD), wintypes.LPVOID]
    _k32.WriteFile.restype = wintypes.BOOL
    _k32.PeekNamedPipe.argtypes = [wintypes.HANDLE, wintypes.LPVOID, wintypes.DWORD, wintypes.LPVOID,
                                   ctypes.POINTER(wintypes.DWORD), wintypes.LPVOID]
    _k32.PeekNamedPipe.restype = wintypes.BOOL
    _k32.CloseHandle.argtypes = [wintypes.HANDLE]
    _k32.CloseHandle.restype = wintypes.BOOL
    _INVALID = ctypes.c_void_p(-1).value
    _GENERIC_RW = 0xC0000000
    _OPEN_EXISTING = 3


class MpvIpc:
    def __init__(self, sink):
        self.sink = sink
        self._sock = None
        self._handle = None
        self._closed = False
        self._wlock = threading.Lock()
        self._plock = threading.Lock()
        self._pending = {}
        self._next_id = 1
        self._thread = None

    # ---- connection -------------------------------------------------------------------

    def connect(self, path, timeout=5.0):
        until = time.time() + timeout
        while True:
            try:
                if IS_WINDOWS:
                    self._connect_pipe(path)
                else:
                    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
                    try:
                        s.connect(path)
                    except OSError:
                        s.close()
                        raise
                    self._sock = s
                return True
            except OSError:
                if time.time() > until:
                    return False
                time.sleep(0.15)

    def _connect_pipe(self, name):
        prefix = "\\\\.\\pipe\\"
        if not name.lower().startswith(prefix.lower()):
            name = prefix + name
        h = _k32.CreateFileW(name, _GENERIC_RW, 0, None, _OPEN_EXISTING, 0, None)
        if h is None or h == _INVALID:
            raise OSError(ctypes.get_last_error(), "cannot open pipe")
        self._handle = h

    def start(self):
        self._thread = threading.Thread(target=self._read_loop, name="mpv-ipc", daemon=True)
        self._thread.start()

    # ---- reading ----------------------------------------------------------------------

    def _chunks(self):
        if IS_WINDOWS:
            buf = ctypes.create_string_buffer(65536)
            avail = wintypes.DWORD()
            got = wintypes.DWORD()
            while not self._closed:
                # Only read when data is waiting: a blocking ReadFile on this synchronous handle
                # would also block WriteFile from the UI thread.
                if not _k32.PeekNamedPipe(self._handle, None, 0, None, ctypes.byref(avail), None):
                    return
                if avail.value == 0:
                    time.sleep(0.008)
                    continue
                n = min(avail.value, len(buf))
                if not _k32.ReadFile(self._handle, buf, n, ctypes.byref(got), None) or got.value == 0:
                    return
                yield buf.raw[:got.value]
        else:
            while not self._closed:
                try:
                    b = self._sock.recv(65536)
                except OSError:
                    return
                if not b:
                    return
                yield b

    def _read_loop(self):
        acc = b""
        try:
            for chunk in self._chunks():
                acc += chunk
                while True:
                    i = acc.find(b"\n")
                    if i < 0:
                        break
                    line, acc = acc[:i], acc[i + 1:]
                    self._dispatch(line)
        except Exception:                                       # noqa: BLE001 - reader must not die noisily
            pass
        if not self._closed:
            self._closed = True
            self.sink("closed", None)

    def _dispatch(self, line):
        try:
            msg = json.loads(line.decode("utf-8", "replace"))
        except ValueError:
            return
        if not isinstance(msg, dict):
            return
        if "event" in msg:
            self.sink("event", msg)
            return
        rid = msg.get("request_id")
        if rid is not None:
            with self._plock:
                cb = self._pending.pop(rid, None)
            if cb is not None:
                self.sink("reply", (cb, msg.get("data") if msg.get("error") == "success" else None))

    # ---- writing ----------------------------------------------------------------------

    def _send(self, obj):
        if self._closed:
            return
        data = (json.dumps(obj, ensure_ascii=False) + "\n").encode("utf-8")
        try:
            with self._wlock:
                if IS_WINDOWS:
                    written = wintypes.DWORD()
                    _k32.WriteFile(self._handle, data, len(data), ctypes.byref(written), None)
                else:
                    self._sock.sendall(data)
        except OSError:
            pass

    def command(self, *args):
        self._send({"command": list(args)})

    def observe(self, ident, prop):
        self.command("observe_property", ident, prop)

    def get_property(self, prop, callback):
        with self._plock:
            rid = self._next_id
            self._next_id += 1
            self._pending[rid] = callback
        self._send({"command": ["get_property", prop], "request_id": rid})

    def close(self):
        self._closed = True
        try:
            if IS_WINDOWS:
                if self._handle is not None:
                    _k32.CloseHandle(self._handle)
                    self._handle = None
            elif self._sock is not None:
                try:
                    self._sock.shutdown(socket.SHUT_RDWR)
                except OSError:
                    pass
                self._sock.close()
        except OSError:
            pass
