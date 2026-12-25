# Installation and first run

How to install ESH, what else it needs for some features, and what happens the first time it starts.

## Easy install and updates

The installers are on the Releases page: `install-windows.zip` (unpack it, both files stay together) and `install-linux-macos.sh` (their sources are in the `installer/` folder of the repository). They install the latest release, and do the same on every system:

1. List the mpv config folders it finds and let you choose, or enter another one.
   - **Linux and macOS:** `$MPV_HOME`, `$XDG_CONFIG_HOME/mpv` or `~/.config/mpv`, the old `~/.mpv`, and mpv from Flatpak or Snap.
   - **Windows:** `%MPV_HOME%`, the standard `%APPDATA%\mpv`, and every `portable_config` folder next to an `mpv.exe` it can find (in PATH, registered with `mpv-register.bat`, `mpv-install.bat` or **Open with**, a running mpv, Scoop, winget, Program Files, `C:\mpv`, Downloads and Desktop). An mpv.exe with a `portable_config` folder uses only that folder, so this is where ESH has to go for it. A portable mpv that was never registered can be anywhere and Windows does not know about it. If yours is not in the list, choose `c` and enter (or drop into the window) the path of `mpv.exe` or of its folder, or start mpv and choose `r` to search again. The installer warns you when a new `portable_config` folder would make mpv ignore your settings in `%APPDATA%\mpv`.
