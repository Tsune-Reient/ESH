-- Platform support: everything that leaves mpv (other programs, files, the clipboard, the browser).
-- Loaded by main.lua when the script starts.
local shared = ...
local mp, utils, options = shared.mp, shared.utils, shared.options

---------------------------------------------------------------------------------------------
-- Platform support (Windows, Linux, macOS)
--
-- Everything that leaves mpv (other programs, the file system, the clipboard, the browser) goes
-- through this table, so the rest of the script is the same on every system.
--
-- Windows notes:
--   * mpv starts programs itself, there is no shell: only real executables work. curl.exe comes
--     with Windows 10 (1803+) and 11; ffmpeg.exe / ffprobe.exe must be on PATH or next to mpv.exe.
--   * Lua's io.open / os.remove / os.getenv work in the ANSI code page, so a path with characters
--     outside it (a profile folder such as C:\Users\Иван) cannot be used from Lua. mpv's own API
--     (subprocess, readdir, file_info, expand-path) is UTF-8 clean, so for such paths the file is
--     read with cmd.exe and written with PowerShell instead. Ordinary ASCII paths use io.open.
local sys = {}
sys.windows = mp.get_property("platform") == "windows" or package.config:sub(1, 1) == "\\"
sys.macos = mp.get_property("platform") == "darwin"

