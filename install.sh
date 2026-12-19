#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
source "$repo/deploy.sh"

mode=
packages=true
sddm=false
check=false
for argument in "$@"; do
    case "$argument" in
        --copy) mode=copy ;;
        --symlink) mode=symlink ;;
        --configs-only) packages=false ;;
        --sddm) sddm=true ;;
        --check) check=true ;;
        *) printf 'Unknown argument %s\n' "$argument" >&2; exit 2 ;;
    esac
done

[[ $EUID != 0 ]] || { printf '%s\n' 'Run Granite as your desktop user.' >&2; exit 1; }
if "$packages"; then
    command -v pacman >/dev/null || { printf '%s\n' 'Package installation requires pacman. Use --configs-only for an existing setup.' >&2; exit 1; }
fi
if "$packages" || "$sddm"; then command -v sudo >/dev/null; fi
for name in "${config_names[@]}"; do
    case "$name" in gtk-*) source_name=gtk ;; *) source_name=$name ;; esac
    [[ -d $repo/$source_name ]] || { printf 'Missing source %s\n' "$source_name" >&2; exit 1; }
done
if "$check"; then printf '%s\n' 'Preflight passed.'; exit 0; fi
if [[ -z $mode ]]; then
    read -r -p 'Deploy as copy or symlink? [copy/symlink] ' mode
    [[ $mode == copy || $mode == symlink ]] || exit 2
fi

mkdir -p -- "$config_home"
exec 9>"$config_home/.granite.lock"
flock -n 9 || exit 1
if exists "$transaction"; then
    printf '%s\n' 'An installation is already recorded. Run uninstall.sh to restore it before reinstalling.' >&2
    exit 1
fi
if "$packages"; then
    package_list=(hyprland hyprlock hypridle hyprpolkitagent xdg-desktop-portal-hyprland
        waybar rofi swaync swayosd hyprsunset wf-recorder power-profiles-daemon networkmanager
        kitty thunar fish cava fastfetch fcitx5 bluetui wl-clipboard cliphist wtype jq grim slurp
        hyprpicker hyprshot awww libnotify playerctl mpc mpd pavucontrol brightnessctl matugen
        ttf-jetbrains-mono-nerd papirus-icon-theme breeze-gtk htop rclone rofimoji inter-font satty breeze)
    if "$sddm"; then package_list+=(sddm); fi
    sudo pacman -Syu --needed -- "${package_list[@]}"
fi

mkdir -m 700 -- "$transaction"
rollback_on_exit() {
    local result=$?
    if ((result != 0)); then
        restore_installation || printf 'Rollback incomplete. Run %s/uninstall.sh to retry.\n' "$repo" >&2
    fi
}
trap rollback_on_exit EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
mkdir -- "$transaction/stage" "$transaction/backup"

for name in "${config_names[@]}"; do
    case "$name" in gtk-*) source_name=gtk ;; *) source_name=$name ;; esac
    if [[ $mode == symlink ]]; then
        ln -s -- "$repo/$source_name" "$transaction/stage/$name"
        printf '%s\n' "$repo/$source_name" > "$transaction/$name.link"
    else
        cp -a -- "$repo/$source_name" "$transaction/stage/$name"
        touch -- "$transaction/stage/$name/.granite-installed"
    fi
done

for name in "${config_names[@]}"; do
    touch -- "$transaction/$name.pending"
    if exists "$config_home/$name"; then
        mv -T -- "$config_home/$name" "$transaction/backup/$name"
    fi
    mv -T -- "$transaction/stage/$name" "$config_home/$name"
done

if "$sddm"; then
    sudo mkdir -p -- /usr/share/sddm/themes /etc/sddm.conf.d
    sudo mkdir -m 700 -- "$sddm_backup"
    touch -- "$transaction/sddm"
    sudo cp -r -- "$repo/sddm" "$sddm_backup/theme.new"
    printf '[Theme]\nCurrent=GraniteSDDM\n' | sudo tee "$sddm_backup/config.new" >/dev/null
    for name in theme config; do
        case "$name" in
            theme) target=/usr/share/sddm/themes/GraniteSDDM ;;
            config) target=/etc/sddm.conf.d/zz-granite.conf ;;
        esac
        sudo touch -- "$sddm_backup/$name.pending"
        if sudo test -e "$target" || sudo test -L "$target"; then
            sudo mv -T -- "$target" "$sddm_backup/$name.old"
        fi
        sudo mv -T -- "$sddm_backup/$name.new" "$target"
    done
fi

if [[ -n ${WAYLAND_DISPLAY:-} ]] && command -v awww >/dev/null 2>&1; then
    "$config_home/granite/wallpaper.sh" default || true
fi

printf 'Granite installed in %s. Backups are in %s/backup.\n' "$config_home" "$transaction"
