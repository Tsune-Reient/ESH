# Subtitle browser

![The Subtitle browser](../assets/screenshots/subtitle-browser.png)

`Alt+b` opens a window of its own, which you can move to another display, and closes it again. It lists every line of a subtitle track with timestamps:

- it follows playback in real time (**Follow**; scrolling or selecting a line turns it off, `Esc` turns it back on)
- search: `Ctrl+F`, `Enter` / `F3` next, `Shift+Enter` / `Shift+F3` previous; **Only matches** hides every line that does not match instead of just highlighting them
- a click only **selects**; a **double-click** or `Enter` seeks there; the **right button** gives Seek / Copy text / Copy with timestamps / Show this track in the player, for the column you click on
- **Second column**: choose another track in the second dropdown and it is shown beside the first one, line by line (matched by time); search looks in both
- the bottom pane shows the **other subtitle tracks at the same moment** (or at the selected line) without switching the track in the player; *Tracks ▾* chooses which; *▾ Other tracks* in the status bar hides or shows the pane
- the top dropdown lists any track without changing the player's track
- `Ctrl` + wheel / `Ctrl +` / `Ctrl -` zoom, `Space` pause, *On top* keeps the window above others
- the window's size, position, zoom and track choices are remembered

Embedded Matroska tracks are read directly (no ffmpeg needed), as are external `.srt`, `.ass`, `.ssa` and `.vtt` files; tracks of other containers such as mp4 need `ffmpeg`, otherwise their lines are collected as they play. Image subtitles (PGS, VobSub) have no text and are shown as such.

By default the window is drawn in the look of the menu: its theme, the colors and the font of **General › Menu appearance**. It changes with them at once, while it is open, also while a look is only being previewed in the menu. **Subtitle browser › Appearance** gives it a look of its own: turn **Follow the menu theme** off, then pick a **Color theme** (the same list as the menu's), single colors and a **Font**; whatever you leave empty stays as in the menu. The window changes while you move through those lists. Its texts are in the menu language (chosen when the window opens). The window is a web view (pywebview): it needs Python 3 with pywebview (see [Optional programs](Installation.md#optional-programs)); if Python is not found by its usual name, set **Advanced › Subtitle browser › Python program**. It talks to mpv over mpv's JSON IPC: the `input-ipc-server` you set is used, otherwise one is made for this mpv.

**From `input.conf`.** Bind a key of your own with `script-binding esh/subtitle-browser`, or use the script messages `subtitle-browser-toggle`, `subtitle-browser-open` and `subtitle-browser-close` (for example `F9 script-message subtitle-browser-toggle`).

**Niri.** On Linux the window is a GTK window, native on Wayland, with the app-id `subtitle_browser`. To open it floating:

```
window-rule {
    match app-id="(?i)^subtitle_browser$"
    match title="^Subtitle Browser"
    open-floating true
}
```

*On top* is greyed out on Niri: it has no always-on-top, and a focused fullscreen window covers floating windows. Put the window on another monitor or workspace, or use niri's windowed fullscreen (`toggle-windowed-fullscreen`) instead of mpv's.

Run it without mpv's script system (to see its errors): `python3 scripts/esh/subtitle_browser/subtitle_browser.py --ipc /path/to/mpv-socket` (Windows: `--ipc \\.\pipe\name`). Its tests: `python3 -m unittest discover -s tests` inside `subtitle_browser/`.
