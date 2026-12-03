#!/usr/bin/env bash
set -euo pipefail

GRANITE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

info() { echo -e "\033[0;34m[ INFO ]\033[0m $1"; }
ok()   { echo -e "\033[0;32m[ OKAY ]\033[0m $1"; }
warn() { echo -e "\033[0;33m[ WARN ]\033[0m $1"; }

PACKAGES=(
  hyprland
  hyprlock
  hypridle
  hyprpolkitagent
  fcitx5
  bluetui
  waybar
  rofi-wayland
  kitty
  swaync
  cava
  fastfetch
  thunar
  fish
  wl-clipboard
  cliphist
  wtype
  jq
  grim
  slurp
  hyprpicker
  libnotify
  playerctl
  mpc
  mpd
  ttf-jetbrains-mono-nerd
  papirus-icon-theme
  breeze-gtk
  sddm
)

AUR_PACKAGES=(
  swayosd-git
  grimblast-git
  awww
)

if command -v pacman >/dev/null 2>&1; then
  info "Installing official packages..."
  sudo pacman -S --needed "${PACKAGES[@]}"

  AUR_HELPER=""
  command -v yay >/dev/null 2>&1 && AUR_HELPER="yay"
  command -v paru >/dev/null 2>&1 && AUR_HELPER="paru"

  if [[ -z "$AUR_HELPER" ]]; then
    info "No AUR helper found. Installing yay..."
    sudo pacman -S --needed --noconfirm git base-devel
    tmp_yay="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay.git "$tmp_yay/yay"
    (cd "$tmp_yay/yay" && makepkg -si --noconfirm)
    rm -rf "$tmp_yay"
    AUR_HELPER="yay"
  fi

  info "Installing AUR packages with $AUR_HELPER..."
  "$AUR_HELPER" -S --needed "${AUR_PACKAGES[@]}"
fi

info "Symlinking Granite configs to ~/.config/..."
for name in hypr waybar rofi cava fastfetch kitty swaync swayosd granite; do
  target="$HOME/.config/$name"
  if [[ -d "$target" && ! -L "$target" ]]; then
    mv "$target" "${target}.bak.$(date +%s)"
    warn "Backed up existing $target"
  fi
  ln -sfn "$GRANITE_DIR/$name" "$target"
done

for gtkdir in gtk-3.0 gtk-4.0; do
  target="$HOME/.config/$gtkdir"
  if [[ -d "$target" && ! -L "$target" ]]; then
    mv "$target" "${target}.bak.$(date +%s)"
    warn "Backed up existing $target"
  fi
  ln -sfn "$GRANITE_DIR/gtk" "$target"
done

command -v xdg-mime >/dev/null 2>&1 && xdg-mime default thunar.desktop inode/directory || true
command -v gsettings >/dev/null 2>&1 && {
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
  gsettings set org.gnome.desktop.interface gtk-theme 'Breeze-Dark' || true
}

info "Installing GraniteSDDM theme..."
sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
sudo rm -rf /usr/share/sddm/themes/GraniteSDDM
sudo cp -r "$GRANITE_DIR/sddm" /usr/share/sddm/themes/GraniteSDDM
printf "[Theme]\nCurrent=GraniteSDDM\n" | sudo tee /etc/sddm.conf.d/zz-granite.conf >/dev/null

if command -v fish >/dev/null 2>&1 && [[ "$SHELL" != *"fish"* ]]; then
  read -rp "Change default shell to fish? [y/N] " change_shell
  if [[ "$change_shell" =~ ^[Yy]$ ]]; then
    chsh -s "$(command -v fish)"
    ok "Default shell changed to fish"
  fi
fi

ok "Granite installed and symlinked!"
info "Default wallpaper: $GRANITE_DIR/wallpapers/default.jpg"
info "See README.md for manual Zen Browser setup."
