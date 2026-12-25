#!/usr/bin/env bash
# ESH installer and updater for Linux and macOS.
#
#   Install / update:   ./install-linux-macos.sh
#   Only check:         ./install-linux-macos.sh --check
#
# It lists the mpv config folders it finds, lets you choose one, downloads the newest ESH from the repository
# and copies it there. It asks before every step that changes, replaces or creates something of yours.
# Run it again at any time to update. Your settings (script-opts/esh.conf) are never overwritten
# unless you ask for it with --overwrite-config. When an update changes the settings file, it offers to
# rebuild your esh.conf in the new layout, keeping your values.
#
# Options:
#   --path DIR          install into this mpv config folder (skips the detection)
#   --check             only tell whether an update is available (exit code 10 = yes, 0 = no, 2 = not installed)
#   -y, --yes           never ask, and do every step except installing programs; fails when the choice is ambiguous (use --path then)
#   --force             reinstall even when already up to date
#   --overwrite-config  replace script-opts/esh.conf with the default one (the old one is saved as .bak)
#   --no-merge-config   do not offer to bring your esh.conf up to date
#   --no-backup         with --yes: do not make a backup of esh.conf before updating it
#   --lang CODE         language of the messages, e.g. de or pt-pt (default: the language of your system)
#   --deps              only check the programs ESH can use and offer to install the missing ones
#   --repo URL          another repository (default: the one below, or $ESH_REPO)
#   --ref NAME          a branch or tag instead of the latest release (or $ESH_REF), e.g. main
#   --no-git            download a zip even when git is installed
#   -h, --help          this text

REPO_URL="${ESH_REPO:-https://github.com/Tsune-Reient/ESH}"
REF="${ESH_REF:-}"
[ "$REF" != release ] || REF=""    # ("release": the latest release, as with no --ref)
TRACK=""                            # what .esh-version follows: "release", or the --ref

TARGET_ARG=""; CHECK=""; YES=""; FORCE=""; OVERWRITE_CONF=""; NO_GIT=""; NO_MERGE=""; NO_BACKUP=""; DEPS_ONLY=""; UI_LANG=""

if [ -t 1 ]; then
    BOLD=$'\033[1m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; RED=$'\033[31m'; DIM=$'\033[2m'; RESET=$'\033[0m'
else
    BOLD=""; GREEN=""; YELLOW=""; RED=""; DIM=""; RESET=""
fi
say()  { printf '%s\n' "$*"; }
ok()   { printf '%s%s%s\n' "$GREEN" "$*" "$RESET"; }
warn() { printf '%s%s%s\n' "$YELLOW" "$*" "$RESET" >&2; }
die()  { printf '%s%s%s\n' "$RED" "$*" "$RESET" >&2; exit 1; }

usage() { awk 'NR>1 { if ($0 !~ /^#/) exit; sub(/^# ?/, ""); print }' "$0"; }

while [ $# -gt 0 ]; do
    case "$1" in
        --path)             [ $# -ge 2 ] || die "--path needs a folder"; TARGET_ARG="$2"; shift 2 ;;
        --path=*)           TARGET_ARG="${1#--path=}"; shift ;;
        --repo)             [ $# -ge 2 ] || die "--repo needs an address"; REPO_URL="$2"; shift 2 ;;
        --repo=*)           REPO_URL="${1#--repo=}"; shift ;;
        --ref)              [ $# -ge 2 ] || die "--ref needs a name"; REF="$2"; shift 2 ;;
        --ref=*)            REF="${1#--ref=}"; shift ;;
        --lang)             [ $# -ge 2 ] || die "--lang needs a language code"; UI_LANG="$2"; shift 2 ;;
        --lang=*)           UI_LANG="${1#--lang=}"; shift ;;
        --check)            CHECK=1; shift ;;
        -y|--yes)           YES=1; shift ;;
        --force)            FORCE=1; shift ;;
        --overwrite-config) OVERWRITE_CONF=1; shift ;;
        --no-git)           NO_GIT=1; shift ;;
        --no-merge-config)  NO_MERGE=1; shift ;;
        --no-backup)        NO_BACKUP=1; shift ;;
        --deps)             DEPS_ONLY=1; shift ;;
        -h|--help)          usage; exit 0 ;;
        *)                  die "Unknown option: $1 (try --help)" ;;
    esac
done

REPO_URL="${REPO_URL%/}"

case "$(uname -s)" in
    Darwin) PLATFORM=mac ;;
    Linux)  PLATFORM=linux ;;
    *)      die "This script is for Linux and macOS. On Windows use install-windows.bat." ;;
esac

TMP="$(mktemp -d 2>/dev/null || mktemp -d -t esh)"
trap 'rm -rf "$TMP"' EXIT

# ---- small helpers ----------------------------------------------------------------------------------

have() { command -v "$1" >/dev/null 2>&1; }

expand_path() {                      # ~ at the start, then an absolute path
    local p="$1"
    case "$p" in "~") p="$HOME" ;; "~/"*) p="$HOME/${p#\~/}" ;; esac
    printf '%s' "${p%/}"
}

canon() { ( cd "$1" 2>/dev/null && pwd -P ); }

