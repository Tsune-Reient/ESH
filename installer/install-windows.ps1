<#
.SYNOPSIS
  ESH installer and updater for Windows.

.DESCRIPTION
  Lists the mpv config folders it finds (the standard one in %APPDATA%, and a portable_config folder next
  to mpv.exe) and lets you choose one, or name your portable mpv.exe yourself. Then it downloads the newest
  ESH from the repository and copies it there. It asks before every step that changes, replaces or creates
  something of yours (-Yes: never). Run it again at any time to update. Your settings (script-opts\esh.conf) are never overwritten unless you use -OverwriteConfig.
  When an update changes the settings file, it offers to rebuild your esh.conf in the new layout,
  keeping your values.

  Easiest: double-click install-windows.bat (it starts this file).

.PARAMETER Path
  Install into this mpv config folder (skips the detection).
.PARAMETER Check
  Only tell whether an update is available (exit code 10 = yes, 0 = no, 2 = not installed).
.PARAMETER Yes
  Never ask, and do every step except installing programs. Fails when the choice is ambiguous (use -Path then).
.PARAMETER Force
  Reinstall even when already up to date.
.PARAMETER OverwriteConfig
  Replace script-opts\esh.conf with the default one (the old one is saved as .bak).
.PARAMETER NoMergeConfig
  Do not offer to bring your esh.conf up to date.
.PARAMETER NoBackup
  With -Yes: do not make a backup of esh.conf before updating it.
.PARAMETER Lang
  Language of the messages, e.g. de or pt-pt (default: the display language of Windows).
.PARAMETER Deps
  Only check the programs ESH can use and offer to install the missing ones.
.PARAMETER Repo
  Another repository (default: the one set below, or the ESH_REPO environment variable).
.PARAMETER Ref
  A branch or tag instead of the latest release (or the ESH_REF environment variable), e.g. main.
.PARAMETER NoGit
  Download a zip even when git is installed.
#>
[CmdletBinding()]
param(
    [string]$Path,
    [switch]$Check,
    [switch]$Yes,
    [switch]$Force,
    [switch]$OverwriteConfig,
    [switch]$NoMergeConfig,
    [switch]$NoBackup,
    [string]$Lang,
    [switch]$Deps,
    [string]$Repo,
    [string]$Ref,
    [switch]$NoGit
)

$DefaultRepo = 'https://github.com/Tsune-Reient/ESH'

# Native programs (git) write to stderr; keep PowerShell 5.1 from turning that into errors.
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }

if (-not $Repo) { $Repo = if ($env:ESH_REPO) { $env:ESH_REPO } else { $DefaultRepo } }
if (-not $Ref)  { $Ref  = $env:ESH_REF }
if ($Ref -eq 'release') { $Ref = '' }    # (the latest release, as with no -Ref)
$script:Track = ''                      # what .esh-version follows: 'release', or the -Ref
$Repo = $Repo.TrimEnd('/')

function Say([string]$t)  { Write-Host $t }
function Ok([string]$t)   { Write-Host $t -ForegroundColor Green }
function Warn([string]$t) { Write-Host $t -ForegroundColor Yellow }
function Fail([string]$t) { Write-Host $t -ForegroundColor Red; exit 1 }

$TmpDir  = Join-Path ([IO.Path]::GetTempPath()) ('esh-install-' + [Guid]::NewGuid().ToString('N'))

function Join-All([string[]]$parts) {
    $r = $parts[0]
    for ($i = 1; $i -lt $parts.Length; $i++) { $r = Join-Path $r $parts[$i] }
    return $r
}

function Is-Dir([string]$p)  { return [bool]($p -and (Test-Path -LiteralPath $p -PathType Container -ErrorAction SilentlyContinue)) }
function Is-File([string]$p) { return [bool]($p -and (Test-Path -LiteralPath $p -PathType Leaf -ErrorAction SilentlyContinue)) }
function Short([string]$s)   { if ($s.Length -gt 7) { return $s.Substring(0, 7) } else { return $s } }

