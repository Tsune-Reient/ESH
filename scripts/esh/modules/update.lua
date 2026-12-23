-- The "Update" page of the settings menu: tells which version of ESH is installed, asks the repository for a
-- newer release and, on request, runs the installer of the repository (installer/install-*) to replace scripts/esh.
-- It works for an ESH that the installer put there: the installer leaves scripts/esh/.esh-version behind (the
-- commit, the repository and what it follows: "release", or a branch or tag). Loaded by settings.lua the first time the page is opened.
local shared = ...
local mp, options, feature, sys, trim, curl_failure = shared.mp, shared.options, shared.feature, shared.sys, shared.trim, shared.curl_failure
local runtime = shared.state
local tr, trf = feature.tr, feature.trf

local update = {}
feature.update = update

-- (GitHub's hosts: a commit, the installer files, the latest release)
local API_BASE, RAW_BASE, WEB_BASE = "https://api.github.com", "https://raw.githubusercontent.com", "https://github.com"

local state = {
    installed = nil, -- {commit, repo, ref, installed} of scripts/esh/.esh-version
    latest = nil,    -- the newest commit found by the last check
    tag = nil,       -- the release it belongs to (when following releases)
    busy = nil,      -- "check" or "update" while it runs
    message = nil, bad = false,
    finished = false, -- updated: scripts/esh holds a newer version than the one running
}

local function read_installed()
    local text = shared.read(".esh-version")
    if not text then return nil end
    local info = {}
    for key, value in text:gmatch("([%w_]+)=([^\r\n]*)") do info[key] = trim(value) end
    if not (info.commit and info.commit:match("^%x+$")) then return nil end
    -- ("HEAD" is what installers wrote before there were releases)
    if (info.ref or "") == "" or info.ref == "HEAD" then info.ref = "release" end
    return info
end

local function short(commit) return (commit or ""):sub(1, 7) end

local function github_parts(repo)
    local owner, name = (repo or ""):match("^https?://github%.com/([^/]+)/([^/]+)$")
    if not owner then return nil end
    return owner, (name:gsub("%.git$", ""))
end

local function last_line(text)
    local found
    for line in tostring(text or ""):gmatch("[^\r\n]+") do
        if trim(line) ~= "" then found = trim(line) end
    end
    return found and found:sub(1, 160) or nil
end

local function curl_args(url, extra)
    local args = {"curl", "--disable", "--silent", "--show-error", "--location", "--max-redirs", "3",
        "--connect-timeout", "5", "--max-time", "15", "--proto", "=http,https",
        "--header", "User-Agent: " .. (feature.user_agent or "ESH for mpv")}
    for _, arg in ipairs(extra) do args[#args + 1] = arg end
    if options.curl_ssl_no_revoke then table.insert(args, 3, "--ssl-no-revoke") end
    args[#args + 1] = "--url"; args[#args + 1] = url
    return args
end

-- Asks the repository for the newest release (or the newest commit of the --ref the installer was given).
-- done() is called once, on the main thread.
function update.check(done)
    if state.busy then return end
    local info = read_installed()
    state.installed = info
    state.message, state.bad = nil, false
    if not info or not info.repo or info.repo == "" then done(); return end
    state.busy = "check"
    local released = info.ref == "release"
    local function finish(commit, err)
        state.busy = nil
        if commit then state.latest = commit
        else state.message, state.bad = err or tr("Could not ask the repository."), true end
        done()
    end
    local owner, name = github_parts(info.repo)
    if owner then
        -- curl with the HTTP status on a last line; then(body) on 200
        local function ask(url, extra, next_step)
            extra[#extra + 1] = "--write-out"
            extra[#extra + 1] = sys.windows and "\\n%{http_code} %{url_effective}" or "\n%{http_code} %{url_effective}"
            mp.command_native_async(sys.process(curl_args(url, extra)), function(success, result)
                if not success or not result then finish(nil, tr("Could not ask the repository.")); return end
                if result.status ~= 0 then finish(nil, curl_failure(result)); return end
                local body, status, final = (result.stdout or ""):match("^(.*)\n(%d%d%d) (%S*)%s*$")
                if tonumber(status) == 200 then next_step(trim(body), final); return end
                finish(nil, trf("The repository answered %s.", tostring(status or "?")) ..
                    (tonumber(status) == 404 and (" " .. tr("Is it public?")) or ""))
            end)
        end
        local function ask_commit(ref)
            ask(("%s/repos/%s/%s/commits/%s"):format(API_BASE, owner, name, ref),
                {"--header", "Accept: application/vnd.github.sha"}, function(body)
                    if body:match("^%x+$") and #body >= 7 then finish(body)
                    else finish(nil, tr("Could not ask the repository.")) end
                end)
        end
        if not released then ask_commit(info.ref); return end
        -- (the address redirects to the latest release)
        ask(("%s/%s/%s/releases/latest"):format(WEB_BASE, owner, name), {"--head", "--output", sys.windows and "NUL" or "/dev/null"},
            function(_, final)
                local tag = final:match("/releases/tag/([%w%._%-]+)$")
                if not tag then finish(nil, tr("Could not ask the repository.")); return end
                state.tag = tag
                ask_commit(tag)
            end)
    else
        -- (not on GitHub: ask git)
        local args = released and {"git", "ls-remote", "--tags", "--refs", info.repo} or {"git", "ls-remote", info.repo,
            "refs/heads/" .. info.ref, "refs/tags/" .. info.ref .. "^{}", "refs/tags/" .. info.ref}
        mp.command_native_async(sys.process(args), function(success, result)
            if not success or not result or result.status ~= 0 then
                finish(nil, tr("Could not ask the repository.") .. " " .. (last_line(result and result.stderr) or ""))
                return
            end
            local commit, best = nil, nil
            for sha, ref in (result.stdout or ""):gmatch("(%x+)%s+(%S+)") do
                if released then
                    local version = ref:match("^refs/tags/v([%d%.]+)$")
                    if version then
                        -- (compared number by number: 1.0.10 is after 1.0.9)
                        local key = version:gsub("%d+", function(n) return ("%08d"):format(tonumber(n)) end)
                        if not best or key > best then best, commit, state.tag = key, sha, "v" .. version end
                    end
                elseif not commit or ref:sub(-3) == "^{}" then commit = sha end
            end
            if commit then finish(commit) else finish(nil, tr("Could not ask the repository.")) end
        end)
    end
end

local function powershell_quote(text) return "'" .. (tostring(text):gsub("'", "''")) .. "'" end

-- Runs the installer of the repository on this config folder, without asking anything. `merge`: add the new
-- settings to esh.conf (the installer saves a backup first); otherwise esh.conf is left alone.
function update.run(merge, done)
    if state.busy then return end
    local info = read_installed()
    local owner, name = github_parts(info and info.repo)
    if not owner then
        state.message, state.bad = tr("Updating from the menu needs a repository on GitHub. Run the installer yourself."), true
        done(); return
    end
    local config_dir = (mp.command_native({"expand-path", "~~/"}) or ""):gsub("[/\\]+$", "")
    if config_dir == "" then state.message, state.bad = tr("The installer failed."), true; done(); return end
    local file = sys.windows and "install-windows.ps1" or "install-linux-macos.sh"
    local ref = info.ref ~= "release" and info.ref or nil
    -- (the installer of the version being installed)
    local url = ("%s/%s/%s/%s/installer/%s"):format(RAW_BASE, owner, name, ref or state.tag or "HEAD", file)
    local args
    if sys.windows then
        local command = "$ErrorActionPreference='Stop'; "
            .. "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12; "
            .. "$s = (Invoke-WebRequest -UseBasicParsing -Uri " .. powershell_quote(url) .. ").Content; "
            .. "if ($s -is [byte[]]) { $s = [Text.Encoding]::UTF8.GetString($s) }; $s = $s.TrimStart([char]0xFEFF); $ErrorActionPreference = 'Continue'; "
            .. "& ([scriptblock]::Create($s)) -Yes -Path " .. powershell_quote(config_dir) .. " -Repo " .. powershell_quote(info.repo)
            .. " -Lang " .. powershell_quote(options.ui_language)
            .. (ref and (" -Ref " .. powershell_quote(ref)) or "") .. (merge and "" or " -NoMergeConfig")
        args = {"powershell", "-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden", "-ExecutionPolicy", "Bypass", "-Command", command}
    else
        local script = 'set -e; f="$(mktemp)"; trap \'rm -f "$f"\' EXIT; curl -fsSL "$1" -o "$f"; shift; bash "$f" "$@"'
        args = {"/bin/bash", "-c", script, "esh-update", url, "--yes", "--path", config_dir, "--repo", info.repo,
            "--lang", options.ui_language}
        if ref then args[#args + 1] = "--ref"; args[#args + 1] = ref end
        if not merge then args[#args + 1] = "--no-merge-config" end
    end
    state.busy, state.message, state.bad = "update", nil, false
    mp.command_native_async(sys.process(args), function(success, result)
        state.busy = nil
        local output = (result and result.stdout or "") .. "\n" .. (result and result.stderr or "")
        if success and result and result.status == 0 then
            state.installed = read_installed() or info
            if state.installed.commit == info.commit then
                state.message = tr("Up to date.")
            else
                state.finished = true
                shared.restart_pending = true -- (modules not loaded yet are no longer read: they belong to the new version)
                state.message = tr("ESH was updated. Restart mpv for it to take effect.")
            end
        else
            state.bad = true
            state.message = last_line(output) or tr("The installer failed.")
        end
        done()
    end)
end

-- The rows of the page. reopen(id) redraws it; alive() tells
-- whether the page is still the one on screen (an answer that arrives later must not bring the menu back).
function update.rows(reopen, alive)
    local rows = {}
    local function header(id, text) rows[#rows + 1] = {id = id, header = true, text = text} end
    local function refresh(id)
        if alive() then reopen(id)
        elseif state.message and not runtime.menu_open then mp.osd_message(state.message, 8) end
    end
    if not state.finished then state.installed = read_installed() end
    local info = state.installed

    if not info then
        header("update_unknown", tr("ESH was not put here by the installer, so its version is not known."))
        header("update_unknown_how", tr("Run the installer once (Releases page); after that this menu can update ESH."))
        return rows
    end

    local when = (info.installed or ""):match("^(%d%d%d%d%-%d%d%-%d%d)")
    header("update_installed", tr("Installed") .. ": " .. short(info.commit) .. (when and (" (" .. when .. ")") or ""))
    if state.latest then header("update_latest", tr("Newest") .. ": " .. short(state.latest)) end

    local available = state.latest ~= nil and state.latest ~= info.commit and not state.finished
    local status
    if state.busy == "check" then status = tr("Checking for updates…")
    elseif state.busy == "update" then status = tr("Updating… (this takes a moment)")
    elseif state.message then status = state.message
    elseif available then status = tr("An update is available.")
    elseif state.latest then status = tr("Up to date.") end
    if status then header("update_status", (state.bad and "! " or "") .. status) end

    if not state.busy and not state.finished then
        rows[#rows + 1] = {id = "update_check", text = tr("Check for updates"), run = function()
            update.check(function() refresh(state.latest and state.latest ~= (read_installed() or {}).commit and "update_apply" or "update_check") end)
            reopen("update_check")
        end}
        if available then
            rows[#rows + 1] = {id = "update_apply", text = tr("Update ESH"),
                detail = tr("new settings are added to esh.conf; a backup is saved first"),
                run = function() update.run(true, function() refresh("update_quit") end); reopen("update_status") end}
            rows[#rows + 1] = {id = "update_keep", text = tr("Update ESH, leave esh.conf alone"),
                run = function() update.run(false, function() refresh("update_quit") end); reopen("update_status") end}
        end
    end
    if info.repo and info.repo ~= "" then
        rows[#rows + 1] = {id = "update_changelog", text = tr("Open changelog"), run = function()
            local url = info.repo:gsub("/+$", "")
            if github_parts(info.repo) then url = url .. (info.ref == "release" and "/releases" or ("/commits/" .. info.ref)) end
            shared.open_browser(url)
        end}
    end
    if state.finished then
        rows[#rows + 1] = {id = "update_quit", text = tr("Quit mpv"), run = function() mp.command("quit") end}
    end
    return rows
end