ask() {                              # ask "prompt" -> REPLY (empty answer with --yes)
    if [ -n "$YES" ]; then REPLY=""; return 0; fi
    if [ -t 0 ]; then read -r -p "$1" REPLY
    elif [ -r /dev/tty ]; then read -r -p "$1" REPLY </dev/tty
    else die "Nothing to ask with (no terminal). Run it with --yes and --path DIR."; fi || exit 1   # (end of input: do not ask for ever)
}

confirm() {                          # confirm "question" -> true for yes (also for Enter, and with --yes)
    while true; do
        ask "$1 [Y/n]: "
        case "$REPLY" in ""|y|Y|yes|Yes|YES) return 0 ;; n|N|no|No|NO) return 1 ;; esac
    done
}

http_get() {                         # http_get URL [FILE] (to stdout without FILE)
    if have curl; then
        if [ -n "${2:-}" ]; then curl -fsSL --connect-timeout 15 --retry 2 -o "$2" -H 'User-Agent: esh-installer' "$1"
        else curl -fsSL --connect-timeout 15 --retry 2 -H 'User-Agent: esh-installer' -H 'Accept: application/vnd.github.sha' "$1"; fi
    elif have wget; then
        if [ -n "${2:-}" ]; then wget -q -O "$2" "$1"
        else wget -q -O - --header='Accept: application/vnd.github.sha' "$1"; fi
    else
        die "Neither curl nor wget is installed."
    fi
}

use_git() {
    [ -z "$NO_GIT" ] || return 1
    have git || return 1
    # on a Mac without the developer tools, "git" is a stub that opens an installer window
    if [ "$PLATFORM" = mac ]; then xcode-select -p >/dev/null 2>&1 || return 1; fi
    return 0
}

github_parts() {                     # OWNER/NAME of a github.com address
    printf '%s' "$REPO_URL" | sed -n 's#^https\{0,1\}://github\.com/\([^/]*\)/\([^/]*\)$#\1/\2#p' | sed 's#\.git$##'
}

# ---- language of the messages -----------------------------------------------------------------------

# A locale (de_DE.UTF-8, zh-Hant-TW) -> the code of a file in installer/intl, "en" for English, or nothing.
lang_code() {
    local l
    l="$(printf '%s' "$1" | tr '[:upper:]_' '[:lower:]-')"; l="${l%%[.@]*}"
    case "$l" in
        zh*hans*)                         echo zh ;;
        zh*hant*|zh-tw*|zh-hk*|zh-mo*)    echo zh-tw ;;
        pt-pt*)                           echo pt-pt ;;
        in|in-*)                          echo id ;;
        *)
            l="${l%%-*}"
            case "$l" in
                en|be|bg|cs|da|de|el|es|et|fi|fr|hi|hu|id|it|ja|kk|ko|lt|lv|nl|pl|pt|ro|ru|sv|th|tr|uk|vi|zh) echo "$l" ;;
            esac ;;
    esac
}

system_lang() {
    local tag code locale="${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}"
    if [ "$PLATFORM" = mac ]; then
        for tag in $(defaults read -g AppleLanguages 2>/dev/null | tr -d '(),"'); do
            code="$(lang_code "$tag")"; [ -z "$code" ] || { echo "$code"; return 0; }
        done
    fi
    # as gettext does it: LANGUAGE, a list, only counts while the locale is not the plain "C"
    if [ -n "$(lang_code "$locale")" ]; then
        for tag in $(printf '%s' "${LANGUAGE:-}" | tr ':' ' '); do
            code="$(lang_code "$tag")"; [ -z "$code" ] || { echo "$code"; return 0; }
        done
    fi
    lang_code "$locale"
}

MESSAGES=""

# The texts are in intl/CODE.json, next to this script or else in the repository; English is in the code.
load_messages() {
    local code file parts
    code="$(lang_code "${UI_LANG:-$(system_lang)}")"
    case "$code" in ""|en) return 0 ;; esac
    file="$(dirname "$0")/intl/$code.json"
    if [ ! -f "$file" ]; then
        parts="$(github_parts)"; [ -n "$parts" ] || return 0
        file="$TMP/messages.json"
        if have curl; then curl -fsSL --max-time 10 -o "$file" "https://raw.githubusercontent.com/$parts/${REF:-HEAD}/installer/intl/$code.json" 2>/dev/null || return 0
        else wget -q -T 10 -t 1 -O "$file" "https://raw.githubusercontent.com/$parts/${REF:-HEAD}/installer/intl/$code.json" 2>/dev/null || return 0; fi
    fi
    MESSAGES="$(cat "$file")"
}

# t TEXT [VALUE...] -> the English TEXT in the language in use, each %s replaced by a value.
# (The files hold one "English": "translation" per line, without quotes or backslashes inside: tests/installer.)
t() {
    local text="$1" rest
    shift
    rest="${MESSAGES#*"\"$text\": \""}"
    [ "$rest" = "$MESSAGES" ] || text="${rest%%\"*}"
    # shellcheck disable=SC2059
    printf -- "$text" "$@"
}

# ---- finding the mpv config folder ------------------------------------------------------------------

CAND_P=(); CAND_L=()