function Expand-UserPath([string]$p) {
    $p = $p.Trim().Trim('"')
    if ($p -eq '~') { $p = $HOME } elseif ($p.StartsWith('~/') -or $p.StartsWith('~\')) { $p = Join-Path $HOME $p.Substring(2) }
    $p = [Environment]::ExpandEnvironmentVariables($p)
    return $p.TrimEnd('\', '/')
}

function Ask([string]$prompt) {
    if ($Yes) { return '' }
    $a = $null
    try { $a = Read-Host $prompt } catch { }
    if ($null -eq $a) { Fail 'Nothing to ask with (no console). Run it with -Yes and -Path DIR.' }   # (end of input is not a yes)
    return ([string]$a).Trim()
}

function Confirm-Yes([string]$question) {      # Enter means yes (and so does -Yes)
    while ($true) {
        $a = Ask "$question [Y/n]"
        if ($a -match '^(y|yes)?$') { return $true }
        if ($a -match '^(n|no)$') { return $false }
    }
}

# ---- language of the messages -------------------------------------------------------------------------

# A culture (de-DE, zh-Hant-TW) -> the code of a file in installer/intl, 'en' for English or an unknown one.
function Get-LangCode([string]$name) {
    $l = $name.ToLowerInvariant().Replace('_', '-')
    if ($l -match '^zh.*hans') { return 'zh' }
    if ($l -match '^zh(.*hant|-(tw|hk|mo))') { return 'zh-tw' }
    if ($l -match '^pt-pt') { return 'pt-pt' }
    $l = ($l -split '-')[0]
    if ($l -eq 'in') { return 'id' }
    if ('be bg cs da de el es et fi fr hi hu id it ja kk ko lt lv nl pl pt ro ru sv th tr uk vi zh'.Split(' ') -contains $l) { return $l }
    return 'en'
}

$script:Messages = $null

# The texts are in intl/CODE.json, next to this script or else in the repository; English is in the code.
function Load-Messages {
    $code = Get-LangCode $(if ($Lang) { $Lang } else { (Get-UICulture).Name })
    if ($code -eq 'en') { return }
    # (piped output, e.g. to mpv, is UTF-8 and not the console's code page)
    try { if ([Console]::IsOutputRedirected) { [Console]::OutputEncoding = New-Object Text.UTF8Encoding $false } } catch { }
    try {
        $file = if ($PSScriptRoot) { Join-All @($PSScriptRoot, 'intl', "$code.json") } else { '' }
        if (-not (Is-File $file)) {
            $parts = Get-GitHubParts
            if (-not $parts) { return }
            New-Item -ItemType Directory -Force -Path $TmpDir | Out-Null
            $file = Join-Path $TmpDir 'messages.json'
            $url = "https://raw.githubusercontent.com/$parts/" + $(if ($Ref) { $Ref } else { 'HEAD' }) + "/installer/intl/$code.json"
            Invoke-WebRequest -Uri $url -OutFile $file -UseBasicParsing -TimeoutSec 10 -ErrorAction Stop
        }
        $script:Messages = [IO.File]::ReadAllText($file) | ConvertFrom-Json
    } catch { }
}

# T TEXT VALUE... -> the English TEXT in the language in use, each %s replaced by a value
function T([string]$text) {
    if ($script:Messages) {
        $found = $script:Messages.PSObject.Properties[$text]
        if ($found) { $text = [string]$found.Value }
    }
    $pieces = $text -split '%s'
    $out = $pieces[0]
    for ($i = 1; $i -lt $pieces.Length; $i++) { $out += [string]$args[$i - 1] + $pieces[$i] }
    return $out
}

# ---- finding mpv --------------------------------------------------------------------------------------

function Resolve-RealExe([string]$exe) {
    # Scoop puts a small mpv.exe shim in PATH; the real program is named in mpv.shim next to it.
    $shim = [IO.Path]::ChangeExtension($exe, 'shim')
    if (Is-File $shim) {
        foreach ($line in @(Get-Content -LiteralPath $shim -ErrorAction SilentlyContinue)) {
            if ($line -match '^\s*path\s*=\s*"?([^"]+?)"?\s*$' -and (Is-File $Matches[1])) { return $Matches[1] }
        }
    }
    # winget and others use links
    try {
        $item = Get-Item -LiteralPath $exe -ErrorAction Stop
        if ($item.LinkType -and $item.Target) {
            $t = [string](@($item.Target)[0])
            if (-not [IO.Path]::IsPathRooted($t)) { $t = Join-Path (Split-Path -Parent $exe) $t }
            if (Is-File $t) { return $t }
        }
    } catch { }
    return $exe
}

function Find-MpvExes {
    $script:Exes = @()
    $found = New-Object System.Collections.ArrayList
    $add = {
        param($p)
        if ($p -and (Is-File $p)) { [void]$found.Add((Resolve-RealExe $p)) }
    }
    foreach ($c in @(Get-Command mpv.exe -All -ErrorAction SilentlyContinue)) { & $add $c.Source }
    # Registered: "mpv --register", mpv-register.bat and mpv-install.bat write App Paths (for the person or for
    # everyone); choosing mpv.exe under "Open with" writes the command.
    foreach ($root in @('HKCU:\Software', 'HKLM:\Software')) {
        foreach ($key in @('Microsoft\Windows\CurrentVersion\App Paths\mpv.exe', 'Classes\Applications\mpv.exe\shell\open\command')) {
            try { $value = [string](Get-ItemProperty -LiteralPath "$root\$key" -ErrorAction Stop).'(default)' } catch { continue }
            if ($value -match '^\s*"?([^"]*[\\/]mpv\.exe)') { & $add ([Environment]::ExpandEnvironmentVariables($Matches[1])) }
        }
    }
    foreach ($proc in @(Get-Process -Name mpv -ErrorAction SilentlyContinue)) { try { & $add $proc.Path } catch { } }

    $dirs = New-Object System.Collections.ArrayList
    foreach ($base in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA, $HOME)) {
        if ($base) {
            [void]$dirs.Add((Join-Path $base 'mpv'))
            [void]$dirs.Add((Join-All @($base, 'Programs', 'mpv')))
        }
    }
    try {
        foreach ($d in [IO.DriveInfo]::GetDrives()) {
            if ($d.DriveType -eq 'Fixed' -and $d.IsReady) { [void]$dirs.Add((Join-Path $d.RootDirectory.FullName 'mpv')) }
        }
    } catch { }
    foreach ($d in $dirs) { & $add (Join-Path $d 'mpv.exe') }

    $scoopRoots = @($env:SCOOP, (Join-Path $HOME 'scoop'), $env:SCOOP_GLOBAL)
    if ($env:ProgramData) { $scoopRoots += (Join-Path $env:ProgramData 'scoop') }
    foreach ($root in $scoopRoots) {
        if ($root) {
            foreach ($f in @(Get-ChildItem -Path (Join-All @($root, 'apps', 'mpv*', 'current', 'mpv.exe')) -ErrorAction SilentlyContinue)) { & $add $f.FullName }
        }
    }
    if ($env:LOCALAPPDATA) {
        foreach ($f in @(Get-ChildItem -Path (Join-All @($env:LOCALAPPDATA, 'Microsoft', 'WinGet', 'Packages', '*mpv*', 'mpv.exe')) -ErrorAction SilentlyContinue)) { & $add $f.FullName }
    }
    foreach ($folder in @((Join-Path $HOME 'Downloads'), (Join-Path $HOME 'Desktop'))) {
        foreach ($f in @(Get-ChildItem -Path (Join-Path $folder 'mpv*') -Directory -ErrorAction SilentlyContinue)) { & $add (Join-Path $f.FullName 'mpv.exe') }
    }
    if ($PSScriptRoot) { & $add (Join-Path $PSScriptRoot 'mpv.exe') }

    $seen = @{}
    foreach ($e in $found) {
        $key = ([IO.Path]::GetFullPath($e)).ToLowerInvariant()
        if (-not $seen.ContainsKey($key)) { $seen[$key] = $true; $script:Exes += $e }
    }
}

$script:Candidates = @()     # existing mpv config folders
$script:Creatable  = @()     # folders that could be created
$script:Exes       = @()

function New-Item2([string]$path, [string]$label, [string]$exe) {
    return [pscustomobject]@{ Path = $path; Label = $label; Exe = $exe }
}

function Add-Unique($list, $item) {
    $key = ([IO.Path]::GetFullPath($item.Path)).ToLowerInvariant()
    foreach ($x in $list) { if (([IO.Path]::GetFullPath($x.Path)).ToLowerInvariant() -eq $key) { return $list } }
    return @($list) + $item
}

function Detect-Folders {
    Find-MpvExes
    $script:Candidates = @(); $script:Creatable = @()

    if ($env:MPV_HOME) {
        $it = New-Item2 $env:MPV_HOME (T '%s (mpv reads only this folder)' 'MPV_HOME') ''
        if (Is-Dir $env:MPV_HOME) { $script:Candidates = Add-Unique $script:Candidates $it }
        else { $script:Creatable = Add-Unique $script:Creatable $it }
    }
    $appdata = if ($env:APPDATA) { Join-Path $env:APPDATA 'mpv' } else { '' }
    if ($appdata) {
        $it = New-Item2 $appdata (T 'standard mpv config folder') ''
        if (Is-Dir $appdata) { $script:Candidates = Add-Unique $script:Candidates $it }
        else { $script:Creatable = Add-Unique $script:Creatable $it }
    }
    foreach ($exe in $script:Exes) {
        $dir = Split-Path -Parent $exe
        $pc = Join-Path $dir 'portable_config'
        $it = New-Item2 $pc (T '%s (mpv reads only this folder)' $exe) $exe
        if (Is-Dir $pc) { $script:Candidates = Add-Unique $script:Candidates $it }
        else { $script:Creatable = Add-Unique $script:Creatable (New-Item2 $pc (T 'new folder next to %s' $exe) $exe) }
    }
}

function Get-EshCommit([string]$dir) {
    $f = Join-All @($dir, 'scripts', 'esh', '.esh-version')
    if (Is-File $f) {
        foreach ($line in @(Get-Content -LiteralPath $f -ErrorAction SilentlyContinue)) {
            if ($line -match '^commit=([0-9a-fA-F]+)\s*$') { return $Matches[1] }
        }
    }
    return ''
}

function Get-EshField([string]$dir, [string]$name) {
    $f = Join-All @($dir, 'scripts', 'esh', '.esh-version')
    if (Is-File $f) {
        foreach ($line in @(Get-Content -LiteralPath $f -ErrorAction SilentlyContinue)) {
            if ($line -match "^$name=(.*)$") { return $Matches[1].Trim() }
        }
    }
    return ''
}

# What to show for a version (the commit without one). On a branch many commits have the same version.
function Get-VersionLabel([string]$version, [string]$ref, [string]$commit) {
    if (-not $version) { return (Short $commit) }
    if ($ref -eq 'release') { return $version }
    return "$version ($(Short $commit))"
}

function Get-InstalledLabel([string]$dir) {
    return (Get-VersionLabel (Get-EshField $dir 'version') (Get-EshField $dir 'ref') (Get-EshCommit $dir))
}

# What the person typed or dropped -> an item, or $null when it cannot be used. mpv.exe, or the folder it is in,
# means the portable_config folder next to it; any other folder is taken as it is.
function Resolve-Choice([string]$p) {
    $p = Expand-UserPath $p
    $exe = ''
    if ($p -match '(^|[\\/])mpv[^\\/]*\.(exe|com)$' -and (Is-File $p)) { $exe = $p }
    elseif ((Is-File (Join-Path $p 'mpv.exe')) -and -not (Get-EshCommit $p)) { $exe = Join-Path $p 'mpv.exe' }
    elseif ((Is-File $p) -or $p -match '\.(exe|com)$') { Warn ("${p}: mpv.exe " + (T 'missing')); return $null }
    if (-not $exe) { return (New-Item2 $p '' '') }
    $exe = Resolve-RealExe $exe
    return (New-Item2 (Join-Path (Split-Path -Parent $exe) 'portable_config') '' $exe)
}

# The numbered list of all folders, found or possible. A portable mpv can be anywhere, so the person can always
# name it, or start it and search again (a running mpv is found wherever it is).
function Pick-Folder {
    while ($true) {
        $items = @()
        foreach ($c in (@($script:Candidates) + @($script:Creatable))) {
            $label = $c.Label
            $ec = Get-EshCommit $c.Path
            if ($ec) { $label += " - ESH $(Get-InstalledLabel $c.Path)" }
            $items += (New-Item2 $c.Path $label $c.Exe)
        }
        for ($i = 0; $i -lt $items.Count; $i++) {
            Write-Host ("  {0}) {1}" -f ($i + 1), $items[$i].Label)
            Write-Host ("       {0}" -f $items[$i].Path) -ForegroundColor DarkGray
        }
        Write-Host ('  c) ' + (T 'portable mpv or another folder: enter the path of mpv.exe or of the folder'))
        Write-Host ('  r) ' + (T 'search again (start your mpv first and it will be found)'))
        $reply = Ask ((T 'Choose') + ' [1]')
        if (-not $reply) { $reply = '1' }
        if ($reply -ieq 'r') { Detect-Folders; continue }
        if ($reply -ieq 'c') {
            $p = Ask ('mpv.exe / ' + (T 'Folder'))
            $pick = if ($p) { Resolve-Choice $p } else { $null }
            if ($pick) { return $pick }
            continue
        }
        $n = 0
        if ([int]::TryParse($reply, [ref]$n) -and $n -ge 1 -and $n -le $items.Count) { return $items[$n - 1] }
    }
}

$script:Target = ''
$script:TargetExe = ''

function Set-Target($item) { $script:Target = $item.Path; $script:TargetExe = $item.Exe }

function Choose-Target {
    if ($Path) { $script:Target = Expand-UserPath $Path; return }
    Detect-Folders
    $cands = @($script:Candidates)
    $installed = @($cands | Where-Object { Get-EshCommit $_.Path })

    if ($installed.Count -eq 1) {
        Say (T 'ESH is installed in %s' $installed[0].Path)
        if (Confirm-Yes (T 'Update it there? (n: choose another folder)')) { Set-Target $installed[0]; return }
    }
    if ($cands.Count -eq 0) { Warn (T 'No mpv config folder exists yet.') }
    if ($Yes) {
        if ($cands.Count -gt 1) { Fail ((T 'Several mpv config folders found.') + ' (-Path DIR)') }
        $only = @($cands + @($script:Creatable))
        if ($only.Count -eq 0) { Fail ((T 'No mpv config folder exists yet.') + ' (-Path DIR)') }
        Set-Target $only[0]
        if ($cands.Count -eq 1) { Say (T 'Found the mpv config folder: %s' $script:Target) }
        return
    }
    Say (T 'Where should ESH go?')
    Set-Target (Pick-Folder)
}

# Asked before anything is downloaded or written
function Confirm-Install([string]$target) {
    $live = Join-All @($target, 'scripts', 'esh')
    if (Test-Path -LiteralPath $live) {
        return (Confirm-Yes (T 'Replace %s with the new version? Changes you made to the files in it are lost.' $live))
    }
    if (Is-Dir $target) { return (Confirm-Yes (T 'Install ESH in this folder?')) }
    $standard = if ($env:APPDATA) { Join-Path $env:APPDATA 'mpv' } else { '' }
    if ((Split-Path -Leaf $target) -eq 'portable_config' -and (Is-Dir $standard)) {
        Warn (T 'Once this folder exists, mpv reads only it and ignores your settings in %s.' $standard)
    }
    return (Confirm-Yes (T 'Create this folder and install ESH in it?'))
}

$script:MissingRequired = 0
$script:MissingOptional = 0
$script:Missing = @()

# $state: ok / required / optional / unsure
function Dep-Line([string]$state, [string]$label, [string]$note, [string]$hint) {
    $tag = '[!]'; $col = 'Yellow'; $name = $label
    switch ($state) {
        'ok'       { $tag = '[+]'; $col = 'Green' }
        'required' { $script:MissingRequired = 1; $label += ' (' + (T 'missing') + ')' }
        'optional' { $script:MissingOptional = 1; $label += ' (' + (T 'missing') + ', ' + (T 'optional') + ')' }
        default    { $tag = '[?]' }
    }
    Write-Host ('  ' + $tag + ' ') -ForegroundColor $col -NoNewline
    Write-Host $label -NoNewline
    Write-Host ('  - ' + $note) -ForegroundColor DarkGray
    if ($state -ne 'ok' -and $hint) {
        Write-Host ('      ' + (T 'install: %s' $hint))
        $script:Missing += [pscustomobject]@{ Name = $name; Command = $hint }
    }
}

# Asks for each missing program whether to install it. Not with -Yes: that is also how the ESH menu updates.
function Offer-Dependencies {
    if ($Yes) { return }
    $seen = @{}; $ran = $false
    foreach ($m in @($script:Missing)) {
        $tool = ($m.Command -split ' ')[0]
        if ($tool -notmatch '^(winget|python|py)$' -or $seen[$m.Command]) { continue }     # (others are notes, not commands)
        $seen[$m.Command] = $true
        if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { continue }
        if (-not (Confirm-Yes (T 'Install %s now? This runs: %s' $m.Name $m.Command))) { continue }
        $ran = $true
        foreach ($c in ($m.Command -split ' ; ')) {
            $words = @($c -split ' ')
            $done = $false
            try { & $words[0] @($words | Select-Object -Skip 1); $done = ($LASTEXITCODE -eq 0) } catch { }
            if (-not $done) { Warn (T 'This command failed: %s' $c); break }
            # (a program installed just now is only in the PATH of new windows)
            foreach ($scope in @('Machine', 'User')) {
                $p = [Environment]::GetEnvironmentVariable('Path', $scope)
                if ($p) { $env:Path += ";$p" }
            }
        }
    }
    if ($ran) { Say ''; Report-Dependencies }
}

function Find-Tool([string]$name) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if ($cmd) { return $true }
    $dirs = @()
    if ($script:TargetExe) { $dirs += (Split-Path -Parent $script:TargetExe) }
    foreach ($e in $script:Exes) { $dirs += (Split-Path -Parent $e) }
    foreach ($d in $dirs) { if (Is-File (Join-Path $d $name)) { return $true } }
    return $false
}

function Test-PythonWebview {
    # ESH tries pythonw, pyw -3, python, py -3; the console twins are used here to be able to run a test
    $result = 'none'
    foreach ($cand in @(@('python'), @('py', '-3'))) {
        $cmd = Get-Command $cand[0] -ErrorAction SilentlyContinue
        if (-not $cmd) { continue }
        $extra = @($cand | Select-Object -Skip 1)
        try {
            & $cmd.Source @extra -c 'import sys; sys.exit(0 if sys.version_info[0] >= 3 else 1)' 2>$null | Out-Null
            if ($LASTEXITCODE -ne 0) { continue }       # (also the Microsoft Store stub, which is not a Python)
            if ($result -eq 'none') { $script:Python = $cand -join ' ' }
            $result = 'nowebview'
            & $cmd.Source @extra -c 'import webview' 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) { return 'ok' }
        } catch { }
    }
    return $result
}