-- (the main chunk is at Lua's limit of 200 local variables, so small helpers are kept inline)
local function needs_helper(path) return sys.windows and path:find("[\128-\255]") ~= nil end

-- cmd.exe takes "/" for an option, so its arguments need Windows separators.
function sys.native_path(path)
    if not sys.windows then return path end
    return (path:gsub("/", "\\"))
end

-- mpv's expand-path (UTF-8 clean on Windows); nil when it left the path unexpanded.
function sys.expand_path(path)
    local expanded = mp.command_native({"expand-path", path})
    if type(expanded) ~= "string" or expanded == "" or expanded:sub(1, 1) == "~" then return nil end
    return expanded
end

function sys.process(args, extra)
    local command = {name = "subprocess", args = args, playback_only = false,
        capture_stdout = true, capture_stderr = true}
    for key, value in pairs(extra or {}) do command[key] = value end
    return command
end

-- Runs a program and waits. Returns its result, or nil and a message when it could not start or
-- did not exit with 0.
function sys.run(args, extra)
    local result, err = mp.command_native(sys.process(args, extra))
    if not result or result.status ~= 0 then
        local detail = result and result.stderr
        if not detail or detail == "" then
            detail = result and (result.error_string ~= "" and result.error_string
                or "exit status " .. tostring(result.status)) or err
        end
        return nil, tostring(detail or "command failed")
    end
    return result
end

-- The text on the clipboard: mpv's own clipboard when it has one (mpv 0.41 and newer), otherwise the
-- system's program for it. Returns the text, or nil and a message.
function sys.read_clipboard()
    -- (an empty answer is not trusted: on some systems mpv's clipboard answers "" for text it cannot reach)
    local value = mp.get_property("clipboard/text")
    if type(value) == "string" and value ~= "" then return value end
    local empty = value == ""
    local commands
    if sys.windows then
        local script = "[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false; Get-Clipboard -Raw"
        commands = {{"powershell", "-NoProfile", "-NonInteractive", "-Command", script},
            {"pwsh", "-NoProfile", "-NonInteractive", "-Command", script}}
    elseif sys.macos then
        commands = {{"pbpaste"}}
    else
        commands = {{"wl-paste", "--no-newline"}, {"xclip", "-selection", "clipboard", "-o"},
            {"xsel", "--clipboard", "--output"}}
        if not os.getenv("WAYLAND_DISPLAY") then table.insert(commands, table.remove(commands, 1)) end
    end
    for _, args in ipairs(commands) do
        local result = mp.command_native(sys.process(args))
        if result and result.status == 0 then
            local text = (result.stdout or ""):gsub("^\239\187\191", "")
            if sys.windows then text = text:gsub("\r?\n$", "") end
            if text ~= "" then return text end
            empty = true
        else
            mp.msg.warn(string.format("clipboard: %s failed (status %s) %s", args[1],
                tostring(result and result.status), tostring(result and (result.stderr or result.error_string) or "")))
            -- (a program that started but found nothing to paste is not a missing program)
            if result and result.status and result.status > 0 and result.status < 100 then empty = true end
        end
    end
    if empty then return nil, "The clipboard is empty or holds no text" end
    return nil, sys.windows and "mpv 0.41 or newer is needed for Paste (or PowerShell)"
        or (sys.macos and "mpv 0.41 or newer is needed for Paste"
        or "Install wl-clipboard (Wayland) or xclip (X11), or use mpv 0.41 or newer")
end

-- Puts the text on the clipboard: the system's program for it, then mpv's own clipboard (mpv 0.41 and newer; on
-- Windows and macOS that one is used alone). done(true), or done(nil, message), is called once it is known. The
-- programs run in the background and are not waited for: some of them (xclip) stay running to hold the text.
function sys.write_clipboard(text, done)
    local function native() return mp.set_property("clipboard/text", text) == true end
    if sys.windows or sys.macos then
        if native() then done(true) else done(nil, "mpv 0.41 or newer is needed for Copy") end
        return
    end
    local commands = os.getenv("WAYLAND_DISPLAY") and {{"wl-copy"}, {"xclip", "-selection", "clipboard"},
        {"xsel", "--clipboard", "--input"}} or {{"xclip", "-selection", "clipboard"}, {"xsel", "--clipboard", "--input"}}
    local function attempt(index)
        local args = commands[index]
        if not args then
            if native() then done(true)
            else done(nil, "Install wl-clipboard (Wayland) or xclip (X11), or use mpv 0.41 or newer") end
            return
        end
        mp.command_native_async(sys.process(args, {stdin_data = text}), function(success, result)
            if success and result and result.status == 0 then done(true) else attempt(index + 1) end
        end)
    end
    attempt(1)
end

-- Returns the content, or nil, a message, and true when the file simply does not exist.
function sys.read_file(path)
    if not needs_helper(path) then
        local file, err, code = io.open(path, "rb")
        if not file then return nil, tostring(err), code == 2 end
        local content, read_error = file:read("*a")
        local closed, close_error = file:close()
        if content == nil then return nil, tostring(read_error) end
        if not closed then return nil, tostring(close_error) end
        return content
    end
    if not utils.file_info(path) then return nil, "No such file or directory", true end
    local result, err = sys.run({"cmd", "/c", "type", sys.native_path(path)})
    if not result then return nil, err end
    return result.stdout or ""
end

-- Like read_file, but without blocking when a helper program is needed: callback(content, err)
-- is called once (at once for ordinary paths). Returns the id of the async command, if any.
function sys.read_file_async(path, callback)
    if not needs_helper(path) then
        callback(sys.read_file(path))
        return nil
    end
    return mp.command_native_async(sys.process({"cmd", "/c", "type", sys.native_path(path)}),
        function(success, result)
            if success and result and result.status == 0 then callback(result.stdout or "")
            else callback(nil, "cannot read " .. path) end
        end)
end

-- Base64 (ASCII only), so a path or content can sit inside a PowerShell command without any quoting.
local BASE64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function base64(data)
    local out = {}
    for i = 1, #data, 3 do
        local a, b, c = data:byte(i, i + 2)
        local n = a * 65536 + (b or 0) * 256 + (c or 0)
        local d1, d2 = math.floor(n / 262144) % 64, math.floor(n / 4096) % 64
        local d3, d4 = math.floor(n / 64) % 64, n % 64
        out[#out + 1] = BASE64:sub(d1 + 1, d1 + 1) .. BASE64:sub(d2 + 1, d2 + 1)
            .. (b and BASE64:sub(d3 + 1, d3 + 1) or "=") .. (c and BASE64:sub(d4 + 1, d4 + 1) or "=")
    end
    return table.concat(out)
end

-- Returns true, or nil and a message. mpv on Windows does not give a started program stdin, and a
-- command line holds about 32,000 characters: path and content travel inside the command as base64.
function sys.write_file(path, content)
    if not needs_helper(path) then
        local file, err = io.open(path, "wb")
        if not file then return nil, tostring(err) end
        local written, write_error = file:write(content)
        local closed, close_error = file:close()
        if not written then return nil, tostring(write_error) end
        if not closed then return nil, tostring(close_error) end
        return true
    end
    local encoded_path, encoded_content = base64(path), base64(content)
    local prefix = "$ErrorActionPreference='Stop';"
        .. "$p=(New-Object System.Text.UTF8Encoding($false)).GetString([Convert]::FromBase64String('" .. encoded_path .. "'));"
    if #encoded_content <= 24000 then
        local script = prefix .. "[System.IO.File]::WriteAllBytes($p,[Convert]::FromBase64String('" .. encoded_content .. "'))"
        local result, err = sys.run({"powershell", "-NoProfile", "-NonInteractive", "-Command", script})
        if not result then return nil, err end
        return true
    end
    -- A longer content goes in pieces, as a command line holds about 32,000 characters: the pieces are
    -- collected in a file next to the target, which replaces the target only once the last one is in
    -- (a failure on the way leaves the target as it was).
    local function remove_pieces()
        sys.run({"powershell", "-NoProfile", "-NonInteractive", "-Command",
            prefix .. "Remove-Item -LiteralPath ($p+'.esh-tmp') -Force -ErrorAction SilentlyContinue"})
    end
    local size, position, number = 15000, 1, 0
    while position <= #content do
        number = number + 1
        local last = position + size > #content
        local piece = base64(content:sub(position, position + size - 1))
        local script = prefix .. "$t=$p+'.esh-tmp';$b=[Convert]::FromBase64String('" .. piece .. "');"
            .. (number == 1 and "[System.IO.File]::WriteAllBytes($t,$b);"
                or "$f=[System.IO.File]::Open($t,'Append');$f.Write($b,0,$b.Length);$f.Close();")
            .. (last and "Move-Item -LiteralPath $t -Destination $p -Force" or "")
        local result, err = sys.run({"powershell", "-NoProfile", "-NonInteractive", "-Command", script})
        if not result then
            remove_pieces()
            return nil, err
        end
        position = position + size
    end
    return true
end

function sys.remove_file(path)
    if needs_helper(path) then
        return sys.run({"cmd", "/c", "del", "/f", "/q", sys.native_path(path)}) ~= nil
    end
    return os.remove(path) and true or false
end

-- mkdir -p
function sys.make_dir(path)
    if #path > 3 then path = path:gsub("[/\\]+$", "") end -- no trailing separator
    local info = utils.file_info(path)
    if info then
        if info.is_dir then return true end
        return nil, path .. " exists and is not a folder"
    end
    local result, err
    if sys.windows then
        result, err = sys.run({"cmd", "/c", "mkdir", sys.native_path(path)})
    else
        result, err = sys.run({"mkdir", "-p", "--", path})
    end
    if not result then return nil, err end
    return true
end

-- A name for a temporary file next to the settings file. Linux: mktemp creates it, mode 0600.
function sys.temporary_file(directory)
    if sys.windows then
        return utils.join_path(directory, string.format(".esh.conf.%d.%d.tmp",
            utils.getpid(), os.time()))
    end
    local result, err = sys.run({"mktemp", utils.join_path(directory, ".esh.conf.XXXXXXXXXX")})
    if not result then return nil, err end
    local name = (result.stdout or ""):gsub("[\r\n]+$", "")
    if name == "" then return nil, "mktemp did not return a temporary filename." end
    return name
end

-- Moves `from` over `to`. os.rename refuses to replace an existing file on Windows; `move /y` replaces.
function sys.replace_file(from, to)
    if sys.windows then
        local result, err = sys.run({"cmd", "/c", "move", "/y", sys.native_path(from), sys.native_path(to)})
        if not result then return nil, err end
        return true
    end
    return os.rename(from, to)
end

-- Where temporary files go. os.getenv would return the ANSI code page on Windows, so mpv's own
-- cache folder (%LOCALAPPDATA%\mpv) is asked for first.
function sys.temporary_root()
    if sys.windows then
        return sys.expand_path("~~cache/") or os.getenv("TEMP") or os.getenv("TMP") or "."
    end
    return os.getenv("TMPDIR") or "/tmp"
end

function sys.home_directory()
    if sys.windows then
        return sys.expand_path("~/") or os.getenv("USERPROFILE") or os.getenv("HOME") or "."
    end
    return os.getenv("HOME") or "."
end

-- `background`: do not bring the browser to the front where the system can do that itself (macOS: open -g).
-- `browser`: an entry of sys.installed_browsers() to open the link in; nil = the system's default browser.
function sys.browser_command(url, background, browser)
    if browser then return browser.command(url, background) end
    if sys.windows then return {"rundll32", "url.dll,FileProtocolHandler", url} end
    if sys.macos then return background and {"open", "-g", url} or {"open", url} end
    return {"xdg-open", url}
end

-- Installed browsers, for the setting "Open in browser" (`browser`). Each entry is
--   {id = what the .conf file stores, name = what the menu shows, command = function(url, background) -> arguments}
-- Linux:   the .desktop files with the category WebBrowser (id: the file name without ".desktop").
-- Windows: the browsers registered under "Clients\StartMenuInternet" (id: the program's file name).
-- macOS:   well-known browsers found in the Applications folders (id: the application's name).
-- Only browsers whose program is really there are listed. The list is made once and kept.
function sys.find_program(name)
    if name:find("/", 1, true) then
        local info = utils.file_info(name)
        return info and info.is_file and name or nil
    end
    for directory in (os.getenv("PATH") or ""):gmatch("[^:]+") do
        local info = utils.file_info(directory .. "/" .. name)
        if info and info.is_file then return directory .. "/" .. name end
    end
end

-- The arguments of an Exec= line of a .desktop file (quotes and backslashes as that format says).
function sys.split_exec(line)
    local args, current, quoted, started, index = {}, {}, false, false, 1
    while index <= #line do
        local char = line:sub(index, index)
        if quoted then
            if char == "\\" and index < #line then
                index = index + 1
                current[#current + 1] = line:sub(index, index)
            elseif char == '"' then
                quoted = false
            else
                current[#current + 1] = char
            end
        elseif char == '"' then
            quoted, started = true, true
        elseif char:find("%s") then
            if started then args[#args + 1] = table.concat(current); current, started = {}, false end
        else
            current[#current + 1], started = char, true
        end
        index = index + 1
    end
    if started then args[#args + 1] = table.concat(current) end
    return args
end

-- Exec= arguments with the link put in the place of %u / %U / %f / %F (appended when there is none).
function sys.desktop_command(args, url)
    local command, used = {}, false
    for _, arg in ipairs(args) do
        if arg:find("%%[uUfF]") then used = true end
        arg = arg:gsub("%%(.)", function(code)
            if code == "u" or code == "U" or code == "f" or code == "F" then return url end
            if code == "%" then return "%" end
            return "" -- %i, %c, %k and the old codes: nothing
        end)
        if arg ~= "" then command[#command + 1] = arg end
    end
    if not used then command[#command + 1] = url end
    return command
end

function sys.scan_linux_browsers()
    local function env(name)
        local value = os.getenv(name)
        return value ~= "" and value or nil
    end
    local home = env("HOME") or ""
    local directories, listed = {}, {}
    local function add(path)
        if path and not listed[path] then listed[path] = true; directories[#directories + 1] = path end
    end
    add(env("XDG_DATA_HOME") or home .. "/.local/share")
    for directory in (env("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"):gmatch("[^:]+") do add(directory) end
    add(home .. "/.local/share/flatpak/exports/share")
    add("/var/lib/flatpak/exports/share")
    add("/var/lib/snapd/desktop")
    local found, seen = {}, {}
    for _, directory in ipairs(directories) do
        for _, file in ipairs(utils.readdir(directory .. "/applications", "normal") or {}) do
            local id = file:match("^(.+)%.desktop$")
            -- (the first directory that has a file of this name wins, as in the XDG rules)
            if id and not seen[id] then
                seen[id] = true
                local content = sys.read_file(directory .. "/applications/" .. file)
                local entry, inside = {}, false
                for line in (content or ""):gmatch("[^\r\n]+") do
                    local header = line:match("^%[(.-)%]%s*$")
                    if header then
                        if inside then break end
                        inside = header == "Desktop Entry"
                    elseif inside then
                        local key, value = line:match("^([%w%-]+)%s*=%s*(.-)%s*$")
                        if key and entry[key] == nil then entry[key] = value end
                    end
                end
                if entry.Exec and (entry.Type == nil or entry.Type == "Application")
                    and entry.Hidden ~= "true" and entry.NoDisplay ~= "true"
                    and (";" .. (entry.Categories or "") .. ";"):find(";WebBrowser;", 1, true)
                    and (not entry.TryExec or sys.find_program(entry.TryExec)) then
                    local args, program = sys.split_exec(entry.Exec), nil
                    for _, arg in ipairs(args) do -- (skip `env NAME=value ...` in front of the program)
                        if arg:match("[^/]*$") ~= "env" and not arg:find("^[%w_]+=") then program = arg; break end
                    end
                    if program and sys.find_program(program) then
                        found[#found + 1] = {id = id, name = entry.Name or id,
                            command = function(url) return sys.desktop_command(args, url) end}
                    end
                end
            end
        end
    end
    return found
end

-- The PowerShell that lists the browsers of the registry: one line each, "name<TAB>command".
function sys.windows_browser_args()
    local script = [==[
$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
foreach ($root in 'HKLM:\SOFTWARE\Clients\StartMenuInternet', 'HKLM:\SOFTWARE\WOW6432Node\Clients\StartMenuInternet', 'HKCU:\SOFTWARE\Clients\StartMenuInternet') {
  foreach ($key in @(Get-ChildItem -LiteralPath $root)) {
    $sub = $key.OpenSubKey('shell\open\command')
    if ($sub) {
      $name = $key.GetValue('')
      if (-not $name) { $name = $key.PSChildName }
      [Console]::Out.WriteLine($name + [char]9 + $sub.GetValue(''))
    }
  }
}
]==]
    local utf16 = script:gsub("\r", ""):gsub(".", function(char) return char .. "\0" end)
    return {"powershell", "-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden",
        "-EncodedCommand", base64(utf16)}
end

function sys.parse_windows_browsers(output)
    local found, seen = {}, {}
    for line in ((output or ""):gsub("^\239\187\191", "")):gmatch("[^\r\n]+") do
        local name, command = line:match("^(.-)\t(.+)$")
        if name and command then
            local program, rest = command:match('^%s*"([^"]+)"%s*(.*)$')
            if not program then program, rest = command:match("^%s*(.-%.[eE][xX][eE])%s*(.*)$") end
            if not program then program, rest = command:match("^%s*(%S+)%s*(.*)$") end
            local id = program and program:match("[^\\/]+$")
            id = id and id:lower()
            local info = program and utils.file_info(program)
            -- (Internet Explorer is still registered on Windows, but only hands over to Edge)
            if id and id ~= "iexplore.exe" and not seen[id] and info and info.is_file then
                seen[id] = true
                local extra = {}
                for arg in rest:gmatch("%S+") do extra[#extra + 1] = (arg:gsub('"', "")) end
                found[#found + 1] = {id = id, name = name, command = function(url)
                    local args = {program}
                    for _, arg in ipairs(extra) do args[#args + 1] = arg end
                    args[#args + 1] = url
                    return args
                end}
            end
        end
    end
    return found
end

function sys.scan_macos_browsers()
    local names = {"Safari", "Google Chrome", "Firefox", "Firefox Developer Edition", "Microsoft Edge",
        "Brave Browser", "Opera", "Opera GX", "Vivaldi", "Arc", "Chromium", "Orion", "Zen", "Zen Browser",
        "DuckDuckGo", "LibreWolf", "Waterfox", "Floorp", "Tor Browser", "Mullvad Browser", "Thorium", "SigmaOS"}
    local directories = {"/Applications", sys.home_directory() .. "/Applications",
        "/System/Cryptexes/App/System/Applications"}
    local found = {}
    for _, name in ipairs(names) do
        local there = name == "Safari" -- (always installed; where its bundle lives differs between versions)
        for _, directory in ipairs(directories) do
            local info = not there and utils.file_info(directory .. "/" .. name .. ".app")
            if info and info.is_dir then there = true end
        end
        if there then
            found[#found + 1] = {id = name, name = name, command = function(url, background)
                if background then return {"open", "-g", "-a", name, url} end
                return {"open", "-a", name, url}
            end}
        end
    end
    return found
end

-- Sorts by name; two browsers with the same name (a Flatpak and a system one) are told apart by id.
function sys.finish_browsers(list)
    table.sort(list, function(a, b)
        if a.name:lower() ~= b.name:lower() then return a.name:lower() < b.name:lower() end
        return a.id < b.id
    end)
    local count = {}
    for _, entry in ipairs(list) do count[entry.name:lower()] = (count[entry.name:lower()] or 0) + 1 end
    for _, entry in ipairs(list) do
        if count[entry.name:lower()] > 1 then entry.name = entry.name .. " (" .. entry.id .. ")" end
    end
    sys.browsers = list
    return list
end

function sys.installed_browsers()
    if sys.browsers then return sys.browsers end
    if sys.windows then
        local result = sys.run(sys.windows_browser_args())
        return sys.finish_browsers(sys.parse_windows_browsers(result and result.stdout))
    end
    return sys.finish_browsers(sys.macos and sys.scan_macos_browsers() or sys.scan_linux_browsers())
end

-- Makes the list ahead of time when a browser is chosen, so the first website does not wait for it.
-- (Windows asks PowerShell, which takes a moment: that is done beside mpv.)
function sys.prefetch_browsers()
    if sys.browsers or options.browser == "default" then return end
    if sys.windows then
        mp.command_native_async(sys.process(sys.windows_browser_args()), function(success, result)
            if not sys.browsers then
                sys.finish_browsers(sys.parse_windows_browsers(success and result and result.stdout))
            end
        end)
    else
        mp.add_timeout(0.5, function() sys.installed_browsers() end)
    end
end

-- The chosen browser: its entry, or nil for the system's default. When the chosen one is not installed
-- (a .conf file taken from another computer) nothing is chosen and the second result is its id.
function sys.selected_browser()
    local id = options.browser
    if id == "default" or id == "" then return nil end
    for _, entry in ipairs(sys.installed_browsers()) do
        if entry.id == id then return entry end
    end
    return nil, id
end

-- The name the menu shows for a value of `browser`.
function sys.browser_name(id)
    if id == "default" or id == "" then return "System default" end
    for _, entry in ipairs(sys.installed_browsers()) do
        if entry.id == id then return entry.name end
    end
    return id .. " (not installed)"
end

-- The list of the setting: the system's default first, then every installed browser.
function sys.browser_choices()
    local choices = {{"default", "System default", "System default"}}
    for _, entry in ipairs(sys.installed_browsers()) do
        choices[#choices + 1] = {entry.id, entry.name, entry.name}
    end
    return choices
end


-- what the other files use
shared.sys, shared.base64, shared.needs_helper = sys, base64, needs_helper
