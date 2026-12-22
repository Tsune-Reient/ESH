#!/usr/bin/env python3
"""Launcher: python3 subtitle_browser.py --ipc /path/to/mpv-socket   (Windows: --ipc \\\\.\\pipe\\name)

Started by ESH (modules/subtitle_browser.lua), which also passes --theme and --lang.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

try:
    import webview  # noqa: F401
except ImportError:
    # (exit status 3 tells modules/subtitle_browser.lua that pywebview is missing; it shows how to install it)
    if sys.stderr is not None:
        sys.stderr.write("pywebview is missing: pip install pywebview  (Arch/CachyOS: sudo pacman -S python-pywebview; "
                         "Debian/Ubuntu: sudo apt install python3-webview)\n")
    sys.exit(3)

from sbrowser.app import main  # noqa: E402

if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
