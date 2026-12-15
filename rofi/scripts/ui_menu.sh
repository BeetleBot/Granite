#!/usr/bin/env bash
set -euo pipefail

config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
state_dir="$config_home/granite-local"
state="$state_dir/ui.conf"
menu=(rofi -dmenu -i -no-custom -theme "$config_home/rofi/menu.rasi")
declare -A prefs=([blur]=off [waybar]=on [animations]=on [gaps]=tight [shader]=normal [focus]=off)
if [[ -f $state ]]; then
    while IFS='=' read -r key value; do
        case "$key:$value" in
            blur:on|blur:off|waybar:on|waybar:off|animations:on|animations:off|focus:on|focus:off|gaps:tight|gaps:loose|shader:normal|shader:nightlight|shader:grayscale|shader:crt|shader:filmgrain)
                prefs[$key]=$value ;;
        esac
    done < "$state"
fi

selection=$(printf '%s\n' "Blur (${prefs[blur]})" "Waybar (${prefs[waybar]})" \
    "Animations (${prefs[animations]})" "Gaps (${prefs[gaps]})" \
    "Screen shader (${prefs[shader]})" "Focus mode (${prefs[focus]})" \
    "Restore Default Wallpaper" |
    "${menu[@]}" -p "Granite Menu") || exit 0
toggle() {
    if [[ ${prefs[$1]} == on ]]; then prefs[$1]=off; else prefs[$1]=on; fi
}
case "$selection" in
    "Restore Default Wallpaper") exec "$config_home/granite/wallpaper.sh" default ;;
    Blur*) toggle blur ;;
    Waybar*) toggle waybar ;;
    Animations*) toggle animations ;;
    Gaps*) if [[ ${prefs[gaps]} == tight ]]; then prefs[gaps]=loose; else prefs[gaps]=tight; fi ;;
    'Screen shader'*) prefs[shader]=$(printf '%s\n' normal nightlight grayscale crt filmgrain | "${menu[@]}" -p Shader) || exit 0 ;;
    'Focus mode'*) toggle focus ;;
    *) exit 0 ;;
esac

mkdir -p -- "$state_dir"
temporary=$(mktemp "$state_dir/ui.XXXXXXXX")
trap 'rm -f -- "$temporary"' EXIT
for key in "${!prefs[@]}"; do
    printf '%s=%s\n' "$key" "${prefs[$key]}"
done > "$temporary"
mv -f -- "$temporary" "$state"
hyprctl reload
case "$selection" in
    Waybar*|'Focus mode'*)
        if [[ ${prefs[waybar]} == off || ${prefs[focus]} == on ]]; then
            pkill -u "$UID" -x waybar || true
        elif ! pgrep -u "$UID" -x waybar >/dev/null; then
            nohup waybar </dev/null >/dev/null 2>&1 &
        fi ;;
esac
