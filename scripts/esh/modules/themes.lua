-- The menu themes (General > Menu theme): the colors and the shape of each look of the settings menu and of the
-- panel of Detailed mode. Data only: ui.lua copies the one in use into `theme` (ui.apply_look) every time the menu
-- is drawn, so a change here (or in the settings) shows at once. To add a theme, add an entry here, and its name to
-- `menu_theme` in main.lua (the check of the value) and in the list of themes in settings.lua.
--   mpv:      like mpv's own menus (console.lua): a black, partly see-through box, the selected row a white bar
--   classic:  the first look of this menu: a dark panel with a thin border, a blue selection, orange accents; the
--             biggest of the themes (bigger text, taller rows)
--   vibe:     a soft panel (one shape, fill and border), a soft selection, orange accents; like uosc in its rows (thin
--             lines, a bar beside the selected row, chevrons) but with its own colors and corners
--   uosc:     like the menus of uosc
-- Besides colors, a look can set: outline, outline_w, outline_inline (a border, and whether it is drawn inside the
-- panel), radius, soft_corners, sel_radius, button_radius, and the layout: unit (scale of everything), row_factor,
-- row_text, row_gap, min_width, pad_x, pad_y, row_lines, select_bar (true, or "accent"), chevrons.
-- Loaded by ui.lua.
local shared = ...
local feature = shared.feature
local ui = feature.ui
local bgr = feature.bgr

ui.looks = {
    mpv = {panel = bgr("000000"), panel_alpha = 0x50, radius = 7,
        sel = bgr("FFFFFF"), sel_text = bgr("222222"), sel_dim = bgr("666666"), sel_radius = 4,
        text = bgr("FFFFFF"), dim = bgr("B4B4B4"), faint = bgr("8C8C8C"), accent = bgr("3AA0FF"),
        button = bgr("3C3C3C"), button_hover = bgr("5A5A5A"), button_radius = 5,
        primary = bgr("FFFFFF"), primary_hover = bgr("E2E2E2"), primary_text = bgr("222222"), field = bgr("222222"),
        good = bgr("7EE787"), bad = bgr("F2777A")},
    classic = {panel = bgr("1E2127"), panel_alpha = 0x10, outline = bgr("3A414C"), outline_w = 2, radius = 0,
        sel = bgr("2F6FDB"), sel_text = bgr("F2F4F7"), sel_dim = bgr("C9D6F5"), sel_radius = 0,
        text = bgr("F2F4F7"), dim = bgr("98A2AE"), faint = bgr("7B8594"), accent = bgr("FFB454"),
        button = bgr("3A3F48"), button_hover = bgr("505764"), button_radius = 0,
        primary = bgr("2F6FDB"), primary_hover = bgr("4A85EA"), primary_text = bgr("F2F4F7"), field = bgr("15181D"),
        good = bgr("7EE787"), bad = bgr("FF7B72"),
        -- (the biggest of the themes: a quarter bigger all through, and rows taller than uosc's; square and flat)
        unit = 1.25, row_factor = 1.4, min_width = 280, pad_x = 12, pad_y = 8},
    -- Like uosc (https://github.com/tomasklaen/uosc), with its default colors: a black panel, rounded 4, a selection that is
    -- white at 15% (as a solid color) with a white bar on its left, a chevron on the rows that open a menu, thin lines
    -- between rows, rows of a menu all as wide as the widest, and its blue for what matched.
    uosc = {panel = bgr("000000"), panel_alpha = 0x00, radius = 8.4,
        sel = bgr("272727"), sel_text = bgr("FFFFFF"), sel_dim = bgr("9A9A9A"), sel_radius = 2,
        text = bgr("FFFFFF"), dim = bgr("808080"), faint = bgr("595959"), accent = bgr("69C5FF"),
        button = bgr("262626"), button_hover = bgr("3A3A3A"), button_radius = 3,
        primary = bgr("FFFFFF"), primary_hover = bgr("E0E0E0"), primary_text = bgr("000000"), field = bgr("1A1A1A"),
        good = bgr("A5E075"), bad = bgr("FF616E"),
        row_lines = 0.043, select_bar = true, chevrons = true,
        row_factor = 1.39, row_text = 0.48, row_gap = 1, min_width = 232, pad_x = 12.67, pad_y = 3.3, unit = 1.125},
    -- (soft_corners: the corner curve this panel always had, tighter than a quarter circle. The radius is the one
    -- Detailed mode used at its default size: 0.4 of the 24-point text.)
    vibe = {panel = bgr("1B1F27"), panel_alpha = 0x14, outline = bgr("3A414C"), outline_w = 1.5, outline_inline = true,
        radius = 9.6, soft_corners = true,
        sel = bgr("2D3545"), sel_text = bgr("FFFFFF"), sel_dim = bgr("A3ADBA"), sel_radius = 4,
        text = bgr("E6E9EE"), dim = bgr("A3ADBA"), faint = bgr("7B8594"), accent = bgr("FFB454"),
        button = bgr("2A303B"), button_hover = bgr("3A414C"), button_radius = 5,
        primary = bgr("FFB454"), primary_hover = bgr("FFC273"), primary_text = bgr("1B1F27"), field = bgr("14171D"),
        good = bgr("7EE787"), bad = bgr("FF7B72"),
        -- (a step toward uosc: thin lines between roomier rows, a bar beside the selected row and chevrons on the rows
        -- that open a menu; but with its own soft panel, tinted selection and an orange bar, and the size of mpv's text)
        row_lines = 0.05, select_bar = "accent", chevrons = true,
        row_factor = 1.3, min_width = 250, pad_x = 12, pad_y = 5},
}
