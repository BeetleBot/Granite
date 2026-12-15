# Granite

A static, monochrome **Dark Granite** Hyprland setup with borderless window shadows, optional blur, a floating-island top Waybar with muted module colors, and soft pastel terminal colors.

## Components

- **Hyprland** (`hypr/`) — `hyprland.lua` (`scrolling` layout, `border_size = 0`, shadows, blur), `hyprlock.conf`, and `hypridle.conf`
- **Waybar** (`waybar/`) — Floating-island top bar with muted per-module colors and interactive calendar tooltip
- **Rofi** (`rofi/`) — Translucent monochrome launcher and utility menus (`SUPER + SPACE`, clipboard, emoji, wallpaper, music, power, packages, audio, wifi, keybinds)
- **Kitty & Fish** (`kitty/`) — Soft pastel ANSI/syntax colors with uniform Hyprland window opacity
- **SwayNC** (`swaync/`) — Notification center & control panel aligned with Waybar
- **SwayOSD** (`swayosd/`) — Volume/brightness OSD styling
- **Cava & Fastfetch** (`cava/`, `fastfetch/`) — Monochrome audio visualizer and compact text-only system info
- **GTK** (`gtk/`) — GTK 3/4 `gtk.css` and `settings.ini` (`Breeze-Dark`)
- **Zen Browser** (`zen/`) — Greyscaled Dark Granite `userChrome.css` and `userContent.css`
- **SDDM** (`sddm/`) — `GraniteSDDM` Qt6 theme with round initial avatars, session picker, and power options

Granite uses fixed dark colors in each application’s configuration. There is no palette switcher or theme generation. SDDM retains its separate GraniteSDDM theme.

## Installation

```bash
./install.sh
```

On Arch, the installer runs a full package upgrade and prompts for copy or symlink deployment under `XDG_CONFIG_HOME` (default `~/.config`). Pass `--copy` or `--symlink` to choose directly. Use `--configs-only` when dependencies are already installed or managed by another distribution, and `--sddm` to install and activate GraniteSDDM. `--check` runs preflight checks.

Run `./uninstall.sh` from this checkout to remove a recorded installation and restore its previous app configs and SDDM files. System packages and independent UI preferences are retained. For older installations, use the existing backups under `~/ConfigBackups` to restore your previous settings.

## Local settings

Granite uses the monitor’s preferred mode and the scrolling layout. To override hardware or applications, set these environment variables before Hyprland starts.

| Setting | Variables |
| --- | --- |
| Monitor override | `GRANITE_MONITOR`, `GRANITE_MONITOR_MODE`, `GRANITE_MONITOR_POSITION`, `GRANITE_MONITOR_SCALE` |
| Applications | `GRANITE_TERMINAL`, `GRANITE_FILE_MANAGER`, `GRANITE_BROWSER` |
| Cursor | `GRANITE_CURSOR` |
| rclone mounts | `GRANITE_WORK_REMOTE`, `GRANITE_BACKUP_REMOTE`, `GRANITE_WORK_MOUNT`, `GRANITE_BACKUP_MOUNT` |

Configure the rclone remotes before mounting. Music playback requires a running MPD instance. The microphone widget uses `wpctl` from WirePlumber. The Granite Menu stores preferences in `granite-local/ui.conf` under your configuration directory. Focus mode hides Waybar and makes windows square with zero gaps.

## Checks

Run `bash tests/check.sh` with ShellCheck, Lua, and Python installed. The installer tests use isolated temporary directories and skip package and SDDM changes.

## Zen Browser (Manual Setup)

Zen Browser is **not** symlinked by `install.sh` because each user's profile folder name is unique. To theme Zen:

1. Open `about:config` in Zen and set `toolkit.legacyUserProfileCustomizations.stylesheets` to `true`.
2. Copy `zen/userChrome.css` and `zen/userContent.css` into your Zen profile's `chrome/` folder (e.g. `~/.config/zen/<your-profile>/chrome/`).
3. Restart Zen.

## Desktop shortcuts

| Shortcut | Action |
| --- | --- |
| Super + Space | Application launcher |
| Super + Tab | Search windows by workspace and title |
| Super + D | System dashboard |
| Super + N | Control center |
| Super + H | Shortcut reference |
| Super + Alt + 4 | Capture a region and annotate it in Satty |
| Super + Shift + W | Choose a wallpaper or restore the bundled mountain image |
| Super + Shift + X | Power menu |

Hyprland applies the bundled wallpaper on first login. The picker remembers your last selection across sessions. Kitty starts Fish with the Granite prompt.
