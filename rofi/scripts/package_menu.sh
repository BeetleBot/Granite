#!/usr/bin/env bash
set -euo pipefail

config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
terminal=kitty
menu=(rofi -dmenu -i -no-custom -theme "$config_home/rofi/menu.rasi")

run_in_terminal() {
    "$terminal" -e bash -c '
        "$@"
        result=$?
        printf "\nExit status %s\n" "$result"
        read -r -p "Press Enter to close..."
        exit "$result"
    ' granite-package-menu "$@"
}

action=$(printf '%s\n' Install Remove Update 'Clean package cache' 'Vacuum journal' |
    "${menu[@]}" -p Packages) || exit 0
case "$action" in
    'Clean package cache') run_in_terminal sudo pacman -Sc; exit ;;
    'Vacuum journal') run_in_terminal sudo journalctl --vacuum-time=7d; exit ;;
esac

managers=(pacman)
if command -v yay >/dev/null; then managers+=(yay); fi
if command -v paru >/dev/null; then managers+=(paru); fi
manager=$(printf '%s\n' "${managers[@]}" | "${menu[@]}" -p 'Package manager') || exit 0
command_args=("$manager")
if [[ $manager == pacman ]]; then command_args=(sudo pacman); fi

case "$action" in
    Update) run_in_terminal "${command_args[@]}" -Syu ;;
    Install|Remove)
        if [[ $action == Install ]]; then
            packages=$("$manager" -Slq)
            operation=-S
        else
            packages=$("$manager" -Qq)
            operation=-R
        fi
        package=$(printf '%s\n' "$packages" | "${menu[@]}" -p "$action") || exit 0
        [[ -n $package ]] && run_in_terminal "${command_args[@]}" "$operation" -- "$package"
        ;;
esac
