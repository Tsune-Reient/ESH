-- The GUI toolkit of the settings menu: themes, drawing, and the four kinds of screen (list, number,
-- key capture, text field). The panel of Detailed mode is drawn with it too.
-- Loaded by main.lua the first time the menu or the Detailed panel is shown.
local shared = ...
local runtime = shared.state
local mp, feature, options, escape, clear_hover = shared.mp, shared.feature, shared.options, shared.escape, shared.clear_hover
local preview_show, preview_hide, render, update_hover = shared.preview_show, shared.preview_hide, shared.render, shared.update_hover

---------------------------------------------------------------------------------------------
-- The settings GUI. It is drawn on one OSD overlay and takes all keyboard and mouse input while open
-- (an exclusive input section, so no key can reach the player: Space doesn't pause, q doesn't quit).
-- One screen is shown at a time: a list, a number stepper, a key capture or a text field. A screen
-- is {draw = function() -> ASS events, on_key = function(name, text), on_leave = function(), ...}.

local ui = {
    section = "esh_gui",
    overlay = mp.create_osd_overlay("ass-events"),
    hits = {}, -- clickable areas of the current drawing: {id, x0, y0, x1, y1, ...}
}
ui.overlay.z = 900
feature.ui = ui -- (the code of Detailed mode comes earlier in this file and reaches the menu's look through this)

-- The look of the menu (General > Menu theme). `theme` holds the look in use: ui.apply_look copies one of
-- ui.looks (the themes, in modules/themes.lua) into it every time the menu is drawn, so a change shows at once.
-- The panel of Detailed mode is drawn in the same look, by the same code (ui.panel_box), so the two always match.
local theme = {}
ui.theme = theme -- (the Detailed mode panel is drawn in this look too)
shared.need("themes") -- ui.looks: the themes (modules/themes.lua)

-- The color themes (General > Menu appearance > Colors > Color theme): ui.schemes and ui.scheme_by_id come from
-- modules/schemes.lua; they set colors only, over any menu theme.
shared.need("schemes")

-- The color theme with this id: one of ui.schemes, or "ui": the colors of the playback UI in use (modules/uicolors.lua;
-- nil when it sets none: the theme's own colors then stay).
function ui.scheme_for(id)
    if id == "ui" then
        local ok = pcall(shared.need, "uicolors")
        return ok and feature.ui_colors and feature.ui_colors() or nil
    end
    return ui.scheme_by_id[id or ""]
end

function ui.apply_look()
    if ui.look_entered then return end -- (a part is being drawn in a look of its own: ui.enter_look)
    local look = ui.looks[feature.menu_theme()] or ui.looks.mpv
    theme.outline, theme.outline_w, theme.outline_inline, theme.soft_corners = nil, nil, nil, nil
    theme.row_lines, theme.row_factor, theme.select_bar, theme.chevrons, theme.row_text, theme.row_gap = nil, nil, nil, nil, nil, nil
    theme.min_width, theme.pad_y, theme.pad_x, theme.line_colour, theme.unit = nil, nil, nil, nil, nil
    for key, value in pairs(look) do theme[key] = value end
    ui.customize()
    if feature.subtitle_browser_look then feature.subtitle_browser_look() end -- (the window follows, previews too)
end

-- Colors here are as ASS wants them (blue, green, red); the settings are written red, green, blue.
function ui.rgb(colour)
    return tonumber(colour:sub(5, 6), 16), tonumber(colour:sub(3, 4), 16), tonumber(colour:sub(1, 2), 16)
end
-- `amount` (0 to 1) of the way from one color to another
function ui.mix(from, to, amount)
    local r1, g1, b1 = ui.rgb(from)
    local r2, g2, b2 = ui.rgb(to)
    local function channel(a, b) return math.floor(a + (b - a) * amount + 0.5) end
    return string.format("%02X%02X%02X", channel(b1, b2), channel(g1, g2), channel(r1, r2))
end
-- How light a color looks, 0 (black) to 1 (white): the relative luminance of the web accessibility guidelines
function ui.lightness(colour)
    local function linear(value)
        value = value / 255
        return value <= 0.03928 and value / 12.92 or ((value + 0.055) / 1.055) ^ 2.4
    end
    local r, g, b = ui.rgb(colour)
    return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
end
-- a text color that can be read on this one: dark on a light color, light on a dark one
function ui.contrast(colour)
    return ui.lightness(colour) > 0.179 and feature.bgr("1B1F27") or feature.bgr("FFFFFF")
end

-- Lays colors (as ASS wants them; nil: leave as it is) over a look, and works out what follows from them: the box
-- a text is typed in, the text on a selection, a button's hover. The menu and the Subtitle browser both use it.
function ui.lay_colours(target, c)
    local panel, text, dim, accent, selection, button, good, bad = c.panel, c.text, c.dim, c.accent, c.selection,
        c.button, c.good, c.bad
    if panel then
        target.panel = panel
        -- (the box a text is typed in: a little darker than the panel, or lighter where it is nearly black)
        local black = ui.lightness(panel) < 0.004
        target.field = ui.mix(panel, black and "FFFFFF" or "000000", black and 0.13 or 0.25)
    end
    if text then target.text = text end
    if dim then target.dim = dim end
    if dim or panel then target.faint = ui.mix(target.dim, target.panel, 0.45) end
    if accent then
        target.accent, target.primary = accent, accent
        target.primary_hover, target.primary_text = ui.mix(accent, "FFFFFF", 0.18), ui.contrast(accent)
    end
    if selection then
        target.sel, target.sel_text = selection, ui.contrast(selection)
        target.sel_dim = ui.mix(target.sel_text, selection, 0.45)
    end
    if button then target.button, target.button_hover = button, ui.mix(button, "FFFFFF", 0.14) end
    if good then target.good = good end
    if bad then target.bad = bad end
end

-- The settings of the menu's look (General > Menu appearance) laid over the theme in `theme`. What follows
-- from a color the person chose (the text on a selection, a button's hover) follows it, so a few colors
-- are enough.
function ui.customize()
    -- a color chosen by itself wins; otherwise the color theme's, if one is chosen
    local scheme = ui.scheme_for(options.menu_palette)
    local function pick(name)
        local value = options["menu_color_" .. name]
        if value and value ~= "" then return feature.bgr(value) end
        if scheme and name ~= "border" and scheme[name] then return feature.bgr(scheme[name]) end
    end
    local panel, border, text, dim = pick("panel"), pick("border"), pick("text"), pick("dim")
    local accent, selection, button, good, bad = pick("accent"), pick("selection"), pick("button"), pick("good"), pick("bad")
    ui.lay_colours(theme, {panel = panel, text = text, dim = dim, accent = accent, selection = selection,
        button = button, good = good, bad = bad})

    local opacity = tonumber(options.menu_opacity)
    if opacity then theme.panel_alpha = math.floor((100 - opacity) * 255 / 100 + 0.5) end
    local radius = tonumber(options.menu_corner_radius)
    if radius then theme.radius = radius end
    if options.menu_corner_style == "soft" then theme.soft_corners = true
    elseif options.menu_corner_style == "round" then theme.soft_corners = nil end
    local width = tonumber(options.menu_border_width)
    if border or (width and width > 0) then
        if not theme.outline then -- (a theme without a border gets one, drawn as Vibe's is)
            theme.outline = border or ui.mix(theme.panel, theme.text, 0.3)
            theme.outline_w, theme.outline_inline = 1.5, true
        elseif border then
            theme.outline = border
        end
    end
    if width then
        if width <= 0 then theme.outline, theme.outline_w, theme.outline_inline = nil, nil, nil
        else theme.outline_w = width end
    end
    if scheme and scheme.border and not border and theme.outline then theme.outline = feature.bgr(scheme.border) end
    -- what a theme with lines between rows draws them with follows the panel and the text
    if theme.row_lines then -- (true: 6% of the way to the text color; or the part, a number)
        theme.line_colour = ui.mix(theme.panel, theme.text, type(theme.row_lines) == "number" and theme.row_lines or 0.06)
    end
end

-- The parts that can have a look of their own (their "Follow the menu theme" off): the names of their settings.
-- By default they are drawn in the look of the menu; with their own look, the color theme, colors (and font, size)
-- set for them are laid over the menu's look. The menu itself is the look in `theme`.
ui.scopes = {
    browser = {follow = "subtitle_browser_follow_theme", palette = "subtitle_browser_palette",
        color = "subtitle_browser_color_", font = "subtitle_browser_font", size = "subtitle_browser_font_size"},
    -- (`shape`: the corners, border and opacity of the part's own panel; empty settings are the menu's)
    detail = {follow = "detail_follow_theme", palette = "detail_palette", color = "detail_color_",
        shape = {style = "detail_corner_style", radius = "detail_corner_radius", width = "detail_border_width",
            opacity = "detail_opacity"}},
}
-- the colors of a look, by the name in their settings, and the field of the look they are
local color_roles = {panel = "panel", border = "outline", text = "text", dim = "dim", accent = "accent",
    selection = "sel", button = "button", bad = "bad"}
ui.color_names = {"panel", "border", "text", "dim", "accent", "selection", "button", "bad"}

-- The look of a part (ui.scopes): a copy of the menu's, with the part's own colors (and font) laid over it when it
-- has a look of its own. The menu's `theme` is untouched.
function ui.scope_look(name)
    local scope = ui.scopes[name]
    local look = {}
    for key, value in pairs(theme) do look[key] = value end
    look.font = options.menu_font
    if options[scope.follow] ~= false then return look end
    local scheme = ui.scheme_for(options[scope.palette])
    local function pick(color)
        local value = options[scope.color .. color]
        if value and value ~= "" then return feature.bgr(value) end
        if scheme and scheme[color] then return feature.bgr(scheme[color]) end
    end
    ui.lay_colours(look, {panel = pick("panel"), text = pick("text"), dim = pick("dim"), accent = pick("accent"),
        selection = pick("selection"), button = pick("button"), good = pick("good"), bad = pick("bad")})
    local border = pick("border") -- (a border it has: the theme's own, or this one)
    if border then
        if not look.outline then look.outline_w, look.outline_inline = 1.5, true end -- (a theme without a border gets one)
        look.outline = border
    end
    local shape = scope.shape
    if shape then
        local opacity = tonumber(options[shape.opacity])
        if opacity then look.panel_alpha = math.floor((100 - opacity) * 255 / 100 + 0.5) end
        local radius = tonumber(options[shape.radius])
        if radius then look.radius = radius end
        if options[shape.style] == "soft" then look.soft_corners = true
        elseif options[shape.style] == "round" then look.soft_corners = nil end
        local width = tonumber(options[shape.width])
        if width then
            if width <= 0 then
                look.outline, look.outline_w, look.outline_inline = nil, nil, nil
            else
                if not look.outline then -- (a theme without a border gets one, drawn as Vibe's is)
                    look.outline, look.outline_inline = ui.mix(look.panel, look.text, 0.3), true
                end
                look.outline_w = width
            end
        end
    end
    if look.row_lines then
        look.line_colour = ui.mix(look.panel, look.text, type(look.row_lines) == "number" and look.row_lines or 0.06)
    end
    local font = scope.font and options[scope.font]
    if font and font ~= "" then look.font = font end
    return look
end
function ui.browser_look() return ui.scope_look("browser") end

-- Draws with the look of a part (ui.scopes) until the returned function is called: the menu's `theme` is replaced
-- by it meanwhile (the panel of Detailed mode is drawn by the menu's own code). A part that follows the menu
-- changes nothing.
function ui.enter_look(name)
    if ui.look_entered or options[ui.scopes[name].follow] ~= false then return function() end end
    ui.look_entered = name
    local look, saved = ui.scope_look(name), {}
    for key, value in pairs(theme) do saved[key] = value end
    for key in pairs(saved) do theme[key] = nil end
    for key, value in pairs(look) do theme[key] = value end
    return function()
        for key in pairs(theme) do theme[key] = nil end
        for key, value in pairs(saved) do theme[key] = value end
        ui.look_entered = nil
    end
end

-- What the menu theme (and the color theme) draws by itself for a look setting, whatever is set for it now:
-- the number the stepper starts from when nothing is set. Opacity in %, radius in pixels, border width (0: none).
function ui.own_value(name)
    local saved = options[name]
    options[name] = ""
    ui.apply_look()
    local value
    -- (the settings of a part with a look of its own are empty: the menu's: its numbers are what the stepper starts from)
    local setting = name:find("^detail_") and "menu_" .. name:sub(8) or name
    if setting == "menu_opacity" then value = math.floor(100 - (theme.panel_alpha or 0) * 100 / 255 + 0.5)
    elseif setting == "menu_corner_radius" then value = theme.radius or 0
    elseif setting == "menu_border_width" then value = theme.outline and (theme.outline_w or 1) or 0 end
    options[name] = saved
    ui.apply_look()
    return value
end

-- The theme color a menu row shows as a swatch (the color settings): what is drawn is the color in use. A color of a
-- part with a look of its own is "<part>:<field of its look>".
ui.swatches = {menu_color_panel = "panel", menu_color_border = "outline", menu_color_text = "text",
    menu_color_dim = "dim", menu_color_accent = "accent", menu_color_selection = "sel", menu_color_button = "button",
    menu_color_good = "good", menu_color_bad = "bad"}
for part, scope in pairs(ui.scopes) do
    for _, color in ipairs(ui.color_names) do ui.swatches[scope.color .. color] = part .. ":" .. color_roles[color] end
end
ui.swatches.detail_color_good = "detail:good"
-- the color a swatch shows (as ASS wants it: blue, green, red)
function ui.swatch_colour(key)
    local part, field = key:match("^(%a+):(.+)$")
    if part then return ui.scope_look(part)[field] end
    return theme[key]
end
-- The color a setting shows when it is empty (the theme's own, or the menu's), whatever it is set to now.
function ui.own_colour(name)
    local saved = options[name]
    options[name] = ""
    ui.apply_look()
    local colour = ui.swatch_colour(ui.swatches[name])
    options[name] = saved
    ui.apply_look()
    -- (a theme without a border has none to show: the one it would get, drawn as Vibe's is, is the color then)
    if not colour then colour = ui.mix(theme.panel, theme.text, 0.3) end
    return colour
end

-- A chevron pointing right (the mark of a row that opens a menu, in themes that have it): its tip is at `x1`.
function ui.chevron(events, x1, y_mid, w, h, arm, colour)
    local x0 = x1 - w
    local y0, y1 = y_mid - h / 2, y_mid + h / 2
    events[#events + 1] = string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\1a&H%02X&\\p1}"
        .. "m %.1f %.1f l %.1f %.1f l %.1f %.1f l %.1f %.1f l %.1f %.1f l %.1f %.1f{\\p0}",
        colour, ui.alpha(0), x0, y0, x0 + arm, y0, x1, y_mid, x0 + arm, y1, x0, y1, x1 - arm, y_mid)
end

-- ASS alpha (00 solid, FF clear) of something drawn, with the fade of a menu shown behind the current one applied
function ui.alpha(alpha)
    alpha = alpha or 0
    local fade = ui.fade
    if fade and fade < 1 then alpha = math.floor(255 - (255 - alpha) * fade + 0.5) end
    return alpha
end
-- The size of the menu's text, as a factor (the rows and buttons that hold it follow)
-- What the Detailed panel follows when it matches the menu: the scale the menu rows are laid out with (the size,
-- the display's scale, fullscreen and the theme's own unit) and the text size of a menu row.
function ui.interface_scale() return ui.scale() * (theme.unit or 1) end
function ui.menu_text_size()
    local S, F = ui.interface_scale(), ui.F()
    if theme.row_text then return math.floor(math.floor(23 * S * F * (theme.row_factor or 1) + 0.5) * theme.row_text + 0.5) end
    return 18 * S * F
end
function ui.F() return math.max(0.5, math.min(2.5, (options.menu_font_size or 100) / 100)) end
-- The font of the menu as an ASS tag: nothing while mpv's own font is used
function ui.font_tag()
    local font = options.menu_font
    if font and font ~= "" then return "\\fn" .. font:gsub("[{}\\]", "") end
    return ""
end
ui.apply_look()

local function utf8_chars(str)
    local list = {}
    for char in str:gmatch("[%z\1-\127\194-\244][\128-\191]*") do list[#list + 1] = char end
    return list
end

-- Searching in the menu's lists. A text is folded first: lower case also for Cyrillic and ё counts as е. This
-- is done by hand on the bytes of the UTF-8 text: Lua's lower() and its %s, %p, %w classes follow the locale
-- of the system (on Windows, for one, a Cyrillic code page turns UTF-8 bytes into other letters), which made
-- "англ" never match "Английский".
-- The letters the folding above does not cover, as their code points (two bytes each): the accents of the Latin
-- languages are dropped (Čeština = cestina, Türkçe = turkce, Español = espanol), Greek is lower-cased without its
-- accents (Ελληνικά = ελληνικα), and the letters of the Cyrillic languages beyond Russian's (Қазақша) are
-- lower-cased. A text typed in a list is folded the same way, so a plain keyboard finds a name with accents.
do
    local table_of = {}
    local function utf8_of(code) return string.char(192 + math.floor(code / 64), 128 + code % 64) end
    -- Latin-1 (lower case here: the capitals were lowered above)
    for code, base in pairs({[0xDF] = "ss", [0xE6] = "ae", [0xF0] = "d", [0xFE] = "th", [0xF8] = "o", [0xE7] = "c",
            [0xF1] = "n", [0xFD] = "y", [0xFF] = "y"}) do table_of[code] = base end
    for code = 0xE0, 0xE5 do table_of[code] = "a" end
    for code = 0xE8, 0xEB do table_of[code] = "e" end
    for code = 0xEC, 0xEF do table_of[code] = "i" end
    for code = 0xF2, 0xF6 do table_of[code] = "o" end
    for code = 0xF9, 0xFC do table_of[code] = "u" end
    -- Latin Extended-A, U+0100 to U+017F, both cases ("?": left as it is)
    local latin_a = "aaaaaaccccccccdd" .. "ddeeeeeeeeeegggg" .. "gggghhhhiiiiiiii" .. "ii??jjkkklllllll"
        .. "lllnnnnnnnnnoooo" .. "oo??rrrrrrssssss" .. "sstttttt" .. "uuuuuuuu" .. "uuuuwwyyyzzzzzzs"
    for index = 1, #latin_a do
        local base = latin_a:sub(index, index)
        if base ~= "?" then table_of[0xFF + index] = base end
    end
    table_of[0x218], table_of[0x219], table_of[0x21A], table_of[0x21B] = "s", "s", "t", "t" -- Romanian Ș ș Ț ț
    -- Greek: capitals to small letters, accents dropped, the final sigma as a sigma
    for code = 0x391, 0x3A9 do
        if code ~= 0x3A2 then table_of[code] = utf8_of(code + 32) end
    end
    for code, base in pairs({[0x386] = 0x3B1, [0x388] = 0x3B5, [0x389] = 0x3B7, [0x38A] = 0x3B9, [0x38C] = 0x3BF,
            [0x38E] = 0x3C5, [0x38F] = 0x3C9, [0x3AA] = 0x3B9, [0x3AB] = 0x3C5, [0x3AC] = 0x3B1, [0x3AD] = 0x3B5,
            [0x3AE] = 0x3B7, [0x3AF] = 0x3B9, [0x3CA] = 0x3B9, [0x3CB] = 0x3C5, [0x3CC] = 0x3BF, [0x3CD] = 0x3C5,
            [0x3CE] = 0x3C9, [0x390] = 0x3B9, [0x3B0] = 0x3C5, [0x3C2] = 0x3C3}) do table_of[code] = utf8_of(base) end
    -- Cyrillic beyond Russian's (Kazakh, Belarusian, Ukrainian...): the capitals are the even code points
    for code = 0x460, 0x481 do if code % 2 == 0 then table_of[code] = utf8_of(code + 1) end end
    for code = 0x48A, 0x4BF do if code % 2 == 0 then table_of[code] = utf8_of(code + 1) end end
    for code = 0x4D0, 0x4FF do if code % 2 == 0 then table_of[code] = utf8_of(code + 1) end end
    for code = 0x4C1, 0x4CD do if code % 2 == 1 then table_of[code] = utf8_of(code + 1) end end
    table_of[0x4C0] = utf8_of(0x4CF)
    function feature.fold_extra(char)
        return table_of[(char:byte(1) - 192) * 64 + char:byte(2) - 128] or char
    end
end

function feature.fold(text)
    text = text:gsub("[A-Z]", function(letter) return string.char(letter:byte() + 32) end)
    text = text:gsub("\195([\128-\158])", function(byte)      -- Latin-1 letters: À-Þ -> à-þ (not ×)
        local value = byte:byte()
        if value ~= 0x97 then return "\195" .. string.char(value + 0x20) end
    end)
    text = text:gsub("\208([\128-\191])", function(byte)      -- Cyrillic
        local value = byte:byte()
        if value == 0x81 then return "\209\145" end                                              -- Ё
        if value >= 0x90 and value <= 0x9F then return "\208" .. string.char(value + 0x20) end -- А-П
        if value >= 0xA0 and value <= 0xAF then return "\209" .. string.char(value - 0x20) end -- Р-Я
        if value >= 0x80 and value <= 0x8F then return "\209" .. string.char(value + 0x10) end -- Ѐ-Џ
    end)
    text = text:gsub("[\195-\211][\128-\191]", feature.fold_extra) -- the other letters (below)
    return (text:gsub("\209\145", "\208\181")) -- ё -> е
end

-- (a line for the log, to see what this Lua makes of Cyrillic: mpv --msg-level=esh=v)
do
    local sample = feature.fold("Английский")
    mp.msg.verbose(string.format("search self-test: fold(Английский) = %s, a prefix match scores %d, %s, locale %s",
        sample, (sample:find(feature.fold("англ"), 1, true)) and 2 or 0,
        _VERSION .. (jit and (" " .. jit.version) or ""), tostring(os.setlocale())))
end

-- The words of a folded text: separated by spaces only (so, again, not by the locale's idea of a space)
function feature.words(text)
    return text:gmatch("[^ \t\r\n]+")
end

-- How well a folded token fits a folded text: 3 = a word starts with it, 2 = it is inside a word, 1 = its letters
-- come in that order inside one word, starting with the word's first letter (a token of three letters or more:
-- "агл" finds "Английский"), 0 = not found.
function feature.match_score(text, token, pattern)
    local at = text:find(token, 1, true)
    if at then
        while at do
            local before = at > 1 and text:byte(at - 1) or nil
            -- a word starts after a space or an ASCII punctuation mark
            if not before or before < 48 or (before > 57 and before < 65) or (before > 90 and before < 97)
                or (before > 122 and before < 128) then return 3 end
            at = text:find(token, at + 1, true)
        end
        return 2
    end
    if pattern then
        for word in feature.words(text) do
            if word:find(pattern) then return 1 end
        end
    end
    return 0
end
function feature.fuzzy_pattern(chars)
    if #chars < 3 then return nil end
    local parts = {}
    for index, char in ipairs(chars) do parts[index] = (char:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end
    return "^" .. table.concat(parts, ".-")
end
-- Byte by byte, whatever the locale says about the order of letters (a language list in Russian is sorted by this)
function feature.bytes_less(a, b)
    for index = 1, math.min(#a, #b) do
        local x, y = a:byte(index), b:byte(index)
        if x ~= y then return x < y end
    end
    return #a < #b
end

local function ass_rect(x0, y0, x1, y1, colour, alpha)
    return string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\1a&H%02X&\\p1}m %.1f %.1f l %.1f %.1f l %.1f %.1f l %.1f %.1f{\\p0}",
        colour, ui.alpha(alpha), x0, y0, x1, y0, x1, y1, x0, y1)
end
local function ass_poly(points, colour)
    local path = {}
    for index = 1, #points, 2 do
        path[#path + 1] = string.format("%s %.1f %.1f", index == 1 and "m" or "l", points[index], points[index + 1])
    end
    return string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\p1}%s{\\p0}", colour, table.concat(path, " "))
end
-- A box with rounded corners (radius in pixels).
-- `border` (a colour) and `bord` (its width) draw the shape with an outline, as the Detailed panel does.
-- (`round`: the corners are true quarter circles whatever the look is, so a shape whose radius is half its side is a
-- real circle: the color wheel's shade and its marker)
function ui.rrect(x0, y0, x1, y1, radius, colour, alpha, border, bord, round)
    if radius < 0.5 and not border then return ass_rect(x0, y0, x1, y1, colour, alpha) end
    local r = math.min(radius, (x1 - x0) / 2, (y1 - y0) / 2)
    -- the control points of a corner: a quarter circle's (0.5523 of the radius), or, in a look with soft_corners,
    -- the corner itself (1), which makes the curve tighter
    local k = r * ((theme.soft_corners and not round) and 1 or 0.5523)
    local function pt(x, y) return string.format("%.1f %.1f", x, y) end
    local path = table.concat({
        "m " .. pt(x0 + r, y0), "l " .. pt(x1 - r, y0),
        "b " .. pt(x1 - r + k, y0) .. " " .. pt(x1, y0 + r - k) .. " " .. pt(x1, y0 + r),
        "l " .. pt(x1, y1 - r),
        "b " .. pt(x1, y1 - r + k) .. " " .. pt(x1 - r + k, y1) .. " " .. pt(x1 - r, y1),
        "l " .. pt(x0 + r, y1),
        "b " .. pt(x0 + r - k, y1) .. " " .. pt(x0, y1 - r + k) .. " " .. pt(x0, y1 - r),
        "l " .. pt(x0, y0 + r),
        "b " .. pt(x0, y0 + r - k) .. " " .. pt(x0 + r - k, y0) .. " " .. pt(x0 + r, y0)}, " ")
    local edge = border and string.format("\\bord%.1f\\3c&H%s&\\3a&H%02X&", bord, border, ui.alpha(0)) or "\\bord0"
    return string.format("{\\an7\\pos(0,0)%s\\shad0\\1c&H%s&\\1a&H%02X&\\p1}%s{\\p0}", edge, colour, ui.alpha(alpha), path)
end
-- One line, never wrapped; `body` is ASS text (already escaped). `opts.clip` = {x0, y0, x1, y1} cuts
-- what doesn't fit; `opts.an` is the alignment (7: x, y is the top left corner).
local function ass_line(x, y, size, colour, body, opts)
    opts = opts or {}
    local clip = opts.clip and string.format("\\clip(%.0f,%.0f,%.0f,%.0f)", opts.clip[1], opts.clip[2], opts.clip[3],
        opts.clip[4]) or ""
    local an = opts.an or 7
    return string.format("{\\an%d\\pos(%.1f,%.1f)\\fs%.1f%s\\b%d\\bord0\\shad0\\q2\\1c&H%s&\\1a&H%02X&%s}%s",
        an, x, y + ui.font_shift(an, size), size * ui.font_factor(), ui.font_tag(), opts.bold and 1 or 0, colour, ui.alpha(0),
        clip, body)
end
local function ass_text(x, y, size, colour, text, opts)
    return ass_line(x, y, size, colour, escape(text), opts)
end

-- How wide a text is drawn, estimated from its letters. Only a fallback: the panels are measured by libass
-- itself (ui.measure below) whenever mpv can do that.
function ui.text_w(str, size)
    local total = 0
    for _, char in ipairs(utf8_chars(str)) do
        local length, first = #char, char:byte()
        if length == 1 then
            if char:find("[%s%.,;:'|!ijlI]") then total = total + 0.32
            elseif char:find("[mwMW]") then total = total + 0.9
            elseif char:find("%u") then total = total + 0.68
            else total = total + 0.58 end
        elseif length == 2 then total = total + 0.62
        elseif length == 3 then total = total + ((first >= 0xE3 and first <= 0xED) and 1.0 or 0.72)
        else total = total + 1.0 end
    end
    return total * size * 0.86
end
-- A text broken into lines of at most `max_w`, and at most `max_lines` of them.
function ui.wrap_text(str, size, max_w, max_lines)
    local lines, line = {}, ""
    for word in str:gmatch("%S+") do
        local attempt = line == "" and word or line .. " " .. word
        if line ~= "" and ui.text_w(attempt, size) > max_w then lines[#lines + 1] = line; line = word else line = attempt end
    end
    if line ~= "" then lines[#lines + 1] = line end
    local kept = {}
    for index = 1, math.min(#lines, max_lines or #lines) do kept[index] = lines[index] end
    return kept
end

local function format_number(value, decimals)
    local text = string.format("%." .. decimals .. "f", value)
    if text:find(".", 1, true) then text = text:gsub("0+$", ""):gsub("%.$", "") end
    return text
end

local mouse_events = {MBTN_LEFT = true, MBTN_LEFT_DBL = true, MBTN_RIGHT = true, MBTN_MID = true,
    MBTN_BACK = true, MBTN_FORWARD = true, WHEEL_UP = true, WHEEL_DOWN = true, WHEEL_LEFT = true, WHEEL_RIGHT = true}
local repeating = {UP = true, DOWN = true, LEFT = true, RIGHT = true, PGUP = true, PGDWN = true, BS = true,
    DEL = true, WHEEL_UP = true, WHEEL_DOWN = true}
-- "Shift+LEFT" -> "LEFT", "Shift+"
local function key_base(name)
    local base = name:match("[^+]+$") or name
    return base, name:sub(1, #name - #base)
end

-- The size of the interface: the display's scale (display-hidpi-scale: 1.5 on a display set to 150%) times
-- Menu appearance > Size and font > Size (the size in a fullscreen window; 100 is the size uosc has in fullscreen,
-- 1.3 of the size the layout was drawn at, its scale_fullscreen) times the share of the screen's height that the window has: a window as tall as the screen (fullscreen) gets the whole size,
-- a shorter one a proportionally smaller menu, down to half of it, with nothing to switch and the setting unchanged.
-- 1 is the size the layout was drawn at (a 720p window).
local FULLSCREEN_SCALE = 1.3 -- (uosc's scale_fullscreen: what a Size of 100 is, in fullscreen)
local function height_share()
    if mp.get_property_native("fullscreen") then return 1 end
    local _, height = mp.get_osd_size()
    if not height or height <= 0 then return 1 end
    local hidpi = mp.get_property_native("display-hidpi-scale")
    if type(hidpi) ~= "number" or hidpi <= 0 then hidpi = 1 end
    -- (the screen's height in pixels, where mpv knows it, else a Full HD screen at the display's scale)
    local screen = mp.get_property_number("display-height")
    if not screen or screen < 200 then screen = 1080 * hidpi end
    return math.max(0.5, math.min(1, height / screen))
end
function ui.scale()
    local hidpi = mp.get_property_native("display-hidpi-scale")
    if type(hidpi) ~= "number" or hidpi <= 0 then hidpi = 1 end
    return hidpi * FULLSCREEN_SCALE * (options.menu_size or 100) / 100 * height_share()
end
-- (the Detailed panel follows the display and the window like the menu, but without the menu's own text size)
ui.display_scale = ui.scale
local function window()
    local width, height = mp.get_osd_size()
    return width, height, ui.scale() * (theme.unit or 1)
end
-- (the size of the interface changes with these, not only with the size of the window)
for _, property in ipairs({"fullscreen", "window-maximized", "display-hidpi-scale"}) do
    mp.observe_property(property, "native", function() if ui.screen then ui.redraw() end end)
end

-- ASS text with its own size (and weight), for measuring.
function ui.body(size, text, bold)
    return string.format("{\\fs%.1f%s\\b%d}", size * ui.font_factor(), ui.font_tag(), bold and 1 or 0) .. escape(text)
end
-- The width of the widest of some texts (ui.body strings), measured by libass as mpv's own menus do, so that a
-- panel is exactly as wide as its widest row. nil when mpv cannot measure; ui.text_w() estimates then.
local function get_ruler()
    if not ui.ruler then
        ui.ruler = mp.create_osd_overlay("ass-events")
        ui.ruler.hidden, ui.ruler.compute_bounds = true, true
    end
    return ui.ruler
end
-- libass sizes a font by its whole line box (the OS/2 win ascent + descent), not by its em: the same \fs gives bigger
-- letters in a font with a tight line box (Arial, mpv's sans-serif on Windows) than in one with a tall box (Noto Sans,
-- sans-serif on Linux), while the rows and panels, which are laid out from the nominal size, stay the same. The
-- menu's text was about 30 % bigger inside identical rows on Windows. So the text is drawn at the size that gives it the
-- width it has in Noto Sans: the factor is measured with libass on a line of text in the font in use and compared with
-- the same line in Noto Sans (7.166 of \fs wide). A font like Noto Sans gets 1, so nothing changes there.
-- "Match font sizes" (menu_font_match) turns it off.
local WIDTH_REF = 7.166 -- "Detailed mode settings" in Noto Sans, as a share of \fs
local WIDTH_TEXT = "Detailed mode settings"
local font_cache, font_count = {}, 0
local function measure_box(name, size, an, x, y, text)
    local ruler = get_ruler()
    local width, height = window()
    ruler.res_x, ruler.res_y = width, height
    ruler.data = string.format("{\\an%d\\pos(%.0f,%.0f)\\fs%.0f\\bord0\\shad0\\q2%s}%s", an, x, y, size,
        name ~= "" and "\\fn" .. name or "", text)
    local ok, box = pcall(ruler.update, ruler)
    if ok and type(box) == "table" and box.x0 and box.x1 and box.y0 and box.y1 then return box end
end
-- The factor of a font, and where its capitals sit in a line (as a share of the size, from the anchor of the line to the
-- middle of a capital, for the top (7, 8, 9), middle (4, 5, 6) and bottom (1, 2, 3) anchors): drawing a font smaller
-- would move its text up in a row that was laid out for the full size, so ui.font_shift() puts the middle back.
local function font_entry(name)
    if options.menu_font_match == false then return nil end
    name = (name or options.menu_font or ""):gsub("[{}\\]", "")
    local key = name .. "|" .. tostring(mp.get_property("osd-font"))
    local known = font_cache[key]
    if known then return known end
    local width, height = window()
    if not (width and width > 0 and height and height > 0) then return nil end
    -- the width of the line (it must fit in the window, and is about 10 times the size in the widest fonts)
    local text_size = math.max(20, math.min(100, width / 12))
    local line = measure_box(name, text_size, 7, 0, 0, WIDTH_TEXT)
    local line_width = line and (line.x1 - line.x0) or 0
    if line_width < text_size * 3 or line_width > text_size * 14 then return nil end -- (not measured: draw as before)
    local size = math.max(60, math.min(300, height * 0.4))
    local top = measure_box(name, size, 7, 0, 0, "H")
    if not top then return nil end
    local cap = top.y1 - top.y0
    if cap < size * 0.2 or cap > size * 1.2 then return nil end
    local entry = {factor = math.max(0.5, math.min(1.5, WIDTH_REF / (line_width / text_size))),
        top = (top.y0 + top.y1) / 2 / size, middle = 0, bottom = 0}
    if math.abs(entry.factor - 1) < 0.04 then entry.factor = 1 end -- (the same font within the measuring error)
    local mid = measure_box(name, size, 5, 0, height / 2, "H")
    if mid then entry.middle = ((mid.y0 + mid.y1) / 2 - height / 2) / size end
    local low = measure_box(name, size, 1, 0, height - 10, "H")
    if low then entry.bottom = ((low.y0 + low.y1) / 2 - (height - 10)) / size end
    if font_count > 50 then font_cache, font_count = {}, 0 end
    font_cache[key], font_count = entry, font_count + 1
    return entry
end
function ui.font_factor(name)
    local entry = font_entry(name)
    return entry and entry.factor or 1
end
-- How far (in pixels, down) text of the size `size` and the alignment `an` is moved so that its capitals stay where they
-- were before the font was drawn smaller.
function ui.font_shift(an, size, name)
    local entry = font_entry(name)
    if not entry or entry.factor == 1 then return 0 end
    local ratio = an >= 7 and entry.top or (an >= 4 and entry.middle or entry.bottom)
    return ratio * size * (1 - entry.factor)
end

function ui.measure(bodies)
    get_ruler()
    local width, height = window()
    ui.ruler.res_x, ui.ruler.res_y = width, height
    local lines = {}
    for index, body in ipairs(bodies) do lines[index] = "{\\an7\\pos(0,0)\\q2\\bord0\\shad0}" .. body end
    ui.ruler.data = table.concat(lines, "\n")
    local ok, result = pcall(ui.ruler.update, ui.ruler)
    if ok and type(result) == "table" and result.x0 and result.x1 then return result.x1 - result.x0 + 3 * select(3, window()) end
    return nil
end

-- The exact width of one text. compute_bounds reports libass's bitmaps, which are padded on the right, so
-- ui.measure() is a few letters too wide for a short text: enough to push a row's name under its note. The left
-- edge of a bitmap is exact, so the text is drawn right-aligned and measured from there (as main.lua does for
-- words). nil when mpv cannot measure it, or the text is wider than the window; ui.measure() serves then.
local advance_cache, advance_count = {}, 0
function ui.advance(size, text, bold)
    local key = string.format("%s|%.1f|%s|%s|%.3f", ui.font_tag(), size, bold and "b" or "", text, ui.font_factor())
    local known = advance_cache[key]
    if known then return known end
    local ruler = get_ruler()
    local width, height, S = window()
    local right = width - 8
    ruler.res_x, ruler.res_y = width, height
    ruler.data = string.format("{\\an9\\q2\\bord0\\shad0\\pos(%.1f,%.1f)}", right, height / 2) .. ui.body(size, text, bold)
    local ok, box = pcall(ruler.update, ruler)
    if not (ok and type(box) == "table" and box.x0 and box.x0 >= 2) then return nil end
    local measured = right - box.x0 + 2 * S -- (a little for the first letter's side bearing)
    if advance_count > 4000 then advance_cache, advance_count = {}, 0 end
    advance_cache[key], advance_count = measured, advance_count + 1
    return measured
end

function ui.mouse()
    local position = mp.get_property_native("mouse-pos")
    if position and position.hover then return position.x, position.y end
end

function ui.hit_at(x, y)
    for index = #ui.hits, 1, -1 do
        local hit = ui.hits[index]
        if x >= hit.x0 and x < hit.x1 and y >= hit.y0 and y < hit.y1 then return hit end
    end
end

function ui.hit_at_mouse()
    local x, y = ui.mouse()
    if x then return ui.hit_at(x, y) end
end

-- The panel: on the side of the window away from the subtitles, so the subtitles (and their preview)
-- stay visible. Returns its box and the scale; `events` receives its background.
-- The background of a panel in the look in use: its fill, border and corners (`S` is the window scale).
-- The menu and the panel of Detailed mode both draw theirs here.
function ui.panel_box(events, x0, y0, x1, y1, S)
    if theme.outline and theme.outline_inline then
        events[#events + 1] = ui.rrect(x0, y0, x1, y1, theme.radius * S, theme.panel,
            theme.panel_alpha, theme.outline, theme.outline_w)
    elseif theme.outline then
        local w = theme.outline_w * S
        events[#events + 1] = ui.rrect(x0 - w, y0 - w, x1 + w, y1 + w, theme.radius * S + w,
            theme.outline, theme.panel_alpha)
    end
    if not theme.outline_inline then
        events[#events + 1] = ui.rrect(x0, y0, x1, y1, theme.radius * S, theme.panel, theme.panel_alpha)
    end
end

-- How wide ui.frame draws a panel whose content is `content_w` wide
function ui.panel_width(content_w, steady_scale)
    local width, _, S = window()
    S = steady_scale or S
    return math.min(width * 0.94, math.max(content_w, width * (options.menu_width or 0) / 100,
        (theme.min_width or 0) * S))
end

function ui.frame(events, content_h, content_w, steady_scale)
    local width, height, S = window()
    S = steady_scale or S -- (a steady list: the scale it kept, so a look being previewed does not move the panel)
    local panel_w = ui.panel_width(content_w, S)
    local x0 = (width - panel_w) / 2
    local ghost = ui.ghost
    if ghost then -- (a faded menu beside the current one: `edge` is its right or its left edge)
        x0 = ghost.side == "left" and ghost.edge - panel_w or ghost.edge
    else
        x0 = x0 + (ui.slide_dx or 0)
    end
    local margin = 12 * S
    -- (General > Menu appearance > Layout > Position: the top unless chosen otherwise, in every theme)
    local function top_for(position)
        if position == "center" then return math.max(margin, (height - content_h) / 2)
        elseif position == "bottom" then return math.max(margin, height - margin - content_h) end
        return margin
    end
    local y0 = top_for(options.menu_position)
    -- (while a position is being chosen, the menu stays where it is and the place it would go to is outlined)
    if ui.position_ghost and not ghost then
        local ghost_y = top_for(ui.position_ghost)
        if math.abs(ghost_y - y0) > 1 then
            events[#events + 1] = ui.rrect(x0, ghost_y, x0 + panel_w, ghost_y + content_h, theme.radius * S, theme.accent, 0x70,
                theme.accent, 2 * S)
        end
    end
    -- (while Height is being chosen: the tallest a menu may be, outlined, from where a menu starts)
    if ui.height_ghost and not ghost then
        local tall = height * ui.height_ghost / 100
        local ghost_y = margin
        if options.menu_position == "center" then ghost_y = math.max(margin, (height - tall) / 2)
        elseif options.menu_position == "bottom" then ghost_y = math.max(margin, height - margin - tall) end
        events[#events + 1] = ui.rrect(x0, ghost_y, x0 + panel_w, ghost_y + tall, theme.radius * S, theme.accent, 0x70,
            theme.accent, 2 * S)
    end
    ui.last_frame = {x0 = x0, y0 = y0, x1 = x0 + panel_w, y1 = y0 + content_h}
    ui.panel_box(events, x0, y0, x0 + panel_w, y0 + content_h, S)
    return x0, y0, x0 + panel_w, y0 + content_h, S
end

-- A clickable button. `action` runs on a click.
function ui.button(events, id, x0, y0, x1, y1, label, S, action, primary, size)
    local focused = ui.focus_id == id -- (the keyboard is on it, in a list's buttons: it gets a ring)
    local over = ui.hover_id == id or focused
    if focused then
        local ring = 2 * S
        events[#events + 1] = ui.rrect(x0 - ring, y0 - ring, x1 + ring, y1 + ring, theme.button_radius * S + ring, theme.accent, 0)
    end
    events[#events + 1] = ui.rrect(x0, y0, x1, y1, theme.button_radius * S,
        primary and (over and theme.primary_hover or theme.primary) or (over and theme.button_hover or theme.button), 0)
    events[#events + 1] = ass_text((x0 + x1) / 2, (y0 + y1) / 2, (size or 14) * S * ui.F(),
        primary and theme.primary_text or theme.text, label, {an = 5})
    ui.hits[#ui.hits + 1] = {id = id, x0 = x0, y0 = y0, x1 = x1, y1 = y1, action = action}
end

-- A message under a menu ("Applied: ...", an error), broken into lines that fit the panel; a run with no spaces
-- (Chinese, Japanese, Thai) or a long address is broken between characters. Also returns the height that the
-- lines after the first need.
function ui.notice_lines(text, S, max_w)
    local size, lines, line = 16 * S * ui.F(), {}, ""
    local function fits(candidate) return (ui.advance(size, candidate) or ui.text_w(candidate, size)) <= max_w end
    for word in tostring(text or ""):gmatch("%S+") do
        local joined = line == "" and word or line .. " " .. word
        if fits(joined) then
            line = joined
        else
            if line ~= "" then lines[#lines + 1] = line; line = "" end
            if fits(word) then
                line = word
            else
                for _, char in ipairs(utf8_chars(word)) do
                    if line ~= "" and not fits(line .. char) then lines[#lines + 1] = line; line = "" end
                    line = line .. char
                end
            end
        end
    end
    if line ~= "" then lines[#lines + 1] = line end
    return lines, math.max(0, #lines - 1) * 20 * S * ui.F()
end

function ui.notice_line(events, x0, y, S, lines, bad)
    for index, line in ipairs(lines) do
        events[#events + 1] = ass_text(x0, y + (index - 1) * 20 * S * ui.F(), 16 * S * ui.F(),
            bad and theme.bad or theme.good, line)
    end
end

-- Sliding menus (General > Menu appearance > Sliding menus), as in uosc: the menus the current one was reached from
-- stay on its left, faded; the menu the selected row opens is shown on its right; and going from one to another slides.
function ui.animate()
    if ui.animating then return end
    ui.animating = true
    mp.add_timeout(1 / 60, function()
        ui.animating = false
        if ui.screen then ui.redraw() end
    end)
end

-- The events of the screen, with the faded menus around it when it has them (and the option is on).
function ui.compose(screen)
    ui.fade, ui.ghost, ui.slide_dx = nil, nil, 0
    local slide = options.menu_slide and screen.slide
    if not slide then return screen.draw() end
    local _, _, S = window()
    local gap = 2 * S
    local events = screen.draw()
    local frame = ui.last_frame
    ui.current_w = frame.x1 - frame.x0
    local now = mp.get_time()
    -- a menu reached from another one starts away from the middle, by what makes the one it came from
    -- (or the one it was shown as, on the right) stay where it was
    if screen.slide_from then
        local from = screen.slide_from
        screen.slide_from = nil
        local ms = options.menu_slide_time or 0
        if from.dir ~= 0 and ms > 0 and from.old_w then
            screen.tween = {t0 = now, duration = ms / 1000, from = from.dir * ((from.old_w + ui.current_w) / 2 + gap)}
        end
    end
    local shift = 0
    if screen.tween then
        local t = (now - screen.tween.t0) / screen.tween.duration
        if t >= 1 then screen.tween = nil else shift = screen.tween.from * (1 - t) ^ 2 end -- (slows down towards the end)
    end
    if shift ~= 0 then
        ui.slide_dx = shift
        ui.hits = {}
        events = screen.draw()
        frame = ui.last_frame
        ui.slide_dx = 0
        ui.animate()
    end

    local behind = {}
    local saved_hover = ui.hover_id
    ui.hover_id = nil -- (the pointer does not light up anything in a faded menu)
    local fade = (options.menu_slide_opacity or 40) / 100
    local function faded(menu, side, edge, level)
        local hits = #ui.hits
        ui.fade, ui.ghost = fade ^ level, {side = side, edge = edge}
        local ok, drawn = pcall(menu.draw)
        ui.fade, ui.ghost = nil, nil
        for index = #ui.hits, hits + 1, -1 do ui.hits[index] = nil end -- (its rows are not clickable one by one)
        if not ok then
            mp.msg.verbose("sliding menus: " .. tostring(drawn))
            return nil
        end
        for _, event in ipairs(drawn) do behind[#behind + 1] = event end
        return ui.last_frame
    end
    local edge = frame.x0 - gap
    for level, menu in ipairs(slide.parents()) do
        if level > 3 then break end
        local box = faded(menu, "left", edge, level)
        if not box then break end
        table.insert(ui.hits, 1, {id = "ghost:back", x0 = box.x0, y0 = box.y0, x1 = box.x1, y1 = box.y1,
            ghost = function() screen.leave() end})
        edge = box.x0 - gap
    end
    local entry = screen.selected and screen.selected()
    if entry and entry.node then
        local box = faded(slide.make(entry.node), "right", frame.x1 + gap, 1)
        if box then
            table.insert(ui.hits, 1, {id = "ghost:open", x0 = box.x0, y0 = box.y0, x1 = box.x1, y1 = box.y1,
                ghost = function() screen.open_selected() end})
        end
    end
    ui.hover_id = saved_hover
    for _, event in ipairs(events) do behind[#behind + 1] = event end -- (the current menu is drawn over them)
    return behind
end

-- The window is darkened behind the menu (Layout > Dim background) the way uosc's curtain does it: a #111111
-- layer at 80 % (uosc's own default) over everything but the subtitles and the previews, black bars included,
-- fading in and out with uosc's own tween (see dim_tween).
-- The layer is not drawn. mpv draws the subtitles over the picture, so a layer would darken them too (and a copy
-- of them over the layer can never be exact). Instead the same result is made underneath them:
--   the picture: contrast is multiplied by (1 - a) and brightness raised by a * 0x11, which gives
--                out = in * (1 - a) + a * 0x11 (measured: within one level of 255);
--   the bars:    the window's background color gets the same formula (mpv's `background-color`, `background`
--                before mpv 0.38).
-- Both are put back exactly when the menu closes. A video output without those controls gets a plain dark layer
-- over the window instead (it darkens the subtitles too, as uosc's does).
local DIM_COLOR = 0x11 -- uosc's curtain color (111111)
local dim = {level = 0, target = 0, saved = nil, layer = false, stop = nil, key = nil}
ui.dim = mp.create_osd_overlay("ass-events")
ui.dim.z = -10

-- uosc's render_delay: the length of one frame of the screen, which its animations tick by
local render_delay = 1 / 60
-- (a refresh rate that is not a sane number, e.g. 0 or nan while the window is not on a screen yet, is ignored)
local function sane_fps(fps) return type(fps) == "number" and fps >= 10 and fps <= 1000 end
local function update_render_delay(_, fps) if sane_fps(fps) then render_delay = 1 / fps end end
local function observe_display_fps(_, fps)
    if sane_fps(fps) then
        mp.unobserve_property(update_render_delay)
        mp.unobserve_property(observe_display_fps)
        mp.observe_property("display-fps", "native", update_render_delay)
    end
end
mp.observe_property("display-fps", "native", observe_display_fps)
mp.observe_property("estimated-display-fps", "native", update_render_delay)

local function dim_strength(level)
    local percent = tonumber(options.menu_dim_opacity) or 80
    return math.max(0, math.min(percent, 100)) / 100 * level
end

-- the window's background color: its property name ("background-color", or "background" before mpv 0.38,
-- where that property is the color itself) and the color as {alpha, r, g, b}
local function read_background()
    for _, name in ipairs({"background-color", "background"}) do
        local value = mp.get_property(name)
        local hex = value and value:match("^#(%x+)$")
        if hex and (#hex == 6 or #hex == 8) then
            local a = 255
            if #hex == 8 then a, hex = tonumber(hex:sub(1, 2), 16), hex:sub(3) end
            local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
            return name, value, {a, r, g, b}
        end
    end
end

-- While the picture is dimmed, contrast, brightness and the background are kept out of watch-later-options (as the
-- subtitle slide does with sub-pos): mpv writes its watch-later file itself when "quit-watch-later" runs, before any
-- script can react, and a dimmed value in it would come back, for good, when the file is opened again.
local function dim_hold(held)
    if not feature.keep_out_of_saved_state then return end
    feature.keep_out_of_saved_state(held, "contrast")
    feature.keep_out_of_saved_state(held, "brightness")
    if dim.saved and dim.saved.bg_name then feature.keep_out_of_saved_state(held, dim.saved.bg_name) end
end
local function dim_restore()
    if dim.saved then
        mp.set_property_number("contrast", dim.saved.contrast)
        mp.set_property_number("brightness", dim.saved.brightness)
        if dim.saved.bg_name then mp.set_property(dim.saved.bg_name, dim.saved.bg_value) end
        dim_hold(false) -- (after the real values are back)
        dim.saved = nil
    end
    if dim.key and dim.key:sub(1, 5) == "layer" then ui.dim:remove() end -- (the key is "layer" and the strength)
    dim.key = nil
end

-- Show the dim at `level` (0 none, 1 full). Cheap when nothing changed.
local function dim_show(level)
    local strength = dim_strength(level)
    if strength <= 0 then dim_restore(); return end
    local key = string.format("%s%.4f", dim.layer and "layer" or "eq", strength)
    if not dim.layer and not dim.saved then
        local saved = {contrast = mp.get_property_number("contrast"), brightness = mp.get_property_number("brightness")}
        if saved.contrast and saved.brightness then
            saved.bg_name, saved.bg_value, saved.bg = read_background()
            dim.saved = saved
            dim_hold(true) -- (before the first dimmed value is set)
        else
            dim.layer = true
        end
    end
    if dim.key == key then return end
    if not dim.layer then
        local keep, saved = 1 - strength, dim.saved
        -- (contrast runs from -100 to 100: 0 is a factor of 1 and -100 a factor of 0, and it scales the colors
        -- as well, so saturation stays as it is. Brightness 1 is about 1 % of the full range)
        mp.set_property_number("contrast", math.max(-100, (saved.contrast + 100) * keep - 100))
        mp.set_property_number("brightness", math.min(100, saved.brightness + strength * DIM_COLOR / 255 * 100))
        if saved.bg_name then
            local bg = saved.bg
            local function shade(value) return math.floor(value * keep + strength * DIM_COLOR + 0.5) end
            mp.set_property(saved.bg_name, string.format("#%02X%02X%02X%02X", bg[1], shade(bg[2]), shade(bg[3]), shade(bg[4])))
        end
        local got = mp.get_property_number("contrast")
        if got and math.abs(got - ((saved.contrast + 100) * keep - 100)) < 1 then dim.key = key; return end
        dim_restore() -- the video output ignored the controls
        dim.layer = true
    end
    local width, height = mp.get_osd_size()
    if not width or width <= 0 or height <= 0 then return end
    local alpha = 255 - math.floor(strength * 255 + 0.5)
    ui.dim.res_x, ui.dim.res_y = width, height
    ui.dim.data = string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H111111&\\1a&H%02X&\\p1}m 0 0 l %d 0 %d %d 0 %d{\\p0}",
        alpha, width, width, height, height)
    ui.dim.hidden, ui.dim.compute_bounds = false, false
    ui.dim:update()
    dim.key = key
end

-- uosc's tween (lib/utils.lua), step by step: the value closes a fixed share of the remaining distance on every
-- tick, so that after `duration` (animation_duration = 100 ms) at one tick per frame of the screen only 1 % of
-- the distance is left. The first tick runs at once, the others one render_delay apart.
local function dim_tween(to)
    if dim.stop then dim.stop() end
    local current, done, timer = dim.level, false, nil
    local distance = math.abs(to - current)
    if distance == 0 then return end
    local cutoff = distance * 0.01
    local target_ticks = 100 / (render_delay * 1000)
    local decay = 1 - (cutoff / distance) ^ (1 / target_ticks)
    local function finish()
        if done then return end
        done, dim.stop = true, nil
        timer:kill()
        dim.level = to
        dim_show(to)
    end
    local function tick()
        current = current + (to - current) * decay
        if math.abs(to - current) <= cutoff then
            finish()
        else
            dim.level = current
            dim_show(current)
            timer:resume()
        end
    end
    timer = mp.add_timeout(render_delay, tick)
    dim.stop = function() if not done then done, dim.stop = true, nil; timer:kill() end end
    tick()
end

function ui.draw_dim()
    local target = (runtime.menu_open and options.menu_dim) and 1 or 0
    if target ~= dim.target then
        dim.target = target
        dim_tween(target)
    elseif not dim.stop then
        dim_show(dim.level) -- (a changed strength, a changed window)
    end
end

mp.register_event("shutdown", function() if dim.stop then dim.stop() end; dim.level = 0; dim_restore() end)

function ui.redraw()
    local screen = ui.screen
    if not screen then return end
    ui.apply_look()
    local width, height = window()
    if width <= 0 or height <= 0 then return end
    ui.draw_dim()
    ui.hits = {}
    local events = ui.compose(screen)
    ui.overlay.res_x, ui.overlay.res_y = width, height
    ui.overlay.data = table.concat(events, "\n")
    ui.overlay.hidden, ui.overlay.compute_bounds = false, false
    ui.overlay:update()
end

-- Other sections enabled later (this script's own keys after they are rebound, mouse areas of other
-- scripts) would sit above this one; flushing first and enabling last keeps the menu on top.
function ui.enable()
    if not ui.defined then
        mp.add_key_binding(nil, "ui-key", ui.on_key, {complex = true, repeatable = true})
        mp.add_key_binding(nil, "ui-text", ui.on_key, {complex = true, repeatable = true})
        ui.defined = true
    end
    local name = mp.get_script_name()
    mp.flush_keybindings()
    mp.commandv("define-section", ui.section, "UNMAPPED script-binding " .. name .. "/ui-key\n"
        .. "ANY_UNICODE script-binding " .. name .. "/ui-text\n", "force")
    mp.commandv("enable-section", ui.section, "exclusive")
end

function ui.show(screen)
    local previous = ui.screen
    if not runtime.menu_open then
        runtime.menu_open = true
        ui.ime = mp.get_property_native("input-ime")
        mp.set_property_native("input-ime", true)
        clear_hover()
        feature.release_pause()
    end
    ui.screen, ui.hover_id = screen, nil
    if previous and previous ~= screen and previous.on_leave then previous.on_leave() end
    ui.enable()
    if screen.preview then preview_show(screen.preview) elseif runtime.preview then preview_hide() end
    if screen.on_open then screen.on_open() end
    ui.redraw()
end

function ui.close()
    local previous = ui.screen
    ui.screen = nil
    feature.slide_node = nil
    if previous and previous.on_leave then previous.on_leave() end
    preview_hide()
    ui.overlay:remove()
    mp.commandv("disable-section", ui.section)
    if ui.ime ~= nil then mp.set_property_native("input-ime", ui.ime) end
    runtime.menu_open = false
    ui.apply_look() -- (a look that was only previewed is put back in the Subtitle browser too)
    ui.draw_dim()
    render() -- brings back the word areas that were not made while the menu was open
    update_hover()
end

function ui.on_key(event)
    local screen = ui.screen
    if not screen or event.canceled then return end
    if event.event == "up" then -- (only a screen that follows a drag wants the button's release)
        if screen.on_release and (event.key_name or ""):find("MBTN_LEFT", 1, true) then screen.on_release() end
        return
    end
    mp.msg.verbose(string.format("key: event=%s name=%q text=%q", tostring(event.event), tostring(event.key_name),
        tostring(event.key_text)))
    local name = event.key_name or ""
    if name == "" or name:find("^MOUSE_") then return end
    -- The key that opens the menu closes it, from any screen. Not while a key is being captured (that key is the
    -- answer), not for a key that types a character (it is typed into the search or the text box), and not
    -- for a repeat (the key is still held from opening the menu).
    if event.event ~= "repeat" and screen.kind ~= "capture" and not (event.key_text and event.key_text ~= "")
        and feature.is_settings_key(name) then
        ui.close()
        return
    end
    if event.event == "repeat" and not event.key_text and not repeating[key_base(name)] then return end
    -- (not while a key is being captured: that one is stored as it was pressed)
    if options.any_keyboard_layout and screen.kind ~= "capture" then
        shared.need("layouts")
        name = feature.latin_key(name)
    end
    screen.on_key(name, event.key_text, event)
end

-- The pointer moved: a list follows it with its highlight, buttons light up.
function ui.mouse_moved()
    local screen = ui.screen
    if not screen then return end
    if screen.on_move then screen.on_move() end -- (a drag, on the color screen)
    local hit = ui.hit_at_mouse()
    local id = hit and hit.id
    if id == ui.hover_id then return end
    ui.hover_id = id
    if screen.on_hover then screen.on_hover(hit) end
    ui.redraw()
end

---------------------------------------------------------------------------------------------
-- A list. spec: title, entries {id, text, detail, run, remove, sticky, header, deep, opens, cycle},
-- focus/first (ids), filter (text typed already), escape, on_focus(entry), on_leave(), preview, hint,
-- notice, notice_bad. Typing filters it.
--   header   a heading: never highlighted, only shown while nothing is typed
--   deep     an option of a menu below this one: only shown while something is typed (the search)
--   run      what Enter does; it is given the text typed so far, so the list can be opened again with it
--   opens    Right does what Enter does (options that open an editor; a row ending in › does it too)
--   cycle    cycle(direction, modifiers, filter) -> true when Left/Right changed the value of the row
-- buttons: {{id, text, run, primary}, ...} drawn as buttons below the rows, as on the number and text screens:
-- Down from the last row reaches them, Left/Right go from one to the next, Up goes back to the rows. A focus
-- of "button:<id>" starts on one.
-- steady: the rows keep the size and place they had when the list opened, whatever the look does meanwhile
-- (the list of themes: a theme with taller rows would move the row under the pointer, which previews another one)
-- Right opens a row that has `opens` or ends in "›"; Left goes back on a row that starts with "‹". Left
-- and Right do nothing on any other row.
-- The lines of a window of text (ui.list with prose = true): each paragraph is broken to fit, one entry per line.
function ui.prose_entries(paragraphs, prefix)
    local width, _, S = window()
    local F = ui.F()
    local size = 19 * S * F
    local max_w = math.min(width * 0.86, 620 * S * math.max(1, F)) - 2 * (theme.pad_x or 10) * S
    local entries = {}
    for _, paragraph in ipairs(paragraphs) do
        for _, line in ipairs(ui.wrap_text(paragraph, size, max_w, 12)) do
            entries[#entries + 1] = {id = (prefix or "line") .. ":" .. (#entries + 1), text = line, header = true}
        end
    end
    return entries
end

function ui.list(spec)
    local entries = spec.entries
    local screen = {kind = "list", preview = spec.preview, on_leave = spec.on_leave}
    local filter, matches, pos, top, focused, centre = spec.filter or "", {}, 1, 1, nil, true
    local buttons, button_at = spec.buttons, nil -- (button_at: the button the keyboard is on)
    for index, button in ipairs(buttons or {}) do
        if spec.focus == "button:" .. button.id then button_at = index end
    end
    local steady -- the metrics a steady list keeps: {S, F, row_h, size, pad, pad_y}

    local function entry_at(position) return matches[position] and entries[matches[position]] end
    local function is_header(position)
        local entry = entry_at(position)
        return entry ~= nil and entry.header == true
    end
    local function announce()
        local entry = entry_at(pos)
        if entry ~= focused then
            focused = entry
            if entry and spec.on_focus then spec.on_focus(entry) end
        end
    end
    -- the highlight never rests on a heading
    local function settle()
        if not is_header(pos) then return end
        for position = pos, #matches do
            if not is_header(position) then pos = position; return end
        end
        for position = pos, 1, -1 do
            if not is_header(position) then pos = position; return end
        end
    end
    local function refilter(prefer)
        local tokens, patterns = {}, {}
        for token in feature.words(feature.fold(filter)) do
            tokens[#tokens + 1] = token
            patterns[#tokens] = feature.fuzzy_pattern(utf8_chars(token))
        end
        matches = {}
        local scores = {}
        for index, entry in ipairs(entries) do
            local shown
            if entry.header or entry.idle then shown = #tokens == 0
            elseif entry.sticky then shown = true
            elseif #tokens == 0 then shown = not entry.deep
            else
                entry.folded = entry.folded or feature.fold(entry.text .. " " .. (entry.shown or "") .. " "
                    .. (entry.detail or "") .. " " .. (entry.keywords or ""))
                shown, scores[index] = true, 0
                for number, token in ipairs(tokens) do
                    local score = feature.match_score(entry.folded, token, patterns[number])
                    if score == 0 then shown = false; break end
                    scores[index] = scores[index] + score
                end
            end
            if shown then matches[#matches + 1] = index end
        end
        -- the best fits first (the rows that are always there keep their places)
        if #tokens > 0 then
            local movable = {}
            for _, index in ipairs(matches) do
                if not entries[index].sticky and not entries[index].header then movable[#movable + 1] = index end
            end
            table.sort(movable, function(a, b)
                if scores[a] ~= scores[b] then return scores[a] > scores[b] end
                return a < b
            end)
            local slot = 0
            for position, index in ipairs(matches) do
                if not entries[index].sticky and not entries[index].header then
                    slot = slot + 1
                    matches[position] = movable[slot]
                end
            end
        end
        local first_real
        for position, index in ipairs(matches) do
            if not entries[index].sticky and not entries[index].header then first_real = position; break end
        end
        mp.msg.verbose(string.format("search: %q -> %d rows", filter, #matches))
        pos = 1
        local preferred
        for position, index in ipairs(matches) do
            if entries[index].id == prefer then preferred = position; break end
        end
        if preferred then pos = preferred elseif #tokens > 0 then pos = first_real or 1 end
        settle()
        centre = true
    end
    local function move(delta, wrap)
        if #matches == 0 then return end
        local step = delta < 0 and -1 or 1
        for _ = 1, math.abs(delta) do
            local target = pos
            repeat
                target = target + step
                if wrap then target = (target - 1) % #matches + 1 end
            until target < 1 or target > #matches or target == pos or not is_header(target)
            if target < 1 or target > #matches or target == pos then break end
            pos = target
        end
        announce()
        ui.redraw()
    end
    local function leave()
        if spec.escape then spec.escape() else ui.close() end
    end
    local function activate(entry, remove_click)
        if not entry or entry.header then return end
        if remove_click and entry.remove then entry.remove() elseif entry.run then entry.run(filter) end
    end
    -- Esc and Left: clear what was typed, or go back when nothing was typed
    local function back_out()
        if filter ~= "" then
            local entry = entry_at(pos)
            filter = ""
            refilter(entry and entry.id)
            announce()
            ui.redraw()
        else
            leave()
        end
    end

    local function find(id)
        for _, entry in ipairs(entries) do if entry.id == id then return id end end
    end
    refilter(find(spec.focus) or find(spec.first) or (entries[1] and entries[1].id))
    -- a list opened again (a language was chosen, a favorite marked) stays where it was: the same row at the same height
    if spec.view and entry_at(pos) and entry_at(pos).id == spec.view.id then
        top, centre = pos - spec.view.offset, false
    end
    screen.view = function()
        local entry = entry_at(pos)
        return entry and {id = entry.id, offset = pos - top}
    end
    screen.on_open = announce

    local area -- where the rows and the scroll bar were last drawn
    local drag -- while the scroll bar is held: the distance from the pointer to the top of the thumb
    -- Moves the view, not the highlight: the highlight stays under the pointer (or inside the view), so that
    -- moving the mouse afterwards does not jump back.
    local function scroll_to(row)
        if not area then return end
        local limit = math.max(1, #matches - area.rows + 1)
        top = math.max(1, math.min(row, limit))
        local x, y = ui.mouse()
        if x and x >= area.x0 and x < area.x1 and y >= area.y0 and y < area.y0 + area.rows * area.row_h then
            pos = top + math.floor((y - area.y0) / area.row_h)
            ui.hover_id, button_at = "row:" .. pos, nil
        end
        pos = math.max(top, math.min(pos, top + area.rows - 1, #matches))
        -- never on a heading, if a row of the view is not one
        if is_header(pos) then
            for position = top, math.min(#matches, top + area.rows - 1) do
                if not is_header(position) then pos = position; break end
            end
        end
        announce()
        ui.redraw()
    end
    local function drag_to(y)
        local travel = area.rows * area.row_h - area.thumb
        local share = travel > 0 and (y - drag - area.y0) / travel or 0
        scroll_to(1 + math.floor(share * (#matches - area.rows) + 0.5))
    end
    screen.on_move = function()
        local _, y = ui.mouse()
        if drag and y then drag_to(y) end
    end
    screen.on_release = function() drag = nil end

    local list_w, measured_for = 0, nil -- the widest the panel has been: it only grows, so typing does not make it jump
    screen.draw = function()
        local events = {}
        local _, height, S = window()
        local F = ui.F()
        local row_h, size = 23 * S * F * (theme.row_factor or 1), 18 * S * F
        -- uosc (Menu.lua): item_height = round(36 * scale) pixels, the text is round(item_height * 0.48) (its value, the
        -- hint, one less), and each row is followed by one pixel (item_spacing); every one of them a whole number
        if theme.row_text then
            local item = math.floor(row_h + 0.5)
            row_h = item + (theme.row_gap or 0)
            size = math.floor(item * theme.row_text + 0.5)
        end
        -- (a window that is only text: full-size text in the normal color, lines close together in every theme)
        local prose = spec.prose
        if prose then size = 19 * S * F; row_h = size * 1.5 end
        local pad = (theme.pad_x or 10) * S
        local pad_y = (theme.pad_y or 10) * S -- (above the first row and below the last)
        -- (a centered window of text: a big bold title, everything in the middle, more room around it)
        local centered = spec.centered
        local title_size, button_gap = size, 8 * S
        if centered then title_size, button_gap, pad = size * 1.7, 18 * S, math.max(pad, 22 * S) end
        if spec.steady then
            -- (keyed on the size of the interface without a theme's own unit, which differs from theme to theme: the
            -- very thing a steady list must not follow; its scale is kept too, so the top margin does not move either)
            local base = ui.scale()
            if not steady or steady[1] ~= base or steady[2] ~= F then steady = {base, F, row_h, size, pad, pad_y, S} end
            row_h, size, pad, pad_y, S = steady[3], steady[4], steady[5], steady[6], steady[7]
        end
        local button_h, button_size = 24 * S * F, 14 * S * F
        ui.focus_id = button_at and "button:" .. buttons[button_at].id or nil
        local hint = spec.hint or (spec.filter ~= false and feature.tr("Type: search") or nil) -- the only hint a list gives
        local faded = ui.ghost ~= nil -- (a menu shown beside the one in use)
        -- the line below the rows (the hint to type, and how many rows there are when there is no title): a theme can leave it out
        local show_footer = options.menu_footer
        if faded or not show_footer then hint = nil end
        local filtering = filter ~= ""
        -- the title of the menu and how many rows there are: not in a theme without a title (the counter goes below then)
        local show_title = options.menu_title or centered
        local head_h = centered and title_size * 1.2 + row_h * 0.45 or show_title and row_h * (filtering and 2.3 or 1.3) or (filtering and row_h * 1.3 or 0)
        local counter_below = show_footer and not show_title and not faded
        local notes = ((hint or counter_below) and 1 or 0) + (spec.notice and 1 or 0)
        -- The buttons: 8 above them, and below them as much room as at the sides. (The panel's height counts pad_y
        -- above the rows, but under a title they start `pad` down: in a look where the two differ, as uosc, the
        -- difference is made up here.)
        local bar_h = buttons and ((show_title and pad or pad_y) - 2 * pad_y + button_gap + button_h + pad) or 0
        local foot_h = (notes > 0 and (notes * row_h * 0.85 + 4 * S) or 0) + bar_h
        local limit = height * (options.menu_height or 72) / 100 * (spec.preview and 0.78 or 1)
        local rows = math.min(math.max(3, math.floor((limit - head_h - foot_h - 2 * pad_y) / row_h)), math.max(1, #matches))
        if centre then top = math.max(1, pos - math.floor(rows / 2)); centre = false end
        if pos < top then top = pos elseif pos > top + rows - 1 then top = pos - rows + 1 end
        top = math.max(1, math.min(top, math.max(1, #matches - rows + 1)))
        local sb = #matches > rows and 8 * S or 0 -- room for the scroll bar
        -- the width of the widest row: measured by libass (estimated when mpv cannot)
        local signature = #matches .. "|" .. filter .. "|" .. size .. "|" .. tostring(hint)
        if signature ~= measured_for then
            measured_for = signature
            local bodies = {centered and ui.body(title_size, spec.title, true)
                or ui.body(size, spec.title) .. ui.body(size * 0.8, "   999 / 999")}
            local estimate = ui.text_w(spec.title, title_size) + ui.text_w("   999 / 999", size * 0.8)
            if hint then
                bodies[#bodies + 1] = ui.body(size * 0.8, hint)
                estimate = math.max(estimate, ui.text_w(hint, size * 0.8))
            end
            for _, index in ipairs(matches) do
                local entry = entries[index]
                if entry.header then
                    bodies[#bodies + 1] = ui.body(size * (prose and 1 or 0.85), entry.text, not prose)
                    estimate = math.max(estimate, ui.text_w(entry.text, size * (prose and 1 or 0.85)))
                else
                    -- (the name on the left; its value, and a note such as its key or its category, on the right)
                    bodies[#bodies + 1] = ui.body(size, entry.text)
                        .. (entry.detail and ("\\h\\h\\h\\h\\h\\h" .. ui.body(size * 0.78, entry.detail)) or "")
                        .. (entry.shown and ("\\h\\h\\h\\h\\h\\h\\h\\h" .. ui.body(size * 0.9, entry.shown)) or "")
                        .. ((entry.remove or entry.star) and "\\h\\h\\h\\h\\h\\h" or "") .. (entry.swatch and "\\h\\h\\h\\h\\h\\h" or "")
                    estimate = math.max(estimate, ui.text_w(entry.text, size) + ((entry.remove or entry.star) and 28 * S or 0)
                        + (entry.detail and (2 * pad + ui.text_w(entry.detail, size * 0.78)) or 0)
                        + (entry.shown and (2 * pad + ui.text_w(entry.shown, size * 0.9)) or 0))
                end
            end
            local stars = 0 -- (the room of the favorite mark: libass does not measure the spaces left for it)
            for _, index in ipairs(matches) do
                if entries[index].star then stars = 28 * S; break end
            end
            list_w = math.max(list_w, (ui.measure(bodies) or estimate) + 2 * pad + stars)
            if buttons then -- (the buttons, side by side, fit too)
                local total = 0
                for _, button in ipairs(buttons) do
                    button.w = (ui.measure({ui.body(button_size, button.text)}) or ui.text_w(button.text, button_size)) + 28 * S
                    total = total + button.w + 6 * S
                end
                list_w = math.max(list_w, total + 2 * pad)
            end
        end
        local notice_lines, notice_extra = ui.notice_lines(spec.notice, S,
            ui.panel_width(list_w + sb, spec.steady and S or nil) - 2 * pad)
        local x0, y0, x1 = ui.frame(events, 2 * pad_y + head_h + rows * row_h + foot_h + notice_extra, list_w + sb,
            spec.steady and S or nil)
        local title_y = y0 + pad + (row_h - size * 1.2) / 2
        -- (headings are not rows: the counter counts only what the highlight can rest on)
        local row_pos, row_total = 0, 0
        for position = 1, #matches do
            if not is_header(position) then
                row_total = row_total + 1
                if position <= pos then row_pos = row_pos + 1 end
            end
        end
        local counter = math.max(row_pos, math.min(1, row_total)) .. " / " .. row_total
        if buttons and is_header(pos) then counter = "" end -- (a window of text and buttons: there is no row to count)
        local title_end = x1 - pad - sb - ui.text_w(counter, size * 0.8) - 8 * S
        local middle = (x0 + x1 - sb) / 2
        if centered then
            events[#events + 1] = ass_text(middle, y0 + pad, title_size, theme.text, spec.title, {an = 8, bold = true})
        elseif show_title then
            events[#events + 1] = ass_text(x0 + pad, title_y, size, theme.text, spec.title,
                {clip = {x0, y0, title_end, y0 + 2 * pad + row_h}})
            events[#events + 1] = ass_text(x1 - pad - sb, title_y + size * 0.1, size * 0.8, theme.dim, counter, {an = 9})
        end
        if filtering then
            local filter_y = show_title and title_y + row_h * 1.1 or y0 + pad_y + (row_h - size * 1.2) / 2
            events[#events + 1] = ass_text(x0 + pad, filter_y, size, theme.accent, "> " .. filter .. "|",
                {clip = {x0, y0, x1 - pad, y0 + (show_title and pad or pad_y) + head_h}})
        end
        local body = y0 + (show_title and pad or pad_y) + head_h
        local remove_from = x1 - pad - sb - 24 * S
        for position = top, math.min(#matches, top + rows - 1) do
            local entry = entries[matches[position]]
            local y = body + (position - top) * row_h
            if entry.header and prose then
                -- a line of text in a window of text: as big as the rows elsewhere, no highlight, not clickable
                events[#events + 1] = ass_text(centered and middle or x0 + pad, y + (row_h - size * 1.2) / 2, size,
                    entry.dim and theme.dim or theme.text, entry.text, {an = centered and 8 or 7, clip = {x0, y, x1, y + row_h}})
            elseif entry.header then
                -- a heading: smaller, in the accent colour, no highlight and not clickable
                events[#events + 1] = ass_text(x0 + pad, y + (row_h - size * 0.85 * 1.2) / 2 + 2 * S, size * 0.85,
                    theme.accent, entry.text, {bold = true, clip = {x0, y, x1, y + row_h}})
            else
                local mouse_x = ui.mouse()
                local over_remove = ui.hover_id == "row:" .. position and mouse_x and mouse_x >= remove_from
                local selected = position == pos and not button_at and not (ui.ghost and ui.ghost.side == "right")
                if selected then
                    events[#events + 1] = ui.rrect(x0 + 4 * S, y, x1 - 4 * S - sb, y + row_h, theme.sel_radius * S, theme.sel, 0)
                    if theme.select_bar then -- (the white bar on the left of the selected row)
                        events[#events + 1] = ui.rrect(x0 + 0.7 * S, y + 3.3 * S, x0 + 2.7 * S, y + row_h - 3.3 * S, S,
                            theme.select_bar == "accent" and theme.accent or theme.text, 0)
                    end
                elseif theme.line_colour and position > top and position - 1 ~= pos then
                    -- (a thin line between rows, not beside the highlight)
                    events[#events + 1] = ass_rect(x0 + pad, y, x1 - pad - sb, y + math.max(1, S * 0.8), theme.line_colour, 0)
                end
                local ink = selected and theme.sel_text or theme.text
                local faint = selected and theme.sel_dim or theme.dim
                local right = x1 - pad - sb - (entry.remove and 22 * S or 0) - (entry.star and 28 * S or 0)
                local label = entry.text
                if theme.chevrons and label:find("›%s*$") then
                    -- a row that opens a menu: a chevron at the right edge instead of the › in its text
                    label = label:gsub("%s*›%s*$", "")
                    local tip, cw = x1 - 1.32 * pad - sb, 7 * S
                    ui.chevron(events, tip, y + row_h / 2, cw, 11 * S * F, 2.6 * S, ink)
                    right = tip - cw - 8 * S
                end
                local swatch = entry.swatch and ui.swatch_colour(entry.swatch)
                if swatch then -- (the colors of the menu's look show their color)
                    local box = row_h * 0.5
                    events[#events + 1] = ui.rrect(right - box, y + (row_h - box) / 2, right, y + (row_h + box) / 2, 3 * S,
                        swatch, 0, theme.dim, 1)
                    right = right - box - 8 * S
                end
                -- (the widths of the name, the value and the note, measured exactly: a name that is cut off is worse
                -- than a note that is left out)
                local function width_of(slot, text_size, text)
                    local key = text_size .. "|" .. text
                    if entry[slot .. "_key"] ~= key then
                        entry[slot .. "_key"] = key
                        entry[slot .. "_w"] = ui.advance(text_size, text) or ui.measure({ui.body(text_size, text)})
                            or ui.text_w(text, text_size)
                    end
                    return entry[slot .. "_w"]
                end
                if entry.shown then
                    local value_size = theme.row_text and (size - 1) or size * 0.9
                    local value_w = width_of("value", value_size, entry.shown)
                    events[#events + 1] = ass_text(right, y + (row_h - value_size * 1.2) / 2, value_size,
                        faint, entry.shown, {an = 9, clip = {x0 + pad, y, right + 4 * S, y + row_h}})
                    right = right - value_w - 10 * S
                end
                local label_end = x0 + pad + width_of("label", size, label)
                local detail_x, show_detail = right, false
                if entry.detail then
                    local detail_size = size * 0.78
                    detail_x = right - width_of("detail", detail_size, entry.detail)
                    -- the name always wins: a note that would touch it is left out (only in a very narrow window)
                    show_detail = detail_x - label_end >= 6 * S
                    if show_detail then
                        events[#events + 1] = ass_text(right, y + (row_h - detail_size * 1.2) / 2, detail_size,
                            faint, entry.detail, {an = 9, clip = {detail_x - 4 * S, y, right + 4 * S, y + row_h}})
                    end
                end
                events[#events + 1] = ass_text(x0 + pad, y + (row_h - size * 1.2) / 2, size, ink, label,
                    {clip = {x0, y, show_detail and detail_x - 3 * S or right, y + row_h}})
                local hit = {id = "row:" .. position, pos = position, x0 = x0, x1 = x1, y0 = y, y1 = y + row_h}
                if entry.star then -- a favorite mark: filled when set, outlined when not
                    local cx = x1 - pad - sb - 10 * S
                    local over = ui.hover_id == "row:" .. position and mouse_x and mouse_x >= cx - 14 * S
                        and mouse_x < cx + 14 * S
                    events[#events + 1] = ass_text(cx, y + row_h / 2, size * 1.05,
                        over and ink or entry.star.on and theme.accent or faint, entry.star.on and "★" or "☆", {an = 5})
                    hit.star_from, hit.star_to = cx - 14 * S, cx + 14 * S
                end
                if entry.remove then
                    events[#events + 1] = ass_text(x1 - pad - sb - 10 * S, y + row_h / 2, size * 1.15,
                        over_remove and theme.bad or faint, "×", {an = 5, bold = true})
                    hit.remove_from = remove_from
                end
                ui.hits[#ui.hits + 1] = hit
            end
        end
        area = {x0 = x0, x1 = x1, y0 = body, row_h = row_h, rows = rows, thumb = 0}
        if sb > 0 then
            local track = rows * row_h
            local thumb = math.max(14 * S, track * rows / #matches)
            local offset = (track - thumb) * (top - 1) / math.max(1, #matches - rows)
            area.thumb, area.thumb_y = thumb, body + offset
            events[#events + 1] = ass_rect(x1 - 8 * S, body + offset, x1 - 4 * S, body + offset + thumb, theme.dim,
                drag and 0x00 or 0x30)
            -- (wider than it looks, to be easy to grab)
            ui.hits[#ui.hits + 1] = {id = "scrollbar", scrollbar = true, x0 = x1 - 16 * S, x1 = x1, y0 = body, y1 = body + track}
        end
        local foot = body + rows * row_h + 2 * S
        if hint or counter_below then
            if hint then
                events[#events + 1] = ass_text(x0 + pad, foot, size * 0.8, theme.dim, hint,
                    {clip = {x0, foot, counter_below and x1 - pad - ui.text_w(counter, size * 0.8) - 8 * S or x1 - pad,
                        foot + row_h}})
            end
            if counter_below then
                events[#events + 1] = ass_text(x1 - pad - sb, foot, size * 0.8, theme.dim, counter, {an = 9})
            end
            foot = foot + row_h * 0.85
        end
        ui.notice_line(events, x0 + pad, foot, S, notice_lines, spec.notice_bad)
        if buttons then -- right-aligned (or in the middle), the last one first from the right
            local bx, by = x1 - pad, foot + (spec.notice and row_h * 0.85 + notice_extra or 0) + button_gap - 2 * S
            if centered then
                local total = -6 * S
                for _, button in ipairs(buttons) do total = total + button.w + 6 * S end
                bx = middle + total / 2
            end
            for index = #buttons, 1, -1 do
                local button = buttons[index]
                ui.button(events, "button:" .. button.id, bx - button.w, by, bx, by + button_h, button.text, S,
                    button.run, button.primary)
                bx = bx - button.w - 6 * S
            end
        end
        return events
    end

    screen.on_hover = function(hit)
        if hit and hit.pos and (hit.pos ~= pos or button_at) then
            pos, button_at = hit.pos, nil
            announce()
        end
    end

    screen.on_key = function(name, text)
        local base, modifiers = key_base(name)
        -- A typed character that arrives without its text (name only), or with Shift in its name: still text
        if (text == nil or text == "") and modifiers == "" and name:find("^[\194-\244][\128-\191]*$")
            and #utf8_chars(name) == 1 then
            text = name
        end
        if modifiers == "Shift+" and text and text ~= "" then modifiers = "" end
        if button_at then -- on the buttons: Left/Right between them, Enter presses, Up back to the rows
            if base == "LEFT" or base == "RIGHT" then
                button_at = math.max(1, math.min(#buttons, button_at + (base == "LEFT" and -1 or 1)))
                return ui.redraw()
            elseif name == "ENTER" or name == "KP_ENTER" then return buttons[button_at].run()
            elseif name == "UP" then button_at = nil; return ui.redraw()
            elseif name == "DOWN" then return
            end
        end
        if name == "DOWN" and buttons and (pos >= #matches or is_header(pos)) then
            button_at = #buttons -- (the last button is the one that finishes)
            ui.redraw()
        elseif name == "UP" then move(-1, true)
        elseif name == "DOWN" then move(1, true)
        elseif name == "PGUP" then move(-8)
        elseif name == "PGDWN" then move(8)
        elseif name == "HOME" then pos = 1; settle(); announce(); ui.redraw()
        elseif name == "END" then pos = #matches; settle(); announce(); ui.redraw()
        elseif name == "WHEEL_UP" or name == "WHEEL_DOWN" then
            local step = name == "WHEEL_UP" and -1 or 1
            if area and #matches > area.rows then scroll_to(top + 3 * step) else move(step) end
        elseif name == "ENTER" or name == "KP_ENTER" then activate(entry_at(pos))
        elseif base == "LEFT" or base == "RIGHT" then
            -- A row that has values changes them. Otherwise the arrows navigate only where the row says
            -- so: Right on a row that ends in ›, Left on a ‹ Back row; on any other row they do nothing.
            local entry = entry_at(pos)
            if not entry then return end
            if entry.star and base == "RIGHT" then
                entry.star.toggle(filter)
            elseif entry.cycle and entry.cycle(base == "LEFT" and -1 or 1, modifiers, filter) then
                return -- the row changed its value (and drew the list again)
            elseif base == "RIGHT" then
                if entry.opens or entry.text:find("›%s*$") then activate(entry) end
            elseif entry.text:find("^‹") then
                activate(entry)
            end
        elseif name == "DEL" then
            local entry = entry_at(pos)
            if entry and entry.remove then entry.remove() end
        elseif name == "ESC" then back_out()
        elseif name == "MBTN_RIGHT" or name == "MBTN_BACK" then leave()
        elseif name == "MBTN_LEFT" then
            local hit = ui.hit_at_mouse()
            if hit and hit.ghost then
                hit.ghost() -- (a faded menu: the one on the left goes back, the one on the right opens)
            elseif hit and hit.action then
                hit.action() -- (one of the buttons)
            elseif hit and hit.scrollbar then
                local _, y = ui.mouse()
                -- held by the thumb, it follows the pointer; elsewhere the thumb jumps there first
                drag = y >= area.thumb_y and y < area.thumb_y + area.thumb and y - area.thumb_y or area.thumb / 2
                drag_to(y)
            elseif hit and hit.pos then
                button_at = nil
                pos = hit.pos
                announce()
                local mouse_x = ui.mouse()
                local entry = entry_at(pos)
                if entry and entry.star and mouse_x and mouse_x >= hit.star_from and mouse_x < hit.star_to then
                    entry.star.toggle(filter)
                else
                    activate(entry, hit.remove_from and mouse_x and mouse_x >= hit.remove_from)
                end
            end
        elseif name == "BS" or name == "Ctrl+u" then
            if filter ~= "" then
                local chars = utf8_chars(filter)
                filter = name == "BS" and table.concat(chars, "", 1, #chars - 1) or ""
                refilter()
                announce()
                ui.redraw()
            end
        elseif text and text ~= "" and spec.filter ~= false and not text:find("%c") and modifiers == "" then
            filter = filter .. text
            refilter()
            announce()
            ui.redraw()
        end
    end

    -- for the faded menus around this one (and for the one built to be shown as one, which is not shown itself)
    screen.selected = function() return entry_at(pos) end
    screen.leave = leave
    screen.open_selected = function() activate(entry_at(pos)) end
    screen.title = spec.title
    screen.slide, screen.slide_from = spec.slide, spec.slide_from
    if spec.build_only then return screen end
    ui.show(screen)
end

---------------------------------------------------------------------------------------------
-- A number stepper. spec: title, value, min, max, step, big, fine, decimals, default, preview,
-- on_change(value) (live), apply(value) -> ok, err (Enter), cancel(), on_leave().
function ui.number(spec)
    local screen = {kind = "number", preview = spec.preview, on_leave = spec.on_leave}
    local value, buffer, notice = spec.value, nil, nil
    local function round(number)
        local factor = 10 ^ spec.decimals
        return math.floor(number * factor + 0.5) / factor
    end
    local function range_text()
        return feature.tr("Allowed: ") .. format_number(spec.min, spec.decimals) .. " to " .. format_number(spec.max, spec.decimals)
    end
    local function set(number)
        value = round(math.max(spec.min, math.min(spec.max, number)))
        buffer, notice = nil, nil
        if spec.on_change then spec.on_change(value) end
        ui.redraw()
    end
    local function nudge(direction, size) set(value + direction * size) end
    -- Default: the default value (for a look setting, "the theme's own", which spec.on_default then records)
    local function reset_default()
        set(spec.default)
        if spec.on_default then spec.on_default() end
    end
    local function typed(char)
        if char == "," then char = "." end
        if not char:match("^[%d%.]$") then return end
        if char == "." and buffer and buffer:find(".", 1, true) then return end
        buffer = (buffer or "") .. char
        if #buffer > 12 then buffer = buffer:sub(1, 12) end
        local number = tonumber(buffer)
        if number and number >= spec.min and number <= spec.max then
            notice = nil
            value = number
            if spec.on_change then spec.on_change(number) end
        elseif number then
            notice = range_text()
        end
        ui.redraw()
    end
    local function submit()
        local number = value
        if buffer then
            number = tonumber(buffer)
            if not number then notice = feature.tr("Type a number."); ui.redraw(); return end
            if number < spec.min or number > spec.max then notice = range_text(); ui.redraw(); return end
        end
        local ok, err = spec.apply(round(number))
        if not ok then notice = err; ui.redraw() end
    end
    local function step_for(modifiers)
        if modifiers:find("Shift", 1, true) then return spec.big end
        if modifiers:find("Ctrl", 1, true) then return spec.fine end
        return spec.step
    end

    screen.draw = function()
        local events = {}
        local _, _, S = window()
        local F = ui.F()
        local row_h, size, pad, small = 23 * S * F, 18 * S * F, 10 * S, 16 * S * F
        local line_h = small * 1.35
        local info = string.format(feature.tr("%s – %s   ·   default %s   ·   step %s"), format_number(spec.min, spec.decimals),
            format_number(spec.max, spec.decimals), spec.default_label or format_number(spec.default, spec.decimals),
            format_number(spec.step, spec.decimals))
        local hint = feature.tr("Shift: big   Ctrl: fine   R: default   or type a number")
        local default_text, cancel_text, apply_text = feature.tr("Default"), feature.tr("Cancel"), feature.tr("Apply")
        local button_w = (ui.measure({ui.body(small, default_text), ui.body(small, cancel_text), ui.body(small, apply_text)})
            or math.max(ui.text_w(default_text, small), ui.text_w(cancel_text, small), ui.text_w(apply_text, small))) + 24 * S
        local arrows_w = 164 * S * F -- the two arrows and the value between them
        local inner = math.max(
            ui.measure({ui.body(size, spec.title), ui.body(small, info), ui.body(small, hint),
                notice and ui.body(small, notice) or ui.body(small, "")})
            or math.max(ui.text_w(spec.title, size), ui.text_w(info, small), ui.text_w(hint, small)),
            3 * button_w + 12 * S, arrows_w)
        if spec.note then inner = math.max(inner, math.min(ui.text_w(spec.note, small), 340 * S)) end
        local note_lines = spec.note and ui.wrap_text(spec.note, small, inner, 3) or {}
        local arrow_w, arrow_h = 30 * S * F, 28 * S * F
        local content_h = pad + row_h + #note_lines * line_h + 4 * S + arrow_h + 4 * S + 2 * line_h + 8 * S + 24 * S * F
            + (notice and line_h + 4 * S or 0) + pad
        local notice_lines, notice_extra = ui.notice_lines(notice, S, ui.panel_width(inner + 2 * pad) - 2 * pad)
        local x0, y0, x1 = ui.frame(events, content_h + notice_extra, inner + 2 * pad)
        local cx = (x0 + x1) / 2
        local y = y0 + pad
        events[#events + 1] = ass_text(x0 + pad, y + (row_h - size * 1.2) / 2, size, theme.text, spec.title)
        y = y + row_h
        for _, line in ipairs(note_lines) do
            events[#events + 1] = ass_text(x0 + pad, y, small, theme.dim, line)
            y = y + line_h
        end
        y = y + 4 * S
        -- ◀ value ▶
        local function arrow(id, left_edge, pointing_left, action)
            local over = ui.hover_id == id
            local mid, middle = left_edge + arrow_w / 2, y + arrow_h / 2
            local tip, base = pointing_left and -6 or 6, pointing_left and 6 or -6
            events[#events + 1] = ass_poly({mid + tip * S, middle, mid + base * S, middle - 9 * S,
                mid + base * S, middle + 9 * S}, over and theme.accent or theme.text)
            ui.hits[#ui.hits + 1] = {id = id, x0 = left_edge, y0 = y, x1 = left_edge + arrow_w, y1 = y + arrow_h,
                action = action}
        end
        arrow("down", cx - 52 * S * F - arrow_w, true, function() nudge(-1, spec.step) end)
        arrow("up", cx + 52 * S * F, false, function() nudge(1, spec.step) end)
        local shown = buffer and (buffer .. "|") or format_number(value, spec.decimals)
        events[#events + 1] = ass_text(cx, y + arrow_h / 2, 22 * S * F, buffer and theme.accent or theme.text, shown,
            {an = 5, bold = true, clip = {cx - 50 * S * F, y - 4 * S, cx + 50 * S * F, y + arrow_h + 4 * S}})
        y = y + arrow_h + 4 * S
        events[#events + 1] = ass_text(cx, y, small, theme.dim, info, {an = 8})
        y = y + line_h
        events[#events + 1] = ass_text(cx, y, small, theme.dim, hint, {an = 8})
        y = y + line_h + 8 * S
        local gap, button_h = 6 * S, 24 * S * F
        local bx = cx - (3 * button_w + 2 * gap) / 2
        ui.button(events, "reset", bx, y, bx + button_w, y + button_h, default_text, S, function() reset_default() end)
        ui.button(events, "cancel", bx + button_w + gap, y, bx + 2 * button_w + gap, y + button_h, cancel_text, S, spec.cancel)
        ui.button(events, "apply", bx + 2 * (button_w + gap), y, bx + 3 * button_w + 2 * gap, y + button_h, apply_text, S,
            submit, true)
        ui.notice_line(events, x0 + pad, y + button_h + 4 * S, S, notice_lines, true)
        return events
    end

    screen.on_key = function(name, text)
        local base, modifiers = key_base(name)
        if base == "LEFT" or base == "DOWN" or base == "WHEEL_DOWN" then nudge(-1, step_for(modifiers))
        elseif base == "RIGHT" or base == "UP" or base == "WHEEL_UP" then nudge(1, step_for(modifiers))
        elseif base == "PGDWN" then nudge(-1, spec.big)
        elseif base == "PGUP" then nudge(1, spec.big)
        elseif name == "HOME" then set(spec.min)
        elseif name == "END" then set(spec.max)
        elseif name == "ENTER" or name == "KP_ENTER" then submit()
        elseif name == "ESC" or name == "MBTN_RIGHT" or name == "MBTN_BACK" then spec.cancel()
        elseif name == "MBTN_LEFT" or name == "MBTN_LEFT_DBL" then
            -- (a quick second click arrives as a double click: it steps again)
            local hit = ui.hit_at_mouse()
            if hit and hit.action then hit.action() end
        elseif name == "BS" then
            if buffer == nil then buffer = format_number(value, spec.decimals) end
            buffer = buffer:sub(1, -2)
            local number = tonumber(buffer)
            if number and number >= spec.min and number <= spec.max then
                value, notice = number, nil
                if spec.on_change then spec.on_change(number) end
            end
            ui.redraw()
        elseif name:match("^KP%d$") then typed(name:sub(3))
        elseif name == "KP_DEC" then typed(".")
        elseif text and (text == "r" or text == "R" or text == "к" or text == "К") then reset_default()
        elseif text and modifiers == "" and #text == 1 then typed(text)
        end
    end

    ui.show(screen)
end

---------------------------------------------------------------------------------------------
-- A color: a wheel (the hue around it, the saturation outwards), a brightness bar, some ready-made colors, and the
-- hex code, which can be typed too. The pointer picks on the wheel and the bar (click or drag); the keys are
-- Left/Right for the hue, Up/Down for the brightness, PgUp/PgDn for the saturation.
-- spec: title, note, start (the color now, RRGGBB), own (true: the setting is empty now), own_hex (the color when it
-- is empty), own_label ("theme's own"), on_change(hex), on_default() (empty again), apply(hex | "") -> true |
-- nil, err, cancel(), on_leave(), preview.
local color_presets = {"000000", "1B1F27", "3A414C", "6B7280", "A3ADBA", "E6E9EE", "FFFFFF", "E5484D", "FF8C42", "FFB454",
    "F2C94C", "7EE787", "A6E3A1", "2EC4B6", "89DCEB", "4DA3FF", "7C6CF2", "BD93F9", "FF7EDB", "F38BA8"}
local WHEEL_RINGS, WHEEL_SECTORS = 12, 72

-- hue 0-360, saturation and value 0-1 -> red, green, blue 0-255
function ui.hsv_rgb(h, s, v)
    local c = v * s
    local sector = (h % 360) / 60
    local x = c * (1 - math.abs(sector % 2 - 1))
    local m = v - c
    local r, g, b
    if sector < 1 then r, g, b = c, x, 0
    elseif sector < 2 then r, g, b = x, c, 0
    elseif sector < 3 then r, g, b = 0, c, x
    elseif sector < 4 then r, g, b = 0, x, c
    elseif sector < 5 then r, g, b = x, 0, c
    else r, g, b = c, 0, x end
    return math.floor((r + m) * 255 + 0.5), math.floor((g + m) * 255 + 0.5), math.floor((b + m) * 255 + 0.5)
end
function ui.rgb_hsv(r, g, b)
    r, g, b = r / 255, g / 255, b / 255
    local top, bottom = math.max(r, g, b), math.min(r, g, b)
    local delta = top - bottom
    local h = 0
    if delta > 0 then
        if top == r then h = 60 * (((g - b) / delta) % 6)
        elseif top == g then h = 60 * ((b - r) / delta + 2)
        else h = 60 * ((r - g) / delta + 4) end
    end
    return h, top > 0 and delta / top or 0, top
end
local atan2 = math.atan2 or math.atan
local function hex_rgb(hex)
    return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
end
local function swap_rb(hex) return hex:sub(5, 6) .. hex:sub(3, 4) .. hex:sub(1, 2) end

-- The wheel as ASS events: rings of small cells, each its own color, at the brightness `value` (the colors are made
-- darker themselves: a black layer over the wheel would show the full colors along its edge, where both are
-- anti-aliased). Each cell is drawn a little larger than it is (an outline of its own color), so no seam shows
-- between them. Behind the wheel, a faint halo in the menu's neutral color keeps it apart from the panel.
local function wheel_events(cx, cy, radius, value, halo, halo_w)
    local outer = radius + halo_w
    local events = {ui.rrect(cx - outer, cy - outer, cx + outer, cy + outer, outer, halo, 0x78, nil, nil, true)}
    for ring = 0, WHEEL_RINGS - 1 do
        local r0, r1 = radius * ring / WHEEL_RINGS, radius * (ring + 1) / WHEEL_RINGS
        -- (the outer ring stops short by its cells' outline, so the wheel ends exactly at its radius)
        if ring == WHEEL_RINGS - 1 then r1 = r1 - 0.8 end
        local saturation = (ring + 0.5) / WHEEL_RINGS
        for sector = 0, WHEEL_SECTORS - 1 do
            local a0, a1 = 2 * math.pi * sector / WHEEL_SECTORS, 2 * math.pi * (sector + 1) / WHEEL_SECTORS
            local r, g, b = ui.hsv_rgb((sector + 0.5) * 360 / WHEEL_SECTORS, saturation, value)
            local colour = string.format("%02X%02X%02X", b, g, r)
            events[#events + 1] = string.format(
                "{\\an7\\pos(0,0)\\bord0.8\\shad0\\1c&H%s&\\3c&H%s&\\p1}m %.1f %.1f l %.1f %.1f %.1f %.1f %.1f %.1f{\\p0}",
                colour, colour, cx + r0 * math.cos(a0), cy - r0 * math.sin(a0), cx + r1 * math.cos(a0), cy - r1 * math.sin(a0),
                cx + r1 * math.cos(a1), cy - r1 * math.sin(a1), cx + r0 * math.cos(a1), cy - r0 * math.sin(a1))
        end
    end
    return events
end

function ui.colour(spec)
    local screen = {kind = "colour", preview = spec.preview}
    local h, s, v = ui.rgb_hsv(hex_rgb(spec.start))
    local chosen_own, buffer, notice, dragging = spec.own, nil, nil, nil
    local notice_good -- (the notice is a confirmation, not a complaint)
    local selected -- the code is being edited and all of it is selected: the next key replaces it
    local exact = spec.start:upper() -- the code as it was typed, pasted or picked (so it is not rounded)
    local wheel_overlay, marker_overlay, wheel_key
    local geometry = {}

    local function clamp(value, low, high) return math.max(low, math.min(high, value)) end
    local function current_hex() return exact or string.format("%02X%02X%02X", ui.hsv_rgb(h, s, v)) end
    local function changed(keep_exact)
        if not keep_exact then exact = nil end
        chosen_own, buffer, notice, notice_good, selected = false, nil, nil, nil, nil
        if spec.on_change then spec.on_change(current_hex()) end
        ui.redraw()
    end
    local function set_hex(hex)
        local nh, ns, nv = ui.rgb_hsv(hex_rgb(hex))
        h, s, v = (ns > 0 and nv > 0) and nh or h, ns, nv
        exact = hex:upper()
        changed(true)
    end
    -- "#216330", "216330" or the short "263" (= 226633), with spaces around: the six digits, or nil
    local function parse_hex(text)
        local digits = tostring(text or ""):match("^%s*#?(%x+)%s*$")
        if digits and #digits == 3 then digits = digits:gsub(".", "%0%0") end
        if digits and #digits == 6 then return digits:upper() end
    end
    local function say(text, good)
        notice, notice_good = text, good
        ui.redraw()
    end
    -- the code goes to the clipboard (the confirmation comes at once; a failure replaces it)
    local function copy_hex()
        local text = "#" .. current_hex()
        say(feature.tr("Copied") .. " " .. text, true)
        if spec.copy then
            spec.copy(text, function(ok, err)
                if not ok and ui.screen == screen then say(err or feature.tr("Clipboard copy failed"), false) end
            end)
        end
    end
    local function paste_hex()
        local value, err
        if spec.paste then value, err = spec.paste() end
        if value == nil then say(err or feature.tr("Clipboard copy failed"), false); return end
        local hex = parse_hex(value)
        if not hex then say(feature.tr("The clipboard holds no hex color."), false); return end
        set_hex(hex)
    end
    -- a click on the code: it is edited, all of it selected (the first key replaces it; Esc leaves it as it was)
    local function begin_edit()
        buffer, selected, notice = current_hex(), true, nil
        ui.redraw()
    end
    local function release_overlays()
        for _, overlay in ipairs({wheel_overlay, marker_overlay}) do
            if overlay then overlay:remove() end
        end
        wheel_overlay, marker_overlay, wheel_key = nil, nil, nil
    end
    screen.on_leave = function() release_overlays(); if spec.on_leave then spec.on_leave() end end

    local function reset_default()
        chosen_own, buffer, notice, selected = true, nil, nil, nil
        exact = spec.own_hex:upper()
        local nh, ns, nv = ui.rgb_hsv(hex_rgb(spec.own_hex))
        h, s, v = (ns > 0 and nv > 0) and nh or h, ns, nv
        if spec.on_default then spec.on_default() end
        ui.redraw()
    end
    -- the pointer is on the wheel or the bar: the color is picked there
    local function pick_at(kind)
        local x, y = ui.mouse()
        if not x or not geometry.cx then return end
        if kind == "wheel" then
            local dx, dy = x - geometry.cx, geometry.cy - y
            local nh = math.deg(atan2(dy, dx)) % 360
            h, s = (dx == 0 and dy == 0) and h or nh, clamp(math.sqrt(dx * dx + dy * dy) / geometry.radius, 0, 1)
            if v < 0.05 then v = 0.5 end -- (a color picked on the wheel must show: it is not black)
        else
            v = clamp((x - geometry.bar_x0) / (geometry.bar_x1 - geometry.bar_x0), 0, 1)
        end
        changed()
    end
    local function submit()
        if buffer and #buffer == 3 then set_hex(parse_hex(buffer)) end -- (a short code: made six digits)
        if buffer and #buffer < 6 then
            notice = feature.tr("Type six hex digits.")
            ui.redraw()
            return
        end
        local ok, err = spec.apply(chosen_own and "" or current_hex())
        if not ok then notice = err; ui.redraw() end
    end

    screen.draw = function()
        local events = {}
        local width, height, S = window()
        local F = ui.F()
        local row_h, size, pad, small = 23 * S * F, 18 * S * F, 10 * S, 16 * S * F
        local line_h = small * 1.35
        local inner = 300 * S * F
        local hint = feature.tr("Drag on the wheel and the bar   ·   arrows: hue, brightness   ·   type or paste a hex code   ·   R: default")
        local hint_lines = ui.wrap_text(hint, small, inner, 3)
        local note_lines = spec.note and ui.wrap_text(spec.note, small, inner, 3) or {}
        local gap = 6 * S
        local cell = (inner - 9 * gap) / 10
        local bar_h, swatch_h, button_h = 18 * S * F, 28 * S * F, 24 * S * F
        local notice_lines, notice_extra = ui.notice_lines(notice, S, inner)
        local fixed = notice_extra + pad + row_h + #note_lines * line_h + 8 * S + bar_h + 10 * S + swatch_h + 10 * S + 2 * cell + gap
            + 10 * S + #hint_lines * line_h + 6 * S + button_h + (notice and line_h + 4 * S or 0) + pad + 12 * S
        local diameter = clamp(height * 0.94 - fixed - 10 * S, 90 * S, 170 * S * F)
        local radius = diameter / 2
        local content_h = fixed + diameter + 10 * S
        local x0, y0, x1 = ui.frame(events, content_h, inner + 2 * pad)
        local left = x0 + pad
        local cx = (x0 + x1) / 2
        local y = y0 + pad
        events[#events + 1] = ass_text(left, y + (row_h - size * 1.2) / 2, size, theme.text, spec.title)
        y = y + row_h
        for _, line in ipairs(note_lines) do
            events[#events + 1] = ass_text(left, y, small, theme.dim, line)
            y = y + line_h
        end
        y = y + 8 * S

        -- the wheel (drawn on overlays of its own: it does not change while the color does, so it is made once)
        local wheel_cy = y + radius
        geometry.cx, geometry.cy, geometry.radius = cx, wheel_cy, radius
        ui.hits[#ui.hits + 1] = {id = "wheel", x0 = cx - radius, y0 = wheel_cy - radius, x1 = cx + radius, y1 = wheel_cy + radius}
        y = y + diameter + 10 * S
        local value = math.floor(v * 100 + 0.5) / 100 -- (the wheel is made again only when the brightness changes)
        local key = string.format("%.1f|%.1f|%.1f|%d|%d|%.2f|%s", cx, wheel_cy, radius, width, height, value, theme.dim)
        if not wheel_overlay then
            wheel_overlay = mp.create_osd_overlay("ass-events")
            wheel_overlay.z = 901
            marker_overlay = mp.create_osd_overlay("ass-events")
            marker_overlay.z = 902
        end
        if key ~= wheel_key then
            wheel_key = key
            wheel_overlay.res_x, wheel_overlay.res_y = width, height
            wheel_overlay.data = table.concat(wheel_events(cx, wheel_cy, radius, value, theme.dim, 1.5 * S), "\n")
            wheel_overlay:update()
        end
        local marks = {}
        local px = cx + s * radius * math.cos(math.rad(h))
        local py = wheel_cy - s * radius * math.sin(math.rad(h))
        local ring = 7 * S
        local r, g, b = ui.hsv_rgb(h, s, v)
        marks[#marks + 1] = ui.rrect(px - ring, py - ring, px + ring, py + ring, ring,
            string.format("%02X%02X%02X", b, g, r), 0, v > 0.6 and s < 0.5 and "000000" or "FFFFFF", 2 * S, true)
        marker_overlay.res_x, marker_overlay.res_y = width, height
        marker_overlay.data = table.concat(marks, "\n")
        marker_overlay:update()

        -- the brightness bar
        local bar_x0, bar_x1 = left, left + inner
        geometry.bar_x0, geometry.bar_x1 = bar_x0, bar_x1
        local strips = 32
        for index = 0, strips - 1 do
            local sr, sg, sb = ui.hsv_rgb(h, s, (index + 0.5) / strips)
            local ax = bar_x0 + (bar_x1 - bar_x0) * index / strips
            local bx = bar_x0 + (bar_x1 - bar_x0) * (index + 1) / strips + 0.6
            events[#events + 1] = ass_poly({ax, y, bx, y, bx, y + bar_h, ax, y + bar_h}, string.format("%02X%02X%02X", sb, sg, sr))
        end
        local mark_x = bar_x0 + (bar_x1 - bar_x0) * v
        events[#events + 1] = ui.rrect(mark_x - 3 * S, y - 3 * S, mark_x + 3 * S, y + bar_h + 3 * S, 3 * S, "FFFFFF", 0, "000000", 1)
        ui.hits[#ui.hits + 1] = {id = "bar", x0 = bar_x0 - 4 * S, y0 = y - 4 * S, x1 = bar_x1 + 4 * S, y1 = y + bar_h + 4 * S}
        y = y + bar_h + 10 * S

        -- before and after, and the code
        local box = swatch_h
        events[#events + 1] = ui.rrect(left, y, left + box, y + box, 4 * S, swap_rb(spec.start), 0, theme.dim, 1)
        events[#events + 1] = ui.rrect(left + box + 4 * S, y, left + 2 * box + 4 * S, y + box, 4 * S,
            chosen_own and swap_rb(spec.own_hex) or string.format("%02X%02X%02X", b, g, r), 0, theme.dim, 1)
        -- the code: a field (the theme's own color has its code too). A click on it edits it; "Copy" copies it.
        local code = "#" .. (buffer or current_hex()) .. ((buffer and not selected) and "|" or "")
        local field_x0, field_x1 = left + 2 * box + 12 * S, left + inner
        local copy_label = feature.tr("Copy")
        local copy_x0 = field_x1 - (ui.text_w(copy_label, small) + 20 * S)
        local over_field, over_copy = ui.hover_id == "code", ui.hover_id == "code_copy"
        local lit = buffer or over_field
        events[#events + 1] = ui.rrect(field_x0, y, field_x1, y + box, 4 * S, theme.field or theme.panel, 0,
            lit and theme.accent or theme.dim, lit and 2 * S or 1)
        local text_x = field_x0 + 10 * S
        local code_w = ui.text_w(code, size) * 1.08
        if selected then
            events[#events + 1] = ui.rrect(text_x - 3 * S, y + 4 * S, text_x + code_w + 3 * S, y + box - 4 * S, 3 * S,
                theme.accent, 0x70)
        end
        events[#events + 1] = ass_text(text_x, y + box / 2, size, (buffer and not selected) and theme.accent
            or (chosen_own and theme.dim or theme.text), code, {an = 4, bold = true})
        if chosen_own and not buffer then -- (which color the code is: the theme's own, the menu's)
            local own_x = text_x + code_w + 12 * S
            if own_x + ui.text_w(spec.own_label, small) <= copy_x0 then
                events[#events + 1] = ass_text(own_x, y + box / 2, small, theme.dim, spec.own_label, {an = 4})
            end
        end
        events[#events + 1] = ass_text(field_x1 - 10 * S, y + box / 2, small, over_copy and theme.accent or theme.dim,
            copy_label, {an = 6})
        ui.hits[#ui.hits + 1] = {id = "code", x0 = field_x0, y0 = y, x1 = copy_x0, y1 = y + box, action = begin_edit}
        ui.hits[#ui.hits + 1] = {id = "code_copy", x0 = copy_x0, y0 = y, x1 = field_x1, y1 = y + box, action = copy_hex}
        y = y + box + 10 * S

        -- ready-made colors
        for index, hex in ipairs(color_presets) do
            local column, row = (index - 1) % 10, math.floor((index - 1) / 10)
            local ax, ay = left + column * (cell + gap), y + row * (cell + gap)
            local id = "preset:" .. index
            local over = ui.hover_id == id
            events[#events + 1] = ui.rrect(ax, ay, ax + cell, ay + cell, 4 * S, swap_rb(hex), 0,
                over and theme.accent or theme.dim, over and 2 * S or 1)
            ui.hits[#ui.hits + 1] = {id = id, x0 = ax, y0 = ay, x1 = ax + cell, y1 = ay + cell,
                action = function() set_hex(hex) end}
        end
        y = y + 2 * cell + gap + 10 * S
        for _, line in ipairs(hint_lines) do
            events[#events + 1] = ass_text(left, y, small, theme.dim, line)
            y = y + line_h
        end
        y = y + 6 * S

        local default_text, cancel_text, apply_text = feature.tr("Default"), feature.tr("Cancel"), feature.tr("Apply")
        local button_w = (inner - 2 * gap) / 3
        ui.button(events, "reset", left, y, left + button_w, y + button_h, default_text, S, reset_default)
        ui.button(events, "cancel", left + button_w + gap, y, left + 2 * button_w + gap, y + button_h, cancel_text, S, spec.cancel)
        ui.button(events, "apply", left + 2 * (button_w + gap), y, left + inner, y + button_h, apply_text, S, submit, true)
        ui.notice_line(events, left, y + button_h + 4 * S, S, notice_lines, not notice_good)
        return events
    end

    screen.on_move = function() if dragging then pick_at(dragging) end end
    screen.on_release = function() dragging = nil end
    screen.on_key = function(name, text)
        local base, modifiers = key_base(name)
        local step = modifiers:find("Shift", 1, true) and 10 or (modifiers:find("Ctrl", 1, true) and 1 or 3)
        if base == "LEFT" then h = (h - step) % 360; changed()
        elseif base == "RIGHT" then h = (h + step) % 360; changed()
        elseif base == "UP" or base == "WHEEL_UP" then v = clamp(v + step / 100, 0, 1); changed()
        elseif base == "DOWN" or base == "WHEEL_DOWN" then v = clamp(v - step / 100, 0, 1); changed()
        elseif base == "PGUP" then s = clamp(s + step / 100 * 1.5, 0, 1); changed()
        elseif base == "PGDWN" then s = clamp(s - step / 100 * 1.5, 0, 1); changed()
        elseif (name == "ENTER" or name == "KP_ENTER") and buffer then
            -- Enter while the code is edited: the code is taken and the editing ends (the window stays; Enter
            -- again, or Apply, closes it)
            local typed = buffer
            if typed == "" or typed == current_hex() then buffer, selected = nil, nil; ui.redraw() -- (nothing changed)
            elseif #typed == 6 or #typed == 3 then set_hex(parse_hex(typed))
            else say(feature.tr("Type six hex digits."), false) end
        elseif name == "ENTER" or name == "KP_ENTER" then submit()
        elseif name == "ESC" and buffer then buffer, selected, notice = nil, nil, nil; ui.redraw() -- (only the editing ends)
        elseif name == "ESC" or name == "MBTN_RIGHT" or name == "MBTN_BACK" then spec.cancel()
        elseif name == "Ctrl+c" or name == "Ctrl+C" or name == "Ctrl+INS" then copy_hex()
        elseif name == "Ctrl+v" or name == "Ctrl+V" or name == "Shift+INS" then paste_hex()
        elseif name == "MBTN_LEFT" or name == "MBTN_LEFT_DBL" then
            local hit = ui.hit_at_mouse()
            if hit and (hit.id == "wheel" or hit.id == "bar") then
                dragging = hit.id
                pick_at(hit.id)
            elseif hit and hit.action then
                hit.action()
            end
        elseif name == "BS" then
            if selected then buffer, selected = "", nil
            else
                if buffer == nil then buffer = current_hex() end
                buffer = buffer:sub(1, -2)
            end
            notice = nil
            ui.redraw()
        elseif text and (text == "r" or text == "R" or text == "к" or text == "К") and not buffer then reset_default()
        elseif text and modifiers == "" and #text == 1 and text:match("[%x#]") then
            if text ~= "#" then
                -- (a new code starts when all of the old one is selected, or when six digits are there already)
                local kept = (selected or #(buffer or "") >= 6) and "" or (buffer or "")
                buffer, selected = (kept .. text:upper()):sub(1, 6), nil
                if #buffer == 6 then
                    local typed = buffer
                    set_hex(typed)
                    buffer = typed
                end
            end
            ui.redraw()
        end
    end

    ui.show(screen)
end

---------------------------------------------------------------------------------------------
-- Key capture: the next key (or mouse button) pressed is the answer. spec: title, mouse (true: wait
-- for a mouse button instead of a key), done(key) -> true | nil, err, cancel().
function ui.capture(spec)
    local screen = {kind = "capture", on_leave = spec.on_leave}
    local notice
    screen.draw = function()
        local events = {}
        local _, _, S = window()
        local F = ui.F()
        local row_h, size, pad, small = 23 * S * F, 18 * S * F, 10 * S, 16 * S * F
        local prompt = feature.tr(spec.mouse and "Click the mouse button to use…" or "Press the key to use…")
        local hint = feature.tr(spec.mouse and "Any button, alone or with Shift / Ctrl / Alt" or "A key or a combination")
        local inner = ui.measure({ui.body(size, spec.title), ui.body(size * 1.1, prompt, true), ui.body(small, hint),
            ui.body(small, notice or "")})
            or math.max(ui.text_w(spec.title, size), ui.text_w(prompt, size * 1.1) * 1.15, ui.text_w(hint, small),
                notice and ui.text_w(notice, small) or 0)
        local prompt_h = size * 1.1 * 1.5
        local content_h = pad + row_h + prompt_h + small * 1.35 + (notice and small * 1.35 + 4 * S or 0) + pad
        local notice_lines, notice_extra = ui.notice_lines(notice, S, ui.panel_width(inner + 2 * pad) - 2 * pad)
        local x0, y0, x1 = ui.frame(events, content_h + notice_extra, inner + 2 * pad)
        local cx = (x0 + x1) / 2
        events[#events + 1] = ass_text(x0 + pad, y0 + pad + (row_h - size * 1.2) / 2, size, theme.text, spec.title)
        events[#events + 1] = ass_text(cx, y0 + pad + row_h, size * 1.1, theme.accent, prompt, {an = 8, bold = true})
        local y = y0 + pad + row_h + prompt_h
        events[#events + 1] = ass_text(cx, y, small, theme.dim, hint, {an = 8})
        ui.notice_line(events, x0 + pad, y + small * 1.35 + 4 * S, S, notice_lines, true)
        return events
    end
    screen.on_key = function(name, text)
        if name == "ESC" then spec.cancel(); return end
        local base = key_base(name) -- "Shift+MBTN_LEFT" -> "MBTN_LEFT"
        local is_mouse = mouse_events[base] ~= nil
        if spec.mouse then
            if not (is_mouse and base:find("^MBTN_") and not base:find("_DBL$")) then return end
        elseif is_mouse then
            return -- clicks and the wheel are not keys here
        end
        local ok, err = spec.done(name)
        if not ok then notice = err; ui.redraw() end
    end
    ui.show(screen)
end

---------------------------------------------------------------------------------------------
-- A text field with a cursor. spec: title, value, masked, note, submit(value) -> true | nil, err,
-- cancel(), paste() -> text | nil, err, browse(value, done) (optional: a Browse button; the window it
-- opens calls done(path) or done(nil, message)).
function ui.text(spec)
    local screen = {kind = "text", on_leave = spec.on_leave}
    local chars = utf8_chars(spec.value or "")
    local cursor = #chars
    local notice
    local browsing = false
    local text_peak -- the widest the box has been: it only grows while you type
    local function browse()
        if not spec.browse or browsing then return end
        browsing, notice = true, nil
        spec.browse(table.concat(chars), function(path, message)
            browsing = false
            if ui.screen ~= screen then return end -- the box was closed meanwhile
            if path then chars = utf8_chars(path); cursor = #chars; notice = nil
            elseif message then notice = message end
            ui.redraw()
        end)
        ui.redraw()
    end
    local function insert(str)
        for _, char in ipairs(utf8_chars(str)) do
            cursor = cursor + 1
            table.insert(chars, cursor, char)
        end
        notice = nil
        ui.redraw()
    end
    local function submit()
        local ok, err = spec.submit(table.concat(chars))
        if not ok then notice = err; ui.redraw() end
    end

    screen.draw = function()
        local events = {}
        local width, _, S = window()
        local F = ui.F()
        local row_h, size, pad, small = 23 * S * F, 18 * S * F, 10 * S, 16 * S * F
        local line_h = small * 1.35
        local typed = {}
        for index, char in ipairs(chars) do typed[index] = spec.masked and "*" or char end
        local typed_text = table.concat(typed)
        local base_w = ui.measure({ui.body(size, spec.title)}) or ui.text_w(spec.title, size)
        local cancel_text, apply_text = feature.tr("Cancel"), feature.tr("Apply")
        local browse_text, choosing_text = feature.tr("Browse…"), feature.tr("Choosing…")
        local button_w = (ui.measure({ui.body(small, cancel_text), ui.body(small, apply_text)})
            or math.max(ui.text_w(cancel_text, small), ui.text_w(apply_text, small))) + 24 * S
        local browse_w = spec.browse and ((ui.measure({ui.body(small, choosing_text), ui.body(small, browse_text)})
            or math.max(ui.text_w(choosing_text, small), ui.text_w(browse_text, small))) + 24 * S) or 0
        base_w = math.max(base_w, 2 * button_w + 6 * S + (spec.browse and browse_w + 14 * S or 0))
        local total_w = ui.measure({ui.body(size, typed_text)}) or ui.text_w(typed_text, size)
        local field_w = total_w + 20 * S -- room for the cursor
        text_peak = math.max(text_peak or 0, base_w, math.min(field_w, 600 * S))
        local panel_w = math.min(width * 0.94, math.max(text_peak + 2 * pad, width * (options.menu_width or 0) / 100))
        local inner_w = panel_w - 2 * pad
        local shown = {}
        for index, char in ipairs(chars) do shown[index] = spec.masked and "*" or char end
        -- characters per row, from the real average width of what is typed (a little less, so no row is cut)
        local per_char = #shown > 0 and total_w / #shown or size * 0.6
        local columns = math.max(8, math.floor((inner_w - 16 * S) / (per_char * 1.15)))
        if total_w <= inner_w - 14 * S then columns = #shown + 1 end -- it fits on one row
        local cursor_row = math.floor(cursor / columns) + 1
        local total_rows = math.max(math.floor(#shown / columns) + 1, cursor_row)
        local first_row = math.max(1, cursor_row - 3)
        local last_row = math.min(total_rows, first_row + 3)
        local visible = last_row - first_row + 1
        local note_lines = ui.wrap_text(spec.note or "", small, inner_w, 3)
        local field_row = size * 1.4
        local content_h = pad + row_h + #note_lines * line_h + 4 * S + visible * field_row + 8 * S
            + (notice and line_h + 4 * S or 0) + 8 * S + 24 * S * F + pad
        local notice_lines, notice_extra = ui.notice_lines(notice, S, ui.panel_width(panel_w) - 2 * pad)
        local x0, y0, x1 = ui.frame(events, content_h + notice_extra, panel_w)
        local y = y0 + pad
        events[#events + 1] = ass_text(x0 + pad, y + (row_h - size * 1.2) / 2, size, theme.text, spec.title)
        y = y + row_h
        for _, line in ipairs(note_lines) do
            events[#events + 1] = ass_text(x0 + pad, y, small, theme.dim, line)
            y = y + line_h
        end
        y = y + 4 * S
        events[#events + 1] = ui.rrect(x0 + pad, y, x1 - pad, y + visible * field_row + 8 * S, theme.sel_radius * S, theme.field, 0)
        for row = first_row, last_row do
            local from, to = (row - 1) * columns + 1, math.min(#shown, row * columns)
            local line_y = y + 4 * S + (row - first_row) * field_row
            local body
            if row == cursor_row then
                local before = cursor >= from and table.concat(shown, "", from, math.min(to, cursor)) or ""
                local after = cursor < to and table.concat(shown, "", math.max(from, cursor + 1), to) or ""
                body = escape(before) .. "{\\1c&H" .. theme.accent .. "&}|{\\1c&H" .. theme.text .. "&}" .. escape(after)
            else
                body = escape(from <= to and table.concat(shown, "", from, to) or "")
            end
            events[#events + 1] = ass_line(x0 + pad + 6 * S, line_y, size, theme.text, body,
                {clip = {x0 + pad, line_y, x1 - pad, line_y + field_row}})
        end
        y = y + visible * field_row + 8 * S
        if notice then
            ui.notice_line(events, x0 + pad, y + 2 * S, S, notice_lines, true)
            y = y + line_h + 4 * S + notice_extra
        end
        y = y + 8 * S
        if spec.browse then
            ui.button(events, "browse", x0 + pad, y, x0 + pad + browse_w, y + 24 * S * F,
                browsing and choosing_text or browse_text, S, browse)
        end
        ui.button(events, "cancel", x1 - pad - 2 * button_w - 6 * S, y, x1 - pad - button_w - 6 * S, y + 24 * S * F, cancel_text, S, spec.cancel)
        ui.button(events, "apply", x1 - pad - button_w, y, x1 - pad, y + 24 * S * F, apply_text, S, submit, true)
        return events
    end

    screen.on_key = function(name, text)
        local base, modifiers = key_base(name)
        if name == "ENTER" or name == "KP_ENTER" then submit()
        elseif name == "ESC" or name == "MBTN_RIGHT" or name == "MBTN_BACK" then spec.cancel()
        elseif name == "MBTN_LEFT" then
            local hit = ui.hit_at_mouse()
            if hit and hit.action then hit.action() end
        elseif name == "LEFT" then cursor = math.max(0, cursor - 1); ui.redraw()
        elseif name == "RIGHT" then cursor = math.min(#chars, cursor + 1); ui.redraw()
        elseif name == "HOME" then cursor = 0; ui.redraw()
        elseif name == "END" then cursor = #chars; ui.redraw()
        elseif name == "BS" then
            if cursor > 0 then table.remove(chars, cursor); cursor = cursor - 1; notice = nil; ui.redraw() end
        elseif name == "DEL" then
            if cursor < #chars then table.remove(chars, cursor + 1); notice = nil; ui.redraw() end
        elseif name == "Ctrl+u" then chars, cursor, notice = {}, 0, nil; ui.redraw()
        elseif name == "Ctrl+o" or name == "Ctrl+O" then browse()
        elseif name == "Ctrl+v" or name == "Ctrl+V" or name == "Shift+INS" then
            local pasted, err = spec.paste()
            if pasted == nil then notice = err; ui.redraw()
            else insert(pasted) end
        elseif text and text ~= "" and modifiers == "" and not text:find("%c") then insert(text)
        end
    end

    ui.show(screen)
end


-- A bug in a screen must not leave the menu half open: its keys taken, the picture dimmed. Whatever goes wrong while
-- the menu draws or takes a key, the menu is closed (and everything it changed put back) and the error is shown.
function ui.panic(where, err)
    local text = tostring(err):gsub("\n.*", "")
    mp.msg.error(string.format("menu %s: %s", where, tostring(err)))
    local previous = ui.screen
    ui.screen, runtime.menu_open = nil, false
    -- (what the screen drew on overlays of its own, as the color wheel, goes too)
    pcall(function() if previous and previous.on_leave then previous.on_leave() end end)
    pcall(function() if dim.stop then dim.stop() end end)
    pcall(function() ui.overlay:remove() end)
    pcall(function() mp.commandv("disable-section", ui.section) end)
    pcall(function() if ui.ime ~= nil then mp.set_property_native("input-ime", ui.ime) end end)
    pcall(function() preview_hide() end)
    -- (the target too: else the next menu, wanting the dim as before, would not fade it in again)
    pcall(function() dim.level, dim.target = 0, 0; dim_restore() end)
    pcall(function() mp.osd_message(feature.tr("Subtitle translate: the menu was closed by an error") .. ": " .. text, 8) end)
    pcall(function() ui.apply_look(); render(); update_hover() end)
end
for _, name in ipairs({"redraw", "on_key", "mouse_moved"}) do
    local inner = ui[name]
    ui[name] = function(...)
        local ok, err = pcall(inner, ...)
        if not ok then ui.panic(name, err) end
    end
end

-- what the other files use
shared.key_base, shared.ui = key_base, ui
