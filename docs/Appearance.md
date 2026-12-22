# Menu appearance

The look of the settings menu starts with **Menu theme** (auto, mpv, classic, vibe or uosc) and can be tuned in **General › Menu appearance**. Every change is applied at once, to the menu you are looking at, and nothing is written to disk until you **Save**. Whatever you leave empty keeps the theme's own value, so changing the theme still changes everything you did not touch. **Reset to defaults** on a group's page removes your changes there.

**One structure everywhere.** The parts that have a look of their own are set the same way: **Appearance** has *Follow the menu theme* (on by default), **Colors** (color theme and single colors, picked on the wheel) and **Size and font**. The menu itself is **General › Menu appearance**; the [Subtitle browser](Subtitle-browser.md#subtitle-browser) has **Subtitle browser › Appearance**; the Detailed panel has **Hover › Detailed mode settings › Appearance**. With *Follow the menu theme* on, a part takes the theme, colors and font of the menu; turn it off and set what should be different (what you leave empty stays as in the menu).

The panel of [Detailed mode](Features.md#detailed-mode) is drawn in the same look by default: the same colors, border, corners and opacity. The pages **Colors** and **Corners and opacity** show it on the screen while you edit, so you see both at once. With *Follow the menu theme* off, the Detailed panel has the same two pages for itself (**Hover › Detailed mode settings › Appearance › Colors** and **› Corners and opacity**): what you leave empty stays as in the menu. (Its size, width and font are its own, under *Detailed mode settings › Appearance*.) The Subtitle browser is a window of its own, so it has colors and a font but no opacity; the one-line hover popup and the auto-translation line take their colors from the subtitle's own style (the *match the subtitle* settings), so they have no color settings.

The [Subtitle browser](Subtitle-browser.md#subtitle-browser) window takes the colors and the **Font** of the menu too (not its corners, opacity or size: it is a window of the system), and follows them while it is open. (Unless **Subtitle browser › Appearance** gives it a look of its own.)

**Colors.** Choosing a color row opens a color picker: a **color wheel** (the hue around it, the saturation outwards), a **brightness bar**, twenty ready-made colors and the hex code. Click or drag on the wheel and the bar; the arrows change the hue (Left/Right) and the brightness (Up/Down), PgUp/PgDn the saturation (Shift: bigger steps, Ctrl: finer); click a ready-made color; or type a hex code right away, six hex digits, red, green, blue, as on web pages: `FFB454`. **Default** goes back to the theme's own color (empty). The menu, the Detailed panel and the Subtitle browser change while you move, and Cancel puts everything back. In the `.conf` file a color is six hex digits; a leading `#` and the short form (`FB5`) are accepted. Each row shows a small swatch of the color in use, also while it is the theme's own, so you can see what you are changing.

| Setting | What it colors |
|---|---|
| Panel color | The box everything is drawn on |
| Border color | The thin line around it |
| Text color | Normal text |
| Secondary text color | Hints, counters, values beside a row |
| Accent color | Headings, the text you type to search, the main button (Save, Apply), the translation line and the underline in Detailed mode |
| Selection color | The selected row |
| Button color | The other buttons |
| Success color, Error color | The messages that report what happened |

You do not have to set the colors that follow from these: the text on a selection or on the main button turns light or dark by itself, whichever can be read, and the hover shade of a button and the box you type in follow the button and panel colors. On a light panel, Detailed mode also switches its phonetics, part-of-speech labels and examples to darker colors, so a light theme stays readable.

**Colors of your player UI.** The default color theme, *Match the playback UI*, finds which UI script you use (the same way as [Subtitle slide](Features.md#subtitle-slide)) and reads the colors from its settings, so the menu, the Detailed panel and the Subtitle browser match your player whatever colors you gave it. It reads `script-opts/<ui>.conf` and `--script-opts`, as the UI does itself:

| UI | What is read | Notes |
|---|---|---|
| ModernZ | `osc_color` (panel), `title_color` (text), `seekbarfg_color` (accent) | Defaults count too: its menus are mpv's own, so this is what makes the menu match it (black, white, orange `FF8232`). |
| ModernX (zydezu) | the same three | Defaults: black, white, blue `1D96F5`. |
| ModernX (cyl0) | the same three | Only the settings you set count besides black and white. |
| uosc | `color` (`foreground`, `background`, `background_text`, `success`, `error`) | Only what you set: with its defaults the *uosc* menu theme is already right. |
| mpv's OSC | `background_color`, `title_color` (mpv 0.38 and newer) | Only what you set. |
| tethys | `seekbarFgColor`, `windowBarColor` | Only what you set. |
| modern, oscc, progressbar, mfpbar | nothing | They set no colors: the theme's own colors stay. |

A setting you did not set keeps the theme's own color, so with plain mpv nothing changes. A single color you set yourself in **Colors** still wins. The color theme list also has *Player UIs* (ModernZ, ModernX, uosc) with their default colors, to pick by hand. The UI's settings are read again about every second while the menu is open, so a color changed in `modernz.conf` shows after the file is saved. Colors given in a mpv profile (`[name]` sections in `mpv.conf`) or by script messages are not seen.

**Corners and opacity.**

| Setting | Values |
|---|---|
| Corner style | *Theme's own*, *Soft* (the tighter curve that Vibe and the Detailed panel use) or *Round* (a quarter circle, the mpv and Classic corner) |
| Corner radius | 0 to 40, in pixels at normal size (it grows and shrinks with the menu's size, below). Empty: the theme's own |
| Border width | 0 to 8; 0 takes the border away. A theme that has no border (mpv) gets one, drawn as Vibe's is, when you set a width or a border color |
| Panel opacity (%) | 10 (very see-through) to 100 (solid). Empty: the theme's own |

**Size and font.**

| Setting | Meaning |
|---|---|
| Size (%) | 50 to 250, 100 by default (the size uosc has in fullscreen: its `scale_fullscreen` of 1.3). The whole menu: text, rows, spaces and corners, in a fullscreen window. **A smaller window gets a smaller menu**, in proportion to its height (a window as tall as the screen gets the whole size, a window half as tall half of it, and never less than half), so the menu follows the window with no second setting to change; the display's scale (`display-hidpi-scale`, e.g. 1.5 on a display set to 150%) is applied as well. This replaces *Size* and *Fullscreen size* of older versions |
| Width (%) | 0 to 94. The menu is at least this wide, in % of the window, whatever it shows. 0: as wide as its content. A menu is never made narrower than its content, so nothing is cut off |
| Height (%) | 30 to 95. The tallest a list may be, in % of the window (a list shown with a preview takes a little less). Longer lists scroll |
| Font | Any installed font, picked from a list. Empty: mpv's own font |
| Font size (%) | 50 to 250. The menu's text and the rows and buttons that hold it, without the spaces and corners: use it to make the text smaller or larger on its own |
| Match font sizes | On by default. libass sizes a font by its whole line box, so the same size gives bigger letters in a font with a tight line box (Arial, mpv's `sans-serif` on Windows) than in one with a tall box (Noto Sans, `sans-serif` on Linux), inside the same rows. With this on, the menu's and the Detailed panel's text is drawn at the size that gives it the width it has in Noto Sans, whatever the font, so the menu looks the same on Windows and Linux. A font like Noto Sans is not changed. Off: the font's own size |

**Sliding menus.** On by default (**Sliding menus** under **General › Menu appearance › Sliding menus**). It adapts the way [uosc](https://github.com/tomasklaen/uosc) moves between menus:

- the menus you came from stay in view on the left of the open one, faded (the nearest one, then fainter ones),
- the page that the selected group row would open is shown, faded, on the right, and changes as the selection moves,
- opening a group slides to it, and going back slides back, so each menu moves from where it was drawn, without a jump,
- clicking a faded menu on the left goes back one level; clicking the preview on the right opens it.

| Setting | Meaning |
|---|---|
| Sliding menus | On (the default) or off. Off: one menu at a time |
| Slide time (ms) | 0 to 500. How long a slide takes (uosc: 100). 0: no motion, the faded menus are still shown |
| Faded menus opacity (%) | 10 to 90. How visible the faded menus are (uosc: 40; the second one on the left is that squared) |

It applies to the pages of the settings tree (the lists with a › row); the boxes you type or pick a value in are shown as usual. It works with every theme and with the width, height and size settings above.

**The uosc theme.** **Menu theme › uosc** takes the look of the menus of [uosc](https://github.com/tomasklaen/uosc). Its sizes and colors were measured on a real uosc menu (a 1080p screenshot) and compared with this menu's own output, rendered the same way, down to the pixel: panel, selection and bar, row lines, text size (uosc's own rule from its source: 48% of the row height in whole units, values one unit smaller), chevrons and corners match. What makes it look like uosc:

- a black panel with rounded corners, and menus that are all at least as wide as one another (260 pixels at normal size, like uosc's `menu_min_width`),
- the title in the panel's own colors (white on black), like the rows,
- a quiet selection (white at 15%) with a white bar on its left edge, a chevron at the right edge of the rows that open a menu, thin lines between the rows, taller rows with smaller text,
- the faded menu on the right, previewed when a group row is selected, has nothing selected in it,
- uosc's colors: its blue (`69C5FF`) for what you type and for headings, its green and red for success and errors.

It is a look only: everything under *Colors*, *Corners and opacity*, *Size and font* and *Layout* can still change any part of it, and it combines with **Sliding menus**.

**Layout.** Under **General › Menu appearance › Layout**:

| Setting | Values |
|---|---|
| Position | *Top* (the default, in every theme), *Center* or *Bottom* |
| Title | On or off: the line with the name of the menu and how many rows it has. With it off, the count goes into the footer |
| Footer | On or off: the line under the rows with the hint to type to search. Faded menus never have one |
| Dim background | On (the default) or off: the window is darkened behind the menu exactly like uosc's curtain: color `111111` at the strength below, black bars included, with uosc's own fade (100 ms, one step per frame of your screen). The subtitles and the previews are not darkened. Nothing is drawn over the window: the picture's contrast and brightness and the window's background color (`background-color`, `background` before mpv 0.38) get the same result underneath the subtitles, and are put back when the menu closes, so mpv still draws the subtitles itself (their real font, size and place). Picture subtitles (PGS/DVD) are not darkened. If the video output has no such controls, a dark layer over the whole window is used instead, and it darkens the subtitles too, as uosc does |
| Dim strength (%) | 10 to 90 (default 80, uosc's own): how dark |

The title is the menu's own name; with **Sliding menus** the menus you came from are in view beside it. The number of unsaved changes is also found in the rows (`*` before a group that has changes, the **Save** row).

**In the `.conf` file** the same settings are written as `menu_color_panel=202A44`, `menu_corner_radius=12`, `menu_font=Noto Sans`, and so on (see the [reference](Settings-reference.md#menu-appearance)). A light theme, for example:

```
menu_color_panel=F4F6F8
menu_color_border=C9D1D9
menu_color_text=1B1F27
menu_color_dim=5B6572
menu_color_accent=1F8A4C
menu_color_selection=D5ECDD
menu_color_good=1A7F37
menu_color_bad=CF222E
```

A color that is not six hex digits, or a number out of range, is reported in mpv's log when the file is read, and the default is used instead.
