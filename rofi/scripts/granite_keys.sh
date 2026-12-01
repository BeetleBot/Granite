#!/usr/bin/env bash

grep -E '^bind' ~/.config/hypr/keybinds.conf 2>/dev/null || grep -E '^bind' /home/nkr/Projects/Granite/hypr/keybinds.conf \
  | sed 's/^bind[a-z]* = //' \
  | rofi -dmenu -i -p "Keybinds" -theme ~/.config/rofi/menu.rasi >/dev/null