add_candidate() {                    # add_candidate PATH LABEL  (existing folders only, no duplicates)
    local p="$1" label="$2" c i=0
    [ -d "$p" ] || return 0
    c="$(canon "$p")"; [ -n "$c" ] || return 0
    while [ $i -lt ${#CAND_P[@]} ]; do
        [ "${CAND_P[$i]}" = "$c" ] && return 0
        i=$((i + 1))
    done
    CAND_P+=("$c"); CAND_L+=("$label")
}

detect_candidates() {
    CAND_P=(); CAND_L=()
    [ -z "${MPV_HOME:-}" ] || add_candidate "$MPV_HOME" "$(t "%s (mpv reads only this folder)" MPV_HOME)"
    add_candidate "${XDG_CONFIG_HOME:-$HOME/.config}/mpv" "$(t "standard mpv config folder")"
    [ -z "${XDG_CONFIG_HOME:-}" ] || add_candidate "$HOME/.config/mpv" "$(t "standard mpv config folder")"
    add_candidate "$HOME/.mpv" "$(t "old mpv config folder")"
    if [ "$PLATFORM" = linux ]; then
        add_candidate "$HOME/.var/app/io.mpv.Mpv/config/mpv" "$(t "mpv from %s" Flatpak)"
        add_candidate "$HOME/snap/mpv/current/.config/mpv" "$(t "mpv from %s" Snap)"
    fi
}

esh_commit_in() { sed -n 's/^commit=//p' "$1/scripts/esh/.esh-version" 2>/dev/null | head -n 1; }
short() { printf '%s' "$1" | cut -c1-7; }
esh_version_in() { sed -n 's/^version=//p' "$1/scripts/esh/.esh-version" 2>/dev/null | head -n 1; }
esh_ref_in()     { sed -n 's/^ref=//p' "$1/scripts/esh/.esh-version" 2>/dev/null | head -n 1; }

version_label() {                    # version_label VERSION REF COMMIT -> what to show (the commit without a version)
    if [ -z "$1" ]; then short "$3"
    elif [ "$2" = release ]; then printf '%s' "$1"
    else printf '%s (%s)' "$1" "$(short "$3")"; fi      # (a branch: many commits have the same version)
}

installed_label() {                  # installed_label DIR
    version_label "$(esh_version_in "$1")" "$(esh_ref_in "$1")" "$(esh_commit_in "$1")"
}

ITEM_P=(); ITEM_L=()

pick_item() {                        # numbered list of ITEM_P/ITEM_L -> TARGET
    local i n=${#ITEM_P[@]} reply
    while true; do
        i=0
        while [ $i -lt $n ]; do
            printf '  %s%d)%s %s\n       %s%s%s\n' "$BOLD" $((i + 1)) "$RESET" "${ITEM_L[$i]}" "$DIM" "${ITEM_P[$i]}" "$RESET"
            i=$((i + 1))
        done
        printf '  %sc)%s %s\n' "$BOLD" "$RESET" "$(t "another folder")"
        ask "$(t "Choose") [1]: "; reply="$REPLY"
        [ -n "$reply" ] || reply=1
        case "$reply" in
            c|C) ask "$(t "Folder"): "; [ -n "$REPLY" ] || continue
                 TARGET="$(expand_path "$REPLY")"; return 0 ;;
            *[!0-9]*) ;;
            *) if [ ${#reply} -le 4 ] && [ "$reply" -ge 1 ] && [ "$reply" -le "$n" ]; then TARGET="${ITEM_P[$((reply - 1))]}"; return 0; fi ;;
        esac
    done
}

choose_target() {
    local i n inst_count=0 inst_idx=-1 default_new
    if [ -n "$TARGET_ARG" ]; then TARGET="$(expand_path "$TARGET_ARG")"; return 0; fi
    detect_candidates
    n=${#CAND_P[@]}

    if [ "$n" -eq 0 ]; then
        default_new="${MPV_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/mpv}"
        warn "$(t "No mpv config folder exists yet.")"
        [ -z "$YES" ] || { TARGET="$default_new"; return 0; }
        ITEM_P=("$default_new"); ITEM_L=("$(t "standard mpv config folder")")
        if [ "$PLATFORM" = linux ] && have flatpak && flatpak info io.mpv.Mpv >/dev/null 2>&1; then
            ITEM_P+=("$HOME/.var/app/io.mpv.Mpv/config/mpv"); ITEM_L+=("$(t "mpv from %s" Flatpak)")
        fi
        say "$(t "Where should ESH go?")"
        pick_item; return 0
    fi

    i=0
    while [ $i -lt $n ]; do
        if [ -n "$(esh_commit_in "${CAND_P[$i]}")" ]; then inst_count=$((inst_count + 1)); inst_idx=$i; fi
        i=$((i + 1))
    done

    if [ "$inst_count" -eq 1 ]; then          # ESH is in exactly one place: update it
        TARGET="${CAND_P[$inst_idx]}"
        say "$(t "ESH is installed in %s" "${BOLD}$TARGET${RESET}")"
        [ -z "$YES" ] || return 0
        confirm "$(t "Update it there? (n: choose another folder)")" && return 0
    elif [ "$n" -eq 1 ] && [ -n "$YES" ]; then
        TARGET="${CAND_P[0]}"
        say "$(t "Found the mpv config folder: %s" "${BOLD}$TARGET${RESET}")"
        return 0
    fi

    [ -z "$YES" ] || die "$(t "Several mpv config folders found.") (--path DIR)"
    ITEM_P=(); ITEM_L=()
    i=0
    while [ $i -lt $n ]; do
        local note="${CAND_L[$i]}" c
        c="$(esh_commit_in "${CAND_P[$i]}")"
        [ -z "$c" ] || note="$note - ESH $(installed_label "${CAND_P[$i]}")"
        ITEM_P+=("${CAND_P[$i]}"); ITEM_L+=("$note")
        i=$((i + 1))
    done
    say "$(t "Where should ESH go?")"
    pick_item
}

confirm_install() {                  # confirm_install TARGET   (asked before anything is downloaded or written)
    if [ -e "$1/scripts/esh" ]; then
        confirm "$(t "Replace %s with the new version? Changes you made to the files in it are lost." "$1/scripts/esh")"
    elif [ -d "$1" ]; then confirm "$(t "Install ESH in this folder?")"
    else confirm "$(t "Create this folder and install ESH in it?")"; fi
}

# ---- programs ESH can use ---------------------------------------------------------------------------

pkg_manager() {
    local m
    if [ "$PLATFORM" = mac ]; then have brew && echo brew; return 0; fi
    for m in apt-get dnf pacman zypper apk; do have "$m" && { echo "$m"; return 0; }; done
}

install_cmd() {                      # install_cmd KEY -> a command line, or a short note
    local key="$1" pm pkgs
    pm="$(pkg_manager)"
    case "$key:$pm" in
        curl:*)          pkgs=curl ;;
        ffmpeg:dnf)      pkgs=ffmpeg-free ;;
        ffmpeg:*)        pkgs=ffmpeg ;;
        python:pacman|python:brew) pkgs=python ;;
        python:*)        pkgs=python3 ;;
        webview:apt-get) pkgs="python3-webview python3-gi gir1.2-webkit2-4.1" ;;
        webview:pacman)  pkgs=python-pywebview ;;
        webview:brew)    printf 'python3 -m pip install pywebview'; return 0 ;;
        webview:*)       printf 'python3 -m pip install pywebview   (+ PyGObject, WebKitGTK)'; return 0 ;;
        xdg-open:*)      pkgs=xdg-utils ;;
        fontconfig:*)    pkgs=fontconfig ;;
        clipboard:*)     if [ "${XDG_SESSION_TYPE:-}" = wayland ]; then pkgs=wl-clipboard; else pkgs=xclip; fi ;;
        focus:*)         pkgs=xdotool ;;
    esac
    case "$pm" in
        apt-get) printf 'sudo apt install %s' "$pkgs" ;;
        dnf)     printf 'sudo dnf install %s' "$pkgs" ;;
        pacman)  printf 'sudo pacman -S %s' "$pkgs" ;;
        zypper)  printf 'sudo zypper install %s' "$pkgs" ;;
        apk)     printf 'sudo apk add %s' "$pkgs" ;;
        brew)    printf 'brew install %s' "$pkgs" ;;
        *)       printf '%s' "$pkgs" ;;
    esac
}

