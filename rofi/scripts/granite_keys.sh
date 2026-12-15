#!/usr/bin/env bash
config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
sed -nE 's/^hl\.bind\(mainMod \.\. "([^"]+)",.*-- \[desc: (.*)\]/SUPER\1    \2/p'   "$config_home/hypr/hyprland.lua" |
  rofi -dmenu -i -p Keybinds -theme "$config_home/rofi/menu.rasi" >/dev/null
