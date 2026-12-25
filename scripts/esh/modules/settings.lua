-- The settings menu and the welcome window: the names of the settings, the menu tree, the lists of
-- choices and every editor. Loaded by main.lua the first time the menu is opened.
local shared = ...
local runtime = shared.state
shared.need("ui") -- the toolkit the menu is drawn with
local options, feature, sys, trim, key_base, preview_refresh = shared.options, shared.feature, shared.sys, shared.trim, shared.key_base, shared.preview_refresh
local mp, report, ui, validate_option, apply_settings, utils = shared.mp, shared.report, shared.ui, shared.validate_option, shared.apply_settings, shared.utils
local defaults, preview_show = shared.defaults, shared.preview_show

local settings_state = {saved = {}, dirty = {}}
for name, value in pairs(options) do settings_state.saved[name] = value end

-- Settings menu: the names shown in the menu. The option names stay the keys in the .conf file.
-- Names never mention a specific key, because every key can be changed.
local setting_labels = {
    -- general
    {"source_lang", "Source language"}, {"target_lang", "Target language"},
    {"browser", "Open in browser"}, {"ui_language", "Menu language"},
    -- search in browser
    {"pause_on_search", "Pause on search"},
    -- (the websites of Search in browser and Click-a-Word are named by feature.setting_label)
    -- hover translation
    {"word_hover", "Hover translation"}, {"select_hover", "Translate selected words"}, {"hover_provider", "Translator"}, {"pause_on_hover", "Pause on hover"},
    {"hover_display", "Popup position"},
    -- detailed mode
    {"detail_mode", "Detailed mode"}, {"key_detail", "Detailed mode on/off"},
    {"detail_google", "Google dictionary"}, {"detail_freedict", "English dictionary"},
    {"detail_wiktionary", "Wiktionary"},
    {"detail_offline", "Offline dictionary"}, {"detail_offline_file", "Offline dictionary file"},
    {"detail_examples", "Show examples"}, {"detail_cache", "Remember looked-up words"},
    {"detail_lines", "Lines shown"}, {"detail_width", "Width (%)"},
    {"detail_font", "Panel font"}, {"detail_font_size", "Panel font size"},
    {"detail_font_inherit", "Match menu font"}, {"detail_size_inherit", "Match menu size"},
    {"pronounce_source", "Pronunciation source"}, {"pronounce_custom_url", "Pronunciation link"},
    {"pronounce_volume", "Pronunciation volume"}, {"pronounce_on_hover", "Read on hover"},
    {"key_word_pronounce", "Listen to the word"}, {"key_word_save", "Save the word"},
    {"save_words_directory", "Save words to"}, {"save_words_custom_directory", "Custom words folder"},
    {"anki", "Add to Anki"}, {"anki_screenshot", "Screenshot on card"}, {"anki_audio", "Audio on card"}, {"anki_deck", "Anki deck"}, {"anki_url", "AnkiConnect address"}, {"anki_api_key", "AnkiConnect API key"},
    {"hover_font_inherit", "Match subtitle style"},
    {"hover_size_inherit", "Match subtitle size"},
    {"hover_font", "Popup font"}, {"hover_font_size", "Popup font size"},
    -- auto-translation
    {"auto_provider", "Translator"}, {"auto_source", "Translation from"}, {"auto_subtitle", "Subtitle track"},
    {"translation_keep_font", "Keep track fonts"},
    {"translation_font_inherit", "Match subtitle style"},
    {"translation_size_inherit", "Match subtitle size"},
    {"translation_font", "Translation font"}, {"translation_font_size", "Translation font size"},
    -- keys and mouse
    {"key_auto", "Auto-translation on/off"}, {"key_hover", "Hover translation on/off"},
    {"key_copy", "Copy subtitle"}, {"key_copy_translation", "Copy translation"},
    {"key_settings", "Open settings"}, {"key_debug", "Debug view"}, {"key_report", "Save debug report"},
    {"key_subtitle_browser", "Subtitle browser on/off"},
    -- subtitle browser
    {"subtitle_browser_auto_open", "Open when mpv starts"}, {"subtitle_browser_python", "Python program"},
    {"subtitle_browser_auto_second", "Auto second column"},
    -- subtitle browser: its own look
    {"subtitle_browser_follow_theme", "Follow the menu theme"}, {"subtitle_browser_palette", "Color theme"},
    {"subtitle_browser_color_panel", "Panel color"}, {"subtitle_browser_color_border", "Border color"},
    {"subtitle_browser_color_text", "Text color"}, {"subtitle_browser_color_dim", "Secondary text color"},
    {"subtitle_browser_color_accent", "Accent color"}, {"subtitle_browser_color_selection", "Selection color"},
    {"subtitle_browser_color_button", "Button color"}, {"subtitle_browser_color_bad", "Error color"},
    {"subtitle_browser_font", "Font"}, {"subtitle_browser_font_size", "Font size (%)"},
    -- detailed panel: its own look
    {"detail_follow_theme", "Follow the menu theme"}, {"detail_palette", "Color theme"},
    {"detail_color_panel", "Panel color"}, {"detail_color_border", "Border color"},
    {"detail_color_text", "Text color"}, {"detail_color_dim", "Secondary text color"},
    {"detail_color_accent", "Accent color"}, {"detail_color_selection", "Selection color"},
    {"detail_color_button", "Button color"}, {"detail_color_good", "Success color"}, {"detail_color_bad", "Error color"},
    {"detail_corner_style", "Corner style"}, {"detail_corner_radius", "Corner radius"},
    {"detail_border_width", "Border width"}, {"detail_opacity", "Panel opacity (%)"},
    -- advanced: API keys, custom API
    {"mymemory_email", "MyMemory email"},
    {"deepl_api_key", "DeepL API key"},
    {"google_api_key", "Google Translate API key"}, {"yandex_api_key", "Yandex API key"},
    {"custom_api_url", "Custom API URL"}, {"custom_api_key", "Custom API key"},
    {"custom_api_response", "Custom API answer"}, {"custom_api_field", "Custom API JSON field"},
    {"llm_preset", "LLM provider"}, {"llm_model", "LLM model"}, {"llm_api_key", "LLM API key"},
    {"llm_url", "LLM address"}, {"llm_context", "LLM sentence context"}, {"llm_prompt", "LLM instructions"},
    {"llm_extra", "LLM extra fields"}, {"llm_no_thinking", "LLM: no thinking"},
    -- advanced: translation behavior
    {"context", "Merge split sentences"},
    {"auto_preload", "Preload ahead (lines)"},
    {"auto_preload_parallel", "Preload requests at once"},
    {"menu_theme", "Menu theme"}, {"menu_palette", "Color theme"},
    {"swap_same_language", "Reverse for subtitles in my language"},
    -- the look of the menu
    {"menu_color_panel", "Panel color"}, {"menu_color_border", "Border color"}, {"menu_color_text", "Text color"},
    {"menu_color_dim", "Secondary text color"}, {"menu_color_accent", "Accent color"},
    {"menu_color_selection", "Selection color"}, {"menu_color_button", "Button color"},
    {"menu_color_good", "Success color"}, {"menu_color_bad", "Error color"},
    {"menu_corner_style", "Corner style"}, {"menu_corner_radius", "Corner radius"},
    {"menu_border_width", "Border width"}, {"menu_opacity", "Panel opacity (%)"},
    {"menu_size", "Size (%)"}, {"menu_width", "Width (%)"}, {"menu_height", "Height (%)"},
    {"menu_font", "Font"}, {"menu_font_size", "Font size (%)"}, {"menu_font_match", "Match font sizes"},
    {"menu_title", "Title"}, {"menu_footer", "Footer"}, {"menu_position", "Position"},
    {"menu_dim", "Dim background"}, {"menu_dim_opacity", "Dim strength (%)"},
    {"menu_slide", "Sliding menus"}, {"menu_slide_time", "Slide time (ms)"},
    {"menu_slide_opacity", "Faded menus opacity (%)"},
    {"skip_other_languages", "Ignore other languages"},
    {"slide", "Slide subtitles"}, {"slide_hold_hover", "Hold under pointer"}, {"slide_duration", "Slide time (s)"},
    {"slide_gap", "Gap above the bar"}, {"slide_source", "Follow"},
    {"slide_hover_grace", "Hold after pointer (s)"}, {"slide_fps", "Frames per second"},
    {"slide_reset_on_load", "Reset on file load"}, {"slide_bar_height", "Bar height"},
    {"slide_hidetimeout", "Bar hide time (ms)"}, {"slide_deadzone", "Bar dead zone"},
    {"hover_delay", "Hover delay (s)"},
    {"pause_release_delay", "Unpause delay (s)"},
    -- advanced: font matching
    {"font_fallback", "Font fallback"}, {"probe_font", "Hover-area font"},
    -- advanced: debugging
    {"debug_directory", "Save reports to"}, {"debug_custom_directory", "Custom reports folder"},
    -- advanced: system
    {"curl_ssl_no_revoke", "Skip revocation check"},
    {"return_focus", "Keep focus on mpv"},
    {"any_keyboard_layout", "Keys work on any keyboard layout"},
    {"return_focus_other_monitor", "Return focus across monitors"},
}
local labels = {}
for _, entry in ipairs(setting_labels) do labels[entry[1]] = entry[2] end
-- The names of the settings of website N (there is any number of them): "Website 2", "Open website 2" ...
function feature.setting_label(name)
    if labels[name] then return feature.tr(labels[name]) end
    for _, form in ipairs({{"^browser_provider_(%d+)$", "Website %s"},
        {"^browser_custom_url_(%d+)$", "Website %s link"}, {"^key_browser_(%d+)$", "Open website %s"},
        {"^word_click_provider_(%d+)$", "Website %s"},
        {"^word_click_custom_url_(%d+)$", "Website %s link"},
        {"^key_word_click_(%d+)$", "Click-a-Word button %s"},
        {"^word_select_provider_(%d+)$", "Website %s"},
        {"^word_select_custom_url_(%d+)$", "Website %s link"},
        {"^key_word_select_(%d+)$", "Word selection button %s"}}) do
        local number = name:match(form[1])
        if number then return feature.trf(form[2], number) end
    end
    return name
end