MISSING_REQUIRED=0; MISSING_OPTIONAL=0; DEP_L=(); DEP_C=()

dep_line() {                         # dep_line STATE LABEL NOTE [INSTALL-KEY]   (STATE: ok / required / optional / unsure)
    local state="$1" label="$2" name="$2" note="$3" key="${4:-}" tag="[!]" colour="$YELLOW"
    case "$state" in
        ok)       tag="[+]"; colour="$GREEN" ;;
        required) MISSING_REQUIRED=1; label="$label ($(t "missing"))" ;;
        optional) MISSING_OPTIONAL=1; label="$label ($(t "missing"), $(t "optional"))" ;;
        *)        tag="[?]" ;;
    esac
    printf '  %s%s%s %s%s%s\n' "$colour" "$tag" "$RESET" "$label" "$DIM" "  - $note$RESET"
    if [ "$state" != ok ] && [ -n "$key" ]; then
        printf '      %s\n' "$(t "install: %s" "$(install_cmd "$key")")"
        DEP_L+=("$name"); DEP_C+=("$(install_cmd "$key")")
    fi
}

# Asks for each missing program whether to install it. Not with --yes: that is also how the ESH menu updates,
# where nobody could answer sudo.
offer_dependencies() {
    local i=0 cmd seen="|" ran=""
    [ -z "$YES" ] && [ -n "$(pkg_manager)" ] || return 0
    [ -t 0 ] || { : </dev/tty; } 2>/dev/null || return 0
    while [ $i -lt ${#DEP_C[@]} ]; do
        cmd="${DEP_C[$i]}"; i=$((i + 1))
        case "$cmd" in *"("*) continue ;; esac              # (a note for the person, not a whole command)
        case "$seen" in *"|$cmd|"*) continue ;; esac
        seen="$seen$cmd|"
        [ "$(id -u)" != 0 ] || cmd="${cmd#sudo }"
        confirm "$(t "Install %s now? This runs: %s" "${DEP_L[$((i - 1))]}" "$cmd")" || continue
        ran=1
        # shellcheck disable=SC2086
        if [ -t 0 ]; then $cmd; else $cmd </dev/tty; fi || warn "$(t "This command failed: %s" "$cmd")"
    done
    [ -z "$ran" ] || { hash -r; say ""; report_dependencies; }
}

