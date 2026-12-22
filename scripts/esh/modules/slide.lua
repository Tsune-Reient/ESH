-- Subtitle slide: raises the subtitles when the playback bar appears and lowers them when it hides
-- (like PotPlayer), by animating mpv's own `sub-pos` (docs/Features.md, "Subtitle slide"). Nothing else about
-- the subtitles changes. The bar that is followed is found by itself: the UI script installed in
-- mpv's `scripts` folder, or mpv's built-in OSC. Known UIs: mpv's OSC and its forks (the thumbfast
-- one), uosc, ModernZ, ModernX (cyl0 and zydezu), modern (maoiscat), tethys, oscc, progressbar, mfpbar.
-- See "The UIs" below for how each one is followed.
--
-- UIs that raise the subtitles themselves (ModernZ, ModernX by zydezu, tethys, the OSC with
-- sub_margins) are not slid by this module, but the subtitle still holds still while the pointer
-- is on a word (Subtitle slide > Hold under pointer, and only while Hover translation is on): what
-- the UI does to sub-pos meanwhile is applied afterwards. Their raised position is also kept out of
-- the saved state (watch-later), as for the slide itself.
--
-- Loaded by main.lua when Subtitle slide is on; replaces feature.slide_apply and feature.slide_hover.
local shared = ...
local mp, utils, feature = shared.mp, shared.utils, shared.feature
local main_options, runtime = shared.options, shared.state

-- The settings of this module are the script's `slide_<name>` settings; `options.name` reads them live.
local options = setmetatable({}, {__index = function(_, name) return main_options["slide_" .. name] end})

local active_property = "user-data/esh/slide_active" -- (true while the slide is on, for other scripts that want to stand aside)
local function set_active(value)
    mp.set_property_native(active_property, value)
end
local startup_pos = mp.get_property_number("sub-pos", 100)
local base = startup_pos                            -- the user's own sub-pos, bar hidden
local offset, target = 0, 0                         -- raised by, in sub-pos units
local sent = {}                                     -- recent sub-pos values written by us
local moving, anim_timer, anim_from, anim_start
local settle_timer, grace_timer
local hovering, media_type = false, nil
local running = false                                   -- Subtitle slide is on
local model                                         -- how the UI in use is followed (see below)
local update

---------------------------------------------------------------------------------------------
-- Moving the subtitles

local function set_moving(value)
    if moving == value then return end
    moving = value
    -- main.lua only moves the translation along while the subtitle slides, and rebuilds the word areas when it stops
    runtime.slide_moving = value
    if shared.render then shared.render() end
end

-- mpv saves `sub-pos` with the playback state (save-position-on-quit, quit-watch-later), and the
-- quit command writes that state itself, before any script can react. So while the subtitles are
-- raised, `sub-pos` is taken out of watch-later-options and put back once they are down again:
-- a raised value is never saved, and the real one still is whenever the bar is hidden.
-- The same is done for a UI that raises the subtitles itself (see track_ui), for `sub-pos` and,
-- where that is what it changes (tethys), `sub-margin-y`.
-- (feature.keep_out_of_saved_state is in main.lua: the menu's dim keeps contrast and brightness out the same way,
-- so both go through one list)
local kept_out = {} -- the properties this module keeps out of watch-later-options right now
local function keep_out_of_saved_state(raised, name)
    name = name or "sub-pos"
    kept_out[name] = raised or nil
    feature.keep_out_of_saved_state(raised, name)
end

