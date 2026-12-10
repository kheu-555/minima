#!/usr/bin/env bash

set -u
uso() {
    cat <<'U'
install-minima.sh - installs minima, a minimalist Quickshell desktop shell.

By default it: checks quickshell, copies the shell to ~/.config/quickshell/minima,
checks the programs it uses (offering to install what is missing), adds the autostart
line to your compositor (niri, Hyprland or sway) and tests that the shell loads.
Every file it changes is backed up first.

Usage: bash install-minima.sh [options]

Options:
  --start            Start the shell when the installation finishes.
  --deps             Install missing packages without asking
                     (pacman + AUR helper, apt or dnf; uses sudo).
  --no-packages      Never install packages; only list what is missing.
  --keybinds         Also add the keyboard shortcuts (launcher, settings,
                     notifications, power menu, lock, record) to the compositor config.
  --compositor=LIST  Only configure these compositors: niri, hyprland, sway
                     (comma separated, e.g. --compositor=niri,sway).
  --no-compositor    Do not touch any compositor config.
  --verify           Only check that an installed shell loads without errors.
  --dry-run          Show what would be done without changing anything.
  --uninstall        Remove minima, its autostart and keybinds, and restore the
                     backups of your config files.
  -h, --help         Show this help.

Examples:
  bash install-minima.sh --keybinds --start
  bash install-minima.sh --dry-run
  bash install-minima.sh --compositor=hyprland --no-packages
U
}
destino="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/minima"
base="${XDG_CONFIG_HOME:-$HOME/.config}"
aqui="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
con_comp=1; elegidos=""; iniciar=0; paquetes=ask; atajos=0; accion=install; simular=0
for a in "$@"; do
    case "$a" in
        --no-compositor) con_comp=0 ;;
        --compositor=*) elegidos="${a#--compositor=}"; elegidos="${elegidos//,/ }" ;;
        --start) iniciar=1 ;;
        --deps) paquetes=yes ;;
        --no-packages) paquetes=no ;;
        --keybinds) atajos=1 ;;
        --verify) accion=verify ;;
        --uninstall) accion=uninstall ;;
        --dry-run) simular=1 ;;
        -h|--help) uso; exit 0 ;;
        *) echo "Unknown option $a (try --help)"; exit 1 ;;
    esac
done

if [ -t 1 ]; then c1=$'\e[38;5;208m'; c2=$'\e[38;5;147m'; c3=$'\e[2m'; c0=$'\e[0m'; else c1=""; c2=""; c3=""; c0=""; fi
n_bien=0; n_aviso=0
bien() { n_bien=$((n_bien + 1)); echo "  ${c2}✓${c0} $*"; }
aviso() { n_aviso=$((n_aviso + 1)); echo "  ${c1}!${c0} $*"; }
nota() { echo "    ${c3}$*${c0}"; }
titulo() { echo; echo "${c1}$*${c0}"; }

hacer() { if [ "$simular" -eq 1 ]; then nota "[dry run] $*"; return 0; fi; "$@"; }
tengo() { command -v "$1" >/dev/null 2>&1; }
corriendo() { pgrep -f "qs.*(-c|--config) minima" >/dev/null 2>&1 || pgrep -f "quickshell.*minima" >/dev/null 2>&1; }
pregunta() {
    [ -t 0 ] || return 1
    local r; read -r -p "  $1 [Y/n] " r; case "$r" in ""|y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

[ "$(id -u)" -eq 0 ] && [ -z "${MINIMA_PERMITIR_ROOT:-}" ] && { aviso "Do not run this as root: the shell is installed in your home folder."; exit 1; }
[ "$simular" -eq 1 ] && echo "${c1}Dry run: nothing will be changed.${c0}"

distro=""; gestor=""
[ -r /etc/os-release ] && distro="$(. /etc/os-release; echo "${ID:-} ${ID_LIKE:-}")"
if tengo pacman; then gestor=pacman
elif tengo apt-get; then gestor=apt
elif tengo dnf; then gestor=dnf
fi
aur=""; for h in paru yay; do tengo "$h" && { aur="$h"; break; }; done

paquete() {
    case "$gestor:$1" in
        apt:notify-send) echo libnotify-bin ;;
        apt:nmcli) echo network-manager ;;
        dnf:ffmpeg) echo ffmpeg-free ;;
        *:notify-send) echo libnotify ;;
        *:nmcli) echo networkmanager ;;
        *:wl-paste) echo wl-clipboard ;;
        *:wpctl) echo wireplumber ;;
        *:qs) echo quickshell ;;
        *) echo "$1" ;;
    esac
}