function Report-Dependencies {
    $script:MissingRequired = 0; $script:MissingOptional = 0; $script:Missing = @()
    if (-not $script:Exes -or $script:Exes.Count -eq 0) { Find-MpvExes }
    Say (T 'Programs ESH uses')

    $needs = T 'ESH needs mpv %s or newer' '0.41'
    $exe = $script:TargetExe
    if (-not $exe -and $script:Exes.Count -gt 0) { $exe = $script:Exes[0] }
    if (-not $exe) {
        Dep-Line 'unsure' 'mpv' ((T 'not found; fine if you start it some other way') + " ($needs)")
    } else {
        $ver = ''
        try { $ver = [string](@(& $exe --version 2>$null) -match '^mpv[ -]v?\d' | Select-Object -First 1) } catch { }
        if ($ver -match '^mpv[ -]v?(\d+)\.(\d+)') {
            $label = "mpv $($Matches[1]).$($Matches[2])"
            if ([int]$Matches[1] -eq 0 -and [int]$Matches[2] -lt 41) {
                Dep-Line 'unsure' $label $needs 'https://mpv.io/installation/'
                $script:MissingRequired = 1
            } else { Dep-Line 'ok' $label (T 'the player') }
        } else { Dep-Line 'unsure' 'mpv' $needs }
    }

    if (Get-Command curl.exe -ErrorAction SilentlyContinue) { Dep-Line 'ok' 'curl.exe' (T 'translation') }
    else { Dep-Line 'required' 'curl.exe' (T 'translation') 'Windows 10 (1803+) / Windows 11' }

    $state = if ((Find-Tool 'ffmpeg.exe') -and (Find-Tool 'ffprobe.exe')) { 'ok' } else { 'optional' }
    Dep-Line $state 'ffmpeg.exe + ffprobe.exe' (T 'embedded fonts, joining split sentences, more tracks in the Subtitle browser') 'winget install Gyan.FFmpeg --source winget'

    $window = T 'the Subtitle browser window'
    switch (Test-PythonWebview) {
        'ok'        { Dep-Line 'ok' 'Python 3 + pywebview' $window }
        'nowebview' { Dep-Line 'optional' 'pywebview' $window "$($script:Python) -m pip install pywebview" }
        default     { Dep-Line 'optional' 'Python 3 + pywebview' $window 'winget install Python.Python.3.13 --source winget ; py -m pip install pywebview' }
    }

    $state = if ($exe -or (Find-Tool 'ffplay.exe')) { 'ok' } else { 'optional' }
    Dep-Line $state 'mpv / ffplay' (T 'reading a word aloud') 'winget install Gyan.FFmpeg --source winget'

    if ($script:MissingRequired) { Warn (T 'Something ESH needs is missing: install it first (see above).') }
    elseif ($script:MissingOptional) { Write-Host (T 'The optional ones only matter for the feature named next to them.') -ForegroundColor DarkGray }
    else { Ok (T 'Everything ESH can use is installed.') }
}

