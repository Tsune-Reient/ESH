-- Subtitle browser: a window of its own (subtitle_browser/subtitle_browser.py, Python 3 with pywebview) that lists
-- every line of a subtitle track with timestamps, follows playback, searches, seeks, copies lines and shows the
-- other tracks at the same moment without switching the track in the player (docs/Subtitle-browser.md).
-- The window talks to mpv over its JSON IPC. It is drawn in the look of the menu (Menu theme and Menu
-- appearance: colors and font), which it follows live, and its texts are in the menu language.
-- Loaded by main.lua the first time the window is asked for; replaces feature.subtitle_browser.
local shared = ...
local mp, utils, options, feature, sys = shared.mp, shared.utils, shared.options, shared.feature, shared.sys
shared.need("ui") -- the menu's look
local ui = shared.ui
local unpack = unpack or table.unpack -- (Lua 5.2 builds of mpv)

local THEME_PROPERTY = "user-data/esh/browser-theme" -- (sbrowser/app.py observes it)
local OPTIONS_PROPERTY = "user-data/esh/browser-options" -- (so does it: the second column's automatic choice)
local token, running, python, python_setting, sent = nil, false, nil, nil, nil

-- The window's look (the menu's, or its own) as the window's palette (sbrowser/ui.html, by role): "#RRGGBB" colors and the font family.
-- Everything the menu has is taken as it is (panel, text box, texts, selection, buttons, primary button for a
-- toggle that is on, border, lines between rows); what the menu has no color for is mixed from them.
local function palette()
    local t = ui.browser_look() -- (the menu's look in use, unless the window has a look of its own: Subtitle browser > Appearance)
    local function hex(colour) return "#" .. feature.bgr(colour) end
    local panel = t.panel
    return {BG = hex(panel), PANEL = hex(panel), FIELD = hex(t.field), TEXT = hex(t.text), DIM = hex(t.dim),
        FAINT = hex(t.faint), ACCENT = hex(t.accent), BAD = hex(t.bad),
        SEL = hex(t.sel), SEL_TEXT = hex(t.sel_text), SEL_DIM = hex(t.sel_dim), SEL_IDLE = hex(ui.mix(panel, t.text, 0.14)),
        BUTTON = hex(t.button), BUTTON_HOVER = hex(t.button_hover), ON = hex(t.primary), ON_TEXT = hex(t.primary_text),
        BORDER = hex(t.outline or t.button), LINE = hex(t.line_colour or ui.mix(panel, t.text, 0.06)),
        CURRENT = hex(ui.mix(panel, t.accent, 0.18)), ALT = hex(ui.mix(t.text, t.accent, 0.3)),
        MATCH = hex(ui.mix(panel, "00C8FF", 0.4)), -- (yellow)
        RADIUS = t.radius, BUTTON_RADIUS = t.button_radius, SEL_RADIUS = t.sel_radius, -- (pixels at 720p)
        FONT = t.font,
        -- the text size, in % of the window's own (that is what Ctrl+wheel in the window sets): a look of its own only
        SCALE = options.subtitle_browser_follow_theme == false and options.subtitle_browser_font_size or 100}
end

-- Called by ui.apply_look whenever the menu's look is worked out (a setting applied, a look previewed, the menu
-- drawn): the window gets the palette when it differs from what it has.
function feature.subtitle_browser_look()
    if not running then return end
    local colours = palette()
    local signature = utils.format_json(colours)
    if signature ~= sent then
        sent = signature
        mp.set_property_native(THEME_PROPERTY, colours)
    end
