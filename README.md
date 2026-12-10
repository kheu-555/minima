# minima

A minimalist, playful desktop shell for Wayland, built with [Quickshell](https://quickshell.org). Fluid animations, a generated wallpaper that doubles as a power menu, and a four-color palette that themes your terminal too.

## Usage

### Wallpaper clicks

| Design | Left click | Right click | Middle click |
|---|---|---|---|
| Columns | Change colors | Switch to stripes | Next design |
| Stripes | Back to columns | Change colors | Next design |
| Circles (power menu) | On a circle: run it (log out, restart and power off ask for a second click). Outside: change colors | Back to columns | Next design |

Hovering a stripe shows system, date, network or sound info. Clicks only apply to the generated wallpaper, not to local images.

### Settings buttons

| Button | Left click | Right click |
|---|---|---|
| Volume bar | Drag to set the level; click to show the audio outputs | n/a |
| Brightness bar | Drag to set the level | n/a |
| Wi-Fi / Mute / Do not disturb | Toggle | n/a |
| Image colors | Toggle shell colors taken from the wallpaper image | n/a |
| Image widgets | Turn all image effects on or off | Expand switches for Sphere, Bottom bars and Motion |
| Dark mode | Toggle dark mode | n/a |
| Auto switch | Toggle the automatic wallpaper change (colors, or local images with a circle reveal) | n/a |
| Dark at night | Toggle automatic light/dark by time of day | n/a |
| Record screen | Start or stop recording | Edit the recording command and pick a quick preset (1080p, 1440p, 4K) |

## Requirements

- Wayland compositor with layer-shell: niri, Hyprland, sway, labwc... (not GNOME)
- Quickshell 0.3 or newer
- Optional: `cava`, `wl-clipboard`, `ffmpeg`, `gpu-screen-recorder`, `brightnessctl`, NetworkManager, PipeWire/WirePlumber

## Install

    git clone https://github.com/kheu-555/minima.git
    cd minima
    bash install-minima.sh --keybinds --start

The installer installs missing packages (pacman/AUR, apt, dnf), copies the shell to `~/.config/quickshell/minima`, adds autostart and keybinds to niri, Hyprland (Lua or classic config) or sway, validates the result with the compositor and restores your config if it is rejected. Useful flags: `--dry-run`, `--deps`, `--verify`, `--uninstall`.

Manual install:

    cp -r minima ~/.config/quickshell/minima
    qs -c minima

## Keybinds

`install-minima.sh --keybinds` adds the default keys below to niri, Hyprland or sway. Every action is also available from the terminal or any other binding tool:

    qs -c minima ipc call shell <command>

| Default key | Command | Action |
|---|---|---|
| Super + Space | `launcher` | Open the launcher (apps and clipboard) |
| Super + N | `notifications` | Open the notifications center |
| Super + Shift + S | `settings` | Open settings |
| Super + Escape | `power` | Show the power menu (circles) |
| Super + L | `lock` | Lock the screen |
| Super + R | `record` | Start or stop screen recording |
| none | `wallpapers` | Open the wallpaper gallery |
| none | `colors` | Change colors |
| none | `design` | Next wallpaper design |
| none | `dark` | Toggle dark mode |
| none | `widgets` | Toggle all image widgets |
| none | `next` | Next wallpaper (colors, or the next local image) |
| none | `close` | Close the open panel |

Inside the shell: `Ctrl+V` in the launcher opens the clipboard history, `Enter` applies the selected item and `Esc` closes the panel.

## Customize

Edit `servicios/Tema.qml`: the four palette colors, the wallpaper text (default: "Alo" + your username) and animation speed.

## Notes

- Close other bars, wallpaper programs and notification daemons first (waybar, swaybg, mako, dunst...).
- On sway the workspace dots are not shown (the protocol is not supported).
- Space Grotesk is included under the SIL OFL (see `fuentes/OFL.txt`).