instalar_paquetes() {
    local lista=("$@") oficiales=() deaur=() p
    case "$gestor" in
        pacman)
            for p in "${lista[@]}"; do
                if pacman -Si "$p" >/dev/null 2>&1; then oficiales+=("$p"); else deaur+=("$p"); fi
            done
            if [ "${#oficiales[@]}" -gt 0 ]; then hacer sudo pacman -S --needed "${oficiales[@]}" || aviso "pacman did not finish cleanly"; fi
            if [ "${#deaur[@]}" -gt 0 ]; then
                if [ -n "$aur" ]; then hacer "$aur" -S --needed "${deaur[@]}" || aviso "$aur did not finish cleanly"
                else aviso "These packages are in the AUR and you have neither yay nor paru: ${deaur[*]}"; fi
            fi ;;
        apt) hacer sudo apt-get install -y "${lista[@]}" || aviso "apt did not finish cleanly" ;;
        dnf) hacer sudo dnf install -y "${lista[@]}" || aviso "dnf did not finish cleanly" ;;
        *) aviso "Unknown package manager. Install by hand: ${lista[*]}" ;;
    esac
}

todos_comp="niri hyprland sway"

hypr_lua() { [ -f "$base/hypr/hyprland.lua" ] && return 0; [ -f "$base/hypr/hyprland.conf" ] && return 1
    tengo Hyprland || return 1
    local v; v="$(Hyprland --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -n 1)"
    [ -n "$v" ] && [ "$(printf '%s\n0.55\n' "$v" | sort -V | head -n 1)" = "0.55" ]; }
comp_cfg() {
    case "$1" in
        niri) echo "$base/niri/config.kdl" ;;
        hyprland) if hypr_lua; then echo "$base/hypr/hyprland.lua"; else echo "$base/hypr/hyprland.conf"; fi ;;
        sway) echo "$base/sway/config" ;;
    esac
}
es_lua() { case "$1" in *.lua) return 0 ;; *) return 1 ;; esac; }
comp_bin() { case "$1" in niri) echo niri ;; hyprland) echo Hyprland ;; sway) echo sway ;; esac; }
comp_nombre() { case "$1" in niri) echo niri ;; hyprland) echo Hyprland ;; sway) echo sway ;; esac; }
comp_marca() { case "$1" in niri) echo "//" ;; hyprland) if es_lua "$2"; then echo "--"; else echo "#"; fi ;; *) echo "#" ;; esac; }
comp_arranque() {
    case "$1" in
        niri) echo 'spawn-at-startup "qs" "-n" "-c" "minima"' ;;
        hyprland) if es_lua "$2"; then echo 'hl.on("hyprland.start", function() hl.exec_cmd("qs -n -c minima") end)'; else echo 'exec-once = qs -n -c minima'; fi ;;
        sway) echo 'exec qs -n -c minima' ;;
    esac
}