python_cmd() { if have python3; then echo python3; elif have python; then echo python; fi; }

report_dependencies() {
    local ver maj min py needs aloud extras window
    needs="$(t "ESH needs mpv %s or newer" 0.41)"; aloud="$(t "reading a word aloud")"; window="$(t "the Subtitle browser window")"
    extras="$(t "embedded fonts, joining split sentences, more tracks in the Subtitle browser")"
    MISSING_REQUIRED=0; MISSING_OPTIONAL=0; DEP_L=(); DEP_C=()
    say "${BOLD}$(t "Programs ESH uses")${RESET}"

    if have mpv; then
        # (the version is not always the first line: mpv may warn about a second config folder before it)
        ver="$(mpv --version 2>/dev/null | sed -n 's/^mpv[ -]v\{0,1\}\([0-9][0-9]*\)\.\([0-9][0-9]*\).*/\1 \2/p' | head -n 1)"
        maj="${ver%% *}"; min="${ver##* }"
        if [ -z "$ver" ]; then dep_line unsure "mpv" "$needs"
        elif [ "$maj" -eq 0 ] && [ "$min" -lt 41 ]; then
            dep_line unsure "mpv $maj.$min" "$needs"; MISSING_REQUIRED=1
        else dep_line ok "mpv $maj.$min" "$(t "the player")"; fi
    elif [ "$PLATFORM" = linux ] && have flatpak && flatpak info io.mpv.Mpv >/dev/null 2>&1; then
        dep_line ok "mpv (Flatpak)" "$(t "the player")"
    else
        dep_line unsure "mpv" "$(t "not found; fine if you start it some other way") ($needs)"
    fi

    if have curl; then dep_line ok "curl" "$(t "translation")"
    else dep_line required "curl" "$(t "translation")" curl; fi

    if have ffmpeg && have ffprobe; then dep_line ok "ffmpeg + ffprobe" "$extras"
    else dep_line optional "ffmpeg + ffprobe" "$extras" ffmpeg; fi

    # Subtitle browser: Python 3 and pywebview
    py="$(python_cmd)"
    if [ -z "$py" ] || ! "$py" -c 'import sys; sys.exit(0 if sys.version_info[0] >= 3 else 1)' >/dev/null 2>&1; then
        dep_line optional "Python 3" "$window" python
    else
        "$py" - >/dev/null 2>&1 <<'PYEOF'
import sys
try:
    import webview
except Exception:
    sys.exit(2)
if sys.platform.startswith("linux"):
    ok = False
    try:
        import gi
        for ns, ver in (("WebKit2", "4.1"), ("WebKit2", "4.0"), ("WebKit", "6.0")):
            try:
                gi.require_version("Gtk", "3.0" if ns == "WebKit2" else "4.0")
                gi.require_version(ns, ver); ok = True; break
            except Exception:
                pass
    except Exception:
        pass
    if not ok:
        for mod in ("PyQt5", "PyQt6", "PySide2", "PySide6"):
            try:
                __import__(mod); ok = True; break
            except Exception:
                pass
    if not ok:
        sys.exit(3)
PYEOF
        case $? in
            0) dep_line ok "Python 3 + pywebview" "$window" ;;
            3) dep_line optional "WebKitGTK (PyGObject) / Qt" "$window" webview ;;
            *) dep_line optional "pywebview" "$window" webview ;;
        esac
    fi

    if have mpv || have ffplay; then dep_line ok "mpv / ffplay" "$aloud"
    else dep_line optional "ffplay" "$aloud" ffmpeg; fi

    if [ "$PLATFORM" = linux ]; then
        if have xdg-open; then dep_line ok "xdg-open" "$(t "opening websites")"
        else dep_line optional "xdg-open" "$(t "opening websites")" xdg-open; fi
        if have fc-list; then dep_line ok "fc-list" "$(t "the list of fonts in the settings menu")"
        else dep_line optional "fc-list" "$(t "the list of fonts in the settings menu")" fontconfig; fi
        if have wl-copy || have xclip || have xsel; then dep_line ok "wl-copy / xclip / xsel" "$(t "copying the subtitle")"
        else dep_line optional "wl-copy / xclip" "$(t "copying the subtitle")" clipboard; fi
        if [ "${XDG_SESSION_TYPE:-}" = x11 ]; then
            if have xdotool || have wmctrl; then dep_line ok "xdotool / wmctrl" "$(t "keeping the keyboard focus on mpv after a website opens")"
            else dep_line optional "xdotool" "$(t "keeping the keyboard focus on mpv after a website opens")" focus; fi
        fi
    fi

    if [ $MISSING_REQUIRED -eq 1 ]; then warn "$(t "Something ESH needs is missing: install it first (see above).")"
    elif [ $MISSING_OPTIONAL -eq 1 ]; then say "${DIM}$(t "The optional ones only matter for the feature named next to them.")${RESET}"
    else ok "$(t "Everything ESH can use is installed.")"; fi
}

# ---- getting ESH ------------------------------------------------------------------------------------