2. Ask before every step that changes something of yours: creating the folder, installing ESH, replacing an installed `scripts/esh/` (your own changes to its files are lost), and writing, resetting or adding to `esh.conf`. If ESH is already installed in exactly one folder, that one is offered for the update.
3. Download the latest release with `git` when it is installed, or as a zip from GitHub when not, and replace `scripts/esh/`.
4. Leave `script-opts/esh.conf` and everything else of yours alone. Only a first install writes the default `esh.conf`.
5. Check the programs ESH can use ([see below](#optional-programs)) and tell you which are missing and how to install them on your system. For each one it can install with your package manager (winget on Windows) or pip, it shows the command and asks whether to run it. With `-Yes` / `--yes` it only lists them and installs none.

The messages are in the language of your system, in all the languages of the ESH menu (English when yours is not among them); `-Lang de` / `--lang de` chooses another one. The texts are in `installer/intl/<code>.json`: the installer reads them next to itself, or downloads the one file it needs from the repository.

### Updating from the menu

**Update** in the settings menu (below **Advanced**, `Alt+m`) works like the update page of uosc:

1. It shows the installed version (the commit, and the day the installer put it there).
2. **Check for updates** asks the repository for the latest release (or, if you gave the installer `--ref` / `-Ref`, the newest commit of that branch). A GitHub repository is asked with `curl`, any other one with `git ls-remote`. For a GitHub repository it also lists the [programs ESH can use](#optional-programs) that are missing, with the command that installs each. **Install missing programs** opens a terminal window where the installer asks for each one; nothing is installed without your yes. Check again afterwards to refresh the list.
3. When there is something newer you get two rows: **Update ESH** and **Update ESH, leave esh.conf alone**. Both download and run the installer of that version (`installer/install-windows.ps1` or `installer/install-linux-macos.sh`) for this config folder, which replaces `scripts/esh/`. The first one also adds the new settings to `esh.conf` and saves a backup first (see below); the second one does not touch `esh.conf`.
4. When it is done the menu says so. **Restart mpv** for the new version to take effect: until then, parts of ESH that were not used yet in this session are not loaded, because they would belong to the new version. **Quit mpv** is the last row.

The version is known from `scripts/esh/.esh-version`, which only the installer writes. An ESH that was copied by hand shows a note instead; run the installer once and the menu works from then on. Updating from the menu needs the repository to be on GitHub (the installer is downloaded from there); for another host, run the installer yourself. **Open changelog** opens the Releases page of the repository in your browser.

### New settings after an update

ESH does not need your `esh.conf` to be complete: a setting that is not in the file simply uses its default, and a setting the file has but this version no longer knows is ignored (mpv writes a line about it to its log). So an old `esh.conf` never breaks anything.

What you miss is seeing the new settings, with their comments, in your file. So when an update brings settings your file does not have, the installer lists them and asks:

1. **Add them to the end of your `esh.conf`?** Only settings that are missing are added, each with the comment lines above it in the new file, after a marked header. Nothing above it is touched (the file is appended to, not rewritten), your values and comments stay byte for byte, and the file's line endings are kept.
2. **Save a backup first?** The copy is saved next to the file as `esh.conf.bak.<date and time>`.

Answer no to the first and nothing changes (you will be asked again at the next update that has the same missing settings). With `-Yes` / `--yes` it adds the settings and makes the backup without asking; `-NoMergeConfig` / `--no-merge-config` skips the merge, and `-NoBackup` / `--no-backup` skips only the backup. `-OverwriteConfig` / `--overwrite-config` is the other way round: it replaces your file with the default one, always saving the old file as `.bak` first.

Run the installer again whenever you want to update. It compares the installed version with the latest release and does nothing when you are up to date.

| | Windows | Linux / macOS |
|---|---|---|
| Install or update | double-click `install-windows.bat` | `bash install-linux-macos.sh` |
| Only check | `install-windows.bat -Check` | `bash install-linux-macos.sh --check` |
| Choose the folder yourself | `-Path "D:\mpv\portable_config"` | `--path ~/.config/mpv` |
| Never ask, do every step except installing programs (scripts need this, even with a folder given) | `-Yes` | `--yes` |
| Reinstall | `-Force` | `--force` |
| Reset `esh.conf` to the defaults (the old file is saved as `.bak`) | `-OverwriteConfig` | `--overwrite-config` |
| Another repository, or a branch or tag instead of the latest release (`main`: the newest code) | `-Repo URL -Ref NAME` | `--repo URL --ref NAME` |
| Use a zip even when git is installed | `-NoGit` | `--no-git` |
| Language of the messages | `-Lang CODE` | `--lang CODE` |
| Only check the programs ESH can use, and offer to install the missing ones | `-Deps` | `--deps` |
| Skip the offer to add new settings to `esh.conf` | `-NoMergeConfig` | `--no-merge-config` |
| With `-Yes`: no backup before adding settings | `-NoBackup` | `--no-backup` |

The check returns exit code 10 when an update is available, 0 when up to date and 2 when ESH is not installed, so it works in a scheduled task or cron job.

On Windows, SmartScreen may warn about a downloaded `.bat`: choose **More info**, then **Run anyway**. Close mpv (and the Subtitle browser window) before updating, because Windows will not replace files that are in use.

## Install by hand

Needs **mpv 0.41 or newer**.

Copy the `scripts` and `script-opts` folders into your mpv config folder, so that you get:

```
scripts/esh/main.lua
scripts/esh/modules/*.lua
scripts/esh/subtitle_browser/
scripts/esh/intl/<code>.json
script-opts/esh.conf
```

The script is a folder so that mpv only reads what is used: `main.lua` (subtitles, hover, translation) and `modules/platform.lua` are loaded at start; the settings menu (`ui.lua`, with its menu themes in `themes.lua` and its color themes in `schemes.lua`, and `settings.lua`; `uicolors.lua` only for the color theme "Match the UI"), Detailed mode (`detail.lua`), the Subtitle slide (`slide.lua`, only once it is switched on), the Subtitle browser (`subtitle_browser.lua` and its window, `subtitle_browser/`) and the texts of the menu language (`intl/<code>.json`) are read the first time they are needed. To add a menu language, copy `intl/ru.json` to `intl/<code>.json`, translate the right-hand texts, and add the code and the language's own name to `feature.interface_languages` in `main.lua`, and do the same for the installer (`installer/intl/<code>.json` and the language lists in the two scripts) (the menu list, the check of `ui_language` and the subtitle browser's `--lang` all use it).

| System | Config folder |
|---|---|
| Windows | `%APPDATA%\mpv\` (paste it into the Explorer address bar), or the `portable_config\` folder next to `mpv.exe` if you use a portable mpv |
| Linux | `~/.config/mpv/` |
| macOS | `~/.config/mpv/` |

Keep the folder name `esh`: mpv names the script after it, and the `.conf` file must be called `esh.conf`.

### Optional programs

The script starts these programs when a feature needs them. Everything works without the ones you do not need.

| Needed for | Windows | Linux | macOS |
|---|---|---|---|
| Hover translation and Auto-translation (services) | `curl.exe`, part of Windows 10 (1803+) and 11 | `curl` | `curl`, built in |
| Fonts embedded in the video, and joining split sentences from an embedded subtitle track | `ffmpeg.exe` and `ffprobe.exe` on your `PATH` or next to `mpv.exe` (not part of Windows) | `ffmpeg`, `ffprobe` | `ffmpeg`, `ffprobe` |
| Detailed mode: reading a word aloud | `mpv` (started again, apart from the player) or `ffplay` on your `PATH`; on Windows also next to `mpv.exe` | `mpv` or `ffplay` | `mpv` or `ffplay` on your `PATH` |
| The list of installed fonts in the settings menu | PowerShell, part of Windows | `fc-list` (fontconfig) | `osascript`, built in |
| Opening a website | your default browser, or the browser chosen in **General** | `xdg-open`, or the chosen browser's own command | `open`, built in |
| Keeping the keyboard focus on mpv after a website opens | PowerShell, part of Windows | `xdotool` or `wmctrl` (X11); the commands of niri, Sway and Hyprland (Wayland) | built in (`open -g`) |
| Copying the subtitle | mpv's own clipboard | `wl-copy`, `xclip` or `xsel` (otherwise mpv's own clipboard) | mpv's own clipboard |
| The Subtitle browser window | Python 3 from python.org, then `pip install pywebview` (it uses Edge WebView2, part of Windows 10 and 11) | Python 3 with pywebview: Arch/CachyOS `python-pywebview`, Debian/Ubuntu `python3-webview`, others `pip install pywebview` (it uses WebKitGTK through PyGObject, or Qt) | `pip3 install pywebview` |
| The Subtitle browser: tracks of containers other than Matroska | `ffmpeg.exe` (otherwise their lines are collected as they play) | `ffmpeg` | `ffmpeg` |

## Quick start

1. When mpv starts and the languages are not chosen yet, the [welcome window](#welcome-window-and-menu-language) opens. Choose **Source language** (the language of the subtitles, or `auto`) and **Target language** (your language), then **Done**. You can also open the settings menu yourself (default key `Alt+m`) and find them in **General**. If you do not want websites to open in your system's default browser, choose one under **Open in browser**.
2. Play a video with subtitles and rest the pointer on a word.
3. Press `Alt+t` to translate every line, or `c` to open the line in a website. Click a word to open it in a browser too.

### Welcome window and menu language

![The welcome window](../assets/screenshots/welcome-window.png)

**Source language** and **Target language** are **not set** by default, and nothing is translated until both are chosen. While either is empty, a small window opens when mpv starts (once a player window exists: at once, or when the first file is loaded). The video is paused the moment the script starts, before the window is drawn, and **stays paused** when the window is closed (press the pause key to carry on); if no player window appears within 10 seconds the pause is given back. The window asks for the source language, the target language, Detailed mode (on or off: while its row is chosen, what it looks like is shown on the screen), the menu theme and the menu language, and each row opens its list right there. The **Done** button saves the choices in `esh.conf` (it asks for both languages first) and then shows how to open the settings menu again for everything else (`Alt+m` by default): **OK** closes that, **More settings** opens the whole menu. `Esc` leaves the welcome window without saving. The window appears at every start until both languages are saved. A key or a click that needs the languages (a website key, Click-a-Word, Auto-translation) says so on the screen instead of doing nothing.

**Menu language** (**General**, `ui_language`): the first time ESH starts (while `esh.conf` has no `ui_language`), it takes the language of your system: from the environment (`LC_ALL`, `LC_MESSAGES`, `LANG`, and the list in `LANGUAGE`) on Linux, from the display language on Windows and from the preferred languages on macOS. A system language that ESH has no texts for (or one it cannot find) gives **English US**. The welcome window is already in that language, and **Done** (or **Save**) writes it to `esh.conf`, so from then on it is your choice and does not follow the system any more. The languages are English US, English UK, Беларуская, Български, 简体中文 and 繁體中文, Čeština, Dansk, Nederlands, Eesti, Suomi, Français, Deutsch, Ελληνικά, हिन्दी, Magyar, Bahasa Indonesia, Italiano, 日本語, Қазақша, 한국어, Latviešu, Lietuvių, Polski, Português (Brasil) and Português (Portugal), Română, Русский, Español, Svenska, ไทย, Türkçe, Українська and Tiếng Việt. A language translates the settings menu and its windows, the help, the messages shown on the screen, the texts of the popups (*Searching…*, the Detailed panel's headings and hints) and the Subtitle browser window. The list of languages is then sorted by their names in the menu language, and typing in a list finds a row by its English or its translated name. Accents do not have to be typed (`cestina` finds *Čeština*, `espanol` finds *Español*), and Greek is found without its accents. Names of services, files and keys and the details of error messages from a service stay as they are. The choice applies at once and is saved with **Save** like any other setting.

### Default keys

Every key can be changed in the menu (**Keybindings**, then press the new key), or turned off. **Keybindings › Keys work on any keyboard layout** (on by default, needs mpv built with LuaJIT) makes letter keys work on other layouts.

| Action | Default | Setting |
|---|---|---|
| Open the subtitle in website 1 | `c` | `key_browser_1` |
| Open the subtitle in a website you added (2, 3 …) | the key you choose | `key_browser_2`, `key_browser_3` … |
| Auto-translation on / off | `Alt+t` | `key_auto` |
| Hover translation on / off | `Alt+h` | `key_hover` |
| Detailed mode on / off | `Alt+d` | `key_detail` |
| Copy the subtitle | `Ctrl+Alt+c` | `key_copy` |
| Copy the translation | `Ctrl+Shift+c` | `key_copy_translation` |
| Open (and close) the settings menu | `Alt+m` | `key_settings` |
| Open (and close) the Subtitle browser | `Alt+b` | `key_subtitle_browser` |
| Debug view on / off | `Ctrl+Alt+d` | `key_debug` |
| Save a debug report (only while the debug view is on) | `Alt+r` | `key_report` |
| Click a word: open it in Click-a-Word website 1 | left mouse button | `key_word_click_1` |
| Click a word: open it in a Click-a-Word website you added | the button you choose | `key_word_click_2` … |
| Detailed mode, on a word: read it aloud | right mouse button | `key_word_pronounce` |
| On a word: save it (works with Detailed mode off too) | middle mouse button | `key_word_save` |

Only website 1 of each comes ready-made. To add more, see [Search in browser](Features.md#search-in-browser) and [Click-a-Word](Features.md#click-a-word). Some Linux desktops use `Alt` + click to move windows; if yours does, choose another button for a website that uses it.