-- Menu layout. The main menu holds only categories; every setting lives inside one. An entry is an
-- option name or a group {title = ..., hint = ..., items = {...}}; a group opens as a submenu.
-- A group with `preview = "hover"` or `"translation"` shows that look on the subtitles while it is open.
-- Options missing from this tree still appear, under "Other", so a newly added option can never
-- become unreachable.
local setting_tree = {
    {title = "General", hint = "languages, theme, browser", items = {
        "source_lang", "target_lang", "browser", "menu_theme", "ui_language",
        {title = "Menu appearance", hint = "colors, corners, size and font of the menu", items = {
            {title = "Colors", hint = "color theme, panel, text, accent, selection and more", preview = "detail", items = {
                "menu_palette", "menu_color_panel", "menu_color_border", "menu_color_text", "menu_color_dim", "menu_color_accent",
                "menu_color_selection", "menu_color_button", "menu_color_good", "menu_color_bad"}},
            {title = "Corners and opacity", hint = "roundness, border and transparency of the panel", preview = "detail",
                items = {"menu_corner_style", "menu_corner_radius", "menu_border_width", "menu_opacity"}},
            {title = "Size and font", hint = "size, width, height, font and font size of the menu", items = {
                "menu_size", "menu_width", "menu_height", "menu_font", "menu_font_size", "menu_font_match"}},
            {title = "Layout", hint = "position, title, footer and the dim behind the menu", items = {
                "menu_position", "menu_title", "menu_footer", "menu_dim", "menu_dim_opacity"}},
            {title = "Sliding menus", hint = "like uosc: the menus around the open one stay in view, faded", items = {
                "menu_slide", "menu_slide_time", "menu_slide_opacity"}}}}}},
    -- "@sites:..." stands for the websites (any number of them: see feature.sites), "@keys:..." for
    -- their keys. `sites` makes the menu offer "Add a website".
    {title = "Search in browser", hint = "websites opened by keys", sites = "browser",
        items = {"pause_on_search", "@sites:browser"}},
    {title = "Click-a-Word", hint = "click a word to open it in a browser", sites = "word_click",
        items = {"@sites:word_click"}},
    {title = "Word selection", hint = "drag over words: translated as you go, opened in a browser on release", sites = "word_select",
        items = {"select_hover", "@sites:word_select"}},
    {title = "Hover", hint = "what happens when you point at a word", items = {
        "word_hover", "hover_provider", "pause_on_hover",
        {title = "Popup appearance", hint = "style, font and size of the one-line popup", preview = "hover", items = {
            "hover_display", "hover_font_inherit", "hover_size_inherit", "hover_font", "hover_font_size"}},
        "detail_mode",
        {title = "Detailed mode settings", hint = "dictionaries, phonetics and pronunciation in a panel", items = {
            {title = "Dictionaries", hint = "where the entries come from", preview = "detail", items = {
                "detail_google", "detail_freedict", "detail_wiktionary",
                {title = "Offline dictionary", hint = "a dictionary file of your own", preview = "detail", items = {
                    "detail_offline", "detail_offline_file"}}}},
            {title = "Appearance", hint = "the panel's look: the menu's by default, what it shows, its size and font",
                preview = "detail", items = {
                "detail_follow_theme",
                {title = "Colors", hint = "color theme, panel, text, accent, selection and more", preview = "detail", items = {
                    "detail_palette", "detail_color_panel", "detail_color_border", "detail_color_text", "detail_color_dim",
                    "detail_color_accent", "detail_color_selection", "detail_color_button", "detail_color_good",
                    "detail_color_bad"}},
                {title = "Corners and opacity", hint = "roundness, border and transparency of the panel", preview = "detail",
                    items = {"detail_corner_style", "detail_corner_radius", "detail_border_width", "detail_opacity"}},
                {title = "Size and font", hint = "font and text size of the panel", preview = "detail", items = {
                    "detail_font_inherit", "detail_size_inherit", "detail_font", "detail_font_size"}},
                {title = "Content", hint = "examples, lines and width", preview = "detail", items = {
                    "detail_examples", "detail_lines", "detail_width"}}}},
            {title = "Pronunciation", hint = "read a word aloud", items = {
                "pronounce_source", "pronounce_custom_url", "pronounce_volume", "pronounce_on_hover"}}}}}},
    {title = "Saving words", hint = "the word list and Anki", items = {
        "key_word_save", "save_words_directory", "save_words_custom_directory",
        {title = "Anki", hint = "cards with screenshot and audio", items = {
            "anki", "anki_screenshot", "anki_audio", "anki_deck", "anki_url", "anki_api_key"}}}},
    {title = "Subtitle slide", hint = "subtitles rise with the playback bar", items = {
        "slide", "slide_hold_hover", "slide_duration", "slide_gap", "slide_source"}},
    {title = "Auto-translation", hint = "translation shown next to the subtitle", preview = "translation", items = {
        "auto_source", "auto_subtitle", "translation_keep_font", "auto_provider", "translation_font_inherit", "translation_size_inherit",
        "translation_font", "translation_font_size"}},
    {title = "Subtitle browser", hint = "a window with every subtitle line: search, seek, other tracks", items = {
        "subtitle_browser_auto_open", "subtitle_browser_auto_second",
        {title = "Appearance", hint = "the window's look: the menu's by default, or colors and font of its own", items = {
            "subtitle_browser_follow_theme",
            {title = "Colors", hint = "color theme, panel, text, accent, selection and more", items = {
                "subtitle_browser_palette", "subtitle_browser_color_panel", "subtitle_browser_color_border",
                "subtitle_browser_color_text", "subtitle_browser_color_dim", "subtitle_browser_color_accent",
                "subtitle_browser_color_selection", "subtitle_browser_color_button", "subtitle_browser_color_bad"}},
            {title = "Size and font", hint = "font and text size of the window", items = {
                "subtitle_browser_font", "subtitle_browser_font_size"}}}}}},
    {title = "Keybindings", hint = "keyboard shortcuts and mouse clicks", items = {
        {title = "Translation keys", hint = "open websites, auto-translation, hover", items = {
            "@keys:browser", "key_auto", "key_hover", "key_detail"}},
        {title = "Other keys", hint = "copy, settings, subtitle browser", items = {
            "key_copy", "key_copy_translation", "key_settings", "key_subtitle_browser"}},
        {title = "Mouse", hint = "click a word, word selection, listen, save", items = {
            "@keys:word_click", "@keys:word_select", "key_word_pronounce", "key_word_save"}},
        "any_keyboard_layout"}},
    {title = "Advanced", hint = "API keys, behavior, debugging, system", items = {
        {title = "API keys", hint = "MyMemory email, DeepL, Google and Yandex keys", items = {
            "mymemory_email", "deepl_api_key", "google_api_key", "yandex_api_key"}},
        {title = "Custom API", hint = "your own translation server", items = {
            "custom_api_url", "custom_api_key", "custom_api_response", "custom_api_field"}},
        {title = "LLM", hint = "AI model for translation", items = {
            "llm_preset", "llm_model", "llm_api_key", "llm_no_thinking", "llm_context", "llm_prompt", "llm_extra", "llm_url"}},
        {title = "Translation behavior", hint = "languages, sentence joining, preloading, hover and pause delays", items = {
            "context", "auto_preload", "auto_preload_parallel", "swap_same_language", "skip_other_languages", "hover_delay",
            "pause_release_delay"}},
        {title = "Subtitle slide", hint = "hold time, animation, a bar followed by mouse movement", items = {
            "slide_hover_grace", "slide_fps", "slide_reset_on_load", "slide_bar_height", "slide_hidetimeout", "slide_deadzone"}},
        {title = "Detailed mode", hint = "word cache", items = {"detail_cache"}},
        {title = "Subtitle browser", hint = "the Python program the window runs on", items = {"subtitle_browser_python"}},
        {title = "Font matching", hint = "missing letters, hover areas that do not line up", items = {
            "font_fallback", "probe_font"}},
        {title = "Debugging", hint = "debug view and reports for troubleshooting", items = {
            "key_debug", "key_report", "debug_directory", "debug_custom_directory"}},
        -- (settings of one system are only listed on that system)
        "curl_ssl_no_revoke", "return_focus", "return_focus_other_monitor"}},
    {title = "Update", hint = "check for a new version of ESH and install it", update = true, items = {}},
}