latest_release() {                   # the tag of the latest release
    local parts out
    parts="$(github_parts)"
    if [ -z "$parts" ]; then         # (not on GitHub: the highest version tag)
        out="$(git ls-remote --tags --refs "$REPO_URL" 2>/dev/null | sed 's#.*refs/tags/##' | grep -E '^v[0-9]+([.][0-9]+)*$' | sort -V | tail -n 1)"
    elif have curl; then             # (the address redirects to the release; no API limit)
        out="$(curl -fsSLI --connect-timeout 15 --retry 2 -o /dev/null -w '%{url_effective}' "https://github.com/$parts/releases/latest" 2>/dev/null)"
        case "$out" in */releases/tag/*) out="${out##*/}" ;; *) out="" ;; esac
    else
        http_get "https://api.github.com/repos/$parts/releases/latest" "$TMP/release.json" 2>/dev/null || return 1
        out="$(sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' "$TMP/release.json" | head -n 1)"
    fi
    [ -n "$out" ] || return 1
    printf '%s' "$out"
}

use_release() {                      # without --ref, REF becomes the latest release
    TRACK="${REF:-release}"
    [ -z "$REF" ] || return 0
    REF="$(latest_release)" || die "$(t "Could not reach the repository (%s). Check your internet connection." "$REPO_URL") (--ref main)"
}

remote_commit() {
    local out="" ref
    if use_git; then
        if [ -z "$REF" ]; then out="$(git ls-remote "$REPO_URL" HEAD 2>/dev/null | awk 'NR==1{print $1}')"
        else
            for ref in "refs/heads/$REF" "refs/tags/$REF^{}" "refs/tags/$REF"; do
                out="$(git ls-remote "$REPO_URL" "$ref" 2>/dev/null | awk 'NR==1{print $1}')"
                [ -z "$out" ] || break
            done
        fi
    else
        local url="${ESH_SHA_URL:-}" parts
        if [ -z "$url" ]; then
            parts="$(github_parts)"
            [ -n "$parts" ] || die "Without git, the repository must be a github.com address: $REPO_URL"
            url="https://api.github.com/repos/$parts/commits/${REF:-HEAD}"
        fi
        out="$(http_get "$url" 2>/dev/null | tr -d '[:space:]')"
    fi
    case "$out" in *[!0-9a-f]*|"") return 1 ;; esac
    printf '%s' "$out"
}

SRC=""

fetch_source() {                     # sets SRC to a folder holding scripts/ and script-opts/
    if use_git; then
        local repo="$TMP/repo"
        say "$(t "Downloading ESH ...")"
        if [ -n "$REF" ]; then git -c advice.detachedHead=false clone -q --depth 1 --branch "$REF" "$REPO_URL" "$repo" || die "$(t "Could not download %s" "$REPO_URL")"
        else git clone -q --depth 1 "$REPO_URL" "$repo" || die "$(t "Could not download %s" "$REPO_URL")"; fi
        SRC="$repo"
    else
        local url="${ESH_ZIP_URL:-}" parts top
        if [ -z "$url" ]; then
            parts="$(github_parts)"
            [ -n "$parts" ] || die "Without git, the repository must be a github.com address: $REPO_URL"
            url="https://github.com/$parts/archive/${REF:-HEAD}.zip"
        fi
        say "$(t "Downloading ESH ...")"
        http_get "$url" "$TMP/esh.zip" || die "$(t "Could not download %s" "$url")"
        mkdir -p "$TMP/unzipped"
        if have unzip; then unzip -q -o "$TMP/esh.zip" -d "$TMP/unzipped"
        elif have bsdtar; then bsdtar -xf "$TMP/esh.zip" -C "$TMP/unzipped"
        elif have python3; then python3 -m zipfile -e "$TMP/esh.zip" "$TMP/unzipped"
        elif have ditto; then ditto -x -k "$TMP/esh.zip" "$TMP/unzipped"
        else die "unzip: $(t "missing")"; fi
        top="$(find "$TMP/unzipped" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
        [ -n "$top" ] || die "$(t "Could not download %s" "$url")"
        SRC="$top"
    fi
    [ -f "$SRC/scripts/esh/main.lua" ] || die "$(t "The download does not look like ESH (%s is missing)." scripts/esh/main.lua)"
    [ -f "$SRC/script-opts/esh.conf" ] || die "$(t "The download does not look like ESH (%s is missing)." script-opts/esh.conf)"
}

source_version() {                   # the release tag, or else v + the VERSION file of the download
    local v
    if [ "$TRACK" = release ]; then printf '%s' "$REF"; return 0; fi
    v="$(tr -d '[:space:]' 2>/dev/null < "$SRC/VERSION")"
    [ -z "$v" ] || printf 'v%s' "$v"
}

