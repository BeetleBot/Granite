#!/usr/bin/env bash
set -euo pipefail

info() { echo -e "\033[0;34m[ INFO ]\033[0m $1"; }
ok()   { echo -e "\033[0;32m[ OKAY ]\033[0m $1"; }
warn() { echo -e "\033[0;33m[ WARN ]\033[0m $1"; }

info "Removing Granite symlinks from ~/.config/..."

for name in hypr waybar rofi cava fastfetch kitty swaync swayosd granite gtk-3.0 gtk-4.0; do
  target="$HOME/.config/$name"
  if [[ -L "$target" ]]; then
    rm "$target"
    ok "Removed $target"
  elif [[ -e "$target" ]]; then
    warn "Skipped $target (not a symlink)"
  fi
done

ok "Granite uninstalled."
