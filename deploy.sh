#!/usr/bin/env bash

config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
transaction="$config_home/.granite-install"
sddm_backup=/etc/sddm.conf.d/.granite-backup
config_names=(hypr waybar rofi cava fastfetch kitty swaync swayosd granite matugen gtk-3.0 gtk-4.0)

exists() { [[ -e $1 || -L $1 ]]; }

restore_configs() {
    local name
    [[ -d $transaction ]] || return 0
    for name in "${config_names[@]}"; do
        [[ -f $transaction/$name.pending ]] || continue
        if ! exists "$transaction/stage/$name"; then
            if [[ -L $config_home/$name && -f $transaction/$name.link ]] &&
                [[ $(readlink -- "$config_home/$name") == "$(<"$transaction/$name.link")" ]] ||
                [[ ! -L $config_home/$name && -f $config_home/$name/.granite-installed ]]; then
                mv -T -- "$config_home/$name" "$transaction/stage/$name" || return
            elif exists "$config_home/$name"; then
                printf 'Preserving replacement at %s\n' "$config_home/$name" >&2
                return 1
            fi
        fi
        if exists "$transaction/backup/$name"; then
            mv -T -- "$transaction/backup/$name" "$config_home/$name" || return
        fi
        rm -- "$transaction/$name.pending" || return
    done
}

restore_sddm() {
    [[ -f $transaction/sddm ]] || return 0
    sudo -v || return
    local name target
    for name in theme config; do
        sudo test -f "$sddm_backup/$name.pending" || continue
        case "$name" in
            theme) target=/usr/share/sddm/themes/GraniteSDDM ;;
            config) target=/etc/sddm.conf.d/zz-granite.conf ;;
        esac
        if ! sudo test -e "$sddm_backup/$name.new"; then
            sudo mv -T -- "$target" "$sddm_backup/$name.new" || return
        fi
        if sudo test -e "$sddm_backup/$name.old" || sudo test -L "$sddm_backup/$name.old"; then
            sudo mv -T -- "$sddm_backup/$name.old" "$target" || return
        fi
        sudo rm -- "$sddm_backup/$name.pending" || return
    done
    sudo rm -rf -- "$sddm_backup" || return
    rm -- "$transaction/sddm"
}

restore_installation() {
    restore_sddm && restore_configs && rm -rf -- "$transaction"
}