local function note_sent(value)
    local now = mp.get_time()
    sent[#sent + 1] = {value = value, time = now}
    while sent[1] and now - sent[1].time > 0.5 do table.remove(sent, 1) end
end

local function apply()
    local raised = offset ~= 0
    local value = math.min(150, math.max(0, base - offset)) -- sub-pos range
    note_sent(value)
    if raised then keep_out_of_saved_state(true) end  -- before the first raised value is set
    mp.set_property_number("sub-pos", value)
    if not raised then keep_out_of_saved_state(false) end -- after the real value is back
end

local function step()
    local progress = (mp.get_time() - anim_start) / options.duration
    if progress >= 1 then
        offset = target
        apply()
        anim_timer:kill()
        anim_timer = nil
        set_moving(false)
        return
    end
    local eased = 1 - (1 - progress) ^ 3
    offset = anim_from + (target - anim_from) * eased
    apply()
end

local function slide_to(new_target)
    if new_target == target or (new_target ~= 0 and math.abs(new_target - target) < 0.01) then return end
    target = new_target
    if options.duration <= 0 then
        offset = target
        apply()
        set_moving(true)
        settle_timer:kill()
        settle_timer:resume()
        return
    end
    anim_from, anim_start = offset, mp.get_time()
    if not anim_timer then
        set_moving(true)
        anim_timer = mp.add_periodic_timer(1 / options.fps, step)
    end
end
settle_timer = mp.add_timeout(0.15, function() set_moving(false) end, true)

-- sub-pos moves a subtitle by (window height - sub-margin-y) * change / 100 pixels
-- (measured against mpv's own rendering).
local function percent_for(pixels, height)
    local margin = mp.get_property_number("sub-margin-y", 22) * height / 720
    return pixels / math.max(1, height - margin) * 100
end

---------------------------------------------------------------------------------------------
-- Reading another script's settings

-- Lua's io.open takes paths in the ANSI code page on Windows, so a config folder with characters
-- outside it (a profile named in Cyrillic, say) cannot be opened that way; cmd.exe can read it.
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

-- The settings of a script as it would read them itself: script-opts/<file>, then --script-opts
-- (`<id>-name=value`). Read by hand: mp.options would warn about every setting not asked for.
-- Everything is text; `number` and `switch` below turn it into what is needed.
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
local function number(value, default)
    return tonumber(value) or default
end
local function switch(value, default)
    if value == nil then return default end
    return value == "yes" or value == "true"
end

local function fullscreen() return mp.get_property_bool("fullscreen", false) end

---------------------------------------------------------------------------------------------
-- The UIs. No UI tells other scripts "my bar is up", except the few that report the room it takes
-- in user-data/osc/margins. So each one is followed in one of four ways:
--
--   reported  the UI reports its bar (margins.b, a part of the window height): that is used as it is
--   timed     the OSC family (mpv's osc.lua and what was made from it): moving the mouse in a zone of
--             the window shows the bar, it hides `hidetimeout` after the last movement unless the
--             pointer rests on it, and when the pointer leaves the window. Imitated from the mouse
--             with the UI's own settings (its .conf file is read) and its own bar height.
--   custom    uosc, progressbar and mfpbar show their bar by where the pointer is: the same maths here
--   none      the UI moves the subtitles itself (or has no bar at the bottom): nothing is done
--
-- A model is {kind = ..., name = ...} plus, for `timed`:
--   cover(height, paused)  pixels of the window bottom the bar covers
--   zone(height)           the pointer shows the bar at or below this y (0: anywhere in the window)
--   keep(height)           the bar stays while the pointer is within this many pixels of the bottom
--   timeout, minmove       seconds until it hides; pixels a movement must be to count
--   pause                  "hold": shown while paused; "show": shown when pausing, then hides as usual
--   on_seek                true: a seek shows the bar
--   shown()                false where the UI is switched off (showwindowed / showfullscreen)

-- Window pixels per unit of an OSC's own drawing: it draws on a canvas 720 high (`vidscale`) or as
-- high as the window, times its scale setting.
local function osc_unit(conf, height, vidscale, names)
    names = names or {}
    local scale = number(conf[fullscreen() and (names.full or "scalefullscreen") or (names.windowed or "scalewindowed")], 1)
    local setting = conf[names.vidscale or "vidscale"]
    if setting == nil then setting = vidscale end
    local by_video
    if setting == "auto" then by_video = mp.get_property_bool("osd-scale-by-window", true)
    else by_video = setting == true or setting == "yes" or setting == "true" end
    return by_video and height * scale / 720 or scale
end
local function osc_shown(conf, windowed, full)
    return function()
        if fullscreen() then return switch(conf[full or "showfullscreen"], true) end
        return switch(conf[windowed or "showwindowed"], true)
    end
end
-- `holds`: the UI moves the subtitles itself, so while a subtitle word is hovered its changes are held back
local function stand_down(name, why, holds)
    return {kind = "none", name = name, why = why, holds = holds}
end

local builders = {}

-- mpv's own OSC (player/lua/osc.lua), and a copy of it in the scripts folder (`fork`: the thumbfast one).
function builders.osc(fork)
    local conf = read_conf("osc.conf", "osc")
    local name = fork and "osc (fork)" or "osc"
    local layout = conf.layout or "bottombar"
    if layout:find("top") then return stand_down(name, "its bar is at the top (layout=" .. layout .. ")") end
    -- (newer mpv can raise the subtitles itself, and report its bar while it is shown)
    if switch(conf.sub_margins, false) and switch(conf.dynamic_margins, false) then
        return stand_down(name, "osc.conf has sub_margins=yes: the OSC raises the subtitles itself", true)
    end
    if switch(conf.dynamic_margins, false) then return {kind = "reported", name = name} end
    -- defaults that changed between versions: the fork keeps the older ones
    local version = tonumber((mp.get_property("mpv-version", ""):match("(%d+%.%d+)"))) or 0
    local recent = not fork and version >= 0.40
    local vidscale = recent and "auto" or true
    local margin = number(conf.barmargin, 0)
    local function cover(height)
        local unit = osc_unit(conf, height, vidscale)
        if layout == "bottombar" then return (56 + margin) * unit end
        if layout == "slimbottombar" then return (25 + margin) * unit end
        -- a box in the lower part of the window: the subtitles go above it
        local h = layout == "slimbox" and 70 or (layout == "floating" and 90 or 138)
        local canvas = height / unit
        local middle = canvas / 2 + (canvas / 2 - h / 2) * number(conf.valign, 0.8)
        return math.max(0, height - (middle - h / 2) * unit)
    end
    local deadzone = number(conf.deadzonesize, recent and 0.75 or 0.5)
    return {kind = "timed", name = name, cover = cover,
        zone = function(height) return deadzone * (height - cover(height)) end,
        keep = cover, timeout = number(conf.hidetimeout, 500) / 1000, minmove = number(conf.minmousemove, 0),
        shown = osc_shown(conf)}
end

-- ModernZ (Samillion/ModernZ): reports its bar while it is shown, and by default raises the subtitles itself.
function builders.modernz()
    local conf = read_conf("modernz.conf", "modernz")
    if switch(conf.sub_margins, true) then
        return stand_down("modernz", "ModernZ raises the subtitles itself; set sub_margins=no in modernz.conf to let this script slide them", true)
    end
    if switch(conf.dynamic_margins, true) then return {kind = "reported", name = "modernz"} end
    local function cover(height)
        local bar = number(conf.osc_height, 60) + number(conf.title_font_size, 24) + number(conf.title_offset, 20)
        return bar * osc_unit(conf, height, "auto")
    end
    local deadzone = number(conf.deadzonesize, 0.75)
    return {kind = "timed", name = "modernz", cover = cover,
        zone = function(height) return deadzone * (height - cover(height)) end,
        keep = switch(conf.keep_with_cursor, true) and cover or function() return 0 end,
        timeout = number(conf.hidetimeout, 1500) / 1000, minmove = number(conf.minmousemove, 0),
        pause = (conf.keeponpause or "no") ~= "no" and "hold" or (switch(conf.showonpause, true) and "show" or nil),
        on_seek = switch(conf.osc_on_seek, true), shown = osc_shown(conf)}
end

-- ModernX by cyl0 (reads osc.conf): a 180-unit bar on a 720 canvas, shown by any movement, held while paused.
builders["modernx"] = function()
    local conf = read_conf("osc.conf", "osc")
    local function unit(height) return osc_unit(conf, height, true) end
    return {kind = "timed", name = "modernx", cover = function(height) return 180 * unit(height) end,
        zone = function() return 0 end, keep = function(height) return 104 * unit(height) end,
        timeout = number(conf.hidetimeout, 1500) / 1000, minmove = number(conf.minmousemove, 1),
        pause = switch(conf.showonpause, true) and "hold" or nil, shown = osc_shown(conf)}
end

-- ModernX by zydezu (reads modernx.conf): by default it raises the subtitles itself.
builders["modernx-zydezu"] = function()
    local conf = read_conf("modernx.conf", "modernx")
    if switch(conf.raise_subtitles, true) then
        return stand_down("modernx-zydezu", "ModernX raises the subtitles itself; set raise_subtitles=no in modernx.conf to let this script slide them", true)
    end
    local names = {windowed = "scale_windowed", full = "scale_fullscreen", vidscale = "vid_scale"}
    local function unit(height) return osc_unit(conf, height, false, names) end
    return {kind = "timed", name = "modernx-zydezu", cover = function(height) return 180 * unit(height) end,
        zone = function(height)
            if not switch(conf.bottom_hover, true) then return 0 end
            return height - number(conf.bottom_hover_zone, 175) * unit(height)
        end,
        keep = switch(conf.osc_keep_with_cursor, false) and function(height) return 180 * unit(height) end
            or function() return 0 end,
        timeout = number(conf.hide_timeout, 1500) / 1000, minmove = number(conf.min_mouse_move, 0),
        pause = switch(conf.keep_on_pause, false) and "hold" or (switch(conf.show_on_pause, false) and "show" or nil),
        on_seek = switch(conf.osc_on_seek, false), shown = osc_shown(conf, "show_windowed", "show_fullscreen")}
end

-- modern by maoiscat (reads osc.conf): 104 units of controls (180 with the title, which shows while
-- paused), shown by movement in the bottom 200 units, held while paused.
function builders.modern()
    local conf = read_conf("osc.conf", "osc")
    local function unit(height) return osc_unit(conf, height, false) end
    local title = switch(conf.showtitle, true)
    return {kind = "timed", name = "modern",
        cover = function(height, paused) return ((paused and title) and 180 or 104) * unit(height) end,
        zone = function(height) return height - 200 * unit(height) end,
        keep = function(height) return 104 * unit(height) end,
        timeout = number(conf.hidetimeout, 1000) / 1000, minmove = number(conf.minmousemove, 3),
        pause = title and "hold" or nil, shown = osc_shown(conf)}
end

-- tethys (Zren/mpv-osc-tethys): it moves the subtitles itself (sub-margin-y) whenever its bar shows.
function builders.tethys()
    return stand_down("tethys", "tethys raises the subtitles itself (it changes sub-margin-y with its bar)", true)
end

-- oscc (0dist/oscc, reads osc.conf): a box that floats above the bottom, shown by any movement.
function builders.oscc()
    local conf = read_conf("osc.conf", "osc")
    local function cover(height)
        return (number(conf.oscboxheight, 78) - number(conf.barmargin, -20)) * osc_unit(conf, height, false)
    end
    return {kind = "timed", name = "oscc", cover = cover, zone = function() return 0 end, keep = cover,
        timeout = number(conf.hidetimeout, 3500) / 1000, minmove = number(conf.minmousemove, 0),
        shown = osc_shown(conf)}
end

-- For source=mouse: a bar like the built-in OSC's, with this script's own three settings.
function builders.mouse()
    local function cover(height) return options.bar_height / 720 * height end
    return {kind = "timed", name = "mouse", cover = cover,
        zone = function(height) return options.deadzone * (height - cover(height)) end,
        keep = cover, timeout = options.hidetimeout / 1000, minmove = 0, shown = function() return true end}
end

function builders.margins() return {kind = "reported", name = "margins"} end

-- uosc: what uosc does (elements/Element.lua, Controls.lua, Timeline.lua) is show its bar by
-- the pointer's distance to it, `proximity_in` to `proximity_out` pixels away. Same maths here.
function builders.uosc()
    local uosc = {
        timeline_size = 40, timeline_border = 1, controls = "default", controls_size = 32,
        controls_margin = 8, timeline_persistency = "", controls_persistency = "",
        proximity_in = 40, proximity_out = 120, scale = 1, scale_fullscreen = 1.3,
    }
    for key, value in pairs(read_conf("uosc.conf", "uosc")) do
        local default = uosc[key]
        if type(default) == "number" then value = tonumber(value) end
        if default ~= nil and value ~= nil then uosc[key] = value end
    end
    local function persistent(flags, fullormaxed)
        for flag in flags:gmatch("[^,%s]+") do
            if (flag == "paused" and mp.get_property_bool("pause", false))
                or (flag == "idle" and mp.get_property_bool("idle-active", false))
                or (flag == "windowed" and not fullormaxed)
                or (flag == "fullscreen" and fullormaxed)
                or flag == media_type then
                return true
            end
        end
        return false
    end
    -- Pixels of the window bottom the uosc bar covers at this moment.
    local function pixels(width, height, pos)
        local fullormaxed = fullscreen() or mp.get_property_bool("window-maximized", false)
        local scale = mp.get_property_number("display-hidpi-scale", 1)
            * (fullormaxed and uosc.scale_fullscreen or uosc.scale)
        local function round(value) return math.floor(value + 0.5) end
        local timeline_size, border = round(uosc.timeline_size * scale), round(uosc.timeline_border * scale)
        local timeline = {ax = 0, ay = height - timeline_size - border, bx = width, by = height}
        local controls
        local controls_size = round(uosc.controls_size * scale)
        if uosc.controls ~= "never" and uosc.controls ~= "" and height - timeline_size > controls_size + 10 then
            local margin = round(uosc.controls_margin * scale)
            local by = timeline.ay - margin
            controls = {ax = margin, ay = by - controls_size, bx = width - margin, by = by}
        end
        local function distance(rect) -- pixels from the pointer to the rectangle, <= 0 inside it
            if not (pos and pos.hover) then return math.huge end
            local x, y = pos.x + 0.5, pos.y + 0.5
            local dx, dy = math.max(rect.ax - x, x - rect.bx), math.max(rect.ay - y, y - rect.by)
            return math.sqrt(math.max(0, dx) ^ 2 + math.max(0, dy) ^ 2) + math.min(0, math.max(dx, dy))
        end
        local function visibility(raw)
            if raw == math.huge then return 0 end
            local range = uosc.proximity_out - uosc.proximity_in
            if range <= 0 then return raw <= uosc.proximity_in and 1 or 0 end
            return 1 - math.min(math.max(raw - uosc.proximity_in, 0), range) / range
        end
        local timeline_distance = distance(timeline)
        local controls_visible = 0
        if controls then
            if persistent(uosc.controls_persistency, fullormaxed) or timeline_distance <= 0 then
                -- uosc hides its controls while the pointer is on the timeline; the subtitles
                -- don't follow that, they stay above where the controls were.
                controls_visible = 1
            else
                controls_visible = visibility(distance(controls))
            end
        end
        local timeline_visible = math.max(controls_visible,
            persistent(uosc.timeline_persistency, fullormaxed) and 1 or visibility(timeline_distance))
        return math.max(controls_visible * (controls and height - controls.ay or 0),
            timeline_visible * (timeline_size + border))
    end
    return {kind = "custom", name = "uosc", pixels = pixels}
end

-- progressbar (torque/mpv-progressbar): a thin bar that grows, with the times above it, while the
-- pointer is in the bottom `hover-zone-height`. Its sizes are in display-scaled pixels; no timers.
function builders.progressbar()
    local conf = read_conf("torque-progressbar/main.conf", "torque-progressbar")
    if not switch(conf["enable-bar"], true) then return stand_down("progressbar", "enable-bar=no") end
    local text = number((conf["default-style"] or ""):match("\\fs(%d+)"), 30)
    local function pixels(_, height, pos)
        local scale = mp.get_property_number("display-hidpi-scale", 1)
        if pos and pos.hover and pos.y >= height - number(conf["hover-zone-height"], 40) * scale then
            -- the grown bar, and the elapsed and remaining times that sit on it
            return (number(conf["bar-height-active"], 8) + math.max(number(conf["elapsed-bottom-margin"], 0),
                number(conf["remaining-bottom-margin"], 0)) + text * 1.1) * scale
        end
        if switch(conf["bar-hide-inactive"], false) then return 0 end
        return number(conf["bar-height-inactive"], 3) * scale
    end
    return {kind = "custom", name = "progressbar", pixels = pixels}
end

-- mfpbar (NRK/mpv-toolbox): a thin bar that grows while the pointer moves within `proximity` of the
-- bottom (two movements in a row; it shrinks again `minimize_timeout` after the last one, and at once
-- when the pointer leaves), and for `maximize_timeout` after a seek. Sizes are in % of the window height.
function builders.mfpbar()
    local conf = read_conf("mfpbar.conf", "mfpbar")
    local state = {active = false, was_near = false, shrink = nil, seek = nil}
    local function pixels_of(value, height) -- "40" pixels or "2%" of the height
        local percent = tostring(value):match("^([%d%.]+)%%$")
        return percent and tonumber(percent) / 100 * height or tonumber(value) or 0
    end
    local function near(pos, height)
        return pos and pos.hover and math.abs(pos.y - height) < pixels_of(conf.proximity or "40", height)
    end
    local function small(height)
        local part = number(conf.pbar_minimized_height, 0.5)
        if part <= 0 or (switch(conf.pbar_fullscreen_hide, true) and fullscreen()) then return 0 end
        return math.max(math.floor(height * part / 100 + 0.5), 4)
    end
    local function large(height)
        -- the bar, and the row with the times on it
        return math.max(math.floor(height * number(conf.pbar_height, 2) / 100 + 0.5), 4)
            + number(conf.font_size, 16) + 2 * number(conf.font_border_width, 2) + number(conf.font_pad, 4)
    end
    state.shrink = mp.add_timeout(number(conf.minimize_timeout, 3), function() state.active = false; update() end, true)
    state.seek = mp.add_timeout(number(conf.maximize_timeout, 1.5), function() update() end, true)
    return {kind = "custom", name = "mfpbar",
        mouse = function(pos, height)
            local is_near = near(pos, height)
            if is_near and state.was_near then
                state.active = true
                state.shrink:kill()
                state.shrink:resume()
            elseif not is_near then
                state.active = false
                state.shrink:kill()
            end
            state.was_near = is_near
        end,
        seek = switch(conf.maximize_on_seek, true) and function()
            state.seek:kill()
            state.seek:resume()
        end or nil,
        pixels = function(_, height)
            if state.active or state.seek:is_enabled() then return large(height) end
            return small(height)
        end}
end

---------------------------------------------------------------------------------------------
-- Finding the UI in use: the scripts in mpv's `scripts` folder (and those given with --script),
-- by their name; two UIs that share a file name are told apart by what the file says. Without a
-- UI script, mpv's own OSC is followed if it is on.

local function script_names()
    local found = {}
    local function note(path)
        local name = path:match("([^/\\]+)$") or path
        found[#found + 1] = {name = name:gsub("%.lua$", ""):gsub("%.js$", ""):lower(), path = path}
    end
    local folder = mp.find_config_file("scripts")
    for _, kind in ipairs({"files", "dirs"}) do
        for _, name in ipairs(folder and utils.readdir(folder, kind) or {}) do
            -- (a folder is a script; of files only .lua, so a script renamed to switch it off is not counted)
            if kind == "dirs" or name:lower():match("%.lua$") then note(utils.join_path(folder, name)) end
        end
    end
    for _, path in ipairs(mp.get_property_native("options/scripts") or {}) do note(path) end
    return found
end

-- What the start of a script file says (a folder: its main.lua).
local function head_of(path)
    local info = utils.file_info(path)
    if info and info.is_dir then path = utils.join_path(path, "main.lua") end
    return (read_text_file(path) or ""):sub(1, 4000):lower()
end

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
        -- two scripts are called modernx.lua: zydezu's says so at its top and reads modernx.conf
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
    -- (a copy of mpv's osc.lua, such as the thumbfast one: it turns the built-in OSC off and takes its name)
    if find("^osc$") then return "osc", true end
    if mp.get_property_bool("osc", true) then return "osc" end
    -- nothing known: a UI that reports its bar is still followed
    return "margins"
end

---------------------------------------------------------------------------------------------
-- Following the bar

local bar_up, last_pos, hide_timer = false, nil, nil

local function reported_pixels(height)
    local margins = mp.get_property_native("user-data/osc/margins")
    return (type(margins) == "table" and tonumber(margins.b) or 0) * height
end

local function timed_pixels(height)
    local mode = mp.get_property("user-data/osc/visibility", "auto")
    if mode == "never" or not model.shown() then return 0 end
    local paused = mp.get_property_bool("pause", false)
    if mode == "always" or bar_up or (model.pause == "hold" and paused) then return model.cover(height, paused) end
    return 0
end

local function show_bar()
    bar_up = true
    hide_timer:kill()
    hide_timer:resume()
end

-- The bar hides `timeout` after the last movement, unless the pointer rests on it.
local function hide_check()
    local _, height = mp.get_osd_size()
    local pos = mp.get_property_native("mouse-pos")
    if pos and pos.hover and height > 0 and pos.y >= height - model.keep(height) then
        hide_timer:resume()
        return
    end
    bar_up = false
    update()
end

local function timed_mouse(pos)
    local _, height = mp.get_osd_size()
    if not pos or not pos.hover then -- the pointer left the window: the bar goes at once
        last_pos = nil
        if not bar_up then return false end
        hide_timer:kill()
        bar_up = false
        return true
    end
    local moved = model.minmove <= 0 or not last_pos or math.abs(pos.x - last_pos.x) >= model.minmove
        or math.abs(pos.y - last_pos.y) >= model.minmove
    last_pos = {x = pos.x, y = pos.y}
    if height > 0 and moved and pos.y >= model.zone(height) then
        show_bar()
        return true
    end
    return false
end

-- While the pointer is on a subtitle word (and shortly after) the subtitle holds still, so
-- the word doesn't move out from under the pointer. ESH reports this.
local function frozen()
    if not (options.hold_hover and main_options.word_hover) then return false end
    return hovering or grace_timer:is_enabled()
end

-- A UI that raises the subtitles itself (model.holds) cannot be told to wait. So while the subtitle
-- holds still, what it writes to sub-pos / sub-margin-y is turned back to the value from when the
-- hold began, and the latest of what it wanted is applied once the subtitle is free to move again.
local hold_props = {"sub-pos", "sub-margin-y"}
local held, deferred = nil, {}

local function begin_hold()
    if held or not (model and model.kind == "none" and model.holds) then return end
    held, deferred = {}, {}
    for _, name in ipairs(hold_props) do held[name] = mp.get_property_number(name) end
end

local function release_hold()
    if not held then return end
    held = nil
    for _, name in ipairs(hold_props) do
        local value = deferred[name]
        if value then
            if name == "sub-pos" then note_sent(value) end
            mp.set_property_number(name, value)
        end
    end
    deferred = {}
end

-- true when a change made by someone else was turned back
local function hold_back(name, value)
    local keep = held and held[name]
    if not keep or not value or not frozen() or math.abs(value - keep) < 0.001 then return false end
    deferred[name] = value
    if name == "sub-pos" then note_sent(keep) end -- our own write, not a new base position
    mp.set_property_number(name, keep)
    return true
end

-- The same UIs would leave their raised position in the saved state too (quit while the bar is up,
-- and the next start has the subtitles stuck up there). They don't say when they are raised, but
-- they do it in one jump of a few percent (sub-pos) or pixels (sub-margin-y) and undo it in one jump
-- back, which a key press (1 at a time) is not: so such a jump keeps the property out of the saved
-- state until the jump back.
local last_value = {}
local function track_ui(name, old, new)
    if not (running and model and model.kind == "none" and model.holds) or not old or not new then return end
    local raise = name == "sub-pos" and old - new or new - old -- sub-pos goes down, sub-margin-y up
    local jump = name == "sub-pos" and 3 or 10
    if raise >= jump then keep_out_of_saved_state(true, name)
    elseif raise <= -jump then keep_out_of_saved_state(false, name) end
end

grace_timer = mp.add_timeout(0.3, function() release_hold(); update() end, true)

update = function()
    local width, height = mp.get_osd_size()
    if not model or width <= 0 or height <= 0 then return end
    if not running then slide_to(0); return end
    if frozen() then return end
    local pixels = 0
    if model.kind == "reported" then pixels = reported_pixels(height)
    elseif model.kind == "timed" then pixels = timed_pixels(height)
    elseif model.kind == "custom" then pixels = model.pixels(width, height, mp.get_property_native("mouse-pos")) end
    if pixels > 0 then pixels = pixels + options.gap * height / 720 end
    slide_to(percent_for(pixels, height))
end

local function choose()
    local name, fork = options.source, false
    if name == "auto" then name, fork = detect() end
    local build = builders[name]
    if not build then
        mp.msg.warn("unknown source \"" .. tostring(name) .. "\": finding the UI by itself")
        name, fork = detect()
        build = builders[name]
    end
    local ok, built = pcall(build, fork)
    if not ok then
        mp.msg.warn("could not set up " .. name .. " (" .. tostring(built) .. "): following reported margins instead")
        built = builders.margins()
    end
    if hide_timer then hide_timer:kill() end
    model, bar_up, last_pos = built, false, nil
    if model.kind == "timed" then hide_timer = mp.add_timeout(math.max(0.05, model.timeout), hide_check, true) end
    if model.kind == "none" then
        mp.msg.info("not sliding the subtitles: " .. model.why
            .. (model.holds and " (they are still held in place while a word is hovered)" or ""))
    else mp.msg.verbose("following " .. model.name .. " (" .. model.kind .. ")") end
    update()
end

-- uosc says so when it starts: followed even when it is not in the scripts folder
mp.register_script_message("uosc-version", function()
    if running and options.source == "auto" and (not model or model.name ~= "uosc") then choose() end
end)

mp.observe_property("mouse-pos", "native", function(_, pos)
    if not (running and model) then return end
    if model.kind == "custom" then
        if model.mouse then
            local _, height = mp.get_osd_size()
            model.mouse(pos, height)
        end
        update()
    elseif model.kind == "timed" and timed_mouse(pos) then
        update()
    end
end)

mp.observe_property("pause", "bool", function(_, paused)
    if not (running and model) then return end
    if model.kind == "timed" and model.pause == "show" and paused then show_bar() end
    update()
end)

mp.register_event("seek", function()
    if not (running and model) then return end
    if model.kind == "timed" and model.on_seek then show_bar()
    elseif model.kind == "custom" and model.seek then model.seek()
    else return end
    update()
end)

-- main.lua says when the pointer is on a subtitle word (and when it is not).
function feature.slide_hover(on_word)
    local was_hovering = hovering
    hovering = on_word == true
    if hovering == was_hovering or not running then return end
    grace_timer:kill()
    if hovering then
        begin_hold()
        -- The pointer got onto a word while the subtitle was still moving (this is told after the pointer
        -- moved, which may already have started a slide): it stops where it is, under the pointer.
        if anim_timer and options.hold_hover and main_options.word_hover then
            anim_timer:kill()
            anim_timer = nil
            target = offset
            set_moving(false)
        end
    end
    if was_hovering and not hovering then
        grace_timer.timeout = math.max(0, options.hover_grace)
        grace_timer:resume()
    end
end

for _, property in ipairs({"fullscreen", "window-maximized", "osd-dimensions", "display-hidpi-scale",
    "sub-margin-y", "idle-active", "user-data/osc/margins", "user-data/osc/visibility"}) do
    mp.observe_property(property, "native", function() update() end)
end

mp.observe_property("track-list", "native", function(_, tracks)
    local video, image, audio = 0, 0, 0
    for _, track in ipairs(tracks or {}) do
        if track.type == "video" then
            if track.image or track.albumart then image = image + 1 else video = video + 1 end
        elseif track.type == "audio" then
            audio = audio + 1
        end
    end
    media_type = video > 0 and "video" or audio > 0 and "audio" or image > 0 and "image" or nil
    update()
end)

-- If sub-pos changes and it wasn't us (the user pressed a key, another script), that is the
-- new base position; our own writes are recognised by value.
mp.observe_property("sub-pos", "number", function(_, value)
    if not value or hold_back("sub-pos", value) then return end
    track_ui("sub-pos", last_value["sub-pos"], value)
    last_value["sub-pos"] = value
    local now = mp.get_time()
    for _, write in ipairs(sent) do
        if now - write.time <= 0.5 and math.abs(write.value - value) < 0.01 then return end
    end
    base = value + offset
end)

mp.observe_property("sub-margin-y", "number", function(_, value)
    if not value or hold_back("sub-margin-y", value) then return end
    track_ui("sub-margin-y", last_value["sub-margin-y"], value)
    last_value["sub-margin-y"] = value
end)

mp.register_event("shutdown", function()
    release_hold()
    if offset ~= 0 then mp.set_property_number("sub-pos", base) end
    for name in pairs(kept_out) do keep_out_of_saved_state(false, name) end
    set_active(false)
end)

mp.register_event("file-loaded", function()
    if running and options.reset_on_load then
        base = startup_pos
        apply()
    end
end)

---------------------------------------------------------------------------------------------
-- Switching on and off, and following the settings (called by apply_settings of main.lua)

local applied_source -- the source the model was built for
function feature.slide_apply()
    local want = main_options.slide == true
    if want and not running then
        running = true
        base = mp.get_property_number("sub-pos", base)    -- whatever sub-pos is now is the user's own
        set_active(true)
        applied_source = nil
    elseif not want and running then
        -- put the subtitles down at once and give them back to mpv and the other scripts
        if anim_timer then anim_timer:kill(); anim_timer = nil end
        offset, target = 0, 0
        apply()
        release_hold()
        grace_timer:kill()
        hovering = false
        set_moving(false)
        running = false
        set_active(false)
        return
    end
    if not running then return end
    if applied_source ~= options.source then
        applied_source = options.source
        choose()
    else
        update()
    end
end
