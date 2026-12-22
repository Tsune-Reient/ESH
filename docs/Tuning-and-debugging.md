# Tuning and debugging

Things you rarely need: font matching, the debug view and keyboard focus after a website opens.

## Font matching

Hover areas are worked out by measuring the subtitle text. If a styled (ASS) subtitle uses a font embedded in an `.mkv`, mpv's subtitle renderer can see it but the renderer this script measures with cannot, and the hover areas drift away from the words. So when a video file is opened, the script extracts the embedded fonts with ffmpeg and gives them to the measuring renderer too. This needs `ffmpeg` and `ffprobe` and is skipped without them. There is nothing to set; plain subtitles (SRT and the like) have no embedded fonts and are not affected.

When a subtitle's font is not installed anywhere, the script measures with mpv's `sub-font` automatically. **Hover-area font** (**Advanced › Font matching**) forces a specific font family instead, picked from a list of the installed fonts. Leave it on *auto* unless hover areas do not line up.

**Font fallback** (on by default; **Advanced › Font matching**). When the popup or the translation copies the subtitle's font and that font has no glyph for some letter of the text (a Latin-only font with a Russian translation, say), those letters would be drawn with whatever font the system picks, which often looks mismatched. With this on, that text is drawn exactly as if **Match subtitle style** (in **Popup appearance** or **Auto-translation**) were off: mpv's own subtitle style with the font from **Popup font** / **Translation font** (*sans-serif* unless you changed it). The size still follows **Match subtitle size**. Only letters are checked (not punctuation), each letter once, and the answers are remembered. Turn it off to always use the subtitle's font.

## Debug view

The debug key (`Ctrl+Alt+d`) draws the word boxes over the subtitle (green and orange) plus a yellow copy of the subtitle as the script models it. A copy that does not sit exactly on the real text shows where the model is off (font, size, wrapping, position). Turning it on only shows the view: **it does not write a report.** A message (and a line on the view) tells which key saves one, `Alt+r` by default. That key exists only while the debug view is on, so it never takes `Alt+r` away from anything else.

Both keys are set under **Advanced › Debugging** (**Debug view** and **Save debug report**), together with **Save reports to**. A report is named `esh_debug_<playing file>_<date>_<time>.txt`, for example `esh_debug_My Movie_2026-10-28_21-30-05.txt`, so reports of different videos and runs never overwrite each other. Characters a file name cannot hold are replaced, and a long file name is shortened. (On Windows, letters other than A-Z in the video's name are replaced, because a path with such letters can only be written in small pieces.)

**Save reports to** chooses where:

- **script-opts/esh_reports** (the default): the `esh_reports` folder inside `script-opts`, next to `esh.conf`. It is created when missing.
- **Documents**, on every system. On Windows this is the real Documents folder, even when it has been moved (to OneDrive, for example); on macOS `~/Documents`; on Linux the folder your desktop calls Documents (it is read from `~/.config/user-dirs.dirs`, so a name such as *Dokumente* works), else `~/Documents`, else the home folder.
- **Home** (Linux only): your home folder itself.
- **Next to the playing file**: the folder of the playing file.
- **Custom**: choosing it opens a box for the path, with a **Browse…** button (`Ctrl+O`) to pick the folder in a window. The folder must exist.

The report contains subtitle text and file paths, so check it before sharing.

## Keeping focus on the player

Opening a website starts or wakes up your browser, which comes to the front and takes the keyboard: Space, the arrow keys and so on would stop working in mpv until you click it. **Keep focus on mpv** (on by default; **Advanced**) prevents that. The browser still opens and is shown; the keyboard stays with mpv.

| System | What happens |
|---|---|
| macOS | The website is opened with `open -g`, which does not bring the browser to the front. |
| Windows | A small PowerShell program started with the browser notices when another window takes the front and puts mpv's window back, once, within a moment (it watches for 8 seconds). |
| Linux, X11 | mpv reports when it loses the focus; it is then given back with `xdotool` or, if that is missing, `wmctrl`. |
| Linux, niri, Sway, Hyprland | The same, with the compositor's own command (`niri msg`, `swaymsg`, `hyprctl`). |
| Linux, GNOME and KDE on Wayland | These offer programs no command for this, but they normally do not give the focus to a window started from another program, so nothing is needed. |

**Where the mouse pointer goes.** Some window managers move the mouse pointer to the middle of the window or display they give the focus to; of the systems above, this matters on niri.

**niri.** Whenever the focus is moved to a window on **another monitor**, niri puts the pointer in the middle of that monitor (never when the focus stays on one monitor, and whatever `warp-mouse-to-focus` says). It has no command that puts the pointer back. The browser raising itself does not move the pointer, but returning the focus to mpv from another monitor does. The setting **Return focus across monitors** (`return_focus_other_monitor`, shown only on niri, **on by default**) decides what happens then. On, the keyboard goes back to mpv and niri moves the pointer to the middle of mpv's monitor. Off, the focus is **not returned when mpv is on another monitor than the window that has the focus** (the pointer stays where it was, and the keyboard stays with the browser until you click mpv). When both are on one monitor the focus is returned as always. To keep the focus from leaving mpv in the first place, give the browser a window rule in niri's `config.kdl`, such as `window-rule { match app-id="firefox$"; open-focused false }` (find the app-id with `niri msg windows`; `open-focused` needs niri 25.01).

Nothing is done if mpv did not have the focus when the website was opened, or if the focus is lost long after (you switched windows yourself).
