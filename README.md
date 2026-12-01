# Granite

A clean, monochrome **Dark Granite** Hyprland setup with borderless window shadows, subtle blur, a floating-island top Waybar with muted module colors, and soft pastel terminal theming.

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

## Installation

```bash
./install.sh
```

Installs required packages (via `pacman` and `yay`/`paru` if available), symlinks all Granite config directories into `~/.config/`, sets Thunar as the default file manager, and applies Dark Granite `gsettings`.

## Zen Browser (Manual Setup)

Zen Browser is **not** symlinked by `install.sh` because each user's profile folder name is unique. To theme Zen:

1. Open `about:config` in Zen and set `toolkit.legacyUserProfileCustomizations.stylesheets` to `true`.
2. Copy `zen/userChrome.css` and `zen/userContent.css` into your Zen profile's `chrome/` folder (e.g. `~/.config/zen/<your-profile>/chrome/`).
3. Restart Zen.