# ---- getting ESH --------------------------------------------------------------------------------------

function Test-Git {
    if ($NoGit) { return $false }
    return [bool](Get-Command git -ErrorAction SilentlyContinue)
}

function Get-GitHubParts {
    if ($Repo -match '^https?://github\.com/([^/]+)/([^/]+?)(\.git)?$') { return "$($Matches[1])/$($Matches[2])" }
    return ''
}

# The tag of the latest release
function Get-LatestRelease {
    $parts = Get-GitHubParts
    if (-not $parts) {              # (not on GitHub: the highest version tag)
        $tags = @(& git ls-remote --tags --refs $Repo 2>$null | ForEach-Object { ($_ -split 'refs/tags/')[-1] } |
            Where-Object { $_ -match '^v\d+(\.\d+){0,3}$' } | Sort-Object { [version](($_.Substring(1) + '.0') -replace '^(\d+(\.\d+){0,3}).*', '$1') })
        if ($tags.Count -gt 0) { return $tags[-1] }
        return ''
    }
    try {
        # (the address redirects to the release; no API limit)
        $r = Invoke-WebRequest -Uri "https://github.com/$parts/releases/latest" -Method Head -UseBasicParsing -Headers @{ 'User-Agent' = 'esh-installer' }
        $uri = if ($r.BaseResponse.ResponseUri) { $r.BaseResponse.ResponseUri } else { $r.BaseResponse.RequestMessage.RequestUri }
        if ([string]$uri -match '/releases/tag/([^/]+)$') { return $Matches[1] }
    } catch { }
    return ''
}