end
-- (called by apply_settings: the menu's look may have changed)
function feature.subtitle_browser_restyle() ui.apply_look(); feature.subtitle_browser_options() end

-- What the window needs of the settings: whether the second column may open by itself (docs/Subtitle-browser.md)
local function window_options()
    return {auto_second = options.subtitle_browser_auto_second ~= false,
        any_layout = options.any_keyboard_layout == true}
end
local options_sent
function feature.subtitle_browser_options()
    if not running then return end
    local data = window_options()
    local signature = utils.format_json(data)
    if signature ~= options_sent then
        options_sent = signature
        mp.set_property_native(OPTIONS_PROPERTY, data)
    end
end

-- The window talks to mpv over the JSON IPC server: the user's if one is set, otherwise one of this mpv.
local function ipc_path()
    local path = mp.get_property("input-ipc-server", "")
    if path ~= "" then return path end
    local name = "mpv-subtitle-browser-" .. tostring(utils.getpid())
    if sys.windows then
        path = "\\\\.\\pipe\\" .. name
    else
        local dir = os.getenv("XDG_RUNTIME_DIR")
        path = utils.join_path((dir and dir ~= "") and dir or sys.temporary_root(), name .. ".sock")
    end
    mp.set_property("input-ipc-server", path)
    return path
end

-- A Python 3 interpreter, found once (again when its setting changes): a list of arguments, or nil.
local function find_python()
    if python and python_setting == options.subtitle_browser_python then return python end
    local candidates
    if options.subtitle_browser_python ~= "" then
        candidates = {{options.subtitle_browser_python}}
    elseif sys.windows then
        -- pythonw has no console window; py is the launcher from python.org
        candidates = {{"pythonw"}, {"pyw", "-3"}, {"python"}, {"py", "-3"}}
    else
        candidates = {{"python3"}, {"python"}}
    end
    for _, command in ipairs(candidates) do
        local probe = {unpack(command)}
        probe[#probe + 1] = "-c"
        probe[#probe + 1] = "import sys; sys.exit(0 if sys.version_info[0] >= 3 else 1)"
        if sys.run(probe) then
            python, python_setting = command, options.subtitle_browser_python
            return command
        end
    end
end

local function last_line(text)
    local last = ""
    for line in tostring(text or ""):gmatch("[^\r\n]+") do last = line end
    return last
end

local function open()
    if running then
        mp.commandv("script-message", "subtitle-browser-window", "show")
        return
    end
    local script = utils.join_path(mp.get_script_directory() or "", "subtitle_browser/subtitle_browser.py")
    if not utils.file_info(script) then
        shared.report(feature.tr("Subtitle browser: subtitle_browser.py not found") .. " (" .. script .. ")")
        return
    end
    local command = find_python()
    if not command then
        shared.report(feature.tr("Subtitle browser: Python 3 not found (set its command in the settings: Advanced › Subtitle browser)"))
        return
    end
    ui.apply_look()
    sent = utils.format_json(palette())
    options_sent = utils.format_json(window_options())
    mp.set_property_native(OPTIONS_PROPERTY, window_options())
    local args = {unpack(command)}
    for _, arg in ipairs({script, "--ipc=" .. ipc_path(), "--lang=" .. options.ui_language,
        "--theme=" .. sent}) do args[#args + 1] = arg end
    running = true
    token = mp.command_native_async(sys.process(args, {capture_stdout = false}), function(success, result, err)
        running, token = false, nil
        if not success then
            shared.report(feature.tr("Subtitle browser: could not start") .. " (" .. tostring(err) .. ")")
        elseif result and result.status ~= 0 and not result.killed_by_us then
            mp.msg.warn("subtitle browser exited with status " .. tostring(result.status) .. " " .. tostring(result.stderr or ""))
            if result.status == 3 then -- (subtitle_browser.py: no pywebview)
                shared.report(feature.tr("Subtitle browser: pywebview is missing (pip install pywebview; Arch/CachyOS: sudo pacman -S python-pywebview; Debian/Ubuntu: python3-webview)"))
            else
                shared.report(feature.tr("Subtitle browser:") .. " " .. last_line(result.stderr))
            end
        end
    end)
end

local function close()
    -- (not "subtitle-browser": that is the key binding's name, and a binding hears script messages of its name too)
    if running then mp.commandv("script-message", "subtitle-browser-window", "close") end
end

-- action: "toggle", "open" (or bring to the front) or "close"
function feature.subtitle_browser(action)
    if action == "close" or (action == "toggle" and running) then close() else open() end
end

mp.register_event("shutdown", function()
    if token then mp.abort_async_command(token) end
end)