comp_ya_arranca() {
    local cfg="$2"
    case "$1" in
        niri) grep -E 'spawn-at-startup|spawn-sh-at-startup' "$cfg" | grep -v '^[[:space:]]*//' | grep -qE 'minima|quickshell|"qs"' ;;
        hyprland) if es_lua "$cfg"; then grep -E 'exec_cmd|hl\.on' "$cfg" | grep -v '^[[:space:]]*--' | grep -qE 'minima|quickshell|"qs[ "]'
                  else grep -E '^[[:space:]]*exec(-once)?[[:space:]]*=' "$cfg" | grep -qE 'minima|quickshell|[[:space:]]qs([[:space:]]|$)'; fi ;;
        sway) grep -E '^[[:space:]]*exec(_always)?[[:space:]]' "$cfg" | grep -qE 'minima|quickshell|[[:space:]]qs([[:space:]]|$)' ;;
    esac
}
comp_atajos() {
    if [ "$1" = hyprland ] && es_lua "${2:-}"; then cat <<'K'
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs -c minima ipc call shell launcher"))
hl.bind("SUPER + N", hl.dsp.exec_cmd("qs -c minima ipc call shell notifications"))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("qs -c minima ipc call shell settings"))
hl.bind("SUPER + ESCAPE", hl.dsp.exec_cmd("qs -c minima ipc call shell power"))
hl.bind("SUPER + L", hl.dsp.exec_cmd("qs -c minima ipc call shell lock"))
hl.bind("SUPER + R", hl.dsp.exec_cmd("qs -c minima ipc call shell record"))
K
        return
    fi
    case "$1" in
        niri) cat <<'K'
    Mod+Space { spawn "qs" "-c" "minima" "ipc" "call" "shell" "launcher"; }
    Mod+N     { spawn "qs" "-c" "minima" "ipc" "call" "shell" "notifications"; }
    Mod+Shift+S { spawn "qs" "-c" "minima" "ipc" "call" "shell" "settings"; }
    Mod+Escape  { spawn "qs" "-c" "minima" "ipc" "call" "shell" "power"; }
    Mod+L     { spawn "qs" "-c" "minima" "ipc" "call" "shell" "lock"; }
    Mod+R     { spawn "qs" "-c" "minima" "ipc" "call" "shell" "record"; }
K
        ;;
        hyprland) cat <<'K'
bind = SUPER, SPACE, exec, qs -c minima ipc call shell launcher
bind = SUPER, N, exec, qs -c minima ipc call shell notifications
bind = SUPER SHIFT, S, exec, qs -c minima ipc call shell settings
bind = SUPER, ESCAPE, exec, qs -c minima ipc call shell power
bind = SUPER, L, exec, qs -c minima ipc call shell lock
bind = SUPER, R, exec, qs -c minima ipc call shell record
K
        ;;
        sway) cat <<'K'
bindsym Mod4+space exec qs -c minima ipc call shell launcher
bindsym Mod4+n exec qs -c minima ipc call shell notifications
bindsym Mod4+Shift+s exec qs -c minima ipc call shell settings
bindsym Mod4+Escape exec qs -c minima ipc call shell power
bindsym Mod4+l exec qs -c minima ipc call shell lock
bindsym Mod4+r exec qs -c minima ipc call shell record
K
        ;;
    esac
}

comp_valida() {
    local cfg="$2"
    case "$1" in
        niri) tengo niri && { niri validate -c "$cfg" >/dev/null 2>&1; return; } ;;
        hyprland) tengo Hyprland && { Hyprland --verify-config -c "$cfg" >/dev/null 2>&1; return; } ;;
        sway) tengo sway && { sway -C -c "$cfg" >/dev/null 2>&1; return; } ;;
    esac
    return 0
}

comp_actual=""
[ -n "${NIRI_SOCKET:-}" ] && comp_actual=niri
[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && comp_actual=hyprland
[ -n "${SWAYSOCK:-}" ] && comp_actual=sway
seleccion=""
if [ -n "$elegidos" ]; then
    for c in $elegidos; do
        case " $todos_comp " in *" $c "*) seleccion="$seleccion $c" ;; *) echo "Unknown compositor "$c" (niri, hyprland, sway)"; exit 1 ;; esac
    done
else
    for c in $todos_comp; do
        if [ -f "$(comp_cfg "$c")" ] || [ "$c" = "$comp_actual" ]; then seleccion="$seleccion $c"; fi
    done
fi