-- Numbers are changed in a stepper in the menu: arrows, the mouse wheel and the ◀ ▶ buttons move by
-- `step` (Shift: `big`, Ctrl: `fine`); a value can also be typed.
local number_specs = {
    auto_preload = {min = 0, max = 30, step = 1, big = 5, fine = 1, decimals = 0,
        note = "Auto-translation with the LLM: lines translated ahead of the video, so they are ready when they appear. 0: off."},
    auto_preload_parallel = {min = 1, max = 8, step = 1, big = 1, fine = 1, decimals = 0,
        note = "How many of those requests run at once. A model on this computer is usually best with 1 or 2."},
    slide_duration = {min = 0, max = 2, step = 0.05, big = 0.25, fine = 0.01, decimals = 2,
        note = "How long the subtitles take to follow the bar. 0: at once."},
    slide_gap = {min = 0, max = 100, step = 1, big = 10, fine = 1, decimals = 0,
        note = "Extra room between the bar and the subtitles, in pixels of a 720p window."},
    slide_hover_grace = {min = 0, max = 3, step = 0.05, big = 0.25, fine = 0.01, decimals = 2,
        note = "How long the subtitles stay put after the pointer leaves a word."},
    slide_fps = {min = 10, max = 240, step = 5, big = 30, fine = 1, decimals = 0,
        note = "Animation steps per second."},
    slide_bar_height = {min = 10, max = 300, step = 1, big = 10, fine = 1, decimals = 0,
        note = "For Follow: Mouse movement, and the built-in OSC when it reports nothing. Pixels of a 720p window."},
    slide_hidetimeout = {min = 50, max = 10000, step = 50, big = 500, fine = 10, decimals = 0,
        note = "Same: time without mouse movement until the bar hides."},
    slide_deadzone = {min = 0, max = 1, step = 0.05, big = 0.25, fine = 0.01, decimals = 2,
        note = "Same: the top part of the window where moving the mouse does not show the bar (osc.conf deadzonesize)."},
    hover_delay = {min = 0, max = 5, step = 0.05, big = 0.5, fine = 0.01, decimals = 2,
        note = "Wait before a hovered word is translated. Longer: fewer requests."},
    pause_release_delay = {min = 0, max = 2, step = 0.05, big = 0.25, fine = 0.01, decimals = 2,
        note = "Pause that stays after the pointer leaves the words. Longer: no stutter between words."},
    hover_font_size = {min = 1, max = 300, step = 1, big = 5, fine = 0.25, decimals = 2},
    translation_font_size = {min = 1, max = 300, step = 1, big = 5, fine = 0.25, decimals = 2},
    detail_lines = {min = 3, max = 30, step = 1, big = 5, fine = 1, decimals = 0,
        note = "Visible lines of the panel; the wheel scrolls the rest."},
    detail_width = {min = 20, max = 90, step = 1, big = 5, fine = 1, decimals = 0,
        note = "Widest the panel may be, in % of the window."},
    detail_font_size = {min = 4, max = 200, step = 1, big = 5, fine = 0.25, decimals = 2},
    pronounce_volume = {min = 0, max = 130, step = 5, big = 10, fine = 1, decimals = 0,
        note = "Volume of the spoken word (100 = unchanged)."},
    menu_size = {min = 50, max = 250, step = 5, big = 25, fine = 1, decimals = 0,
        note = "Size of the whole menu: text, rows and spaces, in a fullscreen window (100 = like uosc). A smaller window gets a smaller menu, in proportion to its height."},
    menu_width = {min = 0, max = 94, step = 1, big = 5, fine = 1, decimals = 0,
        note = "At least this wide, in % of the window. 0: as wide as the content."},
    menu_height = {min = 30, max = 95, step = 1, big = 5, fine = 1, decimals = 0,
        note = "Tallest a list may be, in % of the window."},
    menu_font_size = {min = 50, max = 250, step = 5, big = 25, fine = 1, decimals = 0,
        note = "Size of the menu's text and of the rows that hold it (100 = normal)."},
    subtitle_browser_font_size = {min = 50, max = 300, step = 5, big = 25, fine = 1, decimals = 0,
        note = "Size of the window's text, in % (100 = normal). Ctrl+wheel in the window zooms it further."},
    -- (these three are empty by default: the theme's own; the stepper starts from what the theme draws)
    menu_opacity = {min = 10, max = 100, step = 5, big = 10, fine = 1, decimals = 0,
        note = "How solid the panel is, in % (100 = not see-through)."},
    menu_corner_radius = {min = 0, max = 40, step = 1, big = 5, fine = 1, decimals = 0,
        note = "How round the corners are (pixels at normal size). 0: square."},
    menu_border_width = {min = 0, max = 8, step = 0.5, big = 1, fine = 0.1, decimals = 1,
        note = "Thickness of the panel's border. 0: no border."},
    detail_opacity = {min = 10, max = 100, step = 5, big = 10, fine = 1, decimals = 0,
        note = "How solid the panel is, in % (100 = not see-through)."},
    detail_corner_radius = {min = 0, max = 40, step = 1, big = 5, fine = 1, decimals = 0,
        note = "How round the corners are (pixels at normal size). 0: square."},
    detail_border_width = {min = 0, max = 8, step = 0.5, big = 1, fine = 0.1, decimals = 1,
        note = "Thickness of the panel's border. 0: no border."},
    menu_slide_time = {min = 0, max = 500, step = 10, big = 50, fine = 1, decimals = 0,
        note = "How long a slide takes, in milliseconds (uosc: 100). 0: no motion, the faded menus stay."},
    menu_slide_opacity = {min = 10, max = 90, step = 5, big = 10, fine = 1, decimals = 0,
        note = "How visible the faded menus are, in % (uosc: 40)."},
    menu_dim_opacity = {min = 10, max = 90, step = 5, big = 10, fine = 1, decimals = 0,
        note = "How dark the video gets behind the menu, in % (uosc: 80). Subtitles stay as they are."},
}
local default_number_spec = {min = 0, max = 1000000, step = 1, big = 10, fine = 0.1, decimals = 2}

-- Settings whose effect is shown on the subtitles while they are chosen.
local preview_kind = {
    hover_display = "hover", hover_font = "hover", hover_font_size = "hover",
    hover_font_inherit = "hover", hover_size_inherit = "hover", detail_mode = "mode",
    detail_google = "detail", detail_freedict = "detail", detail_wiktionary = "detail", detail_offline = "detail",
    detail_examples = "detail", detail_lines = "detail", detail_width = "detail", detail_font = "detail",
    detail_font_size = "detail", detail_font_inherit = "detail", detail_size_inherit = "detail",
    menu_color_panel = "detail", menu_color_border = "detail", menu_color_text = "detail", menu_color_dim = "detail",
    menu_color_accent = "detail", menu_color_selection = "detail", menu_color_button = "detail",
    menu_color_good = "detail", menu_color_bad = "detail", menu_corner_style = "detail", menu_corner_radius = "detail",
    menu_border_width = "detail", menu_opacity = "detail",
    menu_palette = "detail",
    detail_follow_theme = "detail", detail_palette = "detail", detail_color_panel = "detail", detail_color_border = "detail",
    detail_color_text = "detail", detail_color_dim = "detail", detail_color_accent = "detail",
    detail_color_selection = "detail", detail_color_button = "detail", detail_color_good = "detail",
    detail_color_bad = "detail", detail_corner_style = "detail", detail_corner_radius = "detail",
    detail_border_width = "detail", detail_opacity = "detail",
    menu_theme = "detail", -- (the menu itself changes as the highlight moves; the Detailed panel is shown with it)
    translation_font = "translation", translation_font_size = "translation",
    translation_font_inherit = "translation", translation_size_inherit = "translation",
}
-- A font or size has no effect while its "uses the subtitle's own" setting is on. While one is being
-- chosen, that setting is treated as off so the choice can be seen.
local preview_gate = {
    hover_font = "hover_font_inherit", hover_font_size = "hover_size_inherit",
    translation_font = "translation_font_inherit", translation_font_size = "translation_size_inherit",
    detail_font = "detail_font_inherit", detail_font_size = "detail_size_inherit",
}
-- The window's own look is not used while it follows the menu's (and is shown while a choice is made).
local browser_look_names = {"subtitle_browser_palette", "subtitle_browser_color_panel", "subtitle_browser_color_border",
    "subtitle_browser_color_text", "subtitle_browser_color_dim", "subtitle_browser_color_accent",
    "subtitle_browser_color_selection", "subtitle_browser_color_button", "subtitle_browser_color_bad",
    "subtitle_browser_font", "subtitle_browser_font_size"}
for _, name in ipairs(browser_look_names) do preview_gate[name] = "subtitle_browser_follow_theme" end
for _, scope_name in ipairs({"detail_palette", "detail_color_panel", "detail_color_border", "detail_color_text",
    "detail_color_dim", "detail_color_accent", "detail_color_selection", "detail_color_button", "detail_color_good",
    "detail_color_bad", "detail_corner_style", "detail_corner_radius", "detail_border_width", "detail_opacity"}) do
    preview_gate[scope_name] = "detail_follow_theme"
end

-- Options with a fixed set of values are picked from a list instead of typed. A choice is
-- {value, text in the list, short text}: the short text is what the menu shows as the current value
-- (without it, the list text up to the first ":" or "(" is used). A list may also be a function
-- that builds it when the option is opened (the font lists).
--
-- Languages. Any code works in the .conf file; this is the list the menu offers.
local language_choices = {}
for position, entry in ipairs(feature.language_list) do
    language_choices[position] = {entry[1], entry[2] .. " (" .. entry[1] .. ")", entry[2]}
end

-- Fonts. The installed font families are asked from the system once (fontconfig on Linux, AppKit on
-- macOS, .NET on Windows) the first time a font list is opened. If that fails, a short built-in
-- list of common families is offered instead. Names the OSD renderer can't find are drawn with
-- its fallback font, same as a typed name would be.
local common_fonts = {"Arial", "Verdana", "Tahoma", "Trebuchet MS", "Segoe UI", "Calibri", "Georgia",
    "Times New Roman", "Courier New", "Consolas", "Helvetica", "Noto Sans", "Noto Serif", "DejaVu Sans",
    "DejaVu Serif", "Liberation Sans", "Roboto", "Open Sans", "Ubuntu"}
local installed_families
local function installed_fonts()
    if installed_families then return installed_families end
    local attempts
    if sys.windows then
        attempts = {{"powershell", "-NoProfile", "-NonInteractive", "-Command",
            "[Console]::OutputEncoding=New-Object System.Text.UTF8Encoding $false;"
            .. "Add-Type -AssemblyName System.Drawing;"
            .. "(New-Object System.Drawing.Text.InstalledFontCollection).Families|ForEach-Object{$_.Name}"}}
    elseif sys.macos then
        attempts = {{"osascript", "-l", "JavaScript", "-e",
            'ObjC.import("AppKit");ObjC.deepUnwrap($.NSFontManager.sharedFontManager.availableFontFamilies).join("\\n")'},
            {"fc-list", ":", "family"}}
    else
        attempts = {{"fc-list", ":", "family"}}
    end
    local found, seen = {}, {}
    for _, args in ipairs(attempts) do
        local result = sys.run(args)
        for line in ((result and result.stdout or ""):gsub("^\239\187\191", "")):gmatch("[^\r\n]+") do
            -- fc-list lists a family under all its names, separated by commas: the first one is enough
            local family = trim(line:match("^[^,]*"))
            if family ~= "" and family:sub(1, 1) ~= "." and not family:find("[%c{}\\]")
                and not seen[family:lower()] then
                seen[family:lower()] = true
                found[#found + 1] = family
            end
        end
        if #found > 0 then break end
    end
    if #found == 0 then found = common_fonts end
    table.sort(found, function(a, b) return a:lower() < b:lower() end)
    installed_families = found
    return found
end

-- The list for a font option: "sans-serif", "serif" and "monospace" (fontconfig's own aliases, always
-- available) first, then the installed families. The measuring font also gets an automatic entry.
local function font_choices(name)
    local list, seen = {}, {}
    local function add(value, text, short)
        if seen[value:lower()] then return end
        seen[value:lower()] = true
        list[#list + 1] = {value, text or value, short or value}
    end
    if name == "probe_font" then add("", "Auto (the subtitle's font)", "auto") end
    if name == "subtitle_browser_font" then add("", "Same as the menu", "as the menu") end
    for _, generic in ipairs({"sans-serif", "serif", "monospace"}) do add(generic) end
    for _, family in ipairs(installed_fonts()) do add(family) end
    return list
end

local function api_choices()
    return {{"mymemory", "MyMemory (no key needed)"}, {"deepl", "DeepL (needs API key)"},
        {"google", "Google (needs API key)"}, {"yandex", "Yandex (needs API key)"},
        {"llm", "LLM (AI model)"}, {"custom", "Custom API (your own server)"}}
end
-- "Search in browser": the websites open a whole subtitle (Reverso Translation is for sentences).
-- Choosing Custom asks for the link in a box of its own (see custom_for in show_settings).
local function browser_choices()
    return {{"google", "Google"}, {"yandex", "Yandex"}, {"deepl", "DeepL"},
        {"reverso", "Reverso Translation"}, {"custom", "Custom"}}
end
-- "Click-a-Word": a single word, so translators and dictionaries can be chosen (a heading starts each group).
local function click_choices()
    return {
        {group = "Translators"},
        {"google", "Google"}, {"yandex", "Yandex"}, {"deepl", "DeepL"},
        {"reverso", "Reverso Context"}, {"mymemory", "MyMemory"},
        {group = "Dictionaries"},
        {"linguee", "Linguee"},
        {"wiktionary", "Wiktionary"},
        {group = "Dictionaries (English)"},
        {"oxford_uk", "Oxford Learner's, British English", "Oxford Learner's, British"},
        {"oxford_us", "Oxford Learner's, American English", "Oxford Learner's, American"},
        {"cambridge_uk", "Cambridge, British English", "Cambridge, British"},
        {"cambridge_us", "Cambridge, American English", "Cambridge, American"},
        {"merriam_webster", "Merriam-Webster (American English)", "Merriam-Webster"},
        {"urban_dictionary", "Urban Dictionary (English slang)", "Urban Dictionary"},
        {group = "Other"},
        {"custom", "Custom"}}
end
-- "Word selection": a few words together, so translators and the dictionaries that take phrases (Linguee). The
-- dictionaries that look up a single word are Click-a-Word's.
local function select_choices()
    return {
        {group = "Translators"},
        {"google", "Google"}, {"yandex", "Yandex"}, {"deepl", "DeepL"},
        {"reverso", "Reverso Context"}, {"mymemory", "MyMemory"},
        {group = "Dictionaries"},
        {"linguee", "Linguee"},
        {group = "Other"},
        {"custom", "Custom"}}
end
-- The color themes (names written as they are, in every language), in the groups of ui.schemes.
local function palette_choices(name)
    local list, group = {{"", "Theme's own", "theme's own"}}, nil
    if name ~= "menu_palette" then list[1] = {"", "Same as the menu", "as the menu"} end
    -- (the colors of the playback UI in use: ModernZ, ModernX, uosc ...)
    list[#list + 1] = {"ui", "Match the playback UI", "match the UI"}
    for _, scheme in ipairs(ui.schemes) do
        if scheme.group ~= group then group = scheme.group; list[#list + 1] = {group = group} end
        list[#list + 1] = {scheme.id, scheme.name, scheme.name, raw = true}
    end
    return list
end
-- How a subtitle track is named in the menu: its number, language, and title (or the name of its file)
local function track_label(track)
    local parts = {"#" .. tostring(track.id)}
    if track.lang and track.lang ~= "" then parts[#parts + 1] = track.lang end
    local title = track.title
    if (not title or title == "") and track.external and track["external-filename"] then
        title = tostring(track["external-filename"]):match("([^/\\]+)$")
    end
    if title and title ~= "" then parts[#parts + 1] = title end
    return table.concat(parts, "  ·  ")
end
-- The tracks of the video that can be chosen to be shown instead of a translation: every loaded one but the one on screen
local function subtitle_choices()
    local list, playing = {{"auto", "Auto: the track in the target language", "auto"}}, mp.get_property_native("sid")
    for _, track in ipairs(feature.sub_tracks()) do
        if track.id ~= playing then
            list[#list + 1] = {tostring(track.id), track_label(track), track_label(track), raw = true}
        end
    end
    return list
end
-- Windows and macOS have no home folder that people use: the reports go to Documents there.
-- Documents everywhere; the home folder itself is offered on Linux only
local folder_choices = {{"documents", "Documents"}}
if not (sys.windows or sys.macos) then folder_choices[2] = {"home", "Home"} end
local setting_choices = {
    hover_provider = api_choices(), auto_provider = api_choices(), llm_preset = feature.llm_choices(),
    menu_palette = palette_choices, subtitle_browser_palette = palette_choices, detail_palette = palette_choices, auto_subtitle = subtitle_choices,
    auto_source = {{"service", "Translation service", "service"}, {"subtitle", "A subtitle track", "subtitle track"}},
    target_lang = language_choices,
    -- (the names of the UIs are written as they are, in every language)
    slide_source = {{"auto", "Auto", "auto"}, {"uosc", "uosc", "uosc", raw = true}, {"osc", "mpv's own OSC", "mpv's OSC"},
        {"modernz", "ModernZ", "ModernZ", raw = true}, {"modernx", "ModernX", "ModernX", raw = true},
        {"modernx-zydezu", "ModernX (zydezu)", "ModernX (zydezu)", raw = true}, {"modern", "modern", "modern", raw = true},
        {"tethys", "tethys", "tethys", raw = true}, {"oscc", "oscc", "oscc", raw = true},
        {"progressbar", "progressbar", "progressbar", raw = true}, {"mfpbar", "mfpbar", "mfpbar", raw = true},
        {"margins", "What the UI reports", "reported"}, {"mouse", "Mouse movement", "mouse movement"}},
    hover_font = font_choices, translation_font = font_choices, probe_font = font_choices, detail_font = font_choices,
    menu_font = font_choices, subtitle_browser_font = font_choices,
    pronounce_source = {{"auto", "Auto (dictionary recording, else Google)", "auto"},
        {"google", "Google's voice", "Google"}, {"custom", "Custom link", "custom"}},
    browser = sys.browser_choices, -- (the installed browsers: built when the list is opened)
    -- (theme names are written as they are, in every language)
    menu_theme = {{"auto", "Auto (uosc if installed, otherwise mpv)", "auto"}, {"mpv", "mpv", "mpv", raw = true},
        {"classic", "classic", "classic", raw = true}, {"vibe", "vibe", "vibe", raw = true},
        {"uosc", "uosc", "uosc", raw = true}},
    menu_position = {{"top", "Top", "Top"}, {"center", "Center", "Center"}, {"bottom", "Bottom", "Bottom"}},
    detail_corner_style = {{"", "Same as the menu", "as the menu"},
        {"soft", "Soft", "Soft"}, {"round", "Round", "Round"}},
    menu_corner_style = {{"theme", "Theme's own", "theme's own"},
        {"soft", "Soft", "Soft"}, {"round", "Round", "Round"}},
    -- (the name of each language is always written in that language: they are not translated)
    ui_language = (function()
        local list = {}
        for _, entry in ipairs(feature.interface_languages) do list[#list + 1] = {entry[1], entry[2], entry[2], raw = true} end
        return list
    end)(),
    hover_display = {{"word", "Next to the word"}, {"line", "Centered"}},
    save_words_directory = {{"config", "mpv folder", "mpv folder"},
        {"custom", "Custom"}},
    debug_directory = {{"reports", "script-opts/esh_reports"},
        {"media", "Next to the playing file"}, {"custom", "Custom"}},
    custom_api_response = {
        {"auto", "Auto", "auto"},
        {"plain", "Plain text", "plain text"},
        {"field", "JSON field", "JSON field"}},
}
-- (the folders go first in the list of the words, whose default they are, and after the default in the reports)
for name, skip in pairs({save_words_directory = 0, debug_directory = 1}) do
    for offset, choice in ipairs(folder_choices) do table.insert(setting_choices[name], skip + offset, choice) end
end
-- "Source language" can also be left to the services: auto
setting_choices.source_lang = {{"auto", "Auto-detect", "auto"}}
for _, choice in ipairs(language_choices) do table.insert(setting_choices.source_lang, choice) end
-- (the lists of the websites, of any number)
setmetatable(setting_choices, {__index = function(_, name)
    if name:find("^browser_provider_%d+$") then return browser_choices() end
    if name:find("^word_click_provider_%d+$") then return click_choices() end
    if name:find("^word_select_provider_%d+$") then return select_choices() end
end})

---------------------------------------------------------------------------------------------
-- Keys as the menu shows them

local mouse_button_names = {MBTN_LEFT = "Left click", MBTN_RIGHT = "Right click", MBTN_MID = "Middle click",
    MBTN_BACK = "Back button", MBTN_FORWARD = "Forward button"}
local function key_short(key)
    local base, modifiers = key_base(key)
    if mouse_button_names[base] then return modifiers .. feature.tr(mouse_button_names[base]) end -- "Shift+Left click"
    local held, letter = key:match("^(.-)(%u)$") -- mpv names Shift+c "C", Ctrl+Shift+c "Ctrl+C"
    if letter and (held == "" or held:sub(-1) == "+") then return held .. "Shift+" .. letter:lower() end
    -- Cyrillic letters look just like Latin ones (с and c): say which one it is
    if key:match("^[\208-\211][\128-\191]$") then return key .. feature.tr(" (Cyrillic)") end
    return key
end
local function split_keys(value)
    local list = {}
    for key_raw in value:gmatch("[^|]+") do
        local key = trim(key_raw)
        if key ~= "" then list[#list + 1] = key end
    end
    return list
end
-- Keyboard actions and mouse actions (the Click-a-Word buttons) are checked against their own kind.
-- The action of the same kind that already uses `key` (other than `except`), if any.
local function key_owner(key, except)
    local mouse = except:find("^key_word_") ~= nil -- the mouse buttons of Click-a-Word and of Word selection
    for name in pairs(options) do
        if name ~= except and name:find("^key_") and (name:find("^key_word_") ~= nil) == mouse then
            for _, used in ipairs(split_keys(options[name])) do
                if used == key then return name end
            end
        end
    end
end

-- Applies a look setting temporarily while it is being chosen, and puts it back unless it is accepted.
-- `set(value)` previews (no value: the original), `restore()` runs when the screen is left,
-- `finish()` runs just before the choice is accepted, so that accepting sees a real change.
-- Layout settings are previewed on the menu itself: the dim strength is seen on the video behind it (the dim is
-- shown while it is chosen even if it is switched off), and a position is outlined where the menu would go
-- (the menu stays put, so that it does not move away from the pointer).
local layout_force = {menu_dim_opacity = {menu_dim = true}}
-- (the size, font and faded menus change the menu being shown at once; the position and the height are only outlined)
local layout_live = {menu_dim_opacity = true, menu_dim = true, menu_position = true, menu_size = true,
    menu_font_match = true, menu_width = true, menu_height = true, menu_font = true, menu_font_size = true,
    menu_slide_opacity = true}
-- (the Subtitle browser window, when open, follows a choice as the menu is redrawn)
for _, name in ipairs(browser_look_names) do layout_live[name] = true end
local function clear_outlines()
    ui.position_ghost, ui.height_ghost = nil, nil
end
local function preview_session(name)
    local kind, gate = preview_kind[name], preview_gate[name]
    local session = {original = options[name], done = false, kind = kind}
    local gate_original = gate and options[gate]
    local forced, forced_original = layout_force[name], {}
    for option in pairs(forced or {}) do forced_original[option] = options[option] end
    local function put_back_forced()
        for option, value in pairs(forced_original) do options[option] = value end
    end
    function session.set(value)
        if not kind and not layout_live[name] then return end
        if value == nil then value = session.original end
        if name == "menu_position" then
            ui.position_ghost = value
        elseif name == "menu_height" then
            ui.height_ghost = tonumber(value)
        else
            options[name] = value
            for option, forced_value in pairs(forced or {}) do options[option] = forced_value end
        end
        if gate then options[gate] = false end
        if kind then preview_refresh() end
        if layout_live[name] then ui.redraw() end
    end
    function session.restore()
        if session.done then return end
        clear_outlines()
        options[name] = session.original
        put_back_forced()
        if gate then options[gate] = gate_original end
        if kind then preview_refresh() end
    end
    function session.finish()
        clear_outlines()
        options[name] = session.original
        put_back_forced()
        if gate then options[gate] = gate_original end
        session.done = true
    end
    return session
end

---------------------------------------------------------------------------------------------
-- The settings menu

runtime.show_settings = function(mode)
    local window_w, window_h = mp.get_osd_size()
    if window_w <= 0 or window_h <= 0 then
        report("The settings menu needs the player window.")
        return
    end
    if ui.screen then ui.close() end
    local open_node, open_help, edit
    local tr, trf = feature.tr, feature.trf
    -- Choosing "Custom" for a website, the debug folder or the pronunciation (or "JSON field" for the Custom API answer) opens
    -- a box for its link, path or field name. That value is a setting of its own: kept, saved and reset
    -- with its menu, but not listed as a row. `when` is the choice that asks, `label` names it in the row.
    local hidden_static = {favorite_languages = true, debug_custom_directory = true, custom_api_field = true, pronounce_custom_url = true,
        save_words_custom_directory = true, llm_url = true}
    local custom_static = {
        debug_directory = {option = "debug_custom_directory", folder = true, label = "Custom"},
        custom_api_response = {option = "custom_api_field", field = true, when = "field", label = "JSON field"},
        pronounce_source = {option = "pronounce_custom_url", label = "Custom"},
        llm_preset = {option = "llm_url", label = "Custom"},
        save_words_directory = {option = "save_words_custom_directory", folder = true, label = "Custom"},
    }
    local function is_hidden(name)
        return hidden_static[name] or name:find("^browser_custom_url_%d+$") ~= nil
            or name:find("^word_click_custom_url_%d+$") ~= nil or name:find("^word_select_custom_url_%d+$") ~= nil
    end
    local function custom_for(name)
        local number = name:match("^browser_provider_(%d+)$")
        if number then return {option = "browser_custom_url_" .. number, label = "Custom"} end
        number = name:match("^word_click_provider_(%d+)$")
        if number then return {option = "word_click_custom_url_" .. number, label = "Custom"} end
        number = name:match("^word_select_provider_(%d+)$")
        if number then return {option = "word_select_custom_url_" .. number, label = "Custom"} end
        return custom_static[name]
    end
    -- The websites are a variable number of settings, so the menu tree names them with a marker:
    -- "@sites:browser" (the services: the rows of Search in browser) or "@keys:word_click" (their keys).
    -- `use` is "rows" (what is listed: the websites that exist), "scope" (what Save and Reset touch: also
    -- a website that was removed but is still in the saved file, so that its removal is saved) or "all".
    local function expand(item, use)
        local what, kind = item:match("^@(%a+):([%a_]+)$")
        local names, list = feature.site_names[kind], {}
        if not names then return list end
        for _, number in ipairs(feature.sites(kind, true)) do
            local provider = names.provider .. number
            local saved = settings_state.saved[provider]
            if use == "all" or options[provider] ~= "" or (use == "scope" and saved ~= nil and saved ~= "") then
                if what == "sites" then
                    list[#list + 1] = provider
                    if use ~= "rows" then
                        list[#list + 1] = names.link .. number
                        list[#list + 1] = names.key .. number
                    end
                else
                    list[#list + 1] = names.key .. number
                end
            end
        end
        return list
    end
    -- A setting that only exists on one system is left out of the menu on the others.
    local only_on = {curl_ssl_no_revoke = "windows", return_focus_other_monitor = "niri"}
    local function applicable(name) return not (only_on[name] and not sys[only_on[name]]) end
    -- Index the menu tree: every group's parent and row id, and the options that are in it.
    local parent_of, id_of, placed = {}, {}, {}
    local root = {title = "Translation settings", items = {}}
    for position, entry in ipairs(setting_tree) do root.items[position] = entry end
    local group_count = 0
    local function walk(node)
        for _, item in ipairs(node.items) do
            if type(item) == "table" then
                group_count = group_count + 1
                id_of[item], parent_of[item] = "group:" .. group_count, node
                walk(item)
            elseif item:sub(1, 1) == "@" then
                for _, name in ipairs(expand(item, "all")) do placed[name] = true end
            elseif options[item] ~= nil then
                placed[item] = true
            end
        end
    end
    walk(root)
    local extra = {}
    for name in pairs(options) do
        if not placed[name] then extra[#extra + 1] = name end
    end
    if #extra > 0 then
        table.sort(extra)
        local other = {title = "Other", hint = "settings not listed elsewhere", items = extra}
        root.items[#root.items + 1] = other
        group_count = group_count + 1
        id_of[other], parent_of[other] = "group:" .. group_count, root
        walk(other)
    end
    local function path_text(node)
        if node == root then return "" end
        local above = path_text(parent_of[node])
        return (above == "" and "" or above .. " › ") .. tr(node.title)
    end
    local function label(name) return feature.setting_label(name) end
    -- the text of a choice in a list ({value, text, short}); the names of the two languages are not translated
    local function ctext(choice, index)
        local english = choice[index] or choice[2]
        if choice.raw then return english end
        return feature.tr_choice(english)
    end
    local function secret(name) return name:match("_api_key$") ~= nil end
    local function is_key(name) return name:match("^key_") ~= nil end
    -- how a value is shown in the menu (on/off) ...
    local function text(value)
        if type(value) == "boolean" then return tr(value and "on" or "off") end
        return tostring(value)
    end
    -- ... and how it is written to the .conf file (mp.options reads yes/no only)
    local function stored(value)
        if type(value) == "boolean" then return value and "yes" or "no" end
        return tostring(value)
    end
    local function notify(message, bad)
        settings_state.notice = message and {text = message, bad = bad} or nil
    end
    local function take_notice()
        local notice = settings_state.notice
        settings_state.notice = nil
        if notice then return notice.text, notice.bad end
    end
    local function display(name)
        if secret(name) then return options[name] == "" and tr("(not set)") or tr("[hidden]") end
        -- (the look of the menu: empty means the theme's own)
        if options[name] == "" and (name:find("^menu_color_") or name == "menu_palette"
            or (feature.theme_ranges[name] and name:find("^menu_"))) then return tr("theme's own") end
        -- (the Subtitle browser's own look: empty means the menu's)
        if options[name] == "" and (name:find("^subtitle_browser_color_") or name:find("^detail_color_")
            or name == "subtitle_browser_palette" or name == "detail_palette" or name == "subtitle_browser_font"
            or name == "detail_corner_style" or (feature.theme_ranges[name] and name:find("^detail_"))) then
            return tr("as the menu")
        end
        if name:find("palette$") and options[name] == "ui" then
            ui.scheme_for("ui") -- (finds out which UI it is)
            return tr("match the UI") .. (feature.ui_name and " (" .. feature.ui_name .. ")" or "")
        end
        if name:find("palette$") and ui.scheme_by_id[options[name]] then return ui.scheme_by_id[options[name]].name end
        if name == "auto_subtitle" and options[name] ~= "auto" then
            for _, track in ipairs(feature.sub_tracks()) do
                if tostring(track.id) == options[name] then return track_label(track) end
            end
            return "#" .. options[name]
        end
        if is_key(name) then
            local shown = {}
            for position, key in ipairs(split_keys(options[name])) do shown[position] = key_short(key) end
            return #shown == 0 and tr("(not set)") or table.concat(shown, ", ")
        end
        if (name == "probe_font" or name == "subtitle_browser_python") and options[name] == "" then return tr("auto") end
        -- (auto: the theme it stands for is named too)
        if name == "menu_theme" and options[name] == "auto" then return tr("auto") .. " (" .. feature.menu_theme() .. ")" end
        if name == "menu_font" and options[name] == "" then return tr("mpv's own font") end
        if name == "llm_model" and options[name] == "" then
            local chosen = feature.llm_chosen_model()
            return tr("auto") .. (chosen and " (" .. chosen .. ")" or "")
        end
        if name == "browser" then
            local shown = sys.browser_name(options[name])
            local missing = shown:find(" %(not installed%)$") ~= nil
            return tr((shown:gsub(" %(not installed%)$", ""))) .. (missing and tr(" (not installed)") or "")
        end
        local companion = custom_for(name)
        if companion and options[name] == (companion.when or "custom") then
            local value = options[companion.option]:gsub("[%c]", " ")
            if value == "" then return tr(companion.label) .. " " .. tr("(not set)") end
            if #value <= 34 then return tr(companion.label) .. ": " .. value end
            -- (cut before the letter that byte 35 belongs to, so no UTF-8 letter is split)
            local cut = 35
            while cut > 1 and value:byte(cut) >= 128 and value:byte(cut) < 192 do cut = cut - 1 end
            return tr(companion.label) .. ": " .. value:sub(1, cut - 1) .. "..."
        end
        -- (a list built on demand, like the fonts, is not built just to draw a row)
        local choices = setting_choices[name]
        for _, choice in ipairs(type(choices) == "table" and choices or {}) do
            if choice[1] == options[name] then
                if choice[3] then return ctext(choice, 3) end
                return (feature.tr_choice(choice[2]):gsub("[:(].*$", ""):gsub("%s+$", ""))
            end
        end
        local value = text(options[name]):gsub("[%c]", " ")
        if value == "" then return tr("(not set)") end
        return #value > 60 and value:sub(1, 60) .. "..." or value
    end
    local function validate(name, value)
        if type(value) == "string" and value:find("[%z\r\n]") then
            return nil, tr("Values must fit on one line and cannot contain NUL characters.")
        end
        local normalized, err = validate_option(name, value)
        if normalized == nil then
            if secret(name) then return nil, tr("Invalid API key; use single-line text without control characters.") end
            return nil, tostring(err or "Invalid value for " .. name)
        end
        if type(normalized) == "string" and normalized:find("[%z\r\n]") then
            return nil, "The normalized value cannot be stored on one configuration line."
        end
        return normalized
    end
    -- Apply a value, then run `back` to redraw the list the option was chosen from. When the new
    -- language equals the other one, they swap (unless that is switched off in Advanced).
    local function accept(name, value, back)
        local normalized, err = validate(name, value)
        if normalized == nil then return nil, err end
        local changed = options[name] ~= normalized
        local swapped
        if changed then
            local other = name == "source_lang" and "target_lang" or (name == "target_lang" and "source_lang")
            if other and options.swap_same_language and options[other] == normalized then
                swapped = other
                options[other] = options[name]
                settings_state.dirty[other] = options[other] ~= settings_state.saved[other] or nil
            end
            options[name] = normalized
            settings_state.dirty[name] = normalized ~= settings_state.saved[name] or nil
            apply_settings()
            -- (an empty LLM model is chosen automatically: the provider's list is asked as soon as the provider and key are set)
            if name:find("^llm_") and trim(options.llm_model) == "" and feature.llm_ready() then
                feature.llm_choose_model(function(model, failure)
                    report(model and (tr("LLM model chosen automatically:") .. " " .. model) or tostring(failure))
                end)
            end
        end
        local message = tr(changed and "Applied:" or "Unchanged:") .. " " .. label(name) .. ": " .. display(name)
        if swapped then
            message = message .. "  ·  " .. tr("swapped:") .. " " .. label(swapped) .. ": " .. display(swapped)
        end
        local gate = preview_gate[name]
        if changed and gate and options[gate] then
            message = message .. "  ·  " .. trf("not used while “%s” is on", label(gate))
        end
        notify(message)
        if back then back() end
        return true
    end
    local function read_config(path)
        local content, err, missing = sys.read_file(path)
        if content == nil then
            if missing then return "", false end
            return nil, "Cannot read settings: " .. tostring(err)
        end
        return content, true
    end
    -- Writes the options in `list` (default: all) to the .conf file; other options are not touched.
    local function save(list)
        local scope = {}
        for _, name in ipairs(list) do scope[name] = true end
        local path, expand_error = mp.command_native({"expand-path", "~~/script-opts/esh.conf"})
        if not path or path == "" then return nil, "Cannot find the mpv config directory: " .. tostring(expand_error) end
        local original, existed = read_config(path)
        if original == nil then return nil, existed end
        local values = {}
        for _, name in ipairs(list) do
            local value, err = validate(name, options[name])
            if value == nil then return nil, name .. ": " .. err end
            values[name] = stored(value)
            settings_state.dirty[name] = options[name] ~= settings_state.saved[name] or nil
        end
        -- mp.options recognizes whole lines beginning with '#' as comments.
        -- Preserve untouched lines and their exact line endings, including duplicates.
        local chunks, found, position = {}, {}, 1
        local newline = original:find("\r\n", 1, true) and "\r\n" or "\n"
        while position <= #original do
            local finish = original:find("\n", position, true)
            local line = original:sub(position, finish and finish - 1 or #original)
            local ending = finish and "\n" or ""
            if line:sub(-1) == "\r" then line, ending = line:sub(1, -2), "\r" .. ending end
            local name = line:match("^([%w_]+)=")
            if name and scope[name] then
                found[name] = true
                if settings_state.dirty[name] then line = name .. "=" .. values[name] end
            end
            chunks[#chunks + 1] = line .. ending
            if not finish then break end
            position = finish + 1
        end
        local content = table.concat(chunks)
        for _, name in ipairs(list) do
            if not found[name] then
                if content ~= "" and content:sub(-1) ~= "\n" then content = content .. newline end
                content = content .. name .. "=" .. values[name] .. newline
            end
        end
        if content == original and existed then return true end
        local directory = utils.split_path(path)
        local made, make_error = sys.make_dir(directory)
        if not made then return nil, "Cannot create settings directory: " .. make_error end
        -- Linux: exclusive mode-0600 temporary file, on the same filesystem as the target.
        -- Windows: a name next to the target; the folder's normal permissions apply.
        local temporary, temp_error = sys.temporary_file(directory)
        if not temporary then return nil, "Cannot create private settings temporary file: " .. tostring(temp_error) end
        local function failed(message)
            if not sys.remove_file(temporary) then message = message .. " Temporary cleanup failed: " .. temporary end
            return nil, message
        end
        local written, write_error = sys.write_file(temporary, content)
        if not written then return failed("Cannot write settings: " .. tostring(write_error)) end
        local latest, still_exists = read_config(path)
        if latest == nil then return failed(still_exists) end
        if latest ~= original or still_exists ~= existed then
            return failed(tr("Settings changed on disk while saving. Nothing was overwritten; select Save again to merge your edits."))
        end
        local renamed, rename_error = sys.replace_file(temporary, path)
        if not renamed then return failed("Cannot replace settings atomically: " .. tostring(rename_error)) end
        return true
    end
    local function clipboard()
        local value, err = sys.read_clipboard()
        if value == nil then return nil, tr("Clipboard is unavailable:") .. " " .. tr(tostring(err)) end
        return value
    end

    -- Keys: a list of the keys an action has (each can be changed or removed), "Add a key", and
    -- capture screens where the key is pressed instead of typed.
    -- `direct`: ask for the key at once (a website was just added and has none yet).
    local function edit_keys(name, back, direct)
        local mouse = name:find("^key_word_") ~= nil
        local function reopen() if direct then back() else edit_keys(name, back) end end
        local function commit(list) return accept(name, table.concat(list, "|"), reopen) end
        local function capture(replace)
            local thing = mouse and "button" or "key"
            ui.capture({title = label(name) .. tr(" — " .. (replace and "change" or "add") .. " a " .. thing), mouse = mouse,
                cancel = reopen,
                done = function(key)
                    if key == "|" then return nil, tr("The | key can't be used: it separates keys in the settings file.") end
                    local list = split_keys(options[name])
                    for position, existing in ipairs(list) do
                        if existing == key and position ~= replace then
                            return nil, trf("%s is already set for this action.", key_short(key))
                        end
                    end
                    local owner = key_owner(key, name)
                    if owner then
                        return nil, trf("%s is already used by “%s”. Remove it there first.", key_short(key), label(owner))
                    end
                    if replace then list[replace] = key else list[#list + 1] = key end
                    return commit(list)
                end})
        end
        if direct then capture(nil); return end
        local list = split_keys(options[name])
        local entries = {{id = "back", text = tr("‹ Back"), sticky = true, run = back},
            {id = "add", text = tr(mouse and "+  Add a mouse button" or "+  Add a key"),
                run = function() capture(nil) end}}
        for position, key in ipairs(list) do
            entries[#entries + 1] = {id = "key:" .. position, text = key_short(key),
                run = function() capture(position) end,
                remove = function()
                    local rest = split_keys(options[name])
                    table.remove(rest, position)
                    commit(rest)
                end}
        end
        if #list > 0 then
            entries[#entries + 1] = {id = "off", text = tr("Reset all"), run = function() commit({}) end}
        end
        if options[name] ~= defaults[name] then
            local default_list = {}
            for position, key in ipairs(split_keys(defaults[name])) do default_list[position] = key_short(key) end
            entries[#entries + 1] = {id = "reset", text = tr("Reset to default:") .. "  " .. (#default_list > 0
                and table.concat(default_list, ", ") or tr("(not set)")), run = function() accept(name, defaults[name], reopen) end}
        end
        local message, bad = take_notice()
        ui.list({title = label(name) .. tr(mouse and " — mouse button" or " — keys"), entries = entries, escape = back, filter = false,
            first = #list > 0 and "key:1" or "add", notice = message, notice_bad = bad})
    end

    -- A number: the stepper. A look setting is previewed on the subtitles while it changes.
    local function edit_number(name, back)
        local spec = number_specs[name] or default_number_spec
        local session = preview_session(name)
        -- (the list behind is built from the option's value, so the preview is undone before it is built)
        local function cancel() session.restore(); back() end
        -- (an outline, or a size the window is not at: shown from the start, not only after the first step)
        if name == "menu_height" then session.set(options[name]) end
        ui.number({title = label(name), note = tr(spec.note), value = options[name], default = defaults[name], preview = session.kind,
            min = spec.min, max = spec.max, step = spec.step, big = spec.big, fine = spec.fine, decimals = spec.decimals,
            on_change = session.set, on_leave = session.restore,
            cancel = cancel,
            apply = function(value)
                session.finish()
                local accepted, err = accept(name, value, back)
                if not accepted then session.done = false; session.set(value) end
                return accepted, err
            end})
    end

    -- The look settings that are empty by default (the theme's own): the same stepper, started from what the
    -- theme draws; Default goes back to the theme's own (empty), anything else is a number.
    local function edit_theme_number(name, back)
        local spec = number_specs[name]
        local session = preview_session(name)
        local own = ui.own_value(name)
        local current = tonumber(options[name])
        local own_chosen = current == nil
        local function cancel() session.restore(); back() end
        ui.number({title = label(name), note = tr(spec.note), value = current or own, default = own,
            default_label = tr(name:find("^detail_") and "as the menu" or "theme's own"), preview = session.kind,
            min = spec.min, max = spec.max, step = spec.step, big = spec.big, fine = spec.fine, decimals = spec.decimals,
            on_change = function(value) own_chosen = false; session.set(string.format("%g", value)) end,
            on_default = function() own_chosen = true; session.set("") end,
            on_leave = session.restore, cancel = cancel,
            apply = function(value)
                session.finish()
                local accepted, err = accept(name, own_chosen and "" or string.format("%g", value), back)
                if not accepted then session.done = false; session.set(string.format("%g", value)) end
                return accepted, err
            end})
    end

    -- A color: the wheel, the brightness bar and some ready-made colors (ui.colour); empty is the theme's own (or, for
    -- a part with a look of its own, the menu's). The menu and the parts change as the color does.
    local function edit_colour(name, back)
        local session = preview_session(name)
        local function rgb_of(bgr) return bgr:sub(5, 6) .. bgr:sub(3, 4) .. bgr:sub(1, 2) end
        local own_hex = rgb_of(ui.own_colour(name) or "808080")
        local stored = tostring(options[name]):upper()
        local chosen = stored:match("^%x%x%x%x%x%x$")
        local function cancel() session.restore(); back() end
        ui.colour({title = label(name), start = chosen or own_hex, own = not chosen, own_hex = own_hex,
            own_label = tr(name:find("^menu_") and "theme's own" or "as the menu"), preview = session.kind,
            on_change = session.set, on_default = function() session.set("") end,
            on_leave = session.restore, cancel = cancel, paste = clipboard,
            copy = function(text, done)
                sys.write_clipboard(text, function(ok, err)
                    if ok then done(true) else done(nil, tr("Clipboard is unavailable:") .. " " .. tr(tostring(err))) end
                end)
            end,
            apply = function(value)
                session.finish()
                local accepted, err = accept(name, value, back)
                if not accepted then session.done = false; session.set(value) end
                return accepted, err
            end})
    end

    -- "Custom" was chosen for a website (or the debug folder): ask for its link (or path) right here. It is
    -- kept as a setting of that one website, so every website can have a different link. Nothing changes
    -- if the box is cancelled.
    local function edit_custom(name, companion, back)
        local option = companion.option
        local folder, field = companion.folder, companion.field
        ui.text({title = label(name) .. tr(folder and " — custom folder" or (field and " — JSON field" or " — custom link")),
            value = options[option],
            note = tr(folder and "The folder must exist: type it, or use Browse."
                or (field and "The name of the field that holds the translation, e.g. translation or data.translatedText. A dot goes one level in; lists count from 1: translations.1.text"
                or "Fill-ins: {text} {source} {target} {source_name} {target_name}.")),
            paste = clipboard,
            browse = folder and feature.browse_folder or nil,
            cancel = function() edit(name, back) end,
            submit = function(value)
                value = trim(value)
                if value == "" then
                    return nil, tr(folder and "Type a folder, or Cancel." or (field and "Type a field name, or Cancel." or "Type a link, or Cancel."))
                end
                if folder then
                    local directory = sys.expand_path(value)
                    local info = directory and utils.file_info(directory)
                    if not (info and info.is_dir) then return nil, tr("That folder does not exist.") end
                end
                local accepted, err = accept(option, value)
                if not accepted then return nil, err end
                return accept(name, companion.when or "custom", back)
            end})
    end

    -- The languages marked as favorite (one list for both languages): codes, as a set and in the order marked.
    local function favorites()
        local set, list = {}, {}
        for code in options.favorite_languages:lower():gmatch("[^,%s]+") do
            if not set[code] then set[code], list[#list + 1] = true, code end
        end
        return set, list
    end
    -- Marks or unmarks one, and saves that at once (it is not a change of how anything is translated).
    local function toggle_favorite(code)
        local set, list = favorites()
        if set[code] then
            for position = #list, 1, -1 do
                if list[position] == code then table.remove(list, position) end
            end
        else
            list[#list + 1] = code
        end
        options.favorite_languages = table.concat(list, ",")
        settings_state.dirty.favorite_languages = options.favorite_languages ~= settings_state.saved.favorite_languages or nil
        if not settings_state.dirty.favorite_languages then return end
        local saved, err = save({"favorite_languages"})
        if saved then
            settings_state.saved.favorite_languages = options.favorite_languages
            settings_state.dirty.favorite_languages = nil
        else
            notify(err, true)
        end
    end

    -- A fixed set of values: a list. A look setting is previewed on the subtitles as the highlight moves.
    -- The lists of the two languages stay open after a choice and have favorites; `keep`: how it was left.
    local function edit_choice(name, back, keep)
        local languages = name == "source_lang" or name == "target_lang"
        local choices = setting_choices[name]
        if type(choices) == "function" then choices = choices(name) end
        -- a value that is not on the list (set in the .conf file) is still shown, as the current one
        local listed = false
        for _, choice in ipairs(choices) do listed = listed or choice[1] == options[name] end
        if not listed and options[name] ~= "" then
            local extended = {{options[name], options[name]}}
            for _, choice in ipairs(choices) do extended[#extended + 1] = choice end
            choices = extended
        end
        -- Another menu language than English: the languages are sorted by their names in it (the automatic choice stays first)
        if languages and not feature.menu_is_english() then
            local sorted = {}
            for _, choice in ipairs(choices) do sorted[#sorted + 1] = choice end
            table.sort(sorted, function(a, b)
                if a[1] == "auto" then return b[1] ~= "auto" end
                if b[1] == "auto" then return false end
                return feature.bytes_less(feature.fold(tr(a[3] or a[2])), feature.fold(tr(b[3] or b[2])))
            end)
            choices = sorted
        end
        local session = preview_session(name)
        local function cancel() session.restore(); back() end
        local entries, current = {{id = "back", text = tr("‹ Back"), sticky = true, run = cancel}}, nil
        local marked = languages and favorites() or {}
        -- the favorites first, under a heading of their own; the whole list follows, with them in it too
        local rows, top_rows = {}, {}
        for _, choice in ipairs(choices) do
            if marked[choice[1]] then top_rows[#top_rows + 1] = {choice[1], choice[2], choice[3], raw = choice.raw, fav = true} end
        end
        if #top_rows > 0 then
            if choices[1][1] == "auto" then rows[1] = choices[1] end
            rows[#rows + 1] = {group = "Favorites", idle = true}
            for _, choice in ipairs(top_rows) do rows[#rows + 1] = choice end
            rows[#rows + 1] = {group = "All languages"}
            for _, choice in ipairs(choices) do
                if choice ~= rows[1] then rows[#rows + 1] = choice end
            end
        else
            rows = choices
        end
        for _, choice in ipairs(rows) do
            if choice.group then
                -- a heading (Translators, Dictionaries ...)
                entries[#entries + 1] = {id = "heading:" .. #entries, text = tr(choice.group), header = true}
            else
                local is_current = choice[1] == options[name]
                local companion = custom_for(name)
                local asks = companion and choice[1] == (companion.when or "custom")
                local entry = {id = (choice.fav and "favorite:" or "choice:") .. choice[1], value = choice[1],
                    idle = choice.fav, -- (a search shows each language once)
                    keywords = choice[2] .. " " .. choice[1],
                    text = ctext(choice, 2) .. (is_current and "  " .. tr("(current)") or ""),
                    run = function(filter)
                        if asks then edit_custom(name, companion, back); return end
                        session.finish()
                        local after = back
                        if languages and not settings_state.welcome then
                            local view = ui.screen and ui.screen.view()
                            after = function() edit_choice(name, back, {view = view, filter = filter}) end
                        end
                        local accepted, err = accept(name, choice[1], after)
                        if not accepted then
                            session.done = false
                            notify(err, true)
                            back()
                        end
                    end}
                if languages and choice[1] ~= "auto" then
                    entry.star = {on = marked[choice[1]] == true, toggle = function(filter)
                        local view = ui.screen and ui.screen.view()
                        toggle_favorite(choice[1])
                        -- unmarked in the block of favorites: its row there is gone, so the view stays at the top
                        if view and view.id == "favorite:" .. choice[1] then
                            local _, rest = favorites()
                            view = {id = rest[1] and "favorite:" .. rest[1] or "back", offset = #entries}
                        end
                        edit_choice(name, back, {view = view, filter = filter})
                    end}
                end
                entries[#entries + 1] = entry
                if is_current and not current then current = entry.id end
            end
        end
        local gate = preview_gate[name]
        local note = session.kind and gate and options[gate]
            and trf("“%s” is on: the preview ignores it", label(gate)) or nil
        local message, bad = take_notice()
        ui.list({title = label(name), entries = entries, escape = cancel, preview = session.kind,
            focus = keep and keep.view and keep.view.id or current, view = keep and keep.view, filter = keep and keep.filter,
            steady = name == "menu_theme", -- (each theme previewed has rows of its own size: they must not move under the pointer)
            on_focus = function(entry) session.set(entry.value) end, on_leave = session.restore,
            hint = note or (languages and tr("Type: search") .. "  ·  " .. tr("→ or ★: favorite")) or nil,
            notice = message, notice_bad = bad})
    end

    -- `direct`: open the box for typing at once (a service was just chosen and its key is missing).
    local function edit_secret(name, back, direct)
        local function type_value()
            ui.text({title = tr(direct and "Enter" or "Replace") .. " " .. label(name), masked = true, value = "",
                note = tr("Typed text is masked and is never shown again."),
                paste = clipboard, cancel = function() if direct then back() else edit(name, back) end end,
                submit = function(value) return accept(name, value, back) end})
        end
        if direct then type_value(); return end
        ui.list({title = label(name) .. tr(" (hidden)"), first = "type", escape = back, filter = false,
            entries = {
                {id = "type", text = tr("Type a new value"), run = type_value},
                {id = "paste", text = tr("Paste from clipboard"), run = function()
                    local value, err = clipboard()
                    if value ~= nil then
                        local accepted
                        accepted, err = accept(name, value, back)
                        if accepted then return end
                    end
                    notify(err, true)
                    back()
                end},
                {id = "clear", text = tr("Clear"), run = function()
                    local accepted, err = accept(name, "", back)
                    if not accepted then notify(err, true); back() end
                end},
                {id = "back", text = tr("‹ Back"), run = back}}})
    end

    local text_notes = {
        mymemory_email = "Optional: raises MyMemory's daily limit. Shared by hover and auto-translation.",
        custom_api_url = "Fill-ins: {text} {source} {target}.",
        detail_offline_file = "A text file of your own entries",
        llm_model = "The model's name, as the provider writes it. Empty: chosen automatically",
        llm_prompt = "Added to the translation instructions: tone, names, slang",
        llm_extra = 'JSON fields added to the request, e.g. {"reasoning_effort":"low"}',
        llm_url = "The address of an OpenAI-compatible chat completions API",
        menu_opacity = "10 to 100: how solid the panel is. Empty: the theme's own",
        menu_corner_radius = "0 to 40 (pixels at normal size). Empty: the theme's own",
        menu_border_width = "0 to 8; 0: no border. Empty: the theme's own",
        detail_opacity = "10 to 100: how solid the panel is. Empty: as the menu",
        detail_corner_radius = "0 to 40 (pixels at normal size). Empty: as the menu",
        detail_border_width = "0 to 8; 0: no border. Empty: as the menu",
        subtitle_browser_python = "The window runs on Python 3 with pywebview. Only needed when it is not found by itself: its name or full path, e.g. /usr/bin/python3. Empty: auto (python3; on Windows pythonw)",
    }
    for name in pairs(ui.swatches) do
        text_notes[name] = not name:find("^menu_") and "Six hex digits, e.g. FFB454. Empty: as in the menu"
            or "Six hex digits, e.g. FFB454. Empty: the theme's own"
    end
    local file_settings = {detail_offline_file = true, subtitle_browser_python = true}
    local function edit_text(name, back)
        ui.text({title = label(name), value = text(options[name]),
            note = tr(text_notes[name]),
            paste = clipboard, cancel = back, browse = file_settings[name] and feature.browse_file or nil,
            submit = function(value) return accept(name, value, back) end})
    end

    -- The service for hover translation or auto-translation: MyMemory first, with its optional email right
    -- under it (one setting, so hover and auto-translation always share it), then "Advanced ›" with the
    -- other services. Each of those is followed by its own settings: the very ones of Advanced › API keys and
    -- Advanced › Custom API, so a key can be entered where the service is chosen.
    local service_title = {mymemory = "MyMemory", google = "Google", yandex = "Yandex", deepl = "DeepL",
        llm = "LLM", custom = "Custom API"}
    local service_settings = {google = {"google_api_key"}, yandex = {"yandex_api_key"},
        deepl = {"deepl_api_key"}, llm = {"llm_preset", "llm_model", "llm_api_key"},
        custom = {"custom_api_url", "custom_api_key", "custom_api_response"}}
    local advanced_services = {"google", "yandex", "deepl", "llm", "custom"}
    local function edit_service(name, back, advanced)
        local function again() edit_service(name, back, advanced) end
        local function up() if advanced then edit_service(name, back) else back() end end
        local current = options[name]
        local entries, focus = {{id = "back", text = tr("‹ Back"), sticky = true, run = up}}, nil
        local function add_service(value, detail)
            local entry = {id = "service:" .. value, detail = detail,
                text = tr(service_title[value]) .. (current == value and "  " .. tr("(current)") or ""),
                run = function()
                    -- applied at once; a key or link that is still missing is asked for right here
                    accept(name, value, function()
                        -- what is still missing is asked for one after the other (Esc skips one)
                        local queue = {}
                        if value == "llm" then
                            for _, option in ipairs(service_settings.llm) do
                                -- (an empty model is chosen automatically, so it is not asked for)
                                if option ~= "llm_model" and trim(options[option]) == "" then queue[#queue + 1] = option end
                            end
                        else
                            local first = service_settings[value] and service_settings[value][1]
                            if first and trim(options[first]) == "" then queue[1] = first end
                        end
                        local function step(index)
                            local option = queue[index]
                            -- (a provider that runs on this computer needs no key)
                            if option == "llm_api_key" and not feature.llm_needs_key() then option = nil end
                            if not option then back(); return end
                            local function after() step(index + 1) end
                            if secret(option) then edit_secret(option, after, true) else edit(option, after) end
                        end
                        step(1)
                    end)
                end}
            entries[#entries + 1] = entry
            if current == value then focus = entry.id end
        end
        local function add_setting(option, detail)
            entries[#entries + 1] = {id = "option:" .. option, detail = detail, shown = display(option),
                text = "\194\160\194\160\194\160\194\160· " .. (settings_state.dirty[option] and "* " or "") .. label(option),
                run = function() edit(option, again) end}
        end
        if not advanced then
            add_service("mymemory")
            add_setting("mymemory_email")
            local entry = {id = "advanced", text = tr("Advanced  ›"),
                detail = current ~= "mymemory" and tr(service_title[current] or current) or nil}
            entry.run = function() edit_service(name, back, true) end
            entries[#entries + 1] = entry
            if current ~= "mymemory" then focus = entry.id end
        else
            for _, value in ipairs(advanced_services) do
                add_service(value)
                for _, option in ipairs(service_settings[value]) do add_setting(option) end
            end
        end
        local message, bad = take_notice()
        ui.list({title = label(name) .. (advanced and tr(" › Advanced") or ""), entries = entries, focus = focus,
            first = advanced and "service:google" or nil, escape = up, notice = message, notice_bad = bad})
    end

    -- `back` redraws the list the option was opened from, with the row still highlighted.
    -- The LLM model: a list of what the provider has (asked when the list opens), "Auto" and a way to type a name.
    local function edit_model(name, back)
        local ids, failure, opened, shown
        local function show()
            local mine = {alive = true}
            shown = mine
            local current = options[name]
            local entries = {{id = "back", text = tr("‹ Back"), sticky = true, run = back}}
            local chosen = feature.llm_chosen_model()
            entries[#entries + 1] = {id = "auto", detail = chosen, keywords = "auto",
                text = tr("Auto") .. (current == "" and "  " .. tr("(current)") or ""),
                run = function()
                    local accepted, err = accept(name, "", back)
                    if not accepted then notify(err, true); back() end
                end}
            entries[#entries + 1] = {id = "type", text = tr("Type a name…"), keywords = "type name",
                run = function() edit_text(name, back) end}
            local function add(id)
                local is_current = id == current
                entries[#entries + 1] = {id = "model:" .. id, keywords = id,
                    text = id .. (is_current and "  " .. tr("(current)") or ""),
                    run = function()
                        local accepted, err = accept(name, id, back)
                        if not accepted then notify(err, true); back() end
                    end}
                return is_current
            end
            local usable, other = {}, {}
            if ids then usable, other = feature.llm_sorted_models(ids) end
            local listed = false
            for _, id in ipairs(ids or {}) do listed = listed or id == current end
            local focus = current == "" and "auto" or "model:" .. current
            -- (a model that is not on the list, typed before or set in the .conf file, is still shown as the current one)
            if current ~= "" and not listed then add(current) end
            if ids then
                entries[#entries + 1] = {id = "heading:models", header = true, text = tr("Available models")}
                for _, id in ipairs(usable) do add(id) end
                if #other > 0 then
                    entries[#entries + 1] = {id = "heading:other", header = true, text = tr("Other models")}
                    for _, id in ipairs(other) do add(id) end
                end
            elseif not failure then
                entries[#entries + 1] = {id = "heading:loading", header = true, text = tr("Looking for the models…")}
            end
            local message, bad = take_notice()
            if failure and not message then message, bad = failure, true end
            ui.list({title = label(name), entries = entries, focus = focus, escape = back,
                on_leave = function() mine.alive = false end, notice = message, notice_bad = bad})
            opened = true
        end
        feature.llm_fetch_models(function(list, message)
            ids, failure = list, message
            if opened and shown and shown.alive then show() end
        end)
        show()
    end

    edit = function(name, back)
        if secret(name) then edit_secret(name, back)
        elseif name == "llm_model" then edit_model(name, back)
        elseif name == "hover_provider" or name == "auto_provider" then edit_service(name, back)
        elseif is_key(name) then edit_keys(name, back)
        elseif ui.swatches[name] then edit_colour(name, back)
        elseif setting_choices[name] then edit_choice(name, back)
        elseif type(options[name]) == "number" then edit_number(name, back)
        elseif feature.theme_ranges[name] then edit_theme_number(name, back)
        else edit_text(name, back) end
    end

    -- Every option in a category, including the groups below it.
    local function names_in(node, list, seen)
        list, seen = list or {}, seen or {}
        for _, item in ipairs(node.items) do
            if type(item) == "table" then
                names_in(item, list, seen)
            else
                for _, name in ipairs(item:sub(1, 1) == "@" and expand(item, "scope") or {item}) do
                    if options[name] ~= nil and not seen[name] and applicable(name) then
                        seen[name] = true
                        list[#list + 1] = name
                    end
                end
            end
        end
        return list
    end
    -- The service rows of Hover and Auto-translation lead to the email and the keys of their
    -- services (they are shown right there). So that "Save" in those menus keeps what was typed there,
    -- these count as part of the menu for saving and for the unsaved count. "Reset to defaults" leaves
    -- them out: it must not wipe API keys.
    local service_links = {"mymemory_email", "google_api_key", "yandex_api_key", "deepl_api_key",
        "custom_api_url", "custom_api_key", "custom_api_response", "custom_api_field",
        "llm_preset", "llm_model", "llm_api_key", "llm_url"}
    local function scope_in(node)
        local list, seen, linked = names_in(node), {}, false
        for _, name in ipairs(list) do
            seen[name] = true
            if name == "hover_provider" or name == "auto_provider" then linked = true end
        end
        if linked then
            for _, name in ipairs(service_links) do
                if not seen[name] then seen[name] = true; list[#list + 1] = name end
            end
        end
        return list
    end
    local function unsaved_in(node)
        local count = 0
        for _, name in ipairs(scope_in(node)) do
            if settings_state.dirty[name] then count = count + 1 end
        end
        return count
    end
    local function unsaved_total()
        local count = 0
        for _ in pairs(settings_state.dirty) do count = count + 1 end
        return count
    end
    -- Title: where we are and how many edits are unsaved (in that category, or in total).
    local function title_for(where, count)
        count = count or unsaved_total()
        return where .. (count > 0 and ("   [" .. count .. " " .. tr("unsaved") .. "]") or "")
    end
    local function plural(count, word) return count .. " " .. word .. (count == 1 and "" or "s") end

    -- Puts every option in `list` back to `source[name]` (the defaults, or the saved values) and
    -- applies it. Returns how many changed, and the keys that were left alone because another action
    -- already uses them (name -> owner). Nothing is written to disk.
    local function restore(list, source)
        local previous, kept = {}, {}
        for _, name in ipairs(list) do
            if options[name] ~= source[name] then
                previous[name] = options[name]
                options[name] = source[name]
            end
        end
        -- never end up with one key on two actions: such a key stays as it was
        local reverted = true
        while reverted do
            reverted = false
            for name, old in pairs(previous) do
                if is_key(name) then
                    for _, key in ipairs(split_keys(options[name])) do
                        local owner = key_owner(key, name)
                        if owner then
                            options[name], previous[name], kept[name] = old, nil, owner
                            reverted = true
                            break
                        end
                    end
                end
            end
        end
        local changed = 0
        for _ in pairs(previous) do changed = changed + 1 end
        for _, name in ipairs(list) do
            settings_state.dirty[name] = options[name] ~= settings_state.saved[name] or nil
        end
        if changed > 0 then apply_settings() end
        return changed, kept
    end
    -- What "Reset to defaults" puts back in a category: everything but the options of the welcome window. The two
    -- languages default to "not chosen" (that would only bring the welcome window back).
    -- The welcome window's options (the languages, Detailed mode, the menu theme and the menu language) are
    -- the person's own choices, not a look to undo: no reset touches them.
    local welcome_items = {"source_lang", "target_lang", "detail_mode", "menu_theme", "ui_language"}
    local keep_on_reset = {}
    for _, name in ipairs(welcome_items) do keep_on_reset[name] = true end
    keep_on_reset.favorite_languages = true
    local function resettable_in(node)
        local list = {}
        for _, name in ipairs(names_in(node)) do
            if not keep_on_reset[name] then list[#list + 1] = name end
        end
        return list
    end
    -- Resets the options of a category (`node`; the root = everything) and redraws it.
    local function reset(node, to_defaults, reopen, id)
        local changed, kept = restore(to_defaults and resettable_in(node) or scope_in(node),
            to_defaults and defaults or settings_state.saved)
        local skipped = {}
        for name, owner in pairs(kept) do
            skipped[#skipped + 1] = trf("%s (its key is used by “%s”)", label(name), label(owner))
        end
        table.sort(skipped)
        local message
        if changed > 0 then
            if not feature.menu_is_english() then
                message = trf(to_defaults and "Reset %d to the defaults." or "Undid %d unsaved.", changed)
            else
                message = (to_defaults and "Reset " or "Undid ") .. plural(changed, "setting")
                    .. (to_defaults and (changed == 1 and " to the default." or " to the defaults.") or "")
            end
        elseif #skipped > 0 then
            message = tr("Nothing was reset.")
        else
            message = tr(to_defaults and "Everything here is already at the defaults." or "There are no unsaved changes here.")
        end
        if #skipped > 0 then message = message .. tr("  Left as it was: ") .. table.concat(skipped, ", ") end
        notify(message, #skipped > 0)
        reopen(id)
    end
    local function reset_changes_row(node, reopen)
        local count = node == root and unsaved_total() or unsaved_in(node)
        if count == 0 then return nil end
        return {id = "reset_changes", text = tr(node == root and "Reset all unsaved changes" or "Reset unsaved changes"),
            run = function() reset(node, false, reopen, "reset_changes") end}
    end
    -- Only offered when something differs from the defaults, and nothing in the menu is unsaved.
    -- "default" (singular) where the menu has a single option, "defaults" otherwise.
    local function reset_defaults_row(node, reopen)
        -- Not offered while this menu has unsaved changes: Save (or Reset unsaved changes) comes first.
        if (node == root and unsaved_total() or unsaved_in(node)) > 0 then return nil end
        local differ, listed = 0, 0
        for _, name in ipairs(resettable_in(node)) do
            if options[name] ~= defaults[name] then differ = differ + 1 end
            if not is_hidden(name) then listed = listed + 1 end
        end
        if differ == 0 then return nil end
        local single = listed == 1
        return {id = "reset_defaults", text = tr(single and "Reset to default" or "Reset to defaults"),
            run = function() reset(node, true, reopen, "reset_defaults") end}
    end

    -- Left/Right on an option row: the previous or next value, without opening a list. Yes/no options
    -- flip, numbers step (Shift: bigger, Ctrl: finer), short lists of choices and the fonts go round. Not
    -- for text, keys and the languages: there Right opens the editor, like Enter.
    local function service_ready(value)
        if value == "mymemory" then return true end
        if value == "custom" then return trim(options.custom_api_url) ~= "" end
        if value == "llm" then return feature.llm_ready() end
        return trim(options[value .. "_api_key"]) ~= ""
    end
    local function cycle_values(name)
        if type(options[name]) == "boolean" then return {true, false} end
        local choices = setting_choices[name]
        local fonts = type(choices) == "function" -- (built when asked for; long, but they go round too)
        if fonts then choices = choices(name) end
        if type(choices) ~= "table" or (#choices > 14 and not fonts) then return nil end
        local values, companion = {}, custom_for(name)
        for _, choice in ipairs(choices) do
            local value = choice[1]
            if value ~= nil then
                local usable = true
                -- a choice that asks for a link, folder or field is reached with Enter until that is filled in
                if companion and value == (companion.when or "custom") and trim(options[companion.option]) == "" then
                    usable = false
                end
                -- a service that has no key yet would only give errors
                if (name == "hover_provider" or name == "auto_provider") and not service_ready(value) then usable = false end
                if usable or value == options[name] then values[#values + 1] = value end
            end
        end
        if #values < 2 then return nil end
        return values
    end
    local function cycle_option(name, direction, modifiers, again)
        if type(options[name]) == "number" then
            local spec = number_specs[name] or default_number_spec
            local step = spec.step
            if modifiers:find("Shift", 1, true) then step = spec.big elseif modifiers:find("Ctrl", 1, true) then step = spec.fine end
            local factor = 10 ^ spec.decimals
            local value = math.max(spec.min, math.min(spec.max, options[name] + direction * step))
            value = math.floor(value * factor + 0.5) / factor
            if value ~= options[name] then
                accept(name, value, again)
                if preview_kind[name] and not runtime.preview then preview_show(preview_kind[name], 4) end
            end
            return true
        end
        local values = cycle_values(name)
        if not values then return false end
        local index = 0
        for position, value in ipairs(values) do
            if value == options[name] then index = position end
        end
        -- (a value that is not on the list, such as a font typed into the .conf file: the first or the last)
        local target = index == 0 and (direction > 0 and 1 or #values) or (index - 1 + direction) % #values + 1
        accept(name, values[target], again)
        -- shown for a few seconds when the change is not on a screen that previews it
        if preview_kind[name] and not runtime.preview then preview_show(preview_kind[name], 4) end
        return true
    end

    -- One option row. On/off options flip on Enter; everything else opens its editor.
    -- `reopen(id, filter)` redraws the list this row belongs to (with the text typed so far).
    local function option_row(name, reopen, where)
        local id = "option:" .. name
        local gate = preview_gate[name]
        local function again_with(filter) return function() reopen(id, filter) end end
        -- where the words go, in full (the folder is chosen above)
        local words_at = name == "save_words_directory" and (feature.words_path() or tr("choose a custom folder first")) or nil
        return {id = id, detail = where or (gate and options[gate] and tr("not used") or nil) or words_at,
            swatch = ui.swatches[name],
            keywords = labels[name], -- (the English name is found by typing too)
            -- (the name on the left, its value on the right)
            text = (settings_state.dirty[name] and "* " or "") .. label(name), shown = display(name),
            opens = true,
            cycle = function(direction, modifiers, filter)
                return cycle_option(name, direction, modifiers, again_with(filter))
            end,
            run = function(filter)
                local again = again_with(filter)
                if type(options[name]) == "boolean" then
                    accept(name, not options[name], again)
                    -- shown for a few seconds when the toggle is not on a screen that previews it
                    if preview_kind[name] and not runtime.preview then preview_show(preview_kind[name], 4) end
                else
                    edit(name, again)
                end
            end}
    end

    -- Writes the options of `list` to the .conf file and marks them saved. Returns true, or nil and a message.
    local function commit(list)
        local saved, err = save(list)
        if not saved then return nil, err end
        for _, name in ipairs(list) do
            settings_state.saved[name] = options[name]
            settings_state.dirty[name] = nil
        end
        return true
    end
    -- At the top: saves every change. In a category: saves only the changes made in that category
    -- (and the groups below it).
    local function save_row(node, reopen)
        local scoped = node ~= root
        local list = scoped and scope_in(node) or names_in(root)
        local count = scoped and unsaved_in(node) or unsaved_total()
        return {id = "save", sticky = true,
            text = tr("Save") .. (count > 0 and ("  [" .. count .. " " .. tr("unsaved") .. "]") or ""),
            run = function()
                local saved, err = commit(list)
                if saved then
                    local others = unsaved_total()
                    notify(tr("Saved.")
                        .. (others > 0 and trf("  Still unsaved in other menus: %d.", others) or ""))
                else
                    notify(err, true)
                    report("Subtitle settings: " .. err)
                end
                reopen("save")
            end}
    end

    -- Websites. Removing one empties its three settings (a website with no service does not exist); they
    -- are saved empty, so the removal is kept. Adding one takes the first free number: its service is
    -- chosen from the list (Custom asks for the link), then the key or mouse button that uses it.
    local function remove_site(kind, number, reopen)
        local names = feature.site_names[kind]
        local provider = names.provider .. number
        local what = label(provider) .. " (" .. display(provider) .. ")"
        for _, prefix in pairs(names) do
            local name = prefix .. number
            options[name] = ""
            settings_state.dirty[name] = options[name] ~= settings_state.saved[name] or nil
        end
        apply_settings()
        notify(trf("Removed %s", what))
        reopen("add_site")
    end
    local function add_site(kind, reopen)
        local names = feature.site_names[kind]
        local number = 1
        while (options[names.provider .. number] or "") ~= "" do number = number + 1 end
        if number > 99 then
            notify(tr("There can be at most 99 websites."), true)
            reopen("add_site")
            return
        end
        feature.add_site_options(kind, number)
        for _, prefix in pairs(names) do
            local name = prefix .. number
            if settings_state.saved[name] == nil then settings_state.saved[name] = "" end
        end
        local provider, key = names.provider .. number, names.key .. number
        edit(provider, function()
            if options[provider] == "" then reopen("add_site"); return end -- the list was left without a choice
            edit_keys(key, function()
                if options[key] == "" then
                    notify(trf(kind ~= "browser" and "%s has no button yet: add one under Keybindings."
                        or "%s has no key yet: add one under Keybindings.", label(provider)))
                end
                reopen("add_site")
            end, true)
        end)
    end
    -- The row of a website: its service, with its key beside it; Del or × removes the website.
    local function website_row(item, name, reopen)
        local row = option_row(name, reopen)
        if item:find("^@sites") then
            local kind, number = item:match(":([%a_]+)$"), tonumber(name:match("(%d+)$"))
            local shown = display(feature.site_names[kind].key .. number)
            row.detail = shown == tr("(not set)") and tr("no key") or shown
            row.remove = function() remove_site(kind, number, reopen) end
        end
        return row
    end

    -- A category (or the top level) as a list: its groups and options, plus navigation rows. Typing filters
    -- it, and the filter reaches into the groups below: their options are listed with their category.
    -- `ghost`: build the screen of the node without showing it (the faded menus of Sliding menus), and return it
    open_node = function(node, focus, filter, ghost)
        settings_state.welcome = false
        local at_top = parent_of[node] == nil
        local function reopen(id, kept) open_node(node, id, kept) end
        local function up() open_node(parent_of[node], id_of[node]) end
        local entries, first = {}, nil
        local function add(row)
            if row then entries[#entries + 1] = row end
        end
        if not at_top then
            add({id = "back", text = tr("‹ Back"), sticky = true, run = up})
            if unsaved_in(node) > 0 then
                add(save_row(node, reopen))
                add(reset_changes_row(node, reopen))
            end
        end
        for _, item in ipairs(node.items) do
            local list = {}
            if type(item) == "table" then
                local count = unsaved_in(item)
                list[1] = {id = id_of[item], opens = true, node = item,
                    text = (count > 0 and "* " or "") .. tr(item.title) .. "  ›",
                    -- (found by typing, not drawn: in both languages)
                    keywords = item.title .. " " .. (item.hint or "") .. " " .. tr(item.hint or ""),
                    run = function() open_node(item) end}
            elseif item:sub(1, 1) == "@" then
                for _, name in ipairs(expand(item, "rows")) do list[#list + 1] = website_row(item, name, reopen) end
            elseif options[item] ~= nil and not is_hidden(item) and applicable(item) then
                list[1] = option_row(item, reopen)
            end
            for _, row in ipairs(list) do
                add(row)
                first = first or row.id
            end
        end
        if node.update then
            shared.need("update")
            for _, row in ipairs(feature.update.rows(reopen, function() return runtime.menu_open and feature.slide_node == node end)) do
                add(row)
                if not row.header then first = first or row.id end
            end
        end
        if node.sites then
            add({id = "add_site", text = tr("+  Add a website"),
                run = function() add_site(node.sites, reopen) end})
            first = first or "add_site"
        end
        -- the options of the groups below (shown only while something is typed)
        local here = path_text(node)
        local prefix = here == "" and "" or here .. " › "
        local found = {} -- (a setting listed in two places is shown once)
        local function collect(group)
            for _, item in ipairs(group.items) do
                if type(item) == "table" then
                    collect(item)
                elseif group ~= node then
                    for _, name in ipairs(item:sub(1, 1) == "@" and expand(item, "rows") or {item}) do
                        if options[name] ~= nil and not found[name] and not is_hidden(name) and applicable(name) then
                            found[name] = true
                            local where = path_text(group)
                            if where:sub(1, #prefix) == prefix then where = where:sub(#prefix + 1) end
                            local row = option_row(name, reopen, where)
                            row.deep = true
                            add(row)
                        end
                    end
                end
            end
        end
        if not ghost then collect(node) end
        if at_top then
            add({id = "help", text = tr("Help"), run = function() open_help() end})
            add(reset_changes_row(node, reopen))
            add(reset_defaults_row(node, reopen))
            add(save_row(node, reopen))
            add({id = "close", text = tr("Close"), run = function() ui.close() end})
        else
            add(reset_defaults_row(node, reopen))
        end
        -- (the title is the menu's own name: the way to it is in view beside it, or one ‹ Back away)
        local where = tr(node.title)
        local message, bad
        local slide, slide_from
        if not ghost then
            message, bad = take_notice()
            if options.menu_slide then
                local cache = {}
                slide = {
                    -- the menus this one was reached from, the nearest first
                    parents = function()
                        local list, child = {}, node
                        while parent_of[child] do
                            local parent = parent_of[child]
                            cache[parent] = cache[parent] or open_node(parent, id_of[child], nil, true)
                            list[#list + 1] = cache[parent]
                            child = parent
                        end
                        return list
                    end,
                    make = function(child)
                        cache[child] = cache[child] or open_node(child, nil, nil, true)
                        return cache[child]
                    end}
                local previous = feature.slide_node
                if previous and previous ~= node and ui.screen and ui.screen.kind == "list" then
                    slide_from = {dir = parent_of[previous] == node and -1 or (parent_of[node] == previous and 1 or 0),
                        old_w = ui.current_w}
                end
            end
            feature.slide_node = node
        end
        return ui.list({title = title_for(where, at_top and unsaved_total() or unsaved_in(node)), entries = entries,
            focus = focus, first = first, filter = filter, escape = not at_top and up or nil, preview = node.preview,
            notice = message, notice_bad = bad, build_only = ghost, slide = slide, slide_from = slide_from})
    end

    open_help = function()
        local lines = {
            tr("Enter or Right opens a row that ends in ›. Esc or ‹ Back goes up."),
            tr("Esc at the top closes the menu. Mouse: click, wheel, right-click = back."),
            tr("Type to search this list and all the menus below it."),
            tr("Left / Right change a value: on/off, short lists, fonts, numbers."),
            tr("Websites: Add a website, pick its service, press its key. Del or × removes."),
            tr("Numbers: arrows, wheel or typing; Shift bigger step, Ctrl finer, R default."),
            tr("Fonts, sizes and styles are previewed; Esc undoes, Enter keeps."),
            tr("Keys: Add a key, then press it. An action can have several keys."),
            tr("A * marks changes that are not saved yet."),
            tr("Save (main menu): all changes go to the .conf file, comments kept."),
            tr("Save (in a category): only that category's changes."),
            tr("Reset unsaved changes: back to the saved values."),
            tr("Reset to defaults: built-in values (when nothing there is unsaved). The welcome window's choices are kept."),
            tr("Neither reset writes to disk. API keys are typed masked."),
            tr("More: docs/Home.md"),
        }
        local function up() open_node(root, "help") end
        ui.list({title = tr("Help"), entries = ui.prose_entries(lines, "help"), escape = up, filter = false, prose = true,
            focus = "button:back", buttons = {{id = "back", text = tr("‹ Back"), primary = true, run = up}}})
    end

    -- The welcome window: shown when mpv starts while the languages are not chosen. It asks for the languages,
    -- the theme and the interface language right there (each row opens its list). Done saves them and shows
    -- how to open the menu again for everything else.
    local hello_node = {title = "Welcome", items = welcome_items}
    local function open_done()
        local key = feature.settings_key_text(key_short)
        local how
        if key ~= "" then
            how = trf("%s opens the settings menu again,", key) .. " " .. tr("for websites, hover, auto-translation, keys and more.")
        else
            how = tr("No key opens the settings menu. In input.conf, bind one to:") .. " " .. "script-binding esh/settings"
        end
        local entries = ui.prose_entries({tr("You can start watching: point at a word to see its translation.")}, "line")
        for _, entry in ipairs(ui.prose_entries({how}, "how")) do
            entry.dim = true
            entries[#entries + 1] = entry
        end
        ui.list({title = tr("All set!"), entries = entries, filter = false, focus = "button:ok", prose = true, centered = true,
            escape = function() ui.close() end,
            buttons = {{id = "more", text = tr("More settings"), run = function() open_node(root) end},
                {id = "ok", text = tr("OK"), primary = true, run = function() ui.close() end}}})
    end
    -- (the window is as wide as its hint: a short one, so that it fits and is not cut)
    local function open_hello(focus)
        settings_state.welcome = true -- (there a chosen language leads back to the window)
        local function reopen(id) open_hello(id) end
        local ready = options.source_lang ~= "" and options.target_lang ~= ""
        local entries = {}
        -- (only said while something is missing: that Done saves is clear from the button)
        if not ready then
            entries[1] = {id = "note", header = true, text = tr("Choose the language of the subtitles (source) and yours (target).")}
        end
        for _, name in ipairs(hello_node.items) do entries[#entries + 1] = option_row(name, reopen) end
        local function done()
            if not (options.source_lang ~= "" and options.target_lang ~= "") then
                notify(tr("Choose the source language and the target language first."), true)
                return reopen("option:" .. (options.source_lang == "" and "source_lang" or "target_lang"))
            end
            local saved, err = commit(scope_in(hello_node))
            if not saved then
                notify(err, true)
                report("Subtitle settings: " .. err)
                return reopen("button:done")
            end
            open_done()
        end
        local message, bad = take_notice()
        local key = feature.settings_key_text(key_short)
        -- Detailed mode shows what it looks like (the panel, or the one-line popup while it is off) while its row is chosen
        local mode_row = "option:detail_mode"
        focus = focus or "option:source_lang"
        ui.list({title = title_for(tr(hello_node.title), unsaved_in(hello_node)), entries = entries,
            focus = focus, filter = false, notice = message, notice_bad = bad,
            preview = focus == mode_row and "mode" or nil,
            on_focus = function(entry)
                if entry.id == mode_row then preview_show("mode") elseif runtime.preview then shared.preview_hide() end
            end,
            hint = key ~= "" and trf("%s opens the settings", key) or nil,
            buttons = {{id = "done", text = tr("Done"), primary = true, run = done}}})
    end

    for _, name in ipairs(names_in(root)) do
        settings_state.dirty[name] = options[name] ~= settings_state.saved[name] or nil
    end
    settings_state.welcome = false
    if mode == "hello" then open_hello() else open_node(root) end
end

