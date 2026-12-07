#!/bin/bash

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
LOG_FILE="$HOME/granite_install.log"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="$HOME/ConfigBackups/$TIMESTAMP"
FAILED_ACTIONS=()

echo "--- Granite Install Log: $TIMESTAMP ---" > "$LOG_FILE"

RED='\033[0;31m'
GRN='\033[0;32m'
YLW='\033[0;33m'
BLU='\033[0;34m'
MAG='\033[0;35m'
CYN='\033[0;36m'
B_MAG='\033[1;35m'
B_CYN='\033[1;36m'
B_WHT='\033[1;37m'
RST='\033[0m'

separator()     { echo -e "${B_MAG}================================================================================${RST}"; }
sub_separator() { echo -e "${MAG}--------------------------------------------------------------------------------${RST}"; }
info()          { echo -e "${BLU}[ INFO ]${RST} $1"; }
ok()            { echo -e "${GRN}[ OKAY ]${RST} $1"; }
fail()          { echo -e "${RED}[ FAIL ]${RST} $1"; FAILED_ACTIONS+=("$1"); }
act()           { echo -e "${CYN}[ ACTN ]${RST} $1"; }
warn()          { echo -e "${YLW}[ WARN ]${RST} $1"; }

CORE_PKGS=(
    "hyprland" "hyprlock" "hypridle" "hyprpolkitagent" "xdg-desktop-portal-hyprland"
    "waybar" "rofi-wayland" "swaync" "swayosd" "sddm" "hyprsunset" "wf-recorder" "power-profiles-daemon" "networkmanager"
)
TOOL_PKGS=(
    "kitty" "thunar" "fish" "cava" "fastfetch" "fcitx5" "bluetui"
    "wl-clipboard" "cliphist" "wtype" "jq" "grim" "slurp" "hyprpicker" "hyprshot" "awww" "libnotify"
    "playerctl" "mpc" "mpd" "pavucontrol" "brightnessctl"
    "ttf-jetbrains-mono-nerd" "papirus-icon-theme" "breeze-gtk"
)
YAY_PKGS=()
DOTFILES=("hypr" "waybar" "rofi" "cava" "fastfetch" "kitty" "swaync" "swayosd" "granite")

install_pacman() {
    local pkg=$1
    echo -ne "${BLU}[ .... ]${RST} checking $pkg..."
    if pacman -Qi "$pkg" &> /dev/null; then
        echo -e "\r${YLW}[ SKIP ]${RST} $pkg already installed."
    else
        echo -e "\r${CYN}[ INST ]${RST} installing $pkg..."
        if sudo pacman -S --noconfirm --needed "$pkg" >> "$LOG_FILE" 2>&1; then
            echo -e "\r${GRN}[ DONE ]${RST} $pkg installed."
        else
            echo -e "\r${RED}[ ERR! ]${RST} failed to install $pkg. check $LOG_FILE"
            FAILED_ACTIONS+=("Pacman: $pkg")
        fi
    fi
}

install_yay() {
    local pkg=$1
    echo -ne "${BLU}[ .... ]${RST} checking $pkg (AUR)..."
    if pacman -Qi "$pkg" &> /dev/null; then
        echo -e "\r${YLW}[ SKIP ]${RST} $pkg already installed."
    else
        echo -e "\r${CYN}[ INST ]${RST} installing $pkg via yay..."
        if yay -S --noconfirm --needed "$pkg" >> "$LOG_FILE" 2>&1; then
            echo -e "\r${GRN}[ DONE ]${RST} $pkg installed."
        else
            echo -e "\r${RED}[ ERR! ]${RST} failed to install $pkg. check $LOG_FILE"
            FAILED_ACTIONS+=("Yay: $pkg")
        fi
    fi
}

pre_flight() {
    separator
    echo -e " ${B_CYN}PHASE 1 : SYSTEM PRE-FLIGHT${RST}"
    separator

    act "checking internet..."
    if ! ping -c 1 -W 2 google.com &>/dev/null; then
        fail "no internet detected."
        exit 1
    fi

    act "checking OS..."
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        if [[ "$ID" != "arch" && "$ID_LIKE" != *"arch"* ]]; then
            fail "this is for arch only. you are running $PRETTY_NAME"
            exit 1
        fi
    fi

    if [[ "$EUID" -eq 0 ]]; then
        fail "don't run as root."
        exit 1
    fi

    act "validating sudo..."
    sudo -v || { fail "need sudo."; exit 1; }
}

if [[ "${1:-}" == "--check" ]]; then
    pre_flight
    info "ready for deployment."
    exit 0
fi

echo -e "${B_MAG}  GRANITE INSTALLER${RST}"
echo ""
read -p "  start install? (y/n) " choice
if [[ ! $choice =~ ^[Yy]$ ]]; then exit 1; fi

