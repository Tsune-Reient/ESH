-- The colors of the playback UI in use (General > Menu appearance > Colors > Color theme > Match the UI).
-- Finds which UI script is installed (the same rules as modules/slide.lua), reads its settings the way the UI
-- reads them itself (script-opts/<name>.conf, then --script-opts), and turns them into a color theme for ui.lua:
--   feature.ui_colors()  ->  {name = "ModernZ", panel = "000000", text = ..., accent = ...} (written red, green,
--                            blue like ui.schemes), or nil when there is nothing to match
-- A UI that has a look of its own in this menu (uosc) or none (mpv's OSC, tethys) only gives the colors that
-- were set in its settings: left as they are, its own look is already right. ModernZ and ModernX have no menus
-- of their own (their menus are mpv's), so their colors, defaults included, are what makes the menu match.
-- Loaded by ui.lua the first time the color theme "Match the UI" is used.
local shared = ...
local mp, utils, feature = shared.mp, shared.utils, shared.feature

---------------------------------------------------------------------------------------------
-- Reading another script's settings (as in modules/slide.lua)

-- Lua's io.open takes paths in the ANSI code page on Windows, so a config folder with characters outside it
-- cannot be opened that way; cmd.exe can read it.
local function read_text_file(path)
    local file = io.open(path, "rb")
    if file then
        local content = file:read("*a")
        file:close()
        return content
    end
    if mp.get_property("platform") == "windows" and path:find("[\128-\255]") then
        local result = mp.command_native({name = "subprocess", playback_only = false, capture_stdout = true,
            args = {"cmd", "/c", "type", (path:gsub("/", "\\"))}})
        if result and result.status == 0 then return result.stdout end
    end
end

-- The settings of a script as it would read them itself: script-opts/<file>, then --script-opts (`<id>-name=value`).
local function read_conf(file, id)
    local values = {}
    local path = mp.find_config_file("script-opts/" .. file)
    local content = path and read_text_file(path)
    if content then
        content = content:gsub("^\239\187\191", "") -- UTF-8 byte order mark (Windows editors add one)
        for line in content:gmatch("[^\r\n]+") do
            local key, value = line:match("^%s*([%w_%-]+)%s*=%s*(.-)%s*$")
            if key then values[key] = value end
        end
    end
    for key, value in pairs(mp.get_property_native("options/script-opts", {})) do
        if key:sub(1, #id + 1) == id .. "-" then values[key:sub(#id + 2)] = value end
    end
    return values
end

-- A color as six hex digits (upper case, red, green, blue), from #RRGGBB, RRGGBB or #RGB; nil if it is none
local function hex(value)
    if type(value) ~= "string" then return nil end
    local digits = value:gsub("^[\"']", ""):gsub("[\"']$", ""):gsub("^#", ""):upper()
    if #digits == 3 then digits = digits:gsub("(.)", "%1%1") end
    if digits:find("^%x%x%x%x%x%x$") then return digits end
end

---------------------------------------------------------------------------------------------
-- Finding the UI (the rules of modules/slide.lua: the script files in mpv's `scripts` folder, by their name)

local function script_names()
    local found = {}
    local function note(path)
        local name = path:match("([^/\\]+)$") or path
        found[#found + 1] = {name = name:gsub("%.lua$", ""):gsub("%.js$", ""):lower(), path = path}
    end
    local folder = mp.find_config_file("scripts")
    for _, kind in ipairs({"files", "dirs"}) do
        for _, name in ipairs(folder and utils.readdir(folder, kind) or {}) do
            if kind == "dirs" or name:lower():match("%.lua$") then note(utils.join_path(folder, name)) end
        end
    end
    for _, path in ipairs(mp.get_property_native("options/scripts") or {}) do note(path) end
    return found
end

local function head_of(path)
    local info = utils.file_info(path)
    if info and info.is_dir then path = utils.join_path(path, "main.lua") end
    return (read_text_file(path) or ""):sub(1, 4000):lower()
end

-- "uosc", "modernz", "modernx", "modernx-zydezu", "tethys", "osc" or the name of another UI; nil: none
local function detect()
    local scripts = script_names()
    local function find(pattern)
        for _, script in ipairs(scripts) do
            if script.name:find(pattern) then return script end
        end
    end
    if find("^uosc") then return "uosc" end
    if find("modernz") then return "modernz" end
    local modernx = find("modernx") or find("modern%-x")
    if modernx then
        if head_of(modernx.path):find("zydezu", 1, true) or mp.find_config_file("script-opts/modernx.conf") then
            return "modernx-zydezu"
        end
        return "modernx"
    end
    if find("tethys") then return "tethys" end
    if find("^oscc") then return "oscc" end
    if find("progressbar") then return "progressbar" end
    if find("mfpbar") then return "mfpbar" end
    if find("^modern$") or find("^mpv%-osc%-modern") or find("^osc%-modern") then return "modern" end
    if find("^osc$") then return "osc" end
    if mp.get_property_bool("osc", true) then return "osc" end
end

---------------------------------------------------------------------------------------------
-- What each UI sets

local ui_names = {uosc = "uosc", modernz = "ModernZ", modernx = "ModernX", ["modernx-zydezu"] = "ModernX", tethys = "tethys",
    osc = "mpv", oscc = "oscc", progressbar = "progressbar", mfpbar = "mfpbar", modern = "modern"}

-- Colors that follow from the few a UI sets: the others of the menu are worked out from them, as for any color theme.
local function build(name, panel, text, accent)
    local ui = feature.ui
    local scheme = {name = name, panel = panel, text = text}
    if panel and text then scheme.dim = ui.mix(text, panel, 0.4) end
    if accent then
        scheme.accent = accent
        scheme.selection = ui.mix(panel or "000000", accent, 0.3)
    elseif panel and text then
        scheme.selection = ui.mix(panel, text, 0.15)
    end
    if panel and text then scheme.button = ui.mix(panel, text, 0.12) end
    return scheme
end

local readers = {}

-- uosc: `color=foreground=ffffff,foreground_text=000000,background=000000,background_text=ffffff,curtain=111111,
-- success=a5e075,error=ff616e`. Its menu is the "uosc" menu theme, which has those defaults: only what was set counts.
function readers.uosc()
    local conf = read_conf("uosc.conf", "uosc")
    if not conf.color then return nil end
    local set = {}
    for key, value in conf.color:gmatch("([%w_]+)=(%x+)") do set[key] = hex(value) end
    local ui = feature.ui
    local panel, text = set.background, set.background_text
    local scheme = {name = "uosc", panel = panel, text = text, good = set.success, bad = set.error}
    local base_panel, base_text = panel or "000000", text or "FFFFFF"
    if panel or text then scheme.dim = ui.mix(base_text, base_panel, 0.5) end
    -- a selection is the foreground at 15% over the panel; the foreground itself is white unless set
    if set.foreground or panel then scheme.selection = ui.mix(base_panel, set.foreground or "FFFFFF", 0.15) end
    if set.foreground and set.foreground ~= "FFFFFF" then scheme.accent = set.foreground end
    return scheme
end

-- ModernZ and ModernX: the OSC's own colors (their menus are mpv's): the bar's color, the title's, the seekbar's.
local function modern(file, id, name, defaults)
    local conf = read_conf(file, id)
    local panel = hex(conf.osc_color) or defaults.osc
    local text = hex(conf.title_color) or defaults.title
    local accent = hex(conf.seekbarfg_color) or defaults.accent
    return build(name, panel, text, accent)
end
function readers.modernz()
    return modern("modernz.conf", "modernz", "ModernZ", {osc = "000000", title = "FFFFFF", accent = "FF8232"})
end
function readers.modernx()
    -- (cyl0's ModernX: its own defaults are not known here, so only what the settings say counts besides black and white)
    return modern("modernx.conf", "modernx", "ModernX", {osc = "000000", title = "FFFFFF"})
end
readers["modernx-zydezu"] = function()
    return modern("modernx.conf", "modernx", "ModernX", {osc = "000000", title = "FFFFFF", accent = "1D96F5"})
end

-- mpv's own OSC (and its copies): background_color and title_color, since mpv 0.38. Black and white by default,
-- which is what the mpv menu theme is: only what was set counts.
function readers.osc()
    local conf = read_conf("osc.conf", "osc")
    local panel, text = hex(conf.background_color), hex(conf.title_color)
    if not panel and not text then return nil end
    return build("mpv", panel, text, nil)
end

-- tethys: tethys.conf, colors as six hex digits (seekbarFgColor, windowBarColor); only what was set counts.
function readers.tethys()
    local conf = read_conf("tethys.conf", "tethys")
    local accent, panel = hex(conf.seekbarFgColor), hex(conf.windowBarColor)
    if not accent and not panel then return nil end
    return build("tethys", panel, panel and "FFFFFF" or nil, accent)
end

---------------------------------------------------------------------------------------------

local cache, cached_at
-- The color theme of the UI in use, or nil. Worked out again when the settings of the UI may have changed (the menu
-- asks on every drawing, so it is remembered for a moment).
function feature.ui_colors()
    local now = mp.get_time()
    if cached_at and now - cached_at < 1.5 then return cache end
    cached_at = now
    local name = detect()
    feature.ui_name = name and ui_names[name] or nil
    local reader = name and readers[name]
    local ok, scheme = pcall(function() return reader and reader() end)
    if not ok then
        mp.msg.warn("colors of the UI: " .. tostring(scheme))
        scheme = nil
    end
    cache = scheme
    if scheme then
        scheme.id = "ui"
        -- the name shown in the menu is the UI's
        feature.ui_name = scheme.name
    end
    return cache
end

