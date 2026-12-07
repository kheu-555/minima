#!/usr/bin/env bash
set -u
target="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/minima"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
with_niri=1; with_hypr=1; start=0
for a in "$@"; do
    case "$a" in
        --no-niri) with_niri=0 ;;
        --no-hyprland) with_hypr=0 ;;
        --start) start=1 ;;
        -h|--help)
            echo "Installs minima: copies the shell, reports what is missing and sets it to start with niri or Hyprland."
            echo "  bash install-minima.sh              install and hook into niri / Hyprland"
            echo "  bash install-minima.sh --no-niri    do not touch the niri configuration"
            echo "  bash install-minima.sh --no-hyprland  do not touch the Hyprland configuration"
            echo "  bash install-minima.sh --start      also start it now"
            exit 0 ;;
        *) echo "Unknown option $a (try --help)"; exit 1 ;;
    esac
done
if [ -t 1 ]; then c1=$'\e[38;5;208m'; c2=$'\e[38;5;147m'; c0=$'\e[0m'; else c1=""; c2=""; c0=""; fi
ok() { echo "  ${c2}✓${c0} $*"; }
warn() { echo "  ${c1}!${c0} $*"; }
heading() { echo; echo "${c1}$*${c0}"; }

heading "1. Quickshell"
if command -v qs >/dev/null 2>&1; then ok "qs: $(qs --version 2>/dev/null | head -n 1)"
else warn "Could not find «qs». Install quickshell (on Arch: quickshell, or quickshell-git from the AUR) and run this again."; exit 1; fi

heading "2. Copying the shell to $target"
if [ "$here" = "$target" ]; then
    ok "you are already running it from there"
else
    if [ -e "$target" ]; then
        backup="$target.before-$(date +%Y%m%d-%H%M%S)"
        mv "$target" "$backup" && ok "your previous version was moved to $backup"
    fi
    mkdir -p "$(dirname "$target")"
    cp -r "$here" "$target" && rm -f "$target/install-minima.sh" && ok "copied" || { warn "could not copy"; exit 1; }
fi

heading "3. Programs it uses"
missing=()
check() {
    if command -v "$1" >/dev/null 2>&1; then ok "$1"
    else warn "$1 — $2"; missing+=("$3"); fi
}
check cava "audio visualizer" cava
check wl-paste "launcher clipboard" wl-clipboard
check ffmpeg "recording saturation" ffmpeg
check gpu-screen-recorder "screen recording (on Arch it may be in the AUR)" gpu-screen-recorder
check brightnessctl "brightness control" brightnessctl
check nmcli "Wi-Fi and network" networkmanager
check notify-send "recorder notifications" libnotify
check wpctl "volume" wireplumber
for opt in ghostty btop fastfetch micro; do
    command -v "$opt" >/dev/null 2>&1 && ok "$opt (the shell applies its colors)"
done
pam=$(find /usr/lib /usr/lib64 /lib /lib64 -name pam_unix.so 2>/dev/null | head -n 1)
if [ -n "$pam" ]; then ok "PAM (lock screen)"
else warn "Could not find pam_unix.so: the lock screen will not be able to check your password"; fi
if [ "${#missing[@]}" -gt 0 ]; then
    echo
    if command -v pacman >/dev/null 2>&1; then echo "  To install what is missing:  sudo pacman -S --needed ${missing[*]}"
    else echo "  Install with your package manager: ${missing[*]}"; fi
fi

heading "4. Start with your compositor"
cfg_home="${XDG_CONFIG_HOME:-$HOME/.config}"
niri_cfg="$cfg_home/niri/config.kdl"
hypr_dir="$cfg_home/hypr"
hypr_lua="$hypr_dir/hyprland.lua"
hypr_conf="$hypr_dir/hyprland.conf"

setup_niri() {
    local backup="$niri_cfg.before-minima"
    if grep -E 'spawn-at-startup|spawn-sh-at-startup' "$niri_cfg" | grep -v '^[[:space:]]*//' | grep -qE 'minima|quickshell|"qs"'; then
        ok "niri already starts quickshell; not adding another line (two instances would draw two bars)"
        grep -nE 'spawn(-sh)?-at-startup.*(minima|quickshell|"qs")' "$niri_cfg" | sed 's/^/      /'
        return
    fi
    [ -e "$backup" ] || cp "$niri_cfg" "$backup"
    printf '\nspawn-at-startup "qs" "-n" "-c" "minima"\n' >> "$niri_cfg"
    if command -v niri >/dev/null 2>&1 && ! niri validate -c "$niri_cfg" >/dev/null 2>&1; then
        cp "$backup" "$niri_cfg"
        warn "niri did not accept the change; I left your configuration as it was. Add by hand:  spawn-at-startup \"qs\" \"-c\" \"minima\""
    else
        ok "added spawn-at-startup to $niri_cfg (backup in $backup)"
    fi
}

hypr_already_starts() {
    local pattern='(exec_cmd|exec-once|exec_once).*(minima|quickshell|\<qs\>)'
    if [ "$1" = lua ]; then
        grep -rhsE --include='*.lua' "$pattern" "$hypr_dir"
    else
        grep -rhsE --include='*.conf' "$pattern" "$hypr_dir"
    fi | grep -vE '^[[:space:]]*(--|#)' | grep -qE "$pattern"
}

lua_syntax_ok() {
    if command -v luac >/dev/null 2>&1; then luac -p "$1" 2>/dev/null
    elif command -v luac5.4 >/dev/null 2>&1; then luac5.4 -p "$1" 2>/dev/null
    elif command -v lua >/dev/null 2>&1; then lua -e 'assert(loadfile(arg[1]))' "$1" 2>/dev/null
    else return 0; fi
}