install_files() {                    # install_files TARGET COMMIT
    local target="$1" commit="$2" stage old backup
    stage="$target/.esh-new.$$"; old="$target/.esh-old.$$"
    mkdir -p "$target/scripts" "$target/script-opts" || die "$(t "Cannot write to %s" "$target")"
    rm -rf "$stage" "$old"
    cp -R "$SRC/scripts/esh" "$stage" || die "$(t "Cannot write to %s" "$target")"
    find "$stage" -name '__pycache__' -type d -prune -exec rm -rf {} + 2>/dev/null
    printf 'commit=%s\nversion=%s\nrepo=%s\nref=%s\ninstalled=%s\n' "$commit" "$NEW_VERSION" "$REPO_URL" "$TRACK" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$stage/.esh-version"
    # (the staging folders are outside scripts/ so mpv never loads a half-copied script)
    [ ! -e "$target/scripts/esh" ] || mv "$target/scripts/esh" "$old" || die "$(t "Cannot write to %s" "$target/scripts/esh")"
    mv "$stage" "$target/scripts/esh" || { [ ! -e "$old" ] || mv "$old" "$target/scripts/esh"; die "$(t "Cannot write to %s" "$target/scripts/esh")"; }
    rm -rf "$old"

    local conf="$target/script-opts/esh.conf"
    if [ ! -e "$conf" ]; then
        confirm "$(t "Write the default settings to %s?" "$conf")" || return 0
        cp "$SRC/script-opts/esh.conf" "$conf" || die "$(t "Cannot write to %s" "$conf")"
        say "$(t "Default settings written to %s" "$conf")"
    elif [ -n "$OVERWRITE_CONF" ] && confirm "$(t "Replace your settings in %s with the defaults? The old file is saved as a backup." "$conf")"; then
        backup="$conf.bak.$(date +%Y%m%d%H%M%S)"
        { cp -p "$conf" "$backup" && cp "$SRC/script-opts/esh.conf" "$conf"; } || die "$(t "Cannot write to %s" "$conf")"
        say "$(t "Settings reset to the defaults. The old file was saved as %s" "$backup")"
    else
        say "${DIM}$(t "Your settings in %s were kept." "$conf")${RESET}"
        merge_config "$SRC/script-opts/esh.conf" "$conf"
    fi
}

