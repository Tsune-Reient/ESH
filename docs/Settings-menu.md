# The settings menu

![The settings menu](../assets/screenshots/settings-menu-hover.png)

Press the settings key (default `Alt+m`); pressing it again closes the menu, from any screen. (It does not close the menu while a key is being captured, and a key that types a character, such as a plain letter, cannot close it: the menu types that into its search box. `Esc` and **Close** always work.) Changes apply immediately. Nothing is written to disk until you choose **Save**. The look of the menu can be changed in **General › Menu theme**, and its language in **General › Menu language**. A row shows the name of a setting on the left and its value on the right.

```
Translation settings
├─ General
│  └─ Menu appearance
│     ├─ Colors
│     ├─ Corners and opacity
│     ├─ Size and font
│     ├─ Layout
│     └─ Sliding menus
├─ Search in browser
├─ Click-a-Word
├─ Word selection
├─ Hover
│  ├─ Popup appearance
│  ├─ Detailed mode              (a row: on/off)
│  └─ Detailed mode settings
│     ├─ Dictionaries
│     │  └─ Offline dictionary
│     ├─ Appearance
│     └─ Pronunciation
├─ Saving words
│  └─ Anki
├─ Subtitle slide
├─ Auto-translation
├─ Subtitle browser
│  └─ Appearance (follows the menu, or its own)
│     ├─ Colors
│     └─ Size and font
├─ Keybindings
│  ├─ Translation keys
│  ├─ Other keys
│  └─ Mouse
├─ Advanced
│  ├─ API keys
│  ├─ Custom API
│  ├─ LLM
│  ├─ Translation behavior
│  ├─ Subtitle slide
│  ├─ Detailed mode
│  ├─ Subtitle browser
│  ├─ Font matching
│  ├─ Debugging
│  ├─ Skip revocation check    (Windows only)
│  └─ Keep focus on mpv
├─ Update
├─ Help
├─ Reset all unsaved changes    (only when something is unsaved)
├─ Reset to defaults            (only when something differs from the defaults, and nothing is unsaved)
├─ Save
└─ Close
```

Every setting is inside a category. Every category menu can end with **Reset to defaults** (shown only while something in it differs from the defaults and nothing in it is unsaved: Save, or Reset unsaved changes, first) and shows **Save** and **Reset unsaved changes** while something in it is unsaved. A menu that has just one setting says **Reset to default** instead. **Advanced** holds everything you rarely need, each topic in its own menu. A setting that only exists on one system (certificate revocation, on Windows) is listed only on that system; the `.conf` file keeps it either way, so a file shared between computers is not harmed.

**Using it**