setup_hyprland() {
    if [ -f "$hypr_lua" ]; then
        if hypr_already_starts lua; then
            ok "Hyprland already starts quickshell; not adding another line (two instances would draw two bars)"
            grep -rnsE --include='*.lua' '(exec_cmd|exec_once).*(minima|quickshell|\<qs\>)' "$hypr_dir" | grep -vE ':[0-9]+:[[:space:]]*--' | sed 's/^/      /'
            return
        fi
        local backup="$hypr_lua.before-minima"
        [ -e "$backup" ] || cp "$hypr_lua" "$backup"
        printf '\nhl.on("hyprland.start", function()\n    hl.exec_cmd("qs -n -c minima")\nend)\n' >> "$hypr_lua"
        if lua_syntax_ok "$hypr_lua"; then
            ok "added a hyprland.start autostart to $hypr_lua (backup in $backup)"
        else
            cp "$backup" "$hypr_lua"
            warn "the edited Lua file did not pass a syntax check; I left your configuration as it was. Add by hand:  hl.on(\"hyprland.start\", function() hl.exec_cmd(\"qs -n -c minima\") end)"
        fi
    elif [ -f "$hypr_conf" ]; then
        if hypr_already_starts conf; then
            ok "Hyprland already starts quickshell; not adding another line (two instances would draw two bars)"
            grep -rnsE --include='*.conf' '(exec-once|exec_once|exec_cmd).*(minima|quickshell|\<qs\>)' "$hypr_dir" | grep -vE ':[0-9]+:[[:space:]]*#' | sed 's/^/      /'
            return
        fi
        local backup="$hypr_conf.before-minima"
        [ -e "$backup" ] || cp "$hypr_conf" "$backup"
        printf '\nexec-once = qs -n -c minima\n' >> "$hypr_conf"
        ok "added exec-once to $hypr_conf (backup in $backup)"
        echo "      Your Hyprland still uses the old hyprlang format; recent versions use hyprland.lua."
    fi
}

found=0
if [ "$with_niri" -eq 1 ] && [ -f "$niri_cfg" ]; then found=1; setup_niri; fi
if [ "$with_hypr" -eq 1 ] && { [ -f "$hypr_lua" ] || [ -f "$hypr_conf" ]; }; then found=1; setup_hyprland; fi
if [ "$with_niri" -eq 0 ] && [ "$with_hypr" -eq 0 ]; then
    echo "  (skipped by --no-niri and --no-hyprland)"
elif [ "$found" -eq 0 ]; then
    warn "Could not find a niri or Hyprland configuration. Add the startup line yourself:"
    echo "      niri:       spawn-at-startup \"qs\" \"-c\" \"minima\""
    echo "      Hyprland:   hl.on(\"hyprland.start\", function() hl.exec_cmd(\"qs -c minima\") end)"
fi
[ "$found" -eq 1 ] && echo "  The autostart runs on the next login; use --start to launch the shell now."

heading "5. Shortcuts you can add"
show_niri=0; show_hypr=0
{ [ -f "$niri_cfg" ] || command -v niri >/dev/null 2>&1; } && show_niri=1
{ [ -f "$hypr_lua" ] || [ -f "$hypr_conf" ] || command -v Hyprland >/dev/null 2>&1; } && show_hypr=1
[ "$show_niri" -eq 0 ] && [ "$show_hypr" -eq 0 ] && { show_niri=1; show_hypr=1; }
if [ "$show_niri" -eq 1 ]; then
    echo "  niri (inside the binds block):"
    cat <<'BINDS'
    Mod+Space { spawn "qs" "-c" "minima" "ipc" "call" "shell" "lanzador"; }
    Mod+N     { spawn "qs" "-c" "minima" "ipc" "call" "shell" "avisos"; }
    Mod+Shift+S { spawn "qs" "-c" "minima" "ipc" "call" "shell" "ajustes"; }
    Mod+Escape  { spawn "qs" "-c" "minima" "ipc" "call" "shell" "energia"; }
    Mod+L     { spawn "qs" "-c" "minima" "ipc" "call" "shell" "bloquear"; }
    Mod+R     { spawn "qs" "-c" "minima" "ipc" "call" "shell" "grabar"; }
BINDS
fi
if [ "$show_hypr" -eq 1 ]; then
    [ "$show_niri" -eq 1 ] && echo
    echo "  Hyprland (hyprland.lua):"
    cat <<'BINDS'
    hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs -c minima ipc call shell lanzador"))
    hl.bind("SUPER + N", hl.dsp.exec_cmd("qs -c minima ipc call shell avisos"))
    hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("qs -c minima ipc call shell ajustes"))
    hl.bind("SUPER + ESCAPE", hl.dsp.exec_cmd("qs -c minima ipc call shell energia"))
    hl.bind("SUPER + L", hl.dsp.exec_cmd("qs -c minima ipc call shell bloquear"))
    hl.bind("SUPER + R", hl.dsp.exec_cmd("qs -c minima ipc call shell grabar"))
BINDS
fi
echo "  Others: colores, diseno, oscuro, fondos, cerrar."

if [ "$start" -eq 1 ]; then
    heading "6. Starting"
    pkill -f "qs.* -c minima" 2>/dev/null; sleep 0.5
    nohup qs -n -c minima >/dev/null 2>&1 &
    ok "minima is running"
else
    echo; echo "Done. To see it now:  qs -c minima   (or log out and back in)"
fi