# Without -Ref, $Ref becomes the latest release
function Use-Release {
    $script:Track = if ($Ref) { $Ref } else { 'release' }
    if ($Ref) { return }
    $script:Ref = Get-LatestRelease
    if (-not $script:Ref) { Fail ((T 'Could not reach the repository (%s). Check your internet connection.' $Repo) + ' (-Ref main)') }
}

function Get-RemoteCommit {
    $out = ''
    if (Test-Git) {
        $refs = if ($Ref) { @("refs/heads/$Ref", "refs/tags/$Ref^{}", "refs/tags/$Ref") } else { @('HEAD') }
        foreach ($r in $refs) {
            $o = @(& git ls-remote $Repo $r 2>$null)
            if ($LASTEXITCODE -eq 0 -and $o.Count -gt 0) { $out = ([string]$o[0]) -split '\s+' | Select-Object -First 1; if ($out) { break } }
        }
    } else {
        $url = $env:ESH_SHA_URL
        if (-not $url) {
            $parts = Get-GitHubParts
            if (-not $parts) { Fail "Without git, the repository must be a github.com address: $Repo" }
            $url = "https://api.github.com/repos/$parts/commits/" + $(if ($Ref) { $Ref } else { 'HEAD' })
        }
        try {
            $r = Invoke-RestMethod -Uri $url -UseBasicParsing -Headers @{ 'Accept' = 'application/vnd.github.sha'; 'User-Agent' = 'esh-installer' }
            if ($r -is [byte[]]) { $r = [Text.Encoding]::UTF8.GetString($r) }
            $out = ([string]$r).Trim()
        } catch { $out = '' }
    }
    if ($out -match '^[0-9a-f]{7,64}$') { return $out }
    return ''
}