pre_flight

echo ""
separator
echo -e " ${B_CYN}PHASE 2 : PACKAGE INJECTION${RST}"
separator

act "refreshing databases..."
sudo pacman -Sy --noconfirm >> "$LOG_FILE" 2>&1

sub_separator
info "core components..."
for pkg in "${CORE_PKGS[@]}"; do install_pacman "$pkg"; done

sub_separator
info "utility arsenal..."
for pkg in "${TOOL_PKGS[@]}"; do install_pacman "$pkg"; done

if [ ${#YAY_PKGS[@]} -gt 0 ]; then
    echo ""
    separator
    echo -e " ${B_CYN}PHASE 3 : AUR ACCESS (OPTIONAL)${RST}"
    separator

    read -p "  install optional AUR packages (${YAY_PKGS[*]})? [y/N] " aur_choice
    if [[ $aur_choice =~ ^[Yy]$ ]]; then
        if ! command -v yay &> /dev/null; then
            warn "yay not found."
            read -p "  install yay? (y/n) " install_yay_choice
            if [[ $install_yay_choice =~ ^[Yy]$ ]]; then
                act "installing yay..."
                sudo pacman -S --needed --noconfirm git base-devel >> "$LOG_FILE" 2>&1
                git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin >> "$LOG_FILE" 2>&1
                (cd /tmp/yay-bin && makepkg -si --noconfirm >> "$LOG_FILE" 2>&1)
                rm -rf /tmp/yay-bin
            fi
        fi

        if command -v yay &> /dev/null; then
            info "AUR packages..."
            for pkg in "${YAY_PKGS[@]}"; do install_yay "$pkg"; done
        fi
    else
        info "skipping AUR packages."
    fi
fi

echo ""
separator
echo -e " ${B_CYN}PHASE 4 : DOTFILE MIGRATION${RST}"
separator

echo -e "  ${B_WHT}deployment mode:${RST}"
echo -e "  ${GRN}[1] SAFE COPY${RST}"
echo -e "  ${CYN}[2] SYMLINK MODE${RST}"
echo ""
read -p "  selection (1/2): " deploy_mode

act "backing up to $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"

for folder in "${DOTFILES[@]}"; do
    target="$HOME/.config/$folder"
    source_folder="$SCRIPT_DIR/$folder"

    if [ ! -d "$source_folder" ]; then
        fail "source $folder missing!"
        continue
    fi

    if [ -e "$target" ] || [ -L "$target" ]; then
        mv "$target" "$BACKUP_DIR/$folder"
        ok "archived $folder"
    fi

    if [[ "$deploy_mode" == "2" ]]; then
        act "linking $folder"
        ln -sfn "$source_folder" "$target"
    else
        act "copying $folder"
        cp -r "$source_folder" "$target"
    fi
done

for gtkdir in gtk-3.0 gtk-4.0; do
    target="$HOME/.config/$gtkdir"
    if [ -e "$target" ] || [ -L "$target" ]; then
        mv "$target" "$BACKUP_DIR/$gtkdir"
    fi
    if [[ "$deploy_mode" == "2" ]]; then
        ln -sfn "$SCRIPT_DIR/gtk" "$target"
    else
        cp -r "$SCRIPT_DIR/gtk" "$target"
    fi
done

command -v xdg-mime >/dev/null 2>&1 && xdg-mime default thunar.desktop inode/directory || true
command -v gsettings >/dev/null 2>&1 && {
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Breeze-Dark' || true
}

echo ""
separator
echo -e " ${B_CYN}PHASE 5 : SDDM & SHELL${RST}"
separator

act "installing GraniteSDDM theme..."
sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
sudo rm -rf /usr/share/sddm/themes/GraniteSDDM
sudo cp -r "$SCRIPT_DIR/sddm" /usr/share/sddm/themes/GraniteSDDM
printf "[Theme]\nCurrent=GraniteSDDM\n" | sudo tee /etc/sddm.conf.d/zz-granite.conf >/dev/null

if command -v fish >/dev/null 2>&1 && [[ "$SHELL" != *"fish"* ]]; then
    read -p "  change default shell to fish? [y/N] " change_shell
    if [[ "$change_shell" =~ ^[Yy]$ ]]; then
        chsh -s "$(command -v fish)"
        ok "default shell changed to fish"
    fi
fi

echo ""
separator
if [ ${#FAILED_ACTIONS[@]} -eq 0 ]; then
    ok "Granite installed! Default wallpaper: $SCRIPT_DIR/wallpapers/default.jpg"
else
    warn "Completed with ${#FAILED_ACTIONS[@]} failed action(s). Check $LOG_FILE"
fi
info "See README.md for manual Zen Browser setup."
