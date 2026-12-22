-- "Keys work on any keyboard layout" (any_keyboard_layout). mpv names a key by the character it types and gives
-- scripts no physical key code, so a shortcut on "c" is also bound to what that key types in other layouts.
-- Those characters are asked of the system, by key code, for the layouts that are installed (Windows and X11 /
-- XWayland). This needs mpv built on LuaJIT.
local shared = ...
local feature, mp = shared.feature, shared.mp

-- The physical keys that can carry a letter in some layout, as scan codes (X11's key codes are these + 8):
-- the three letter rows with the punctuation keys beside them. Positions below are indexes of this list.
local scancodes = {}
for _, row in ipairs({{0x10, 0x1B}, {0x1E, 0x28}, {0x2C, 0x35}}) do
    for code = row[1], row[2] do scancodes[#scancodes + 1] = code end
end

local function utf8_char(n)
    if n < 0x80 then return string.char(n) end
    if n < 0x800 then return string.char(192 + math.floor(n / 64), 128 + n % 64) end
    if n < 0x10000 then
        return string.char(224 + math.floor(n / 4096), 128 + math.floor(n / 64) % 64, 128 + n % 64)
    end
    return string.char(240 + math.floor(n / 262144), 128 + math.floor(n / 4096) % 64,
        128 + math.floor(n / 64) % 64, 128 + n % 64)
end

local ffi_ok, ffi = pcall(require, "ffi") -- (LuaJIT only)

-- Each reader returns a list of layouts: {lower = {[position] = character}, upper = {...}}
local function read_windows()
    pcall(ffi.cdef, [[
        int GetKeyboardLayoutList(int count, void **list);
        unsigned int MapVirtualKeyExW(unsigned int code, unsigned int type, void *layout);
        int ToUnicodeEx(unsigned int vkey, unsigned int scan, const uint8_t *state, uint16_t *buffer,
            int size, unsigned int flags, void *layout);
    ]])
    local user32 = ffi.load("user32")
    local handles = ffi.new("void *[32]")
    local state, buffer = ffi.new("uint8_t[256]"), ffi.new("uint16_t[8]")
    local found = {}
    for i = 0, user32.GetKeyboardLayoutList(32, handles) - 1 do
        local layout = {lower = {}, upper = {}}
        for position, code in ipairs(scancodes) do
            local vkey = user32.MapVirtualKeyExW(code, 3, handles[i]) -- scan code -> virtual key
            for case, name in ipairs({"lower", "upper"}) do
                state[0x10] = case == 2 and 0x80 or 0 -- Shift
                -- (flag 4: leave the keyboard's state alone, so a dead key being typed is not lost)
                if vkey ~= 0 and user32.ToUnicodeEx(vkey, code, state, buffer, 8, 4, handles[i]) == 1
                    and buffer[0] > 32 then
                    layout[name][position] = utf8_char(buffer[0])
                end
            end
        end
        found[#found + 1] = layout
    end
    return found
end

local function read_x11()
    if not os.getenv("DISPLAY") then return {} end
    pcall(ffi.cdef, [[
        void *XOpenDisplay(const char *name);
        int XCloseDisplay(void *display);
        unsigned long XkbKeycodeToKeysym(void *display, unsigned int keycode, int group, int level);
        uint32_t xkb_keysym_to_utf32(uint32_t keysym);
    ]])
    local x11, xkb = ffi.load("libX11.so.6"), ffi.load("libxkbcommon.so.0")
    local display = x11.XOpenDisplay(nil)
    if display == nil then return {} end
    local found = {}
    for group = 0, 3 do -- (X11 holds up to four layouts)
        local layout = {lower = {}, upper = {}}
        for position, code in ipairs(scancodes) do
            for level, name in ipairs({"lower", "upper"}) do
                local keysym = tonumber(x11.XkbKeycodeToKeysym(display, code + 8, group, level - 1))
                local n = keysym ~= 0 and xkb.xkb_keysym_to_utf32(keysym) or 0
                if n > 32 then layout[name][position] = utf8_char(n) end
            end
        end
        found[#found + 1] = layout
    end
    x11.XCloseDisplay(display)
    return found
end

-- where QWERTY has its letters, for when no Latin layout is installed
local qwerty_home = {}
for row, letters in ipairs({"qwertyuiop", "asdfghjkl", "zxcvbnm"}) do
    for i = 1, #letters do qwerty_home[letters:sub(i, i)] = ({0, 12, 23})[row] + i end
end

-- home: where each Latin letter is, on the user's own Latin layout; others: the layouts to add keys for
local home, others = qwerty_home, {}
local problem, warned = nil, false

function feature.layout_scan()
    local found = {}
    problem = nil
    if not ffi_ok then
        problem = "this needs mpv built with LuaJIT"
    else
        local ok, result = pcall(ffi.os == "Windows" and read_windows or read_x11)
        if ok and ffi.os ~= "OSX" then found = result end
        if not ok then mp.msg.verbose("keyboard layouts not readable: " .. tostring(result)) end
        if #found == 0 then problem = "the keyboard layouts could not be read" end
    end
    local own, foreign = nil, {}
    for _, layout in ipairs(found) do
        local letters, count = {}, 0
        for position, character in pairs(layout.lower) do
            if character:match("^%a$") and not letters[character] then
                letters[character], count = position, count + 1
            end
        end
        if count >= 20 then own = own or letters -- a Latin layout (QWERTY, AZERTY, Dvorak ...)
        elseif next(layout.lower) then foreign[#foreign + 1] = layout end
    end
    home, others = own or qwerty_home, foreign
    if not problem then mp.msg.verbose("keyboard layouts read from the system: " .. #foreign) end
end

-- Says once why the option does nothing: in the log, and on the screen when it was switched on in the menu
-- (it is on by default: a message at every start would only be in the way).
function feature.layout_warn()
    if not problem or warned then return end
    warned = true
    local text = feature.tr("Keys work on any keyboard layout") .. ": " .. feature.tr(problem)
    mp.msg.warn(text)
    if shared.state.menu_open then mp.osd_message(text, 8) end
end

-- (the option was switched off: say it again when it is switched on)
function feature.layout_forget() warned = false end

-- The same key in other layouts: "c" -> {"с", ...}, "Alt+b" -> {"Alt+и", ...}, "C" -> {"С", ...}.
-- A shortcut written with another layout's letter ("с") also gets the Latin one. Other keys: none.
function feature.layout_keys(key)
    local prefix, base = key:match("^(.-)([^+]*)$")
    -- mpv writes Shift with a letter as the capital letter
    local plain, shifted = prefix:gsub("[Ss][Hh][Ii][Ff][Tt]%+", "")
    local case, position
    if base:match("^%a$") then
        if shifted > 0 then base = base:upper() end
        case, position = base:match("%u") and "upper" or "lower", home[base:lower()]
    elseif #base > 1 then
        for _, layout in ipairs(others) do
            for _, name in ipairs({"lower", "upper"}) do
                for place, character in pairs(layout[name]) do
                    if not position and character == base then case, position = name, place end
                end
            end
        end
        if shifted > 0 then case = "upper" end
    end
    if not position then return {} end
    local result, seen = {}, {[base] = true}
    local function add(character)
        -- (a punctuation mark of another layout is not taken: it is a key of the Latin layout too)
        if character and not (#character == 1 and not character:match("%a")) and not seen[character] then
            seen[character] = true
            result[#result + 1] = plain .. character
        end
    end
    for letter, place in pairs(home) do
        if place == position then add(case == "upper" and letter:upper() or letter) end
    end
    for _, layout in ipairs(others) do add(layout[case][position]) end
    return result
end

-- A Ctrl shortcut of the menu typed in another layout, as its Latin name: "Ctrl+м" -> "Ctrl+v".
function feature.latin_key(name)
    if not name:find("Ctrl+", 1, true) then return name end
    for _, other in ipairs(feature.layout_keys(name)) do
        if other:match("%+%a$") then return other end
    end
    return name
end

feature.layout_scan()
