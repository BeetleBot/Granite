#!/usr/bin/env bash
set -euo pipefail
default="$(dirname -- "${BASH_SOURCE[0]}")/default.png"
state="${XDG_STATE_HOME:-$HOME/.local/state}/granite"
mkdir -p -- "$state"
image=$default
case "${1:-restore}" in
    restore) if [[ -s $state/wallpaper ]]; then image=$(<"$state/wallpaper"); fi ;;
    default) ;;
    set) image=$2 ;;
    *) exit 2 ;;
esac
[[ -f $image && -r $image ]] || image=$default
if ! awww query >/dev/null 2>&1; then
    awww-daemon </dev/null >/dev/null 2>&1 &
    for ((i=0; i<50; i++)); do
        if awww query >/dev/null 2>&1; then break; fi
        sleep 0.1
    done
fi
awww img "$image" --transition-type fade --transition-duration 0.6 --transition-fps 60
if command -v matugen >/dev/null 2>&1; then
    scheme=$(sed -n 's/^matugen_scheme=//p' "${XDG_CONFIG_HOME:-$HOME/.config}/granite-local/ui.conf" 2>/dev/null | tail -n 1)
    matugen image "$image" -m dark -t "${scheme:-scheme-fidelity}" --fallback-color "#6e7482" --source-color-index 0 >/dev/null 2>&1 || true
fi
mkdir -p -- "$HOME/.cache/granite"
ln -sfnT -- "$image" "$HOME/.cache/granite/current-wallpaper"
if [[ $image == "$default" ]]; then
    rm -f -- "$state/wallpaper"
else
    temporary=$(mktemp "$state/wallpaper.XXXXXXXX")
    printf '%s\n' "$image" > "$temporary"
    mv -- "$temporary" "$state/wallpaper"
fi