- **Up / Down** moves, **Enter** selects, **Esc** or **‹ Back** goes up one level. Esc at the top closes the menu. The mouse works too: hover to highlight, left-click to select, wheel to scroll (the highlight stays under the pointer), drag or click the scroll bar, right-click to go back.
- **Right** opens a row that ends in **›** (a category), and on a setting that opens an editor (text, keys, the language lists) it opens that editor. **Left** goes back up one level only on a **‹ Back** row. On any other row the two arrows do nothing, so a stray Left never takes you out of a menu: use **Esc** (or Enter on **‹ Back**) to go up.
- **Left / Right on a setting with values change the value**, without opening anything: on/off settings flip, short lists of choices go round (a choice that still needs a link, folder or field name is skipped until you have entered it with Enter; a service without a key is skipped), **fonts** go round through the installed fonts (previewed for a few seconds), and numbers step (**Shift** bigger, **Ctrl** finer, within their limits). The language lists are opened with Enter or Right.
- **The language lists** (Source language, Target language) stay open after a choice, so a wrong one is corrected right there. The **☆** on a row (or **Right**) marks a favorite: favorites are listed first and stay in the full list too. They are saved at once, as `favorite_languages`. In the welcome window a choice leads back to the window.
- **Typing searches.** Type in any list and it is filtered; the filter reaches into every category below it. The search is fuzzy: case does not matter (also for Cyrillic, and `ё` counts as `е`), each word you type only has to start a word of the row (`англ` finds *Английский*) or sit inside it, and three or more letters in order within one word also match (`агл` finds *Английский* too). The best fits come first, and the first one is selected, so a language is often just a few letters and Enter. With any menu language other than English the English names are found too (`eng`). The folding is done by the script itself, byte by byte, so it does not depend on the system's locale (a Cyrillic code page on Windows made the usual case folding fail). In the main menu that is every setting. Each result from a category below shows its category on the right, and a website row shows its key or button there. A result can be changed right there, with Left / Right or Enter, and the filter stays. Esc clears the filter first, then goes back.
- On/off settings flip when you press Enter. Settings with a fixed choice open a list (some lists have headings, such as *Translators* and *Dictionaries*); the languages and the fonts are picked from lists too. Text settings open a text field: Enter applies, Esc cancels, `Ctrl+V` pastes.
- A `*` in front of a row (or a category) marks a change that is not saved yet. The top line counts them: in the main menu all of them, in a category only that category's.
- API keys are never displayed. You can type a new one (masked), paste it from the clipboard, or clear it.
- **Translator** (in the **Hover** menu and in the **Auto-translation** menu) opens a list: **MyMemory** (no key needed, with its optional **MyMemory email** right under it) and **Advanced ›**, which lists Google, Yandex, DeepL, LLM and Custom API. Each of those is followed by its own key (or link) setting, the very same setting as in **Advanced › API keys** or **Advanced › Custom API**, so a key can be entered where the service is chosen. Choosing a service whose key is not set yet asks for it at once. The email and the keys are one setting each, shared by hover translation and Auto-translation: set in one place, they apply to both.
- Choosing **Custom** as a website opens a box for its link at once (choosing **Custom** for *Save reports to* opens a box for the folder, and **JSON field** for *Custom API answer* a box for the field name). Every website has its own link, so any number of websites can use a different Custom link. Esc leaves the box and changes nothing. The box for a folder also has a **Browse…** button (or `Ctrl+O`) that opens the system's folder picker (a Windows folder window, the macOS dialog, or `zenity` / `kdialog` / `yad` on Linux) and puts the folder you pick into the field.
- Settings made in the menu and in the `.conf` file are the same settings. The menu only uses friendlier names (see the [Settings reference](Settings-reference.md#settings-reference)).

**Numbers**

Numeric settings (the font sizes, **Hover delay** and **Unpause delay**) open a small stepper inside the menu instead of a text prompt (or step with Left / Right directly on the row, as above). A one-line note under the title explains the delays.

- The **◀ ▶** buttons, **Left / Right** (or Down / Up) and the **mouse wheel** change the value by one step. **Shift** makes the step bigger, **Ctrl** finer. Page Up / Page Down take a big step; Home / End jump to the smallest / largest value.
- Or just **type** the number (a comma works as a decimal point). A value outside the allowed range is not accepted, and the allowed range is shown.
- **Default** (or `R`) goes back to the default value. **Apply** (or Enter) keeps the value, **Cancel** (or Esc) undoes it. The range, the default and the step are shown under the value.

**Keybindings**

A key setting (**Keybindings** menu, and the two debug keys in **Advanced › Debugging**) opens the list of keys that action has. **Add a key**, then press the key or key combination you want: you do not type its name. Select a key to replace it with another one, press **Del** (or click **×**) to remove it, or use **Reset all** to leave the action without a key (the row then shows *not set*). An action can have several keys, for example one for each keyboard layout.

- `Esc` cancels the capture, so it cannot be used as a key. Shift+letter is saved as the capital letter (`Shift+c` is `C`).
- A key that another action of this script already uses is refused, with the name of that action, so nothing is bound twice. The `|` key cannot be used, because it separates keys in the `.conf` file.
- **The Click-a-Word and Word selection buttons** (**Keybindings › Mouse**, one per website of each) work the same way but wait for a mouse button instead of a key (**Add a mouse button**). A button can be pressed together with `Shift`, `Ctrl` or `Alt` (shown as `Shift+Left click`). A button that another Click-a-Word or Word selection website already uses is refused.
- Non-Latin letters that look like Latin ones are labelled, for example `c` and `c (Cyrillic)`.

**Previewing fonts and styles**

Fonts, font sizes and the popup style are shown on the subtitles while you choose them, before anything is applied or saved:

- Open **Hover › Popup appearance** or **Auto-translation** and the popup or translation is drawn on the subtitle on screen. Moving the highlight through the font list, stepping a font size, or highlighting a popup style changes it at once. The same goes for the **Dictionaries** (with **Offline dictionary**) and **Appearance** menus of the [Detailed mode](Features.md#detailed-mode) options: they show a sample panel on the subtitle, with a section for each dictionary that is on, and the lines, width (the panel is drawn as wide as the setting allows), font and size change as you set them.
- **Esc** or **Cancel** puts the previous value back; **Enter** or **Apply** keeps the new one. A `*` then marks it as unsaved.
- **The menu's own settings are previewed on the menu**, in **General › Menu appearance**: *Size*, *Width*, *Font*, *Font size*, *Faded menus opacity* and the *Dim strength* change the menu (or the dimmed video) as you step or move the highlight. *Position* and *Height* leave the menu where it is and outline the place or the height it would have. The colors, corners, opacity and theme are previewed with a sample Detailed panel.
- If no subtitle is on screen, a sample line is used. The sample text is in your target language, so you can see whether a font has the letters you need. If Auto-translation is running, your real translation is resized instead of a sample.
- A font or size has no effect while its "uses the subtitle's own" setting is on. The list says so, and the preview ignores that setting so the choice can still be seen.
- **A bug in the menu cannot leave it stuck.** If anything fails while the menu draws or takes a key, the menu is closed, the keys and the dimmed picture are put back, and the error is shown on screen (and logged). The dimming works through mpv's contrast, brightness and background; while the picture is dimmed they are kept out of mpv's `watch-later-options` (as `sub-pos` is while the subtitles are raised), so closing mpv with the menu open (`quit-watch-later`) never saves a dimmed picture for the file.
- While the menu is open the real hover popup is suspended, and the menu takes all keyboard and mouse input: Space does not pause, `q` does not quit, clicking a word does nothing. The menu is at the top of the window (see **Layout** to move it), and the video behind it is dimmed (**General › Menu appearance › Layout › Dim background** turns that off); the subtitles and the previews are not.

**Saving and resetting**

Changes apply at once; nothing is written to disk until you save.

- **Save** on the main menu saves every unsaved change. **Save** inside a category saves only the changes made in that category and the menus below it; changes elsewhere stay unsaved (the menu tells you how many). The exceptions are **Hover** and **Auto-translation**: their **Save** also keeps the email and keys typed in their service list, so choosing a service and entering its key there is saved in one step.
- **Reset unsaved changes** puts the settings of the menu back to what was last saved (in the main menu: all settings).
- **Reset to defaults** puts the settings of the menu, and of the menus below it, back to the built-in defaults (websites you added are removed); in the main menu, every setting. It is offered only while something differs from the defaults and nothing in the menu is unsaved, so after changing something, **Save** first (or **Reset unsaved changes**). The choices of the welcome window are never reset: the source and target language (their default is "not chosen", which would bring the welcome window back), Detailed mode, the menu theme and the menu language. In the main menu it includes API keys; inside **Hover translation** and **Auto-translation** the keys and the email are left alone, so a reset there never wipes them. It is not written to the file until you save, so **Reset unsaved changes** can still undo it. A key that another action already uses is left as it was, and the menu says which action has it.

Saving changes only the lines you edited, adds any setting of the saved menu that is missing from the file, and keeps your comments and other lines as they are. If the file was changed by something else while the menu was open, Save refuses and tells you, so nothing is overwritten. Select Save again to merge.

The menu is drawn by the script itself and does not need mpv's console. Its look is the **Menu theme**: **auto** (the default: **uosc** when uosc is installed, **mpv** otherwise), **mpv**, which looks like mpv's own menus (a dark, rounded box, the selected row in white), **classic** (square and flat, the biggest theme: larger text and taller rows), **vibe** (rounded, with orange accents; its rows are laid out like uosc's, with thin lines between them, an orange bar beside the selection and chevrons, but it keeps its own colors and soft corners), or **uosc**, which looks like the menus of [uosc](https://github.com/tomasklaen/uosc). While you move through the list of themes, the menu itself and a sample of the Detailed panel are shown in the highlighted theme; Esc puts the previous one back. The panel of [Detailed mode](Features.md#detailed-mode) is drawn in the same theme, by the same code, so the two always match: same fill, border, corners and accent colour. Every window is only as large as its content.