# The new esh.conf, filled with the user's values: the layout and comments are those of the shipped file.
# Settings listed in installer/renamed-settings.txt keep their value under the new name; settings the new
# version no longer has are left out. Websites 2, 3 ... (not in the shipped file) are kept next to website 1.
MERGE_AWK='
BEGIN { np = split("browser_provider_ browser_custom_url_ key_browser_ word_click_provider_ word_click_custom_url_ key_word_click_ word_select_provider_ word_select_custom_url_ key_word_select_", P, " ") }
function is_site(k,    i, n) {
    for (i = 1; i <= np; i++) if (index(k, P[i]) == 1) {
        n = substr(k, length(P[i]) + 1)
        if (n ~ /^[0-9][0-9]?$/ && n + 0 > 0) return 1
    }
    return 0
}
{ sub(/\r$/, ""); sub(/^\357\273\277/, "") }
FILENAME == ARGV[1] { if ($0 !~ /^#/ && NF == 2) { ro[++nr] = $1; rn[nr] = $2 }; next }
FILENAME == ARGV[2] {
    if (match($0, /^[A-Za-z0-9_]+=/)) {
        k = substr($0, 1, RLENGTH - 1)
        if (!(k in val)) order[++nu] = k
        val[k] = substr($0, RLENGTH + 1)
    }
    next
}
{
    line[++ns] = $0
    if (match($0, /^[A-Za-z0-9_]+=/)) active[substr($0, 1, RLENGTH - 1)] = 1
    else if (match($0, /^#[A-Za-z0-9_]+=/)) optional[substr($0, 2, RLENGTH - 2)] = 1
}
END {
    for (i = 1; i <= nr; i++) {
        o = ro[i]; n = rn[i]
        if ((o in val) && !(o in active) && !(o in optional) && !(n in val)) {
            val[n] = val[o]; delete val[o]
            was[n] = (o in was) ? was[o] : o; gone[o] = 1
            order[++nu] = n
        }
    }
    for (i = 1; i <= ns; i++) {
        l = line[i]
        if (match(l, /^[A-Za-z0-9_]+=/)) {
            k = substr(l, 1, RLENGTH - 1)
            if (k in val) l = k "=" val[k]
            else print "added " k > report
            if (k in was) print "renamed " was[k] " -> " k > report
            printf "%s%s", l, eol
            for (p = 1; p <= np; p++) if (k == P[p] "1")
                for (m = 2; m <= 99; m++) { x = P[p] m; if ((x in val) && !(x in active)) printf "%s=%s%s", x, val[x], eol }
            continue
        }
        if (match(l, /^#[A-Za-z0-9_]+=/)) {
            k = substr(l, 2, RLENGTH - 2)
            if ((k in val) && !(k in active)) {
                l = k "=" val[k]
                if (k in was) print "renamed " was[k] " -> " k > report
            }
        }
        printf "%s%s", l, eol
    }
    for (i = 1; i <= nu; i++) {
        k = order[i]
        if ((k in val) && !(k in active) && !(k in optional) && !(k in gone) && !is_site(k)) print "removed " k > report
    }
}'

names_of() {                         # names_of KIND REPORT -> COUNT and SHOWN (at most 12 names); fails when none
    local names
    names="$(sed -n "s/^$1 //p" "$2")"
    [ -n "$names" ] || return 1
    COUNT="$(printf '%s\n' "$names" | wc -l | tr -d ' ')"
    SHOWN="$(printf '%s\n' "$names" | head -n 12 | tr '\n' ',' | sed 's/,$//; s/,/, /g')"
    [ "$COUNT" -le 12 ] || SHOWN="$SHOWN, ..."
}

merge_config() {                     # merge_config SHIPPED_CONF USER_CONF
    local shipped="$1" conf="$2" renames="$SRC/installer/renamed-settings.txt" new="$TMP/esh.conf.new"
    local report="$TMP/esh.conf.report" backup="" eol
    [ -f "$renames" ] || renames=/dev/null
    eol=$'\n'; if grep -q $'\r' "$conf" 2>/dev/null; then eol=$'\r\n'; fi
    : > "$report"
    LC_ALL=C awk -v report="$report" -v eol="$eol" "$MERGE_AWK" "$renames" "$conf" "$shipped" > "$new" && [ -s "$new" ] \
        || { warn "$(t "Cannot write to %s" "$new")"; return 0; }
    if cmp -s "$new" "$conf"; then return 0; fi
    say ""
    if names_of added "$report"; then say "$(t "New settings that your esh.conf does not have yet: %s" "${BOLD}$COUNT${RESET}")"; say "  $SHOWN"; fi
    if names_of renamed "$report"; then say "$(t "Renamed settings (your values are kept): %s" "${BOLD}$COUNT${RESET}")"; say "  $SHOWN"; fi
    if names_of removed "$report"; then say "$(t "Obsolete settings that will be removed: %s" "${BOLD}$COUNT${RESET}")"; say "  $SHOWN"; fi
    [ -z "$NO_MERGE" ] || return 0
    confirm "$(t "Update your esh.conf to match this version? Your values are kept, your own comments are not.")" || return 0
    if [ -n "$YES" ]; then backup="${NO_BACKUP:+no}"
    else confirm "$(t "Save a backup copy of your esh.conf first?")" || backup=no; fi
    if [ "$backup" != no ]; then
        backup="$conf.bak.$(date +%Y%m%d%H%M%S)"
        cp -p "$conf" "$backup" || { warn "$(t "Cannot write to %s" "$backup")"; return 0; }
        say "$(t "Backup saved: %s" "$backup")"
    fi
    # (written into the existing file: a symbolic link and the file's permissions stay)
    if cat "$new" > "$conf"; then ok "$(t "esh.conf updated.")"
    else warn "$(t "Cannot write to %s" "$conf")"; fi
}

# ---- main -------------------------------------------------------------------------------------------

load_messages

if [ -n "$DEPS_ONLY" ]; then
    report_dependencies
    offer_dependencies
    exit $MISSING_REQUIRED
fi

if [ -n "$CHECK" ]; then
    targets=()
    if [ -n "$TARGET_ARG" ]; then targets+=("$(expand_path "$TARGET_ARG")")
    else
        detect_candidates
        i=0
        while [ $i -lt ${#CAND_P[@]} ]; do
            [ -z "$(esh_commit_in "${CAND_P[$i]}")" ] || targets+=("${CAND_P[$i]}")
            i=$((i + 1))
        done
    fi
    [ ${#targets[@]} -gt 0 ] || { say "$(t "ESH is not installed.")"; exit 2; }
    use_release
    remote="$(remote_commit)" || die "$(t "Could not reach the repository (%s). Check your internet connection." "$REPO_URL")"
    status=0
    for dir in "${targets[@]}"; do
        local_c="$(esh_commit_in "$dir")"
        new_label="$(short "$remote")"; [ "$TRACK" != release ] || new_label="$REF"
        if [ -z "$local_c" ]; then say "$dir: $(t "ESH is not installed.")"; [ $status -ne 0 ] || status=2
        elif [ "$local_c" = "$remote" ]; then shown="$(installed_label "$dir")"; [ "$TRACK" != release ] || shown="$REF"
            ok "$dir: $(t "ESH is up to date (%s)." "$shown")"
        else warn "$dir: $(t "An update is available: %s" "$(installed_label "$dir") -> $new_label")"; status=10; fi
    done
    exit $status
fi

say "${BOLD}$(t "ESH installer")${RESET}"
choose_target
[ -n "$TARGET" ] || exit 1
say "$(t "Installing into: %s" "${BOLD}$TARGET${RESET}")"

use_release
remote="$(remote_commit)" || die "$(t "Could not reach the repository (%s). Check your internet connection." "$REPO_URL")"
local_c="$(esh_commit_in "$TARGET")"

if [ -n "$local_c" ] && [ "$local_c" = "$remote" ] && [ -z "$FORCE" ] && [ -z "$OVERWRITE_CONF" ]; then
    shown="$(installed_label "$TARGET")"; [ "$TRACK" != release ] || shown="$REF"
    ok "$(t "ESH is up to date (%s)." "$shown")"
    say ""
    report_dependencies
    offer_dependencies
    exit 0
fi

confirm_install "$TARGET" || { say "$(t "Nothing was changed.")"; exit 0; }
old_label="$(installed_label "$TARGET")"     # (read before the files are replaced)
fetch_source
NEW_VERSION="$(source_version)"
install_files "$TARGET" "$remote"
new_label="$(version_label "$NEW_VERSION" "$TRACK" "$remote")"

if [ -z "$local_c" ] || [ "$local_c" = "$remote" ]; then ok "$(t "ESH %s installed." "$new_label")"
else ok "$(t "ESH updated: %s" "$old_label -> $new_label")"; fi
say ""
report_dependencies
offer_dependencies
say ""
say "$(t "Start mpv. A welcome window asks for your languages the first time; %s opens the settings." "${BOLD}Alt+m${RESET}")"
say "$(t "To update later, run this installer again.")"
