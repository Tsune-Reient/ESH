# Features in detail

Everything ESH can do, one feature at a time. The [Subtitle browser](Subtitle-browser.md) and the [menu look](Appearance.md) have pages of their own.

## Search in browser

A key sends the current subtitle to a website. **Website 1** comes ready-made: Google, on the key `c`. Add more in the **Search in browser** menu:

1. Select **+ Add a website**.
2. Choose its service: Google, Yandex, DeepL, Reverso (**Reverso Translation**, the text translator) or **Custom** (a box asks for the link, see [Custom links](Translation-services.md#custom-links)).
3. Press the key that should open it. (Esc skips this; a website without a key can be given one later under **Keybindings › Translation keys**.)

There is no limit to the number of websites. Each row shows its service and its key; change the service with Enter or Left / Right, and remove a website with **Del** or the **×** on its row (its service, link and key all go). Your changes apply at once and are kept when you **Save**. MyMemory and the dictionaries are not offered for whole subtitles, because they only suit single words; use them for [Click-a-Word](#click-a-word).

**Pause on search** (on by default; the first row of the **Search in browser** menu) pauses the video when you press a website key, so you can read the page without missing the scene. Unlike *Pause on hover*, the video does not start again by itself, because the script cannot know when you have finished reading: press Space when you are back. A video that is already paused stays paused, and a pause made by hovering at that moment becomes this pause. Turn the setting off if you would rather the video kept playing. It pauses only when a website really opens: a message such as "No subtitle text found" or an unsupported language does not stop the video.

When *Source language* is `auto`, Google and Yandex are asked to **detect the subtitle's language themselves** (`sl=auto` and the like). With a language chosen they are given it. **DeepL's website cannot be asked to detect the language**: an `auto` in its link is ignored and the page translates from whatever language it had before. So with `auto` the script names the language for DeepL: the language tag of the subtitle track if it has one, otherwise a guess from the text itself (the writing system for Greek, Hebrew, Korean, Japanese, Chinese, Arabic and Cyrillic, which tells Russian, Ukrainian and Bulgarian apart by their own letters; common words and letters for the Latin-script languages; for a clicked word, the whole subtitle around it), and English if nothing can be told. A language chosen in *Source language* is always used as it is. DeepL's page also reads the text from the part of the link after `#`, where `/`, `\` and `|` have a meaning of their own; the script escapes them, so a subtitle containing a slash is no longer cut off there. Reverso needs to be told the language. Custom links always get the language setting.

If the website you open is DeepL, Google or Yandex **and** you entered an API key for it, the translation is also shown in the player, next to the subtitle. Without a key the key simply opens the website.

Reverso links need the subtitle's language and support: `en ru de fr es it pt nl pl ar he ja zh tr uk ko ro cs sv el hu`. For other languages use a [custom link](Translation-services.md#custom-links).

## Click-a-Word

Clicking a word opens it in a browser: a translation website or a dictionary. **Website 1** comes ready-made (left click, Google). Add more in the **Click-a-Word** menu with **+ Add a website**: pick the service from the list below, then click the mouse button that should open it (alone or with `Shift`, `Ctrl` or `Alt`). Any number can be added; **Del** or **×** removes one. The mouse buttons are also under **Keybindings › Mouse**. Choosing a website's service opens a list with headings:

| Heading | Choices | What opens |
|---|---|---|
| **Translators** | Google | Google Translate's *details* view of the word, with its dictionary open (`translate.google.com/details?sl=…&tl=…&text=…`) |
| | Yandex, DeepL | the website's translation page |
| | Reverso | **Reverso Context** (examples of the word in use); in *Search in browser*, Reverso opens Reverso Translation instead |
| | MyMemory | MyMemory's website |
| **Dictionaries** | Linguee | Linguee, which takes words **and phrases**: English with German, French, Spanish, Italian, Portuguese, Dutch, Polish, Russian, Japanese, Chinese, Romanian, Czech, Swedish, Greek or Hungarian |
| | Wiktionary | the Wiktionary written in your **target** language (`ru.wiktionary.org` for Russian), which lists the word in every language it knows |
| **Dictionaries (English)** | Oxford Learner's, British / American | Oxford Learner's Dictionaries |
| | Cambridge, British / American | Cambridge Dictionary |
| | Merriam-Webster | Merriam-Webster (American English only; it has no British edition) |
| | Urban Dictionary | Urban Dictionary, a crowd-sourced dictionary of English slang (`urbandictionary.com/define.php?term=…`) |
| **Other** | Custom | your own link, see [Custom links](Translation-services.md#custom-links) |

The **English dictionaries** are for English words only. If the subtitle is in another language the script says so instead of opening a page that cannot find the word. With *Source language* set to `auto`, the language tag of the subtitle track is used for this check (and for Reverso, MyMemory and Linguee, which need the language); without a tag the page is opened anyway, except for those, which ask you to choose the language. **Linguee** needs English on one side and knows only the pairs in the table above: for a pair it does not have, the script says so instead of opening a page that finds nothing; for such a pair, or for another site, choose **Custom** and enter a link. Wiktionary needs only the target language.

**Which dictionaries go where.** The dictionaries that look up a **single word** (Wiktionary, Oxford, Cambridge, Merriam-Webster, Urban Dictionary) are only offered for Click-a-Word: they do not find a phrase, so they are not offered for **Word selection**, **Search in browser**, hover or Auto-translation. **Linguee** takes phrases too, so it is also offered for **Word selection**. A `.conf` file that asks for a single-word dictionary where it is not offered gets a message saying why, and that website falls back to its default.

The video stays paused while you are on a word if **Pause on hover** is on, so you can read the page without losing the scene.

## Word selection


![Word selection](../assets/screenshots/word-selection.png)
To look up a phrase instead of a single word: hold **Ctrl**, press the **left mouse button** on the first word, keep it down and **drag over the other words**. A **frame** (a gold box around the selected words of each line) follows the pointer. **Let the button go** and the selected words open in a browser, as one text. A frame can run over several lines and in either direction. While you drag, a popup next to the word under the pointer translates the selected words (see **Translation while selecting** below).

- **Websites of their own.** The **Word selection** menu has its own websites, **independent of Click-a-Word**: **Website 1** comes ready-made (`Ctrl` + left button, Google). Add more with **+ Add a website**: pick the service (the translators, **Linguee**, which takes phrases, and **Custom**, which asks for a link; the dictionaries that only look up one word are Click-a-Word's, see above), then press the mouse button that should select for it (alone or with `Shift`, `Ctrl` or `Alt`). Any number can be added; **Del** or **×** removes one. Each website has its own button: with `Ctrl` + left it can be Google, with `Shift` + left a dictionary, and so on. The buttons are also under **Keybindings › Mouse**.
- **Undo.** Press **Esc** while dragging, or let the button go away from the subtitle (a little more than a line of its words' area): the frame disappears and nothing opens.
- **One word.** Pressing and letting go on the same word, without dragging, opens just that word.
- **One button, one job.** A button can belong to a Word selection website or to a Click-a-Word website, not both: the menu refuses a button that is already used, and if a `.conf` file gives one button to both, selecting wins.
- **Translation while selecting.** With **Translate selected words** on (the default; first row of the **Word selection** menu), the selected words are translated as one text and the translation is shown in a popup that changes as the selection grows or shrinks. It follows **Popup position**: *Next to the word* places it at the selected words of the line the pointer is on, *Centered* puts it in the middle of the subtitle. Either way it shows **only the translation**, without the original words (those are framed on the subtitle); hovering over a single word still shows `word — translation` in the centered style. The translation comes from the **Translator**, and the popup's font and size follow the **Popup appearance** settings. After a change of the selection, the script waits a moment (at least 0.2 s, or **Hover delay** if that is longer) before it asks the service, so dragging over many words does not send a request for each one; the popup of the previous selection stays until the new one is ready, and texts that were translated before appear at once. Like the hover popup, it is not shown for a subtitle that is already in the target language or in a third language. It does not depend on **Hover translation**: you can have either one without the other.
- **Pause.** While you select, the video stays paused if **Pause on hover** is on. The hover popup of a single word is not shown while you select; the selection's own popup is.
- On macOS a Ctrl+click may be reported as a right click; choose another button then.
- Word selection needs at least one Word selection website with a button, and it starts only on a word. A new subtitle, a new window size or the settings menu also end a selection.

**Why the button is held, and not only the key.** The idea of "hold a key and move over the words, then click" cannot be built in an mpv script. mpv tells a script about a key only together with a real key or button (Ctrl+click, Shift+X …), never about Ctrl or Shift pressed on its own, and mouse movement never carries the modifiers. This was checked against mpv's manual and by sending real key events to a running mpv: a Shift tap produced no event, and mouse moves with Shift held arrived as plain moves. The script therefore starts the selection with the pressed button (`Ctrl+` is only part of its name) and follows the pointer while it is held.

## Browser for websites

**Open in browser** (**General**) chooses the browser that opens the websites of [Search in browser](#search-in-browser) and [Click-a-Word](#click-a-word). It starts as **System default**. The list shows **only the browsers that are installed**, so a browser you do not have is never offered. Left / Right on the row go round the list; Enter opens it.

| System | Where the list comes from | Stored in the `.conf` file as |
|---|---|---|
| Linux | The desktop entries (`.desktop` files) of the standard application folders, Flatpak and Snap included, that are marked as web browsers. Hidden entries and entries whose program is missing are left out. | the name of the entry without `.desktop`: `firefox`, `google-chrome`, `com.brave.Browser` |
| Windows | The browsers registered with Windows (the same ones as in *Settings › Default apps*). | the program's file name: `chrome.exe`, `firefox.exe`, `msedge.exe` |
| macOS | Well-known browsers found in `/Applications` and `~/Applications` (Safari, Chrome, Firefox, Edge, Brave, Opera, Vivaldi, Arc, Chromium, Orion, Zen and a few more). | the application's name: `Google Chrome` |

Two browsers with the same name (a Flatpak and a system one) are told apart by their id. A browser chosen here is started apart from mpv, so closing mpv does not close it, and [Keep focus on mpv](Tuning-and-debugging.md#keeping-focus-on-the-player) works the same as with the default browser.

If a `.conf` file names a browser that is not installed on this computer (a file shared between computers, for example), a message says so, the default browser is used, and the file is left as it is.

## Hover translation


![Hover translation](../assets/screenshots/hover.png)
The settings of hover translation and of the [Detailed mode](#detailed-mode) are together in the **Hover** menu. Rest the pointer on a word for a moment (**Hover delay**, see below) and its translation appears. The popup shows "Searching…" first and shows an error message if the service fails. Turn it on and off with `Alt+h` (**Hover translation on/off**).

**Popup position** (in **Popup appearance**) decides how it looks:

- *Next to the word*: only the translation, placed at the word.
- *Centered*: centered on the whole subtitle, shown as `word — translation`. This is the default.

The popup that translates [selected words](#word-selection) follows this setting too, but in the centered style it shows only the translation, without `word —`.

Under **Popup appearance**, the popup can copy the subtitle's own font, colors and outline (**Match subtitle style**, on by default) and its size (**Match subtitle size**, off by default). When one of them is off, **Popup font** or **Popup font size** is used instead. **Popup font** is picked from the fonts installed on your system. The size number is on the same scale as mpv's `sub-font-size` (whose own default is 55). These settings are [previewed](Settings-menu.md#the-settings-menu) while you choose them.

**Pause on hover** (on by default) pauses the video while the pointer rests on a word and starts it again a moment after the pointer has left the words of the subtitle. That moment is **Unpause delay** (**Advanced › Translation behavior**, 0.1 s by default): `0` plays again at once, a longer delay (0.3 s or so) keeps the video from stuttering when the pointer crosses the gap between two words or lines. The pause begins when the popup does, so it follows **Hover delay**. Only a pause made by this setting is undone: a video you paused yourself stays paused, and if you unpause by hand while on a word, the script lets go. It works with **Hover translation**, so turning that off (`Alt+h`) also stops the pausing. Opening the settings menu or changing the subtitle gives the pause back as well. Turn it off in the **Hover translation** menu if you would rather the video kept playing.

**Hover delay** (**Advanced › Translation behavior**, 0 s by default: the popup appears at once) is how long the pointer must rest on a word before it is translated. Without it, moving the pointer across a subtitle would send a request for every word it passes, using up your service's daily limit and flickering popups. A longer delay (0.3 s or so) means fewer requests; `0`, the default, gives the fastest popup. Words that were translated before appear at once, whatever the delay.

The service used is **Translator** (in the **Hover** menu): MyMemory by default, or any service from its **Advanced ›** list. See [Translation services](Translation-services.md#translation-services-api).

## Detailed mode


![Detailed mode](../assets/screenshots/detailed-mode.png)
An optional second kind of hover popup, adapted from [interSubs](https://github.com/oltodosel/interSubs). Turn it on with the **Detailed mode** row of the **Hover** menu (between *Popup appearance* and *Detailed mode settings*), or with `Alt+d` (**Detailed mode on/off**). While it is on, pointing at a word opens a panel instead of the one-line popup; turned off (the default), nothing about hover translation changes.

The panel is drawn in the look of the menu (**General › Menu theme**): the same fill, border and rounded corners, and its accent and text colours follow the theme.

The panel has a fixed top and a scrolling body:

- **Top:** the word with its phonetics (and its base form, when Google gives one), the translation from your **Translator** (so DeepL, Google and the others work here as they do for the one-line popup), and other translations of the word when the service is MyMemory (it sends them along with its answer, at no extra cost). The hovered word is underlined.
- **Body:** one block per dictionary, in this order, each of which can be switched off under **Hover › Detailed mode settings › Dictionaries**:
  - **Offline dictionary:** your own file (see below).
  - **Google dictionary:** translations by part of speech with their back-translations (less common ones dimmed), definitions, synonyms, examples. Works for every language. It is not an official service: it needs no key, but Google limits how fast one connection may ask and can change it without notice (see *Rate limits* below).
  - **English dictionary:** definitions, examples, synonyms, phonetics and a recording, from the Free Dictionary API (dictionaryapi.dev). English words only.
  - **Wiktionary:** definitions, written in English, for words of other languages (and for English words, only when the English dictionary is off).
- **Footer:** the buttons that work over a word, and the scroll position.

The panel opens above the subtitle (below it when the subtitle is at the top of the window) and keeps its size while you scroll. The **mouse wheel** scrolls it two lines at a time while the pointer is on a word. **Show examples**, **Lines shown**, **Width**, **Panel font** and **Panel font size** are under **Hover › Detailed mode settings › Appearance**. Lines are wrapped by measuring them, so every font and every script wraps correctly, including Chinese and Japanese.

Every source is asked at the same moment, the panel fills in as the answers arrive, and a source that fails says so in red instead of leaving a gap. When **Source language** is `auto` and the subtitle track has no language tag, Google finds the language first and the sources that need it follow. A word must be pointed at for at least 0.15 s before the requests go out (**Hover delay** can make it longer), so moving the pointer across a subtitle sends nothing; a word whose translation is already known opens at once. Leaving a word stops its requests, and an answer that arrives late never replaces the panel of the word you moved to.

**Rate limits.** The free services allow one connection only so many requests, and Google's dictionary is the strictest. The script is careful with them: requests to the same service are spaced (about half a second apart for Google, 0.7 s for the English dictionary), and what was answered once is never asked again (**Remember looked-up words**). Google's dictionary is asked through two of Google's own addresses, the one its web pages use and the one its dictionary browser extension uses; if one answers "too many requests" (HTTP 429, or 403/503), it is left alone for a minute, then two, five and ten if it keeps happening, and the other one is asked instead. While both are resting the panel says so in red (*"Google dictionary is limiting requests from this connection; resting for about N min"*), sends nothing more (asking again while blocked tends to make the block last longer), and the other sources keep working. It starts asking again by itself when the time is up. A server that fails (HTTP 500, 502, 503 or 504; the English dictionary does this now and then) is a different case: it is asked once more a second later, which usually settles it and is not noticed; if it fails again it rests for 20 seconds (then a minute, then three) and the panel says *is not answering right now*. If it happens often, switch **Google dictionary** off under **Hover › Detailed mode settings › Dictionaries**, or raise **Hover delay**; connections shared by many people (a VPN, a university or company network) reach the limit sooner.

**Remember looked-up words** (on by default; **Advanced › Detailed mode**) keeps the dictionary answers in a file in mpv's cache folder (up to 1500 words; the least recently used are dropped). A word you have seen before shows at once and costs no request, even in another session. Only successful answers are kept, and the translation from the **Translator** is not stored there.

**Pronunciation.** The mouse button **Listen to the word** (right button by default, in **Keybindings › Mouse**) reads the word aloud. **Pronunciation source** chooses the voice: *auto* uses the dictionary's own recording when there is one (English words) and Google's voice otherwise; *Google's voice*; or *custom*, a link of your own audio file with `{text}`, `{source}` and `{target}` in it (see [Custom links](Translation-services.md#custom-links)), for example `https://example.com/audio/{source}/{text}.mp3`. Choosing *custom* opens a box for the link at once; choose it again to see or change the link. If a recording cannot be played, Google's voice is used instead. **Read on hover** does it as soon as the panel opens, and **Pronunciation volume** sets how loud it is. The word is played by a separate short-lived `mpv` (the sound goes where your player's sound goes); if that cannot be started, `ffplay` is tried. A new word stops the one that is still playing.

**Three settings that are easy to mix up.** They all involve a file, but they do different jobs:

| Setting | What it is | Who writes the file |
|---|---|---|
| **Remember looked-up words** | A memory for speed. Answers from the online dictionaries are kept, so a word you have seen before shows at once and costs no request. | The script, by itself. You never need to open it; deleting it only makes the first lookups slower again. |
| **Saved words** (**Save words to**) | Your own list of words: a line for each word with its translations and subtitle line, to study later. | The script, when you press the button. It is yours to keep, edit and import. |
| **Offline dictionary file** | A dictionary you supply, used like another dictionary. | You (or a converter). The script only reads it. |

They do not affect each other: the cache is not the saved words, and a saved word is not added to the offline dictionary.

**Saving words** has [its own section](#saving-words) below.

**Offline dictionary** (**Hover › Detailed mode settings › Dictionaries › Offline dictionary**). A dictionary of your own, used next to the online ones: turn **Offline dictionary** on and choose **Offline dictionary file** (the box has a **Browse** button, also `Ctrl+O`). The file is a plain text file with one entry per line: the word, a tab, then the entry, for example `hello`, a tab, `a greeting used when you meet someone`. When a hovered word is in the file, the panel gets an *Offline dictionary* section with its entry. `\n` in an entry is a line break, `<tags>` are removed and capitals do not matter; a word with several lines in the file shows all of them. This is the format of interSubs' tab-separated dictionaries, so files made for it work here (programs such as PyGlossary can write them from StarDict and other dictionaries). The file is read once, in small slices, and only the positions of the words are kept in memory, so a large dictionary does not slow mpv down; while it is being read, the panel says how far it is. You do not need this setting unless you have such a file.

**While Detailed mode is on**, the wheel, the *Listen* button and the *Save* button are taken over on a word; elsewhere in the window they work as usual, and when it is off nothing is taken over. A button that Click-a-Word or Word selection already uses is left to them. The popup for [selected words](#word-selection) stays the one-line popup, and **Popup position** (*next to the word* or *centered*) does not apply to the panel.

## Saving words

The button **Save the word** (middle button by default) adds the word under the pointer to your list, and it works with Detailed mode off too. The list is `esh_words.tsv`, in the folder that **Save words to** names (Documents by default): one line for each word, with three columns divided by tabs: the word, its translations (divided by `; `) and the subtitle line it was in:

```
storm	tormenta; temporal; tempestad	The storm broke the old lighthouse.
lighthouse	faro	The storm broke the old lighthouse.
```

- The subtitle column is the same whether **Add to Anki** is on or off. It is left out when the word is not in the current subtitle (you hovered a translated or second subtitle). A line without it gets it the next time you save the word. So that spreadsheets read the text correctly, a leading hyphen is written as a dash, and quotes in a line that starts with one are written as “ ”.
- The first translation is the one the translator gave. With **Detailed mode** on, and its panel showing the word, the dictionary's other translations follow it (the same ones as after "also" in the panel); without it, the line has the one translation.
- A word that is in the file already is not added a second time. It is looked for in the first column of every line, and the case does not matter (accents do: `año` and `ano` are two words). The translations its line does not have yet are added to the end of its second column, so saving a word again with Detailed mode on brings in the dictionary's other translations; anything else you put on the line, your other lines and the line breaks of the file stay as they were. When there is nothing new, you see "Already saved".
- It also works on lines you edited by hand: translations in the second column may be divided by `;`, `,`, `/` or `|` when it is checked for what is there.
- A tab-separated file opens as a table in Excel, LibreOffice and Google Sheets (sort, filter and edit it cell by cell), and Anki and most flashcard programs import it as it is (choose "tab" as the separator). In a plain text editor the columns just do not line up.
- The file is written as a whole next to itself first and then moved over the old one, so a failed save leaves your words as they were. A file that cannot be read is never written over.

### Adding words to Anki

ESH can send each saved word straight to [Anki](https://apps.ankiweb.net/) as well:

1. In Anki, choose **Tools › Add-ons › Get Add-ons**, enter `2055492159` ([AnkiConnect](https://ankiweb.net/shared/info/2055492159)) and restart Anki.
2. In ESH, open **Saving words › Anki** and turn **Add to Anki** on.
3. Keep Anki open while you watch, and press **Save the word** as usual.

If you gave AnkiConnect an `apiKey` in its add-on config, enter the same value in **AnkiConnect API key**. Otherwise leave it empty.

- The card shows the word and the subtitle line it was in, with the word in bold, and plays the line’s audio; the back adds the translations and a screenshot.
- **Screenshot on card** and **Audio on card** can each be turned off. The screenshot is the video frame without subtitles, at most 854 pixels wide. The files are temporary: they are deleted once Anki has them, and the words file never mentions them. For a web stream the audio takes longer, as it is fetched again.
- Cards go to the deck named in **Anki deck** (`ESH`), with the tag `esh` and a note type of their own, **ESH Word** (fields `Word`, `Translations`, `Sentence`, `Audio`, `Picture`). Both are created when needed. You may restyle the cards in Anki, but keep the names of the note type and its fields.
- A word that has a card already gets no second one. Translations it lacks are added, and the sentence if it has none; audio and a screenshot are added only if they belong to the card’s sentence. Everything else on the card, and its review history, stay as they are.
- The words file is written whether or not Anki answers. If Anki was closed, the message says so; save the word again later and the card gets all the translations on its line.
- To bring in words you saved earlier, import `esh_words.tsv` in Anki (**File › Import**) with the note type **ESH Word** (it exists once ESH has added a first card) and the deck of your choice.

## Subtitle slide


![Subtitle slide](../assets/screenshots/subtitle-slide.png)
The subtitles rise when the playback bar appears and go down when it hides, like in PotPlayer, so the bar never covers them. It moves mpv's own `sub-pos` and nothing else about the subtitles. It is on by default; **Subtitle slide › Slide subtitles** (`slide=no`) turns it off.

The bar to follow is found by itself (**Follow**, *Auto*): the UI script in mpv's `scripts` folder (uosc, ModernZ, ModernX, modern, tethys, oscc, progressbar, mfpbar), otherwise mpv's own OSC. For a UI that is not known, **Follow** can be *What the UI reports* (`user-data/osc/margins`) or *Mouse movement*, which imitates a bar from where the mouse moves (**Advanced › Subtitle slide** has its size and hide time).

- **Hold under pointer** (on by default) keeps the subtitle where it is while the pointer is on a word, so the word does not move from under it. It only applies while **Hover translation** is on: with it off, nothing is held. When the pointer leaves the word the subtitle moves on after **Hold after pointer** (0.3 s).
- **A UI that slides the subtitles itself** (ModernZ and ModernX by zydezu with their defaults, tethys) is not slid by this script: two of them would fight over `sub-pos`. The hold still works for them: what the UI does to `sub-pos` while a word is hovered is turned back, and made once the pointer has left. To let this script do the sliding instead, switch the UI's own off (`sub_margins=no` in `modernz.conf`, `raise_subtitles=no` in `modernx.conf`). The log (`mpv --msg-level=esh=info`) says which UI is followed, or why none is.
- A raised position is never saved (watch-later, save-position-on-quit): mpv's `watch-later-options` leaves `sub-pos` out while the subtitles are up.
- **Slide time**, **Gap above the bar** and the rest are in the table under [Subtitle slide settings](Settings-reference.md#subtitle-slide-settings).

## Auto-translation


![Auto-translation](../assets/screenshots/auto-translation.png)
Translates every subtitle as it plays and shows the translation next to it: above the subtitle when it is in the lower half of the window, below it when it is in the upper half. It always starts **off**; turn it on and off with the Auto-translation key (`Alt+t`). It never opens a browser. The service used is **Translator** (in the **Auto-translation** menu): MyMemory by default, or any service from its **Advanced ›** list. See [Translation services](Translation-services.md#translation-services-api).

**Preloading** (**Advanced › Translation behavior › Preload ahead**, 6 lines by default): a service that answers more slowly than the subtitles come cannot keep up when every line is translated as it appears. With Auto-translation on, the next lines are translated in the background, a few requests at a time, and are ready when they appear. The lines come from the subtitle track read whole: an external SRT/VTT, or an embedded or ASS track read with ffmpeg (so ffmpeg must be installed); a track that cannot be read (picture subtitles, a stream) is not preloaded. The LLM service is preloaded that far; the others, which count characters, at most 3 lines ahead. A failed request pauses preloading for 30 seconds. Preloading sends the same text that Auto-translation would, so nothing is translated twice; lines you skip over are translated for nothing (set it to 0 to turn it off). If it is still too slow, the service itself is the limit: choose a faster one, or for an LLM a smaller or non-thinking model.

**Merge split sentences** (on by default; **Advanced › Translation behavior**): subtitles often split one sentence over several lines ("I was going to" / "tell you that we should leave."). Translating each line alone loses the sentence, so lines that continue each other are translated together and each of them shows the translation of the whole sentence. The next lines are read from the subtitle file (an external SRT/VTT, or an embedded text track read with ffmpeg) when possible, so even the first line already knows its continuation. Otherwise only the lines shown just before are used. Styled ASS/SSA tracks cannot be read ahead for this (only the lines shown just before are used), and picture subtitles (PGS, DVD, DVB) cannot be read at all.

The look of the shown translation is also set in the **Auto-translation** menu: four settings that work like the hover popup's, previewed as you choose them. They also apply when a browser key shows a translation in place (see above).

## The source language: auto-detect

**Source language** can be `auto` (first in its list): the translation service finds the language itself. This is handy for videos whose subtitles come in several languages.

- **Google, DeepL and Yandex** (API) detect the language by themselves, and so do the Google and Yandex websites (they are asked to when *Source language* is `auto`). The DeepL website cannot be asked to: the script names the language for it, see [Search in browser](#search-in-browser).
- **MyMemory** cannot do this reliably. When the subtitle track has a language tag, the tag is used; otherwise the request is sent as is, and if MyMemory refuses it the message says to choose *Source language*.
- **Reverso, MyMemory's website, Linguee and the English dictionaries** need to know the language; the track's tag is used, and without one a message asks you to choose it (or tag the track).
- **Custom links and the Custom API** get `auto` in `{source}`.
- *Reverse for subtitles in my language* and *Ignore other languages* need a known source language, so they do nothing while it is `auto`.
- **A subtitle that is already in the target language** is translated into **English** instead, while *Source language* is `auto`: a language cannot be translated into itself (the services would only give the text back, and MyMemory refuses the pair with `API 403`). The subtitle's language is taken from the track's tag, or else from the text itself.
- **When the subtitle is already in the target language and there is nothing to translate it into** (the target already is English, or the source and target are the same language), **the hover popup is off** for that subtitle: no popup and no request, and **Pause on hover is off too**, the same as for a subtitle in a third language: the video keeps playing while the pointer rests on a word. Auto-translation shows nothing and no error. For MyMemory this also covers the case where its own detection finds that the subtitle is already in the target language: its refusal ("select two distinct languages") is not shown as an error, the popup goes away, the pause just made is given back, and the other words of that subtitle are not asked about again. Other MyMemory refusals, such as an invalid language pair, are still shown.

## Reverse for subtitles in my language

**Advanced › Translation behavior.** When on (the default), two things happen:

- **Subtitles in your target language are translated the other way.** With *Source language* English and *Target language* Russian, a Russian subtitle is translated from Russian to English instead, for hover, Auto-translation and the website keys alike; an English subtitle is translated to Russian as usual. The language of the subtitle is the language tag of its track (`rus`, `ru` and `ru-RU` all work; mpv takes it from the file name of an external file, such as `movie.ru.srt`). A track without a tag is judged by the writing system of its text, and only when the two languages use different ones: English and Russian do, English and German do not (there the tag is needed). This is worked out for each translation and never changes your settings. Nothing is saved, the menu keeps showing your two languages, and the next English track is translated the usual way again.
- **In the menu**, choosing a language that the other one already uses swaps the two instead of ending up the same. For example, with *Source language* English and *Target language* Russian, choosing English as *Target language* makes *Source language* Russian. The menu says what was swapped, and that change is a normal unsaved one. A `.conf` file is used as written.

Turn the setting off to always translate from *Source language* to *Target language*.

## Subtitles in a third language

Hover translation and Auto-translation are **off for a subtitle that is in neither** *Source language* **nor** *Target language*. With English and Russian set, a French or Japanese subtitle is not translated as if it were English. A short note on the screen says so (once for each subtitle track): *Hover and Auto-translation are off: subtitles match neither the source (en) nor the target (ru) language*. Pressing the Auto-translation key says it too. The language is found the same way as for the swap: from the track's language tag, or for an untagged track from the writing system of its text. So a Japanese track is recognised even without a tag, while a French track without a tag looks like English (both are Latin) and is translated as English; tag it to switch it off. A tag that says nothing (`und`, `mul`, `mis`, `zxx`) counts as no tag. This does not apply to the actions you start yourself: the website keys and Click-a-Word still work on any subtitle.

To translate such subtitles anyway (as if they were in the source language), turn **Ignore other languages** off (**Advanced › Translation behavior**).

## Copy subtitle

Copies the text of the current subtitle to the clipboard (`Ctrl+Alt+c`).

**Copy translation** (`Ctrl+Shift+c`) copies only the translation shown beside it by Auto-translation, from a service or from a subtitle track.

## Subtitles instead of a translation

Some videos come with a subtitle track in your language already. With **Auto-translation › Translation from › A subtitle track** that text is shown where the translation would be, and no service is asked.

- **Subtitle track** is *Auto* by default: the embedded or loaded track tagged with the target language (`ru` and `rus` are the same). When a track has no language tag, choose it by hand in the list (each row shows its number, language, and title or file name). The track on screen is never offered.
- **Keep track fonts** (off by default) draws the translation the way the chosen track draws it: the font, size, colors and outline of the line's style in an ASS/SSA track, with the tags at the start of the line over them. Sizes follow the track's own `PlayRes`, so they match what the track looks like on its own. A track without styles (SRT and the like) has none to keep, so **Match subtitle style**, **Match subtitle size**, **Translation font** and **Translation font size** below are used for it, as they are whenever this is off. Needs ffmpeg for a track inside the video; a loaded `.ass` or `.ssa` file is read directly.
- SRT and VTT files are read directly; other formats and embedded tracks are read with `ffmpeg` (picture subtitles cannot be used).
- **Synchronised to the subtitle on screen.** The track is read whole and compared with the subtitle in use: the time shift most lines agree on, and a frame-rate difference (23.976 / 24 / 25 fps and so on) if there is one, are found once and applied, so a file that is late, early or made for another frame rate still lines up. Where the two cannot be matched, the times are taken as they are.
- When there is no usable track, the service translates and mpv says so once.