$script:Src = ''

function Fetch-Source {
    if (Test-Git) {
        New-Item -ItemType Directory -Force -Path $TmpDir | Out-Null
        $repoDir = Join-Path $TmpDir 'repo'
        Say (T 'Downloading ESH ...')
        if ($Ref) { & git clone -q --depth 1 --branch $Ref $Repo $repoDir 2>$null } else { & git clone -q --depth 1 $Repo $repoDir 2>$null }
        if ($LASTEXITCODE -ne 0) { Fail (T 'Could not download %s' $Repo) }
        $script:Src = $repoDir
    } else {
        $url = $env:ESH_ZIP_URL
        if (-not $url) {
            $parts = Get-GitHubParts
            if (-not $parts) { Fail "Without git, the repository must be a github.com address: $Repo" }
            $url = "https://github.com/$parts/archive/" + $(if ($Ref) { $Ref } else { 'HEAD' }) + '.zip'
        }
        Say (T 'Downloading ESH ...')
        New-Item -ItemType Directory -Force -Path $TmpDir | Out-Null
        $zip = Join-Path $TmpDir 'esh.zip'
        try { Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing -Headers @{ 'User-Agent' = 'esh-installer' } }
        catch { Fail (T 'Could not download %s' $url) }
        $dest = Join-Path $TmpDir 'unzipped'
        try { Expand-Archive -LiteralPath $zip -DestinationPath $dest -Force } catch { Fail (T 'Could not download %s' $url) }
        $top = @(Get-ChildItem -LiteralPath $dest -Directory) | Select-Object -First 1
        if (-not $top) { Fail (T 'Could not download %s' $url) }
        $script:Src = $top.FullName
    }
    if (-not (Is-File (Join-All @($script:Src, 'scripts', 'esh', 'main.lua')))) { Fail (T 'The download does not look like ESH (%s is missing).' 'scripts\esh\main.lua') }
    if (-not (Is-File (Join-All @($script:Src, 'script-opts', 'esh.conf')))) { Fail (T 'The download does not look like ESH (%s is missing).' 'script-opts\esh.conf') }
}

# The release tag, or else v + the VERSION file of the download
function Get-SourceVersion {
    if ($script:Track -eq 'release') { return $Ref }
    $f = Join-Path $script:Src 'VERSION'
    if (Is-File $f) { return 'v' + [IO.File]::ReadAllText($f).Trim() }
    return ''
}

