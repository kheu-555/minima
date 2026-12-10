#!/bin/sh

cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
estado="${XDG_STATE_HOME:-$HOME/.local/state}/minima"
echo "== state"; cat "$estado/colores" 2>/dev/null || echo "the shell has not applied themes yet"
ls "$estado" 2>/dev/null
for p in ghostty btop cava micro fastfetch pkill; do printf '%s: %s\n' "$p" "$(command -v $p || echo 'missing')"; done
echo "== versions"; ghostty +version 2>/dev/null | head -n 1; btop --version 2>/dev/null | head -n 1; cava -v 2>&1 | tail -n 1
echo "== ghostty"; ls "$cfg/ghostty" "$cfg/ghostty/themes" 2>&1
grep -HnE '^[[:space:]]*(theme|config-file|background|foreground)[[:space:]]*=' "$cfg"/ghostty/config* 2>/dev/null | grep -v antes-de-minima
ghostty +show-config 2>/dev/null | grep -E '^(theme|background|foreground) '
echo "== btop"; grep -E '^(color_theme|theme_background)' "$cfg/btop/btop.conf" 2>&1; ls "$cfg/btop/themes" 2>&1
echo "== cava"; sed -n '/^\[color\]/,/^\[/p' "$cfg/cava/config" 2>&1 | grep -v '^[[:space:]]*[;#]'; ls "$cfg/cava/themes" 2>&1
echo "== micro"; m="${MICRO_CONFIG_HOME:-$cfg/micro}"; micro -version 2>/dev/null | head -n 1; grep -H '"colorscheme"' "$m/settings.json" 2>&1; ls "$m/colorschemes" 2>&1
echo "== fastfetch"; head -n 1 "$cfg/fastfetch/config.jsonc" 2>&1
