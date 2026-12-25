# Settings reference

The first column is the name in `esh.conf`; the second is the name in the settings menu. On/off settings are written `yes` (on) or `no` (off) in the file; the menu shows them as on and off. A `.conf` line looks like `name=value`, and comments go on their own lines starting with `#` (never after a value). The sections of the `.conf` file follow the menu.

## General

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `source_lang` | Source language | (not set) | Language of the subtitles (`en`, `ru`, `de`, `fr`, `es`, `pt-br` …), or `auto` to let the service detect it (see [auto-detect](Features.md#the-source-language-auto-detect)). Empty means not set: nothing is translated and the [welcome window](Installation.md#welcome-window-and-menu-language) asks for it. The menu offers a list of about 70 languages; a code that is not on it can be written in the `.conf` file. |
| `target_lang` | Target language | (not set) | Language to translate into. Picked from the same list (without *auto*). Empty means not set, as above. |
| `favorite_languages` | Favorite languages (★ in the language lists) | empty | Codes, comma-separated: `ja,ru`. Listed first in both lists. |
| `browser` | Open in browser | default | The browser that opens websites (Search in browser, Click-a-Word). `default` is the system's default browser; otherwise the id of an installed browser, as the menu writes it (see [Browser for websites](Features.md#browser-for-websites)). A browser that is not installed is ignored and the default browser opens instead. |
| `menu_theme` | Menu theme | auto | The look of this menu, applied at once: `auto` (the default: `uosc` when uosc is installed, `mpv` otherwise), `mpv` (like mpv's own menus: a black, see-through box with the selected row in white), `classic` (a dark, square panel with a thin border, a blue selection and orange headings, and the biggest of the themes), `vibe` (a dark panel with a thin border, rounded corners and orange accents, with rows like uosc's: thin lines, a bar beside the selection, chevrons) or `uosc` (like the menus of uosc). The list previews each theme as you move through it. |
| `menu_palette` | Color theme | ui | A color theme laid over the menu theme, in **General › Menu appearance › Colors**: *Match the playback UI* (`ui`, the default: see [Colors of your player UI](Appearance.md)); *Player UIs* (`ui-modernz`, `ui-modernx`, `ui-uosc`: those UIs with their default colors); Catppuccin (Latte, Frappé, Macchiato, Mocha); dark: Nord, Arc Dark, Dracula, Gruvbox Dark, Tokyo Night, One Dark, Rosé Pine, Solarized Dark, Monokai, Everforest Dark, Kanagawa, Ayu Mirage, Material Ocean, AMOLED Black; colorful: Synthwave, Crimson, Matrix, Deep Ocean, Sunset, Midnight Gold; light: Gruvbox Light, Solarized Light, GitHub Light, Rosé Pine Dawn, Everforest Light, Sakura, Sepia, Mint, Lavender. Empty is the theme's own colors. It changes colors only, works with every menu theme, and a color you set by itself still wins. The Detailed panel and the subtitle browser follow it. The values for the file are `catppuccin-latte`, `catppuccin-frappe`, `catppuccin-macchiato`, `catppuccin-mocha`, `nord`, `arc`, `dracula`, `gruvbox-dark`, `gruvbox-light`, `tokyo-night`, `one-dark`, `rose-pine`, `solarized-dark`, `solarized-light`, `monokai`, `everforest-dark`, `kanagawa`, `ayu-mirage`, `material-ocean`, `amoled`, `synthwave`, `crimson`, `matrix`, `deep-ocean`, `sunset`, `midnight-gold`, `github-light`, `rose-pine-dawn`, `everforest-light`, `sakura`, `sepia`, `mint`, `lavender`. |
| `ui_language` | Menu language | the system's, else en | The language of the settings menu, its windows and the messages on the screen. While the setting is not in `esh.conf` the language of the system is used (see [Welcome window and menu language](Installation.md#welcome-window-and-menu-language)), and English US when it has no texts here: `en` (English US), `en-gb` (British English, English UK in the menu: only the few spellings that differ, the rest stays English), `be`, `bg`, `cs`, `da`, `de`, `el`, `es`, `et`, `fi`, `fr`, `hi`, `hu`, `id`, `it`, `ja`, `kk`, `ko`, `lt`, `lv`, `nl`, `pl`, `pt` (Brazilian), `pt-pt` (European), `ro`, `ru`, `sv`, `th`, `tr`, `uk`, `vi`, `zh` (Simplified) or `zh-tw` (Traditional) (the texts are read from `intl/<code>.json` only when chosen). See [Welcome window and menu language](Installation.md#welcome-window-and-menu-language). |

### Menu appearance

Under **General › Menu appearance**. An empty value means the theme's own. See [Menu appearance](Appearance.md#menu-appearance).

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `menu_color_panel` | Panel color | empty | `RRGGBB` (hex). The box everything is drawn on. |
| `menu_color_border` | Border color | empty | The thin line around the panel. |
| `menu_color_text` | Text color | empty | Normal text. |
| `menu_color_dim` | Secondary text color | empty | Hints, counters, values beside a row. |
| `menu_color_accent` | Accent color | empty | Headings, the typed search, the main button, the translation line and underline of Detailed mode. |
| `menu_color_selection` | Selection color | empty | The selected row. |
| `menu_color_button` | Button color | empty | The other buttons. |
| `menu_color_good` | Success color | empty | Messages that report success. |
| `menu_color_bad` | Error color | empty | Messages that report an error. |
| `menu_corner_style` | Corner style | theme | `theme`, `soft` (the tighter curve of Detailed mode) or `round` (a quarter circle). |
| `menu_corner_radius` | Corner radius | empty | 0 to 40, pixels at normal size. Opens the same small stepper window as the font sizes; its **Default** button goes back to the theme's own (empty). |
| `menu_border_width` | Border width | empty | 0 to 8; 0: no border. A stepper window like the font sizes; **Default** is the theme's own (empty). |
| `menu_opacity` | Panel opacity (%) | empty | 10 to 100. A stepper window like the font sizes, started from what the theme draws; **Default** is the theme's own (empty). |
| `menu_size` | Size (%) | 100 | 50 to 250. The whole menu in a fullscreen window (100 is uosc's `scale_fullscreen`, 1.3); a shorter window gets a smaller menu in proportion to its height, down to half. |
| `menu_font_match` | Match font sizes | yes | Yes: text is drawn at the size that gives it the width it has in Noto Sans, so the menu and the Detailed panel look the same in any font and on any system (Arial on Windows would otherwise be about 30 % bigger than Noto Sans on Linux). No: the font's own size. |
| `menu_width` | Width (%) | 0 | 0 to 94. At least this wide, in % of the window; 0: as wide as the content. |
| `menu_height` | Height (%) | 72 | 30 to 95. The tallest a list may be, in % of the window. |
| `menu_font` | Font | empty | A font name. Empty: mpv's own font. |
| `menu_font_size` | Font size (%) | 100 | 50 to 250. The text and the rows that hold it. |
| `menu_position` | Position | top | `top`, `center` or `bottom`, in every theme. While you move through the choices, the menu stays where it is and the place it would go to is outlined. |
| `menu_title` | Title | yes | The line with the name of the menu and the number of rows. |
| `menu_footer` | Footer | yes | The hint to type below the rows. `yes` or `no`, as above. |
| `menu_dim` | Dim background | yes | Darkens the video behind the menu like uosc's curtain; `no` turns it off. Subtitles and previews are not darkened. |
| `menu_dim_opacity` | Dim strength (%) | 80 | 10 to 90 (uosc: 80). The video behind the menu is dimmed as you change it, even while **Dim background** is off. |
| `menu_slide` | Sliding menus | yes | uosc-style movement between menus: the menus you came from stay on the left, faded, the page a selected group opens is previewed on the right, and going from one to another slides. |
| `menu_slide_time` | Slide time (ms) | 100 | 0 to 500. 0: no motion, the faded menus are still shown. |
| `menu_slide_opacity` | Faded menus opacity (%) | 40 | 10 to 90. How visible the faded menus are. |

## Search in browser

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `pause_on_search` | Pause on search | yes | Pause the video when a key opens a website. It stays paused until you play it again. |
| `browser_provider_1` | Website 1 | google | Service of website 1, opened by the key `key_browser_1`. Empty: no such website. |
| `browser_custom_url_1` | (a box, opened by choosing Custom) | empty | Link used when website 1 is `custom`. See [Custom links](Translation-services.md#custom-links). |
| `browser_provider_N`, `browser_custom_url_N`, `key_browser_N` (N = 2, 3 …) | Website N, its link, Open website N | (none) | Websites you added. Add them in the menu (**Add a website**), or write the three lines in the `.conf` file with the next number (for example `browser_provider_2=reverso`, `browser_custom_url_2=` and `key_browser_2=C`). A website whose service is empty does not exist: that is how a removed website is saved. Numbers may have gaps. |

Services: `google`, `yandex`, `deepl`, `reverso` (Reverso Translation), `custom`.

## Click-a-Word

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `word_click_provider_1` | Website 1 | google | Service of website 1, opened by the button `key_word_click_1` (left click). Empty: no such website. |
| `word_click_custom_url_1` | (a box, opened by choosing Custom) | empty | Link used when website 1 is `custom`. See [Custom links](Translation-services.md#custom-links). |
| `word_click_provider_N`, `word_click_custom_url_N`, `key_word_click_N` (N = 2, 3 …) | Website N, its link, Click-a-Word button N | (none) | Websites you added, written like the Search in browser ones (for example `word_click_provider_2=reverso` with `key_word_click_2=Shift+MBTN_LEFT`). |

Choices: `google` (details view), `yandex`, `deepl`, `reverso` (Reverso Context), `mymemory`; dictionaries `linguee`, `wiktionary`, `oxford_uk`, `oxford_us`, `cambridge_uk`, `cambridge_us`, `merriam_webster`, `urban_dictionary`; and `custom`.

## Word selection

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `select_hover` | Translate selected words | yes | Translate the selected words while you drag, in a popup that follows `hover_display` but shows only the translation (no `word —` in the centered style). Uses `hover_provider`. |
| `word_select_provider_1` | Website 1 | google | Service of website 1, used by the button `key_word_select_1` (`Ctrl+MBTN_LEFT`). Empty: no such website. |
| `word_select_custom_url_1` | (a box, opened by choosing Custom) | empty | Link used when website 1 is `custom`. See [Custom links](Translation-services.md#custom-links). |
| `word_select_provider_N`, `word_select_custom_url_N`, `key_word_select_N` (N = 2, 3 …) | Website N, its link, Word selection button N | (none) | Websites you added, written like the Click-a-Word ones (for example `word_select_provider_2=linguee` with `key_word_select_2=Shift+MBTN_LEFT`). Add them in the menu (**Add a website**) or in the `.conf` file. |

Choices: `google`, `yandex`, `deepl`, `reverso` (Reverso Context), `mymemory`, `linguee` (the one dictionary that takes phrases) and `custom`; the dictionaries that look up a single word are Click-a-Word's, and asking for one here gives a message and the default. A button can not be used by both a Click-a-Word and a Word selection website: if a `.conf` file gives one button to both, selecting wins. See [Word selection](Features.md#word-selection).

## Hover

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `word_hover` | Hover translation | yes | Translate words when the pointer rests on them. |
| `hover_provider` | Translator | mymemory | Service that translates hovered words, and selected words (`select_hover`): `mymemory`, `deepl`, `google`, `yandex`, `llm`, `custom`. |
| `pause_on_hover` | Pause on hover | yes | Pause the video while the pointer rests on a word; resume when it leaves. |
| `detail_mode` | Detailed mode (a row between *Popup appearance* and *Detailed mode settings*) | no | Show the panel instead of the one-line popup when a word is hovered (see [Detailed mode](Features.md#detailed-mode)). |

The next five are in the **Popup appearance** menu, which previews them. They are for the one-line popup (with Detailed mode on, only for selected words).

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `hover_display` | Popup position | line | `word` = translation next to the word. `line` = centered, as `word — translation`. |
| `hover_font_inherit` | Match subtitle style | yes | Copy the subtitle's font, colors and outline. |
| `hover_size_inherit` | Match subtitle size | no | Copy the subtitle's font size. |
| `hover_font` | Popup font | sans-serif | Used when `hover_font_inherit` is no (and as the fallback, see `font_fallback`). Picked from the installed fonts in the menu; any family name works in the `.conf` file. |
| `hover_font_size` | Popup font size | 36.75 | Used only when `hover_size_inherit` is no. |

## Detailed mode settings

These are in **Hover › Detailed mode settings**, in three menus: the first rows are in **Dictionaries**, then **Appearance**, then **Pronunciation**. The word cache is under **Advanced › Detailed mode** (below).

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `detail_google` | Google dictionary | yes | Translations, definitions, synonyms and examples from Google's web dictionary. |
| `detail_freedict` | English dictionary | yes | English words: definitions, phonetics and a recording (Free Dictionary API). |
| `detail_wiktionary` | Wiktionary | yes | Definitions in English for other languages' words; for English words only when `detail_freedict` is no. |
| `detail_offline` | Offline dictionary (in its own menu under Dictionaries) | no | Look words up in your own file as well. |
| `detail_offline_file` | Offline dictionary file | (none) | One entry per line: word, tab, entry. `~` and `~~` work in the path. The box has a **Browse** button. |
| `detail_examples` | Show examples | yes | Show the example sentences. |
| `detail_lines` | Lines shown | 8 | Visible lines of the body, 3 to 30. The wheel scrolls the rest. |
| `detail_width` | Width (%) | 40 | Widest the panel may be, 20 to 90. |
| `detail_follow_theme` | Follow the menu theme | yes | The panel is drawn in the look of the menu. `no`: the color settings below are used (**Appearance › Colors**). |
| `detail_palette` | Color theme | empty | One of the color themes of the menu (see `menu_palette`). Empty: the menu's colors. |
| `detail_color_panel`, `detail_color_border`, `detail_color_text`, `detail_color_dim`, `detail_color_accent`, `detail_color_selection`, `detail_color_button`, `detail_color_good`, `detail_color_bad` | Panel, Border, Text, Secondary text, Accent, Selection, Button, Success and Error color | empty | Six hex digits. Empty: as in the menu. Used when `detail_follow_theme` is no. |
| `detail_corner_style` | Corner style | empty | `soft` or `round`. Empty: as the menu. Used when `detail_follow_theme` is no. |
| `detail_corner_radius` | Corner radius | empty | 0 to 40, pixels at normal size. Empty: as the menu. |
| `detail_border_width` | Border width | empty | 0 to 8; 0: no border. Empty: as the menu. |
| `detail_opacity` | Panel opacity (%) | empty | 10 to 100: how solid the panel is. Empty: as the menu. |
| `detail_font_inherit` | Match menu font | yes | The panel is drawn in the font of the menu (**Menu appearance › Size and font › Font**; mpv's own font when none is set) and follows the menu's **Font size (%)**. No: `detail_font`, and the panel's own size only. |
| `detail_size_inherit` | Match menu size | no | Yes: the panel's text and spacing are the menu's own: its Size and Font size and the text size of the menu theme (smaller than the panel's usual 24). No (the default): `detail_font_size`, as it always was. |
| `detail_font` | Panel font | sans-serif | Used when `detail_font_inherit` is no. Any installed font family. |
| `detail_font_size` | Panel font size | 24 | Used only when `detail_size_inherit` is no. Size at normal interface size (a window, display scale 1); like the menu it follows the display's scale and fullscreen, not the window's height. |
| `pronounce_source` | Pronunciation source | auto | `auto` = the dictionary's recording if there is one, else Google's voice. `google`. `custom` = `pronounce_custom_url`. |
| `pronounce_custom_url` | (a box, opened by choosing *custom*) | (none) | Link of an audio file, with `{text}`, `{source}`, `{target}`. |
| `pronounce_volume` | Pronunciation volume | 100 | 0 to 130; 100 leaves the sound as it is. |
| `pronounce_on_hover` | Read on hover | no | Read the word as soon as the panel opens. |

The keys of Detailed mode (`key_detail`, `key_word_pronounce`, `key_word_save`) are in [Keybindings](#keybindings).

## Saving words

In **Saving words** on the main menu; the settings starting with `anki` are in its **Anki** submenu. See [Saving words](Features.md#saving-words).

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `key_word_save` | Save the word | `MBTN_MID` | The button or key that saves the word under the pointer. Also under [Keybindings](#keybindings). |
| `save_words_directory` | Save words to | documents | The folder of the words file (`esh_words.tsv`), where **Save the word** writes: `documents` (the Documents folder), `home` (Linux only: the home folder), `config` (the mpv configuration folder) or `custom`. |
| `save_words_custom_directory` | (a box, opened by choosing *Custom*) | (none) | The folder for `custom`. It must exist. |
| `anki` | Add to Anki | no | Also add each saved word to Anki. Needs Anki open with the AnkiConnect add-on. |
| `anki_screenshot` | Screenshot on card | yes | The card gets the video frame on screen when you saved the word. |
| `anki_audio` | Audio on card | yes | The card gets the sound of the subtitle line. |
| `anki_deck` | Anki deck | ESH | The deck for new cards; created when it is not there. |
| `anki_url` | AnkiConnect address | `http://127.0.0.1:8765` | Change it only if you changed AnkiConnect’s address or port. |
| `anki_api_key` | AnkiConnect API key | empty | Only if you gave AnkiConnect an `apiKey` in its add-on config. |

## Subtitle slide settings

In **Subtitle slide** (the first five) and **Advanced › Subtitle slide** (the rest). See [Subtitle slide](Features.md#subtitle-slide).

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `slide` | Slide subtitles | yes | Raise the subtitles with the playback bar. |
| `slide_hold_hover` | Hold under pointer | yes | Keep the subtitle still while the pointer is on a word. Needs `word_hover`. |
| `slide_duration` | Slide time (s) | 0.15 | 0 to 2. How long the subtitles take to follow the bar. 0: at once. |
| `slide_gap` | Gap above the bar | 0 | 0 to 100. Extra room above the bar, in pixels of a 720p window. |
| `slide_source` | Follow | auto | `auto`, `uosc`, `osc`, `modernz`, `modernx`, `modernx-zydezu`, `modern`, `tethys`, `oscc`, `progressbar`, `mfpbar`, `margins` (what a UI reports), `mouse` (imitate a bar). |
| `slide_hover_grace` | Hold after pointer (s) | 0.3 | 0 to 3. How long the subtitle stays put after the pointer leaves a word. |
| `slide_fps` | Frames per second | 60 | 10 to 240. Animation steps per second. |
| `slide_reset_on_load` | Reset on file load | no | Set `sub-pos` back to mpv's own whenever a file loads. Only to clean up videos that saved a raised position. |
| `slide_bar_height` | Bar height | 56 | 10 to 300. For *Mouse movement* and the built-in OSC when it reports nothing: pixels of a 720p window. |
| `slide_hidetimeout` | Bar hide time (ms) | 500 | 50 to 10000. Same: time without mouse movement until the bar hides. |
| `slide_deadzone` | Bar dead zone | 0.5 | 0 to 1. Same: the top part of the window where moving the mouse does not show the bar. |

## Auto-translation

These settings are in the **Auto-translation** menu. The look settings are previewed.

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `auto_provider` | Translator | mymemory | Service that translates the subtitles: `mymemory`, `deepl`, `google`, `yandex`, `llm`, `custom`. |
| `auto_source` | Translation from | service | `service`: the translation of the Translator. `subtitle`: show a subtitle track that is already in the target language instead (see [Subtitles instead of a translation](Features.md#subtitles-instead-of-a-translation)). |
| `auto_subtitle` | Subtitle track | auto | Which track `subtitle` shows: `auto` (the track tagged with the target language) or the number of a track, for one with no language tag. |
| `translation_keep_font` | Keep track fonts | no | Draw the translation in the font, size, colors and outline of the chosen ASS/SSA track's own style. Tracks without styles use the look below. |
| `translation_font_inherit` | Match subtitle style | yes | Copy the subtitle's font, colors and outline. |
| `translation_size_inherit` | Match subtitle size | no | Copy the subtitle's font size. |
| `translation_font` | Translation font | sans-serif | Used when `translation_font_inherit` is no (and as the fallback). Picked from the installed fonts in the menu. |
| `translation_font_size` | Translation font size | 36.75 | Used only when `translation_size_inherit` is no. |

## Subtitle browser

These settings are in the **Subtitle browser** menu (the look of the window in its **Appearance** submenu); its key is in **Keybindings › Other keys**. The Python program is in **Advanced › Subtitle browser**.

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `subtitle_browser_auto_open` | Open when mpv starts | no | Open the window when mpv starts. |
| `subtitle_browser_auto_second` | Auto second column | yes | The second column opens by itself: the track you chose for it is remembered between runs, and when the player switches to that track the two columns swap (so switching from Russian to English can bring Russian in as the second column). `no`: nothing opens by itself; the second column is only what you pick in its menu, for as long as that track is not the first column. |

The look of the window (**Subtitle browser › Appearance**, with the pages **Colors** and **Size and font**). By default the window follows the menu: its theme, colors and font. Turn **Follow the menu theme** off to give the window a look of its own; what you leave empty stays as it is in the menu. While it is on, the rows below are shown as *not used*. The window changes as you move through the color theme and font lists.

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `subtitle_browser_follow_theme` | Follow the menu theme | yes | The window is drawn in the look of the menu. `no`: the settings below are used. |
| `subtitle_browser_palette` | Color theme | empty | One of the color themes of the menu (the values are listed under `menu_palette`). Empty: the menu's colors. |
| `subtitle_browser_color_panel` | Panel color | empty | Six hex digits, e.g. `1B1F27`. Empty: as in the menu. |
| `subtitle_browser_color_border` | Border color | empty | The window's border. |
| `subtitle_browser_color_text` | Text color | empty | |
| `subtitle_browser_color_dim` | Secondary text color | empty | |
| `subtitle_browser_color_accent` | Accent color | empty | Headings, the current line and buttons that are on. |
| `subtitle_browser_color_selection` | Selection color | empty | |
| `subtitle_browser_color_button` | Button color | empty | |
| `subtitle_browser_color_bad` | Error color | empty | |
| `subtitle_browser_font` | Font | empty | A font family of the installed fonts. Empty: the menu's font. |
| `subtitle_browser_font_size` | Font size (%) | 100 | 50 to 300. The window's text size in % of its own (Ctrl+wheel in the window zooms it further). Used with a look of its own. |

## Keybindings

Menu groups: **Translation keys** (the website keys, then Auto-translation and Hover translation on/off), **Other keys** (copy, settings, Subtitle browser) and **Mouse** (the Click-a-Word and Word selection buttons, and Detailed mode's *Listen* and *Save* buttons). In the menu you press the key instead of typing its name. The two debug keys are in **Advanced › Debugging**.

| Setting | Menu name | Default |
|---|---|---|
| `key_browser_1` | Open website 1 | `c` |
| `key_browser_N` (N = 2, 3 …) | Open website N | (none: set when you add the website) |
| `key_auto` | Auto-translation on/off | `Alt+t` |
| `key_hover` | Hover translation on/off | `Alt+h` |
| `key_detail` | Detailed mode on/off | `Alt+d` |
| `key_copy` | Copy subtitle | `Ctrl+Alt+c` |
| `key_copy_translation` | Copy translation | `Ctrl+C` (Ctrl+Shift+c) |
| `key_settings` | Open settings | `Alt+m` |
| `key_subtitle_browser` | Subtitle browser on/off | `Alt+b` |
| `key_word_click_1` | Click-a-Word button 1 | `MBTN_LEFT` |
| `key_word_click_2` | Click-a-Word button 2 | `Shift+MBTN_LEFT` |
| `key_word_click_3` | Click-a-Word button 3 | `Alt+MBTN_LEFT` |
| `key_word_select_1` | Word selection button 1 | `Ctrl+MBTN_LEFT` |
| `key_word_select_2` | Word selection button 2 | `Shift+MBTN_LEFT` |
| `key_word_pronounce` | Listen to the word (Detailed mode) | `MBTN_RIGHT` |
| `key_word_save` | Save the word | `MBTN_MID` |
| `any_keyboard_layout` | Keys work on any keyboard layout | yes |

Keys are mpv key names (`Alt+m`, `Alt+c`, `MBTN_LEFT`, `Shift+MBTN_LEFT` …); `C` means `Shift+c`. Join several keys for one action with `|` and no spaces (the menu does this for you). An empty value turns the action off. For example, `key_auto=Alt+t|Alt+е` also works on a Russian layout. With `any_keyboard_layout=yes` that is not needed: letter keys work on the other installed layouts by themselves (needs mpv built with LuaJIT; Windows, X11 or XWayland).

## Advanced

Each heading below is a menu under **Advanced**.

### API keys

The email and the keys are also shown in the service list of **Hover** and **Auto-translation** (under **Advanced ›**); it is the same setting.

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `mymemory_email` | MyMemory email | empty | Raises the MyMemory daily limit. Shared by hover translation and Auto-translation. |
| `deepl_api_key` | DeepL API key | empty | Needed for DeepL. A key ending in `:fx` (DeepL API Free) uses DeepL's Free address, any other key the Pro address. |
| `google_api_key` | Google Translate API key | empty | Needed for Google (Cloud Translation). Not for Gemini: that is LLM. |
| `yandex_api_key` | Yandex API key | empty | Needed for Yandex. |

### Custom API

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `custom_api_url` | Custom API URL | empty | Address of your own server (when a service is `custom`). |
| `custom_api_key` | Custom API key | empty | Sent as a Bearer token when set. |
| `custom_api_response` | Custom API answer | auto | Where the answer holds the translation: `auto`, `plain` or `field`. See [Custom API](Translation-services.md#custom-api). |
| `custom_api_field` | (a box, opened by choosing JSON field) | translation | The JSON field, used when the answer is `field`. A dot goes one level in; lists count from 1. |

### LLM

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `llm_preset` | LLM provider | (not set) | `openai`, `claude`, `gemini`, `deepseek`, `kimi`, `kimi_cn`, `qwen`, `qwen_cn`, `openrouter`, `ollama`, `lmstudio`, `unsloth` or `custom`. See [LLM translation](Translation-services.md#llm-translation). |
| `llm_model` | LLM model | empty | The model's name as the provider writes it. Empty: chosen automatically. The provider's default is used where the script knows one (`claude`: `claude-haiku-5-5`); otherwise the script asks the provider's model list (`…/models`) and takes a fast, inexpensive text model (for example a *flash*, *mini* or *haiku* one; previews, thinking models and non-text models are skipped). Type a name to choose another. |
| `llm_api_key` | LLM API key | empty | The provider's key. Not needed for `ollama`, `lmstudio` and usually `custom`; `unsloth` needs the key from its *Settings › API*. |
| `llm_url` | (a box, opened by choosing Custom) | empty | The address for `custom`: a full chat completions address; one ending in `/messages` is Anthropic's API. |
| `llm_context` | LLM sentence context | yes | Send the whole subtitle with a hovered or selected word. |
| `llm_no_thinking` | LLM: no thinking | yes | Ask the model not to think before it answers, in the way the provider takes it (Unsloth Studio, LM Studio, Ollama, Qwen). A server that does not know the field is asked again without it. For other providers use `llm_extra`. |
| `llm_prompt` | LLM instructions | empty | Your own words added to the instructions. |
| `llm_extra` | LLM extra fields | empty | A JSON object on one line, added to every request (for example `{"reasoning_effort":"low"}`). |

### Translation behavior

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `context` | Merge split sentences | yes | Translate lines that belong to one sentence together. |
| `auto_preload` | Preload ahead (lines) | 6 | With Auto-translation: translate this many lines ahead of the video, in the background, so they are ready when they appear (services other than the LLM: at most 3). 0: off. |
| `auto_preload_parallel` | Preload requests at once | 2 | How many of those requests run at the same time. |
| `swap_same_language` | Reverse for subtitles in my language | yes | A subtitle in the target language is translated the other way (this session only, never saved). Choosing, in the menu, a language that the other one already uses swaps the two. |
| `skip_other_languages` | Ignore other languages | yes | Hover and Auto-translation are off for a subtitle that is in neither language. `no` treats it as being in the source language. |
| `hover_delay` | Hover delay (s) | 0 | How long the pointer must rest on a word before it is translated. `0` is allowed. |
| `pause_release_delay` | Unpause delay (s) | 0.1 | How long the video stays paused after the pointer has left the words of the subtitle (**Pause on hover**). `0` plays again at once; a longer delay keeps it from stuttering between words and lines. |

### Detailed mode

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `detail_cache` | Remember looked-up words | yes | Keep the dictionary answers in a file in mpv's cache folder (1500 words at most). |

### Subtitle browser

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `subtitle_browser_python` | Python program | (empty) | The Python 3 command, e.g. `/usr/bin/python3`. Empty: `python3` (on Windows `pythonw`, `pyw -3`, `python`, `py -3`). Only needed when the window does not start by itself. |

### Font matching

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `font_fallback` | Default font if the subtitle font lacks letters | yes | When the inherited subtitle font has no glyph for a letter of the text, draw it as if *uses subtitle font and style* were off: mpv's own subtitle style with *Popup font* / *Translation font*. |
| `probe_font` | Hover-area font | empty | Font family used only for measuring, picked from the installed fonts in the menu. Empty = detected automatically. |

### Debugging

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `key_debug` | Debug view | `Ctrl+Alt+d` | Debug view on / off. |
| `key_report` | Save debug report | `Alt+r` | Saves a report. Works only while the debug view is on. |
| `debug_directory` | Save reports to | reports | `reports` (the `esh_reports` folder inside `script-opts`, made when missing), `documents` (the Documents folder), `home` (Linux only: the home folder), `media` (next to the playing file) or `custom`. |
| `debug_custom_directory` | (a box, opened by choosing Custom) | empty | Used when the folder is `custom`. Must exist. |

The report is named `esh_debug_<playing file>_<date>_<time>.txt`.

### System settings

These are listed directly in **Advanced**, and only on the system they belong to.

| Setting | Menu name | Default | Meaning |
|---|---|---|---|
| `return_focus` | Keep focus on mpv | yes | After a website opens, the keyboard focus stays with (or goes back to) mpv. All systems; see [Keeping focus on the player](Tuning-and-debugging.md#keeping-focus-on-the-player). |
| `return_focus_other_monitor` | Return focus across monitors | yes | niri only (the menu shows it only there). niri moves the mouse pointer to the middle of a monitor when the focus moves to a window on it. `yes` returns the focus to mpv even when the browser is on another monitor, and niri moves the pointer. `no` does not return it then, so the pointer stays where it was. |
| `curl_ssl_no_revoke` | Skip revocation check | no | Windows only. See [Troubleshooting](Troubleshooting.md#troubleshooting). |

## Update

**Update** (below **Advanced** in the main menu) has no settings. It shows which version of ESH is installed, checks the repository for a newer one and installs it. See [Updating from the menu](Installation.md#updating-from-the-menu).
