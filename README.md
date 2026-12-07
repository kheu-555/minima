# minima

A minimalist shell for Wayland, built with Quickshell.

## Wallpaper
- **Two layouts:** in *columns*, left click changes colors and right click switches to *stripes*. In *stripes*, right click changes colors and left click returns to columns. The five pillars transform into the stripes and the sphere's pillar moves to the first position from the left; with music, that stripe opens into horizontal bars.
- **Stripe information:** hover one of the four stripes (not the visualizer one) and it widens: system, today, network and sound. The song only shows up if your player uses MPRIS.
- **Generated:** click the desktop to change colors. The automatic change (every 5 minutes) can be turned off in Settings.
- **Dark mode:** in Settings. One column becomes a sphere, like a moon, and stays that way until you go back to light mode.
- **Music:** when something is playing (music, video, games) the column becomes a sphere, in light or dark mode, and rays follow the audio. Needs `cava`. It does not appear while an image is set.
- **Your images:** wallpapers button in the bar; one click on an image applies it. The first tile goes back to the generated one.
- It searches your pictures folder (up to 3 levels, 500 files). To use another, type the path at the top of the panel and press Enter.
- Your choice is saved between sessions. For `.webp`, install qt6-imageformats.
- Close other wallpaper programs (swaybg, hyprpaper, swww) and remove the `output * bg` line from Sway.

## Requirements
- Linux with Wayland and a compositor with layer-shell (Sway, Hyprland, niri, labwc...). It does not work on GNOME.
- Quickshell 0.3 or newer (on Arch: `sudo pacman -S quickshell`).
- Optional: PipeWire (volume), brightnessctl (brightness), NetworkManager (Wi-Fi), foot (terminal apps; or set $TERMINAL).

## Install and start
    bash install-minima.sh

Or by hand:

    mkdir -p ~/.config/quickshell
    unzip minimav2.zip -d ~/.config/quickshell/
    qs -c minima

Close other bars and notification daemons first (waybar, mako, dunst...).

## Keyboard shortcuts
Command: `qs -c minima ipc call shell lanzador` (also `ajustes`, `avisos`, `fondos`, `colores`, `diseno`, `oscuro`, `grabar`, `cerrar`). The target names are kept as-is: `lanzador` = launcher, `ajustes` = settings, `avisos` = notifications, `fondos` = wallpapers, `colores` = colors, `diseno` = layout, `oscuro` = dark mode, `grabar` = record, `cerrar` = close, `energia` = power menu, `bloquear` = lock.

Sway:

    exec qs -c minima
    bindsym $mod+space exec qs -c minima ipc call shell lanzador

niri:

    spawn-at-startup "qs" "-c" "minima"
    binds { Mod+Space { spawn "qs" "-c" "minima" "ipc" "call" "shell" "lanzador"; } }

Hyprland (0.55+, `~/.config/hypr/hyprland.lua`):

    hl.on("hyprland.start", function()
        hl.exec_cmd("qs -n -c minima")
    end)
    hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs -c minima ipc call shell lanzador"))

## Customize (servicios/Tema.qml)
- `crema`, `noche`, `naranja`, `lila`: the four colors.
- `frase`: the wallpaper text; by default "Alo" + the PC's username (`$USER`). `cicloFondo`: minutes between changes (0 = never).
- `ritmo`: 1.0 normal, 1.5 slower, 0.05 almost no animation.

## Notes
- The workspace dots require the compositor to support ext-workspace-v1.
- The Space Grotesk font is included (license in fuentes/OFL.txt).

## Terminal: Ghostty, btop, cava, micro and fastfetch
The shell connects them on its own the first time it starts (it keeps `.before-minima` copies) and updates the themes when switching between light and dark. They use the same four colors.

- Report in the log: `qs log -c minima | grep temas`
- Reconnect by hand: `sh ~/.config/quickshell/minima/temas/instalar.sh`
- Diagnostics (changes nothing): `sh ~/.config/quickshell/minima/temas/revisar.sh`
- Open Ghostty, btop and cava reload on their own (Ghostty 1.2+, btop 1.4+; needs `pkill`). fastfetch uses the terminal's colors, so it follows Ghostty. It shows the minima logo (`temas/logo-claro.png` and `logo-oscuro.png`); the image shows in terminals with the kitty graphics protocol, like Ghostty.
- micro uses the `minima` theme: text and background come from the terminal, so it follows Ghostty when the mode changes. The first time, close and reopen it (or `Ctrl-e` and `reload`). With micro older than 2.0.15, export `MICRO_TRUECOLOR=1` to see exact colors.
- In light mode, lilac is only used for backgrounds and details because it is unreadable as text on cream.
- fastfetch gets a new configuration with its modules; yours stays in `config.jsonc.before-minima`.
- To undo, restore the files ending in `.before-minima`. The shell will not reconnect them on its own.

## Sound
- **Drag** the volume bar (or use the wheel) to change the level.
- **One click** on the bar shows the audio outputs; another click on one uses it.

## Screen recording
- **Left click** on the Settings button: records or stops (also the orange block in the bar).
- **Right click:** view and edit the command. Enter saves, Esc cancels; if you leave it empty and press Enter, the original returns.
- Right click also gives three quick presets: **1080p, 1440p and 4K at 60 fps**, with qp 16 and saturation `eq=saturation=1.3`. gpu-screen-recorder has no filters, so saturation is applied with ffmpeg when it finishes (it re-encodes with crf 12; slow in 4K). If you edit the command by hand, the saturation is removed.
- `$MONITOR` is the current monitor and `$ARCHIVO` a new file name in your videos folder.

Original command: `gpu-screen-recorder -w "$MONITOR" -f 60 -a default_output -bm qp -ffmpeg-video-opts qp=16 -o "$ARCHIVO"`

## What's new (v2)

- **Dark at night:** in Settings, "Dark at night" switches to light mode at 7:00 and dark at 19:00 (change it in `Tema.qml`: `amanecer`, `anochecer`). It only changes when crossing those hours, so you can switch by hand whenever you like. Turn it off with the same button.
- **Startup:** the pillars grow from the bottom when the shell starts (and when the screen is locked).
- **Third layout, circles = power menu:** five circles in a row (lock, sleep, log out, restart, shut down). The focused one grows and the others shrink; the focus moves along the row by itself, and if you hover one it stays on it. Clicking a circle runs it (log out, restart and shut down ask for a second click); clicking outside changes colors and right click returns to columns. Reach it with a middle click on the wallpaper or `ipc call shell energia`.
- **Notifications:** grouped by app (press the counter to expand), swipe sideways to dismiss, and the × on each group clears it entirely.
- **Lock:** `ipc call shell bloquear`. The password is checked by PAM with `pam/minima` (needs `pam_unix`). If the shell closes while locked, the compositor keeps the lock: open another TTY and run `qs -c minima` or a locker like swaylock.
- **Clipboard:** in the launcher, the "Clipboard" button or Ctrl+V. It keeps up to 40 texts in memory only, and does not keep anything a password manager marks as sensitive. Needs wl-clipboard.
- **Installer:** `bash install-minima.sh` (`--no-niri`, `--no-hyprland`, `--start`). It adds the autostart line to niri's `config.kdl` and to Hyprland's `hyprland.lua` (or `exec-once` in an old `hyprland.conf`) only if it is not already there, keeps a `.before-minima` backup, and rolls back if niri rejects the change or the Lua file fails a syntax check (when `luac` or `lua` is installed).
