# Troubleshooting

**Typing Cyrillic in a menu list finds nothing.** Start mpv from a terminal with `mpv --msg-level=esh=v`, open a list and type a few letters. The script then prints one `key:` line for every key it receives (the key's name and its text), one `search:` line with the number of rows found, and, once at start, a `search self-test` line with the Lua version and the locale. Those lines show whether the letters arrive and how they are matched.

**Nothing is translated.** Check that **Source language** and **Target language** are set (they are empty until you choose them; a message on the screen says so, and the welcome window opens at start), that they are the right languages, and that the service (**Translator**) works (a missing key or a used-up quota is reported on screen). Also see the next entry.

**Hover and Auto-translation do nothing, and a note says the subtitles match neither language.** The subtitle track is in a language that is neither *Source language* nor *Target language*, so these two are off for it (see [Subtitles in a third language](Features.md#subtitles-in-a-third-language)). Choose another track, change the two languages, or turn **Ignore other languages** off (**Advanced › Translation behavior**). A wrong language tag on a track has the same effect: fix the tag, or the file name of an external subtitle (`movie.en.srt`).

**A subtitle is translated the wrong way, or is not swapped.** The swap (**Advanced › Translation behavior**) needs to know the language of the subtitle: it uses the track's language tag, or, for an untagged track, the writing system of the text (which cannot tell apart two languages that share one, such as English and German). Tag the track (for an external file, name it like `movie.ru.srt`), or turn **Reverse for subtitles in my language** off and set the two languages yourself.

**"Missing … API key".** The service you chose needs a key. Add it under **Advanced › API keys** (or in the service list, under **Advanced ›**), or switch the service back to MyMemory.

**LLM: "Choose the LLM provider" or "Missing LLM API key".** The service is LLM but something is not set yet: open **Advanced › LLM** and fill in the provider and the key. **"LLM model list failed"**: the automatic model choice could not read the provider's model list (the message says why, e.g. HTTP 403 for a wrong key); type the model in **LLM model** instead. A provider that runs on your computer needs no key.

**LLM: "HTTP 401", "HTTP 404" or "HTTP 429".** The server's own message follows the number. 401 is usually a wrong or missing key, 404 a wrong model name or address, 429 a limit reached or an empty account. With **Custom**, check that the address is the full one (ending in `/chat/completions`).

**LLM: the popup takes many seconds.** The model is probably thinking before it answers. Use a smaller, faster model, or turn its thinking down or off with **LLM extra fields** (see [LLM translation](Translation-services.md#llm-translation)). A local model is also slow the first time, while it is loaded.

**LLM: "API returned no translated text".** The model sent an empty answer, often because a thinking model used up its allowance on thinking. See the entry above.

**"quota reached".** MyMemory's daily limit is used up. Add an email (**MyMemory email**, shown right under MyMemory in the service list, or under **Advanced › API keys**) or choose another service.

**Windows: "curl could not check the certificate revocation".** Windows' curl fails when it cannot reach the server that reports revoked certificates (some proxies, antivirus programs and ISPs block it). Set **Skip revocation check** (**Advanced**, listed on Windows only) to yes. Only that check is skipped; the certificate itself is still verified.

**Hover areas do not line up with the words.** If the subtitle uses fonts embedded in the video, make sure `ffmpeg` and `ffprobe` are installed. If it still drifts, try **Hover-area font** (**Advanced › Font matching**), and use the debug view to see where the model differs from the real subtitle.

**The settings menu does not open.** It needs mpv 0.41 or newer and a player window (it cannot be shown without one).

**A key does nothing on another keyboard layout.** Check that **Keybindings › Keys work on any keyboard layout** (`any_keyboard_layout=yes`) is on; it needs mpv built with LuaJIT, and on Linux X11 or XWayland. When it cannot work, mpv's log says why (so does a message when you switch it on in the menu). Without that, add the layout's variant after a `|`, for example `key_auto=Alt+t|Alt+е`.

**The "open website" key or a click on a word opens the wrong website or fails.** If the website is set to *Custom*, choose **Custom** again to see or change its link (each website has its own). A website with no service or no key does not open: check it in **Search in browser** or **Click-a-Word**. Reverso and MyMemory links only work for the languages listed under [Search in browser](Features.md#search-in-browser) and need the subtitle's language (with *Source language* on `auto`, the track must be tagged). The dictionaries only suit English words.

**The player loses the keyboard after a website opens.** Check that **Keep focus on mpv** (**Advanced**) is on. On Linux with X11 install `xdotool` or `wmctrl`; on Wayland it works with niri, Sway and Hyprland. GNOME and KDE (Wayland) have no command for it. On Windows the PowerShell program that gives the focus back is blocked if PowerShell is restricted by policy.

**A hover pause does not end.** The pause is given back shortly after the pointer leaves the subtitle (**Unpause delay**), when the subtitle changes, or when you open the settings menu. If you paused or unpaused the video by hand in between, the script no longer touches it: press Space.

**The mouse pointer jumps to the middle of the display after clicking a word.** On niri this happens when the focus is returned to mpv from a window on another monitor, which is what **Return focus across monitors** (**Advanced**, on by default) does. Turn it off to keep the pointer where it is; the keyboard then stays with the browser until you click mpv. See [Keeping focus on the player](Tuning-and-debugging.md#keeping-focus-on-the-player).

**Detailed mode shows a red line for a dictionary.** That source did not answer: the message says why (no network, an unexpected answer, "not answering right now (HTTP 502)", or "limiting requests … resting"). The other sources are not affected. A resting source starts again by itself (see *Rate limits* in [Detailed mode](Features.md#detailed-mode)); to check whether your connection is being limited, run `curl -i "https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=fr&dt=t&q=hello"` in a terminal: a first line with `429` means Google is limiting your connection, `200` means it is not. You can also switch the source off under **Hover › Detailed mode settings › Dictionaries**. Words already looked up are kept (**Remember looked-up words**) and need no request.

**Detailed mode says "No dictionary entries found".** None of the enabled dictionaries knows the word, often because it is a conjugated or inflected form, a name, or a word of the wrong language (check **Source language**). The English dictionary only knows English words.

**A word is not read aloud.** The right mouse button reads it (**Keybindings › Mouse**) while Detailed mode is on. The sound is played by a second `mpv` (or `ffplay`) that must be on your `PATH` (on Windows, next to `mpv.exe` also works). Check the volume (**Pronunciation volume**); with **Pronunciation source** *custom*, check that the link gives an audio file.

**The wheel or the right button does nothing different on a word.** They are only taken over while Detailed mode is on and the pointer is on a word, and a button that Click-a-Word or Word selection uses is left to them.

**Ctrl + drag does not select.** The press must start on a word (not on the space beside the subtitle), and there must be at least one Word selection website with a button (**Word selection** menu and **Keybindings › Mouse**). If a frame appears but nothing opens on release, the button was let go too far from the subtitle (that is how a selection is undone).

**`Alt` + click does nothing.** Some Linux desktops use `Alt` + click to move windows and never pass it to mpv. Give **Click-a-Word button 3** another button under **Keybindings › Mouse**.