if [ "$accion" = uninstall ]; then
    titulo "Uninstalling minima"
    if corriendo; then hacer pkill -f "qs.*(-c|--config) minima" 2>/dev/null; bien "the shell was stopped"; fi
    if [ -e "$destino" ]; then
        aparte="$destino.desinstalada-$(date +%Y%m%d-%H%M%S)"
        hacer mv "$destino" "$aparte" && bien "the folder was moved to $aparte (delete it whenever you like)"
    else aviso "nothing found in $destino"; fi
    for cfgc in "$base/niri/config.kdl" "$base/hypr/hyprland.lua" "$base/hypr/hyprland.conf" "$base/sway/config"; do
        [ -f "$cfgc" ] && grep -qE '(//|#|--) minima: ' "$cfgc" || continue
        if [ "$simular" -eq 1 ]; then nota "[dry run] would remove minima from $cfgc"; continue; fi
        cp "$cfgc" "$cfgc.antes-de-desinstalar"
        case "$cfgc" in
            */niri/*) sed -i '/^\/\/ minima: keybinds/,/^}/d; /^\/\/ minima: /d; /spawn-at-startup "qs".*"minima"/d' "$cfgc" ;;
            *.lua) sed -i '/^-- minima: keybinds/,/^-- minima: end/d; /^-- minima: /d; /^hl\.on("hyprland\.start", function() hl\.exec_cmd("qs -n -c minima") end)$/d' "$cfgc" ;;
            */hypr/*) sed -i '/^# minima: keybinds/,/^# minima: end/d; /^# minima: /d; /^exec-once = qs -n -c minima$/d' "$cfgc" ;;
            *) sed -i '/^# minima: keybinds/,/^# minima: end/d; /^# minima: /d; /^exec qs -n -c minima$/d' "$cfgc" ;;
        esac
        bien "removed the autostart and keybinds from $cfgc (backup in $cfgc.antes-de-desinstalar)"
    done
    cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
    for f in ghostty/config ghostty/config.ghostty btop/btop.conf cava/config micro/settings.json fastfetch/config.jsonc; do
        if [ -e "$cfg/$f.antes-de-minima" ]; then
            hacer cp "$cfg/$f.antes-de-minima" "$cfg/$f" && bien "restored your $f"
        fi
    done
    hacer rm -rf "${XDG_STATE_HOME:-$HOME/.local/state}/minima"
    echo; echo "Done. Theme files already written (minima.conf, etc.) are harmless."
    exit 0
fi

verificar() {
    titulo "Checking that the shell loads"
    if [ -z "${WAYLAND_DISPLAY:-}" ]; then nota "no Wayland session; skipping the check"; return; fi
    if corriendo; then nota "minima is already running; not interrupting it to test"; return; fi
    local reg; reg="$(mktemp)"
    qs -n -p "$destino" >"$reg" 2>&1 &
    local pid=$!
    sleep 7
    if kill -0 "$pid" 2>/dev/null; then
        if grep -q 'ERROR' "$reg"; then
            aviso "the shell started but logged errors:"; grep 'ERROR' "$reg" | head -n 8 | sed 's/^/      /'
        else bien "loads without errors"; fi
        kill "$pid" 2>/dev/null; wait "$pid" 2>/dev/null
    else
        aviso "the shell exited on its own. It said:"; head -n 10 "$reg" | sed 's/^/      /'
    fi
    rm -f "$reg"
}

if [ "$accion" = verify ]; then
    tengo qs || { aviso "Cannot find qs"; exit 1; }
    [ -d "$destino" ] || destino="$aqui"
    verificar; exit 0
fi

titulo "1. Quickshell"
if ! tengo qs; then
    aviso "Cannot find "qs" (quickshell)."
    if [ "$paquetes" != no ] && [ -n "$gestor" ]; then
        if [ "$paquetes" = yes ] || pregunta "Install quickshell now?"; then
            instalar_paquetes "$(paquete qs)"
            [ "$gestor" = pacman ] && ! tengo qs && [ -n "$aur" ] && hacer "$aur" -S --needed quickshell-git
        fi
    fi
    hash -r
    if ! tengo qs && [ "$simular" -eq 0 ]; then
        aviso "Cannot continue without quickshell. On Arch: sudo pacman -S quickshell (or quickshell-git from the AUR)."; exit 1
    fi
fi
if tengo qs; then
    version="$(qs --version 2>/dev/null | head -n 1)"
    bien "qs: ${version:-instalado}"
    num="$(printf '%s' "$version" | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n 1)"
    if [ -n "$num" ] && [ "$(printf '%s\n0.2.1\n' "$num" | sort -V | head -n 1)" != "0.2.1" ]; then
        aviso "Your quickshell ($num) is old; minima was tested with 0.3.x. Update it if something does not load."
    fi
fi
hay_comp=0
for c in $todos_comp; do
    if tengo "$(comp_bin "$c")"; then hay_comp=1; bien "$(comp_nombre "$c")$([ "$c" = "$comp_actual" ] && echo " (this session)")"; fi
done
[ "$hay_comp" -eq 1 ] || aviso "Cannot find niri, Hyprland or sway. The shell works on other Wayland compositors (wlroots), but you must start it and set the keybinds by hand."
case "$comp_actual" in sway) nota "sway has no workspaces in the protocol the bar uses: the workspace dots will not appear" ;; esac
[ -n "${WAYLAND_DISPLAY:-}" ] && bien "Wayland session detected" || nota "not inside a Wayland session: the startup test will be skipped"

titulo "2. Copying the shell to $destino"
if [ "$aqui" = "$destino" ]; then
    bien "you are already running it from there"
elif [ -d "$destino" ] && diff -rq -x install-minima.sh "$aqui" "$destino" >/dev/null 2>&1; then
    bien "already up to date; nothing to copy"
else
    if [ -e "$destino" ]; then
        copia="$destino.antes-$(date +%Y%m%d-%H%M%S)"
        hacer mv "$destino" "$copia" && bien "your previous version was moved to $copia"
    fi
    hacer mkdir -p "$(dirname "$destino")"
    if hacer cp -r "$aqui" "$destino"; then
        hacer rm -f "$destino/install-minima.sh"; bien "copied"
    else aviso "could not copy"; exit 1; fi

    ls -dt "$destino".antes-* 2>/dev/null | tail -n +4 | while read -r vieja; do hacer rm -rf "$vieja"; nota "removed the old backup $vieja"; done
fi

titulo "3. Programs it uses"
faltan=(); faltan_pq=()
mira() {
    if tengo "$1"; then bien "$1"
    else aviso "$1 — $2"; faltan+=("$1"); faltan_pq+=("$(paquete "$1")"); fi
}
mira cava "audio visualizer"
mira wl-paste "launcher clipboard"
mira ffmpeg "recording saturation"
mira gpu-screen-recorder "screen recording"
mira brightnessctl "brightness control"
mira nmcli "Wi-Fi and network"
mira notify-send "recorder notifications"
mira wpctl "volume"
tengo systemctl && bien "systemctl (power off, restart, suspend)" || aviso "systemctl: without it the power circles will not work"
for opt in ghostty btop fastfetch micro; do
    tengo "$opt" && bien "$opt (the shell sets its colors)" || nota "$opt is not installed; it is optional"
done
pam="$(find /usr/lib /usr/lib64 /lib /lib64 -name pam_unix.so 2>/dev/null | head -n 1)"
[ -n "$pam" ] && bien "PAM (lock screen)" || aviso "Cannot find pam_unix.so: the lock screen will not be able to check your password"
tengo xdg-user-dir || nota "xdg-user-dir is missing: the wallpaper folder will be ~/Pictures"

if [ "${#faltan_pq[@]}" -gt 0 ]; then
    echo
    if [ -z "$gestor" ]; then
        echo "  Install with your package manager: ${faltan_pq[*]}"
    elif [ "$paquetes" = no ]; then
        echo "  To install what is missing:  $gestor → ${faltan_pq[*]}"
    elif [ "$paquetes" = yes ] || pregunta "Install the missing packages now (${faltan_pq[*]})?"; then
        instalar_paquetes "${faltan_pq[@]}"
        hash -r
        for i in "${!faltan[@]}"; do
            if tengo "${faltan[$i]}"; then bien "${faltan[$i]} is now installed"; else aviso "${faltan[$i]} is still missing; that feature will not work"; fi
        done
    else
        echo "  Whenever you like:  bash install-minima.sh --deps"
    fi
fi

anadir_bloque() {
    local c="$1" texto="$2" que="$3" cfgc respaldo
    cfgc="$(comp_cfg "$c")"; respaldo="$cfgc.antes-de-minima"
    [ -e "$respaldo" ] || hacer cp "$cfgc" "$respaldo"
    if [ "$simular" -eq 1 ]; then nota "[dry run] would add $que to $cfgc"; return 0; fi
    cp "$cfgc" "$cfgc.tmp-minima"
    printf '%s\n' "$texto" >> "$cfgc"
    if ! comp_valida "$c" "$cfgc"; then
        cp "$cfgc.tmp-minima" "$cfgc"; rm -f "$cfgc.tmp-minima"
        return 1
    fi
    rm -f "$cfgc.tmp-minima"; return 0
}
titulo "4. Start with your session"
if [ "$con_comp" -eq 0 ]; then
    nota "skipped by --no-compositor"
elif [ -z "${seleccion# }" ]; then
    aviso "Found no niri, Hyprland or sway config. Make your session run:  qs -n -c minima"
else
    for c in $seleccion; do
        cfgc="$(comp_cfg "$c")"; nom="$(comp_nombre "$c")"; m="$(comp_marca "$c" "$cfgc")"; linea="$(comp_arranque "$c" "$cfgc")"
        if [ ! -f "$cfgc" ]; then
            aviso "$nom: cannot find $cfgc. Add this line to your config:  $linea"
        elif comp_ya_arranca "$c" "$cfgc"; then
            bien "$nom already starts quickshell; not adding another line (two instances would draw two bars)"
        elif anadir_bloque "$c" $'\n'"$m minima: start the shell with the session"$'\n'"$linea" "the autostart"; then
            bien "$nom: added the autostart to $cfgc (backup in $cfgc.antes-de-minima)"
        else
            aviso "$nom rejected the change; left your config as it was. Add by hand:  $linea"
        fi
    done
fi

titulo "5. Keyboard shortcuts"
if [ "$atajos" -eq 1 ] && [ "$con_comp" -eq 1 ] && [ -n "${seleccion# }" ]; then
    for c in $seleccion; do
        cfgc="$(comp_cfg "$c")"; nom="$(comp_nombre "$c")"; m="$(comp_marca "$c" "$cfgc")"; txt="$(comp_atajos "$c" "$cfgc")"
        [ -f "$cfgc" ] || { aviso "$nom: cannot find $cfgc; could not add the keybinds"; continue; }
        if grep -qE 'ipc[" ]+call[" ]+shell' "$cfgc"; then bien "$nom already has minima keybinds; not repeating them"; continue; fi
        if [ "$c" = niri ]; then bloque=$'\n'"$m minima: keybinds"$'\nbinds {\n'"$txt"$'\n}'
        else bloque=$'\n'"$m minima: keybinds"$'\n'"$txt"$'\n'"$m minima: end"; fi
        if anadir_bloque "$c" "$bloque" "the keybinds"; then
            bien "$nom: added the keybinds to $cfgc"
        else
            aviso "$nom rejected the keybinds (maybe a key is already in use); left your config unchanged. Add them by hand:"
            echo "$txt"
        fi
    done
else
    for c in ${seleccion:-niri}; do
        echo "  $(comp_nombre "$c")  →  add this to $(comp_cfg "$c") (or run the installer with --keybinds):"
        comp_atajos "$c" "$(comp_cfg "$c")" | sed 's/^/    /'
    done
fi
nota "Other commands: next, colors, design, dark, wallpapers, close  →  qs -c minima ipc call shell <command>"

[ "$simular" -eq 0 ] && verificar

if [ "$iniciar" -eq 1 ]; then
    titulo "6. Starting"
    if corriendo; then hacer pkill -f "qs.*(-c|--config) minima" 2>/dev/null; sleep 0.5; fi
    if [ "$simular" -eq 0 ]; then nohup qs -n -c minima >/dev/null 2>&1 & fi
    bien "minima is running"
fi
echo
echo "${c1}Summary:${c0} $n_bien ok, $n_aviso warnings."
if [ "$iniciar" -eq 0 ]; then echo "To see it now:  qs -c minima   (or log out and back in)"; fi
echo "To remove it:    bash install-minima.sh --uninstall"
