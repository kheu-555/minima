# minima

A minimalist, playful desktop shell for Wayland, built with [Quickshell](https://quickshell.org). Fluid animations, a generated wallpaper that doubles as a power menu, and a four-color palette that themes your terminal too.

## Features

- **Generated wallpaper** with three designs that morph into each other: columns, stripes and circles (the circles are the power menu: lock, sleep, log out, restart, power off).
- **Local image wallpapers** with a pillar transition, music-reactive lens and bars, and shell colors extracted from the image. Each effect can be toggled individually.
- **Audio visualizer** (via `cava`): the sphere pulses with whatever is playing.
- **Light / dark mode**, automatic by time of day, optional.
- **Launcher** with app search and clipboard history.
- **Notifications** grouped by app, swipe to dismiss.
- **Lock screen** using PAM.
- **Settings panel**: volume and output device, brightness, Wi-Fi, mute, do not disturb, screen recording (GPU Screen Recorder, editable command).
- **Terminal theming**: Ghostty, btop, cava, micro and fastfetch follow the shell's palette.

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

## Usage

Control it from your compositor's keybinds:

    qs -c minima ipc call shell launcher

Other commands: `settings`, `notifications`, `power`, `lock`, `wallpapers`, `colors`, `design`, `dark`, `widgets`, `record`, `close`.

Wallpaper: left click changes colors, right click switches design, middle click opens the power menu.

## Customize

Edit `servicios/Tema.qml`: the four palette colors, the wallpaper text (default: "Alo" + your username) and animation speed.

## Notes

- Close other bars, wallpaper programs and notification daemons first (waybar, swaybg, mako, dunst...).
- On sway the workspace dots are not shown (the protocol is not supported).
- The Hyprland Lua config support is based on public documentation and has not been tested on a real system.
- Space Grotesk is included under the SIL OFL (see `fuentes/OFL.txt`).