function Install-Files([string]$target, [string]$commit) {
    $scripts = Join-Path $target 'scripts'
    $opts    = Join-Path $target 'script-opts'
    try { New-Item -ItemType Directory -Force -Path $scripts, $opts -ErrorAction Stop | Out-Null }
    catch { Fail (T 'Cannot write to %s' $target) }

    # (the staging folders are outside scripts\ so mpv never loads a half-copied script)
    $stage = Join-Path $target ".esh-new-$PID"
    $old   = Join-Path $target ".esh-old-$PID"
    foreach ($p in @($stage, $old)) { if (Test-Path -LiteralPath $p) { Remove-Item -Recurse -Force -LiteralPath $p } }
    try { Copy-Item -Recurse -Force -LiteralPath (Join-All @($script:Src, 'scripts', 'esh')) -Destination $stage -ErrorAction Stop }
    catch { Fail (T 'Cannot write to %s' $target) }
    Get-ChildItem -LiteralPath $stage -Recurse -Directory -Filter '__pycache__' -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

    $version = "commit=$commit`nversion=$($script:NewVersion)`nrepo=$Repo`nref=$($script:Track)`ninstalled=" + (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ') + "`n"
    [IO.File]::WriteAllText((Join-Path $stage '.esh-version'), $version, (New-Object Text.UTF8Encoding $false))

    $live = Join-Path $scripts 'esh'
    try {
        if (Test-Path -LiteralPath $live) { Move-Item -LiteralPath $live -Destination $old -ErrorAction Stop }
        Move-Item -LiteralPath $stage -Destination $live -ErrorAction Stop
    } catch {
        if ((Test-Path -LiteralPath $old) -and -not (Test-Path -LiteralPath $live)) { Move-Item -LiteralPath $old -Destination $live -ErrorAction SilentlyContinue }
        Remove-Item -Recurse -Force -LiteralPath $stage -ErrorAction SilentlyContinue
        Fail (T 'Cannot replace %s. Close mpv and the Subtitle browser window, then run this again.' $live)
    }
    if (Test-Path -LiteralPath $old) { Remove-Item -Recurse -Force -LiteralPath $old -ErrorAction SilentlyContinue }

    $conf = Join-Path $opts 'esh.conf'
    $shipped = Join-All @($script:Src, 'script-opts', 'esh.conf')
    if (-not (Test-Path -LiteralPath $conf)) {
        if (-not (Confirm-Yes (T 'Write the default settings to %s?' $conf))) { return }
        try { Copy-Item -LiteralPath $shipped -Destination $conf -ErrorAction Stop } catch { Fail (T 'Cannot write to %s' $conf) }
        Say (T 'Default settings written to %s' $conf)
    } elseif ($OverwriteConfig -and (Confirm-Yes (T 'Replace your settings in %s with the defaults? The old file is saved as a backup.' $conf))) {
        $backup = "$conf.bak." + (Get-Date -Format 'yyyyMMddHHmmss')
        try {
            Copy-Item -LiteralPath $conf -Destination $backup -ErrorAction Stop
            Copy-Item -Force -LiteralPath $shipped -Destination $conf -ErrorAction Stop
        } catch { Fail (T 'Cannot write to %s' $conf) }
        Say (T 'Settings reset to the defaults. The old file was saved as %s' $backup)
    } else {
        Write-Host (T 'Your settings in %s were kept.' $conf) -ForegroundColor DarkGray
        Merge-Config $shipped $conf
    }
}

# The new esh.conf, filled with the user's values: the layout and comments are those of the shipped file.
# Settings listed in installer\renamed-settings.txt keep their value under the new name; settings the new
# version no longer has are left out. Websites 2, 3 ... (not in the shipped file) are kept next to website 1.
function Get-UpdatedSettings([string]$conf, [string]$shipped, [string]$renames) {
    $prefixes = @('browser_provider_', 'browser_custom_url_', 'key_browser_', 'word_click_provider_', 'word_click_custom_url_',
                  'key_word_click_', 'word_select_provider_', 'word_select_custom_url_', 'key_word_select_')
    $site = '^(' + ($prefixes -join '|') + ')([1-9][0-9]?|0[1-9])$'
    # (New-Object: setting names are compared with their case, as mpv does)
    $val = New-Object System.Collections.Hashtable
    $active = New-Object System.Collections.Hashtable
    $optional = New-Object System.Collections.Hashtable
    $was = New-Object System.Collections.Hashtable
    $gone = New-Object System.Collections.Hashtable
    $order = New-Object System.Collections.ArrayList
    $old = [IO.File]::ReadAllText($conf)
    $eol = if ($old.Contains("`r")) { "`r`n" } else { "`n" }
    foreach ($l in ($old -split "`r?`n")) {
        if ($l -cmatch '^([A-Za-z0-9_]+)=(.*)$') {
            if (-not $val.ContainsKey($Matches[1])) { [void]$order.Add($Matches[1]) }
            $val[$Matches[1]] = $Matches[2]
        }
    }
    $lines = @([IO.File]::ReadAllText($shipped) -split "`r?`n")
    if ($lines.Count -gt 1 -and $lines[-1] -eq '') { $lines = @($lines[0..($lines.Count - 2)]) }
    foreach ($l in $lines) {
        if ($l -cmatch '^([A-Za-z0-9_]+)=') { $active[$Matches[1]] = $true }
        elseif ($l -cmatch '^#([A-Za-z0-9_]+)=') { $optional[$Matches[1]] = $true }
    }
    if (Is-File $renames) {
        foreach ($l in ([IO.File]::ReadAllText($renames) -split "`r?`n")) {
            $f = @($l.Trim() -split '\s+')
            if ($l.StartsWith('#') -or $f.Count -ne 2) { continue }
            $o = $f[0]; $n = $f[1]
            if ($val.ContainsKey($o) -and -not $active.ContainsKey($o) -and -not $optional.ContainsKey($o) -and -not $val.ContainsKey($n)) {
                $val[$n] = $val[$o]; $val.Remove($o)
                $was[$n] = if ($was.ContainsKey($o)) { $was[$o] } else { $o }
                $gone[$o] = $true
                [void]$order.Add($n)
            }
        }
    }
    $added = New-Object System.Collections.ArrayList
    $renamed = New-Object System.Collections.ArrayList
    $removed = New-Object System.Collections.ArrayList
    $text = New-Object Text.StringBuilder
    foreach ($line in $lines) {
        $l = $line
        if ($l -cmatch '^([A-Za-z0-9_]+)=') {
            $k = $Matches[1]
            if ($val.ContainsKey($k)) { $l = "$k=" + $val[$k] } else { [void]$added.Add($k) }
            if ($was.ContainsKey($k)) { [void]$renamed.Add($was[$k] + " -> $k") }
            [void]$text.Append($l + $eol)
            foreach ($p in $prefixes) {
                if ($k -cne ($p + '1')) { continue }
                foreach ($m in 2..99) {
                    $x = $p + $m
                    if ($val.ContainsKey($x) -and -not $active.ContainsKey($x)) { [void]$text.Append("$x=" + $val[$x] + $eol) }
                }
            }
            continue
        }
        if ($l -cmatch '^#([A-Za-z0-9_]+)=') {
            $k = $Matches[1]
            if ($val.ContainsKey($k) -and -not $active.ContainsKey($k)) {
                $l = "$k=" + $val[$k]
                if ($was.ContainsKey($k)) { [void]$renamed.Add($was[$k] + " -> $k") }
            }
        }
        [void]$text.Append($l + $eol)
    }
    foreach ($k in $order) {
        if ($val.ContainsKey($k) -and -not $active.ContainsKey($k) -and -not $optional.ContainsKey($k) -and -not $gone.ContainsKey($k) -and $k -cnotmatch $site) {
            [void]$removed.Add($k)
        }
    }
    return [pscustomobject]@{ Text = $text.ToString(); Changed = ($text.ToString() -cne $old.TrimStart([char]0xFEFF))
                              Added = @($added); Renamed = @($renamed); Removed = @($removed) }
}

function Show-Settings([string]$message, $names) {
    $names = @($names)
    if ($names.Count -eq 0) { return }
    $shown = (@($names | Select-Object -First 12)) -join ', '
    if ($names.Count -gt 12) { $shown += ', ...' }
    Say (T $message $names.Count)
    Say "  $shown"
}

function Merge-Config([string]$shipped, [string]$conf) {
    $r = Get-UpdatedSettings $conf $shipped (Join-All @($script:Src, 'installer', 'renamed-settings.txt'))
    if (-not $r.Changed) { return }
    Say ''
    Show-Settings 'New settings that your esh.conf does not have yet: %s' $r.Added
    Show-Settings 'Renamed settings (your values are kept): %s' $r.Renamed
    Show-Settings 'Obsolete settings that will be removed: %s' $r.Removed
    if ($NoMergeConfig) { return }
    if (-not (Confirm-Yes (T 'Update your esh.conf to match this version? Your values are kept, your own comments are not.'))) { return }
    $save = if ($Yes) { -not $NoBackup } else { Confirm-Yes (T 'Save a backup copy of your esh.conf first?') }
    if ($save) {
        $backup = "$conf.bak." + (Get-Date -Format 'yyyyMMddHHmmss')
        try { Copy-Item -LiteralPath $conf -Destination $backup -ErrorAction Stop }
        catch { Warn (T 'Cannot write to %s' $backup); return }
        Say (T 'Backup saved: %s' $backup)
    }
    try {
        [IO.File]::WriteAllText($conf, $r.Text, (New-Object Text.UTF8Encoding $false))
        Ok (T 'esh.conf updated.')
    } catch { Warn (T 'Cannot write to %s' $conf) }
}

# ---- main ---------------------------------------------------------------------------------------------

try {
    Load-Messages
    if ($Deps) {
        Report-Dependencies
        if (-not [Console]::IsInputRedirected) { Offer-Dependencies }
        exit $script:MissingRequired
    }
    if ($Check) {
        $targets = @()
        if ($Path) { $targets = @(Expand-UserPath $Path) }
        else {
            Detect-Folders
            $targets = @($script:Candidates | Where-Object { Get-EshCommit $_.Path } | ForEach-Object { $_.Path })
        }
        if ($targets.Count -eq 0) { Say (T 'ESH is not installed.'); exit 2 }
        Use-Release
        $remote = Get-RemoteCommit
        if (-not $remote) { Fail (T 'Could not reach the repository (%s). Check your internet connection.' $Repo) }
        $status = 0
        foreach ($dir in $targets) {
            $lc = Get-EshCommit $dir
            if (-not $lc) { Say ("${dir}: " + (T 'ESH is not installed.')); if ($status -eq 0) { $status = 2 } }
            elseif ($lc -eq $remote) {
                $shown = if ($script:Track -eq 'release') { $Ref } else { Get-InstalledLabel $dir }
                Ok ("${dir}: " + (T 'ESH is up to date (%s).' $shown))
            }
            else {
                $new = if ($script:Track -eq 'release') { $Ref } else { Short $remote }
                Warn ("${dir}: " + (T 'An update is available: %s' "$(Get-InstalledLabel $dir) -> $new")); $status = 10
            }
        }
        exit $status
    }

    Say (T 'ESH installer')
    Choose-Target
    if (-not $script:Target) { exit 1 }
    $target = $script:Target
    Say (T 'Installing into: %s' $target)

    Use-Release
    $remote = Get-RemoteCommit
    if (-not $remote) { Fail (T 'Could not reach the repository (%s). Check your internet connection.' $Repo) }
    $localCommit = Get-EshCommit $target

    if ($localCommit -and $localCommit -eq $remote -and -not $Force -and -not $OverwriteConfig) {
        $shown = if ($script:Track -eq 'release') { $Ref } else { Get-InstalledLabel $target }
        Ok (T 'ESH is up to date (%s).' $shown)
        Say ''
        Report-Dependencies
        Offer-Dependencies
        exit 0
    }

    if (-not (Confirm-Install $target)) { Say (T 'Nothing was changed.'); exit 0 }
    $oldLabel = Get-InstalledLabel $target      # (read before the files are replaced)
    Fetch-Source
    $script:NewVersion = Get-SourceVersion
    Install-Files $target $remote
    $newLabel = Get-VersionLabel $script:NewVersion $script:Track $remote

    if (-not $localCommit -or $localCommit -eq $remote) { Ok (T 'ESH %s installed.' $newLabel) }
    else { Ok (T 'ESH updated: %s' "$oldLabel -> $newLabel") }
    Say ''
    Report-Dependencies
    Offer-Dependencies
    Say ''
    Say (T 'Start mpv. A welcome window asks for your languages the first time; %s opens the settings.' 'Alt+m')
    Say (T 'To update later, run this installer again.')
} finally {
    if (Test-Path -LiteralPath $TmpDir) { Remove-Item -Recurse -Force -LiteralPath $TmpDir -ErrorAction SilentlyContinue }
}
