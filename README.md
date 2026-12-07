# minima

<video src="https://github.com/kheu-555/minima/raw/main/demo-small.mp4" controls muted loop width="100%"></video>

A minimalist, playful desktop shell for Wayland, built with [Quickshell](https://quickshell.org). One slim bar, a handful of panels, and a generated wallpaper made of bold color pillars that morphs into stripes or circles, reacts to your music and follows your terminal theme.

Everything runs from a single four-color palette, so the bar, the panels, the wallpaper, the lock screen, your terminal, `btop`, `cava`, `micro` and `fastfetch` always look like one system.

## Contents

- [Highlights](#highlights)
- [Visual style](#visual-style)
- [The wallpaper](#the-wallpaper)
- [The bar](#the-bar)
- [Panels](#panels)
- [Terminal theming](#terminal-theming)
- [Screen recording](#screen-recording)
- [Keybindings and IPC](#keybindings-and-ipc)
- [Requirements](#requirements)
- [Installation](#installation)
- [Configuration](#configuration)
- [Project layout](#project-layout)
- [Troubleshooting](#troubleshooting)
- [Credits and license](#credits-and-license)

## Highlights

- **Generated wallpaper** with three layouts (columns, stripes, circles)
- **Audio-reactive:** when something is playing, one pillar becomes a sphere or a bar visualizer driven by `cava`.
- **Light and dark modes**, switchable by hand or automatically by time of day (7:00 / 19:00).
- **Your own images** Wallpaper with local images
- **Launcher** with fuzzy, accent-insensitive search and a built-in **clipboard history**.
- **Notification center** with popups, grouping by app and swipe-to-dismiss.
- **Lock screen** (PAM) and a **power menu** drawn as five animated circles.
- **Settings panel:** volume (with output picker), brightness, Wi-Fi, mute, do-not-disturb, theme switches and a screen recorder using **gpu-screen-recorder**.
- **One palette everywhere:** Ghostty, btop, cava, micro and fastfetch are themed automatically and follow light/dark mode.
- Works with any compositor that supports layer-shell. Installer sets up autostart for **niri** and **Hyprland** (Lua config included).

## Visual style

**Palette.** Four colors drive everything:

| Name | Hex | Role |
| --- | --- | --- |
| cream (`crema`) | `#F6F2E9` | paper in light mode, text in dark mode |
| night (`noche`) | `#131D3A` | text in light mode, paper in dark mode |
| orange (`naranja`) | `#FF5913` | accent, active states, recording |
| lilac (`lila`) | `#9FA1FF` | secondary accent, hover, bar buttons |

Text on orange and lilac is always night blue. In light mode lilac is only used for fills and details, never as text, because it is unreadable on cream.

**Type.** [Space Grotesk](https://fonts.google.com/specimen/Space+Grotesk) (Medium and Bold, bundled). Headings are big, bold and uppercase; secondary text is small and letter-spaced.

**Shapes.** Flat color blocks with generous rounded corners, full circles, pills and pillars. No gradients, no shadows, no translucency. Borders are thick and solid, buttons are chunky blocks that fill with orange on hover and press.

**Motion.** Everything that changes, moves: panels open with a curtain wipe from the edge where their button is, workspace dots stretch into pills, buttons fill on hover, the launcher logo rotates, color changes ripple out from where you clicked, and the pillars grow from the bottom at startup and after unlocking. All durations scale with one value (`ritmo` in `servicios/Tema.qml`); set it to `0.05` for almost no animation.

## The wallpaper

The wallpaper is drawn live, covers every screen and sits on the background layer. It has three layouts that share the same five pillars, which morph into each other.

### Layouts and mouse gestures

| Layout | Left click | Right click | Middle click |
| --- | --- | --- | --- |
| **Columns** (default) | next color set, as a ripple from the cursor | switch to stripes | next layout |
| **Stripes** | back to columns | next stripe colors | next layout |
| **Circles** (power menu) | on a circle: run its action. Elsewhere: next color set | back to columns | next layout |

Layout order for the middle click is columns, stripes, circles. The text on the wallpaper reads **"Alo"** followed by your Linux username (taken from `$USER`). Change or remove it in `servicios/Tema.qml`.

### Columns

Five vertical pillars of different heights with the greeting on top. There are three light and three dark color sets. The generated colors change by themselves every 5 minutes (turn this off in Settings; set `cicloFondo` to `0` to disable it for good).

### Stripes

The five pillars turn into full-height vertical stripes. The sphere's pillar moves to the first position on the left. Hover one of the other four stripes and it widens to show live information that fills the stripe from top to bottom:

- **system:** CPU, memory, disk, uptime, battery
- **today:** time, date, week number, day of the year, days left
- **network:** Wi-Fi name or wired, interface, download/upload speed, local IP
- **sound:** volume, output device, current track (needs an MPRIS player)

### Circles: the power menu

Five circles in a row (**lock, sleep, log out, restart, shut down**), slightly uneven in height. One large circle travels along the row while the others shrink; hovering a circle stops it there. Click a circle to run it. Log out, restart and shut down ask for a second click ("click again to confirm"). Locking and every power action play a full-screen animation first.

### Dark mode and the moon

In dark mode one column becomes a simple sphere, like a moon, and stays that way until you return to light mode.

### Music visualizer

When any audio is playing (music, video, games), in light or dark mode:

- in **columns** the sphere grows rays that follow the audio;
- in **stripes** the first stripe opens into horizontal bars.

The visualizer waits 10 seconds after the sound stops before going away. It needs `cava` and does not show while an image wallpaper is set.

### Your own images

Open the wallpapers panel from the bar and click an image to apply it. The new image is revealed with a circular wipe. The first tile returns to the generated wallpaper. It searches your Pictures folder (up to 3 levels deep, 500 files, `jpg`, `jpeg`, `png`, `webp`, `bmp`); to use another folder, type its path at the top of the panel and press Enter. Your choice is remembered between sessions. For `.webp`, install `qt6-imageformats`.

## The bar

A slim vertical bar on the left edge of every screen:

- **Top:** the launcher button (four-shape logo that rotates on hover).
- **Workspace dots:** one per workspace; the active one stretches into a pill and turns orange. Click to switch. Needs a compositor that supports `ext-workspace-v1`.
- **Bottom:** the date written vertically, the clock (hours over minutes), a **recording timer** block that appears while recording (click to stop), then the buttons for **wallpapers**, **notifications** (with the unread count, or a "z" when do-not-disturb is on) and **settings**.

## Panels

Every panel opens with a curtain animation. Press `Esc` or click outside a panel to close it.

### Launcher

Lists the apps from your desktop entries. Type to search (case- and accent-insensitive; matches name, generic name and keywords; names that start with your query come first). Arrow keys move, `Enter` launches. Terminal apps open in `$TERMINAL` (default `foot`).

**Clipboard history:** click the "Clipboard" button or press `Ctrl+V` inside the launcher. It keeps the last 40 copied texts **in memory only** and ignores anything a password manager marks as sensitive. `Up`/`Down`/`Tab` move, `Enter` copies the selected entry back, `×` removes one, "Clear clipboard" removes all. Needs `wl-clipboard`.

### Notifications

Popups appear on the right (up to four at once). Critical ones are labeled "URGENT" and always show, even with do-not-disturb. The notification center groups them by app: click the counter to expand a group, swipe an entry sideways to dismiss it, click the × to clear a whole group, or "Clear all". minima acts as your notification daemon, so close mako, dunst and friends first.

### Settings

- **Volume:** drag the bar, use the mouse wheel or the arrow keys. One click on the bar lists the audio outputs; click one to switch.
- **Brightness** via `brightnessctl`.
- **Toggles:** Wi-Fi, Mute, Do not disturb.
- **Theme:** Dark mode, Auto switch (changes the generated colors every few minutes), Dark at night (light from 7:00, dark from 19:00; only switches when crossing those hours, so you can still change mode by hand).
- **Record screen:** see [Screen recording](#screen-recording).

### Lock screen

Run `bloquear` (see below). Big clock and date, one colored dot per typed character, a shake on a wrong password and an animation when unlocking. The password is checked by PAM with `pam/minima` (requires `pam_unix`). If the shell quits while locked, the compositor keeps the screen locked: switch to another TTY and run `qs -c minima` again, or use a locker such as swaylock.

## Terminal theming

minima writes themes for these programs from the same four colors and updates them whenever the mode changes:

| Program | What it gets |
| --- | --- |
| Ghostty | full 16-color ANSI theme `minima` |
| btop | `minima.theme`, with the theme background enabled |
| cava | two-color gradient theme `minima` |
| micro | `minima` color scheme that takes text and background from the terminal |
| fastfetch | a generated config with a minima logo (light/dark variants) and ANSI colors |

On first start each installed program is connected automatically. Before touching any of your files the shell keeps a copy ending in `.before-minima`. Open Ghostty (1.2+), btop (1.4+) and cava reload on their own. Restore the `.before-minima` files to undo it; minima will not reconnect them by itself afterwards.

Helpers in `temas/`:

```sh
sh ~/.config/quickshell/minima/temas/instalar.sh   # reconnect everything by hand
sh ~/.config/quickshell/minima/temas/revisar.sh    # diagnostics, changes nothing
qs log -c minima | grep temas                      # what the shell reported
```

The fastfetch logo is shown with the kitty graphics protocol, so it needs a terminal such as Ghostty or kitty. Modules shown: title, os, kernel, shell, wm, terminal, packages, cpu, memory, disk.

## Screen recording

Uses [GPU Screen Recorder](https://git.dec05eba.com/gpu-screen-recorder/about/) in `qp` mode (quality 16).

- **Left click** the Record button in Settings (or the orange timer block in the bar) to start or stop. Files go to your Videos folder as `recording-YYYY-MM-DD_HH-MM-SS.mp4` and a notification tells you when it is saved.
- **Right click** the button to see and edit the exact command. `Enter` saves, `Esc` cancels, an empty command restores the default.
- The editor also has three quick presets: **1080p, 1440p and 4K at 60 fps**, with qp 16 and a saturation boost (`eq=saturation=1.3`). gpu-screen-recorder has no filters, so saturation is applied with `ffmpeg` after the recording ends (re-encoded with crf 12; slow at 4K). Editing the command by hand removes the saturation step.
- `$MONITOR` is the current monitor and `$ARCHIVO` is a new file name in your videos folder.

Default command:

```sh
gpu-screen-recorder -w "$MONITOR" -f 60 -a default_output -bm qp -ffmpeg-video-opts qp=16 -o "$ARCHIVO"
```

## Keybindings and IPC

minima does not grab any keys itself. You bind keys in your compositor to commands that talk to the running shell:

```sh
qs -c minima ipc call shell <target>
```

| Target | What it does |
| --- | --- |
| `lanzador` | toggle the launcher |
| `avisos` | toggle the notification center |
| `ajustes` | toggle Settings |
| `fondos` | toggle the wallpapers panel |
| `energia` | show the power menu (circles layout) |
| `bloquear` | lock the screen |
| `grabar` | start or stop screen recording |
| `colores` | next color set of the current wallpaper layout |
| `diseno` | next wallpaper layout |
| `oscuro` | toggle dark mode |
| `cerrar` | close any open panel |

### niri (`config.kdl`)

```kdl
spawn-at-startup "qs" "-n" "-c" "minima"
or
spawn-sh-at-startup "qs -c minima"

binds {
    Mod+Space       { spawn "qs" "-c" "minima" "ipc" "call" "shell" "lanzador"; }
    Mod+N           { spawn "qs" "-c" "minima" "ipc" "call" "shell" "avisos"; }
    Mod+Shift+S     { spawn "qs" "-c" "minima" "ipc" "call" "shell" "ajustes"; }
    or
    Mod+Escape      { spawn-sh "qs -c minima ipc call shell energia"; }
    Mod+L           { spawn-sh "qs -c minima ipc call shell bloquear"; }
    Mod+R           { spawn-sh "qs -c minima ipc call shell grabar"; }
}
```

### Hyprland (0.55+, `~/.config/hypr/hyprland.lua`)

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -n -c minima")
end)

hl.bind("SUPER + SPACE",       hl.dsp.exec_cmd("qs -c minima ipc call shell lanzador"))
hl.bind("SUPER + N",           hl.dsp.exec_cmd("qs -c minima ipc call shell avisos"))
hl.bind("SUPER + SHIFT + S",   hl.dsp.exec_cmd("qs -c minima ipc call shell ajustes"))
hl.bind("SUPER + ESCAPE",      hl.dsp.exec_cmd("qs -c minima ipc call shell energia"))
hl.bind("SUPER + L",           hl.dsp.exec_cmd("qs -c minima ipc call shell bloquear"))
hl.bind("SUPER + R",           hl.dsp.exec_cmd("qs -c minima ipc call shell grabar"))
```

On older Hyprland with `hyprland.conf` use `exec-once = qs -n -c minima` and `bind = SUPER, SPACE, exec, qs -c minima ipc call shell lanzador`.

### Sway

```
exec qs -c minima
bindsym $mod+space exec qs -c minima ipc call shell lanzador
```

### Keys inside the shell

| Where | Keys |
| --- | --- |
| Any panel | `Esc` closes |
| Launcher | type to search, arrows move, `Enter` opens, `Ctrl+V` toggles clipboard |
| Clipboard list | `Up`/`Down`/`Tab` move, `Enter` copies back |
| Wallpapers | arrows move, `Enter` applies, path box: `Enter` to browse a folder |
| Volume bar | `Left`/`Right` change level, `Enter`/`Space` opens outputs |
| Buttons | `Enter` or `Space` press the focused button |
| Recording command editor | `Enter` saves, `Esc` cancels |
| Lock screen | type password, `Enter` unlocks, `Esc` clears, `Ctrl+Backspace` clears all |

## Requirements

- Linux with Wayland and a compositor that supports layer-shell: niri, Hyprland, Sway, labwc and similar. It does **not** work on GNOME.
- **Quickshell 0.3 or newer** (Arch: `sudo pacman -S quickshell`, or `quickshell-git` from the AUR).
- Optional, each enables a feature:

| Package | Feature |
| --- | --- |
| `cava` | audio visualizer |
| `wl-clipboard` | clipboard history |
| `gpu-screen-recorder`, `ffmpeg`, `libnotify` | screen recording and its notifications |
| `brightnessctl` | brightness |
| `networkmanager` (`nmcli`) | Wi-Fi toggle and network info |
| `wireplumber` (`wpctl`) / PipeWire | volume and output selection |
| `qt6-imageformats` | `.webp` wallpapers |
| `foot` (or set `$TERMINAL`) | terminal apps from the launcher |
| `ghostty`, `btop`, `micro`, `fastfetch` | themed automatically if installed |
| PAM with `pam_unix` | lock screen |

Close other bars, notification daemons and wallpaper programs first (waybar, mako, dunst, swaybg, hyprpaper, swww).

## Installation

```sh
git clone <https://github.com/kheu-555/minima.git>
cd <minima>
bash install-minima.sh
```

The installer copies the shell to `~/.config/quickshell/minima`, reports any missing program (with the `pacman` command to fix it on Arch), and adds the autostart line to your compositor **only if it is not already there**:

- **niri:** appends `spawn-at-startup "qs" "-n" "-c" "minima"` to `config.kdl`; validates with `niri validate` and rolls back if rejected.
- **Hyprland:** appends the `hl.on("hyprland.start", …)` block to `hyprland.lua` (or `exec-once` to an old `hyprland.conf`); checks Lua syntax when `luac` or `lua` is installed and rolls back on error. Files loaded with `require` are scanned too, so it never starts a second instance.

A backup ending in `.before-minima` is written before any change. Options:

```sh
bash install-minima.sh --no-niri       # do not touch niri
bash install-minima.sh --no-hyprland   # do not touch Hyprland
bash install-minima.sh --start         # also launch the shell now
```

Manual install:

```sh
mkdir -p ~/.config/quickshell
cp -r minima ~/.config/quickshell/
qs -c minima
```

The autostart runs on your next login.

## Configuration

Everything you are likely to change lives in `servicios/Tema.qml`:

| Setting | Meaning |
| --- | --- |
| `crema`, `noche`, `naranja`, `lila` | the four colors; change them and the whole shell and your terminal follow |
| `frase` | the wallpaper text (default "Alo" + `$USER`); set to `""` to remove it |
| `cicloFondo` | minutes between automatic color changes (`0` = never) |
| `ritmo` | animation speed: `1.0` normal, `1.5` slower, `0.05` almost none |
| `amanecer`, `anochecer` | hours for "Dark at night" (default 7 and 19) |
| `barra` | bar width in pixels |

The wallpaper color sets themselves are in `servicios/Fondos.qml`. State (mode, layout, palette, chosen image and folder, recorder command) is saved in Quickshell's state directory and restored on the next start.

## Project layout

```
minima/
├── shell.qml              entry point: windows, IPC handler, terminal theming
├── install-minima.sh      installer (niri and Hyprland autostart)
├── modulos/               windows: Fondo (wallpaper), Barra, Lanzador, Galeria,
│                          Ajustes, CentroAvisos, Emergentes, Bloqueo, Transicion
├── componentes/           building blocks: Composicion (the generated wallpaper),
│                          Ventana, Bloque, Tarjeta, Ficha, Datos, Deslizador, Cortina...
├── servicios/             singletons: Tema, Fondos, Audio, Sistema, Info, Avisos,
│                          Portapapeles, Grabador, Energia, Estado
├── temas/                 terminal theming: aplicar.sh, instalar.sh, revisar.sh,
│                          cava config, fastfetch logos
├── pam/minima             PAM service used by the lock screen
└── fuentes/               Space Grotesk and its license
```

Code identifiers and the IPC target names are in Spanish; the interface and documentation are in English.

## Troubleshooting

- **Two bars appear:** your compositor starts quickshell twice. Keep only one `spawn-at-startup` / `exec-once` line.
- **No workspace dots:** your compositor needs `ext-workspace-v1`.
- **No visualizer:** install `cava`; check `qs log -c minima`. It also hides while an image wallpaper is set.
- **A terminal does not take the colors:** run `temas/revisar.sh`. Another line in your terminal config may override the theme (the shell logs a warning when it detects this). micro needs a restart the first time; on micro older than 2.0.15 export `MICRO_TRUECOLOR=1`.
- **Screen recording button says "not installed":** install `gpu-screen-recorder`.
- **Stuck on the lock screen after a crash:** open another TTY and run `qs -c minima`.

## Credits and license

- Built with [Quickshell](https://quickshell.org).
- Font: [Space Grotesk](https://github.com/floriankarsten/space-grotesk), SIL Open Font License 1.1 (see `fuentes/OFL.txt`).
- Add a `LICENSE` file for your own code before publishing.
