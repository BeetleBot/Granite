#!/usr/bin/env bash
set -euo pipefail
config=${XDG_CONFIG_HOME:-$HOME/.config}
windows=$(hyprctl clients -j | jq -c 'map(select(.mapped and (.hidden | not))) | sort_by(.workspace.id, .at[0])')
if [[ $windows == '[]' ]]; then
    notify-send Granite 'No open windows'
    exit 0
fi
choice=$(jq -jr '.[] | (.workspace.name + "  ·  " + .title | gsub("[[:cntrl:]]"; " ")) + "\u0000icon\u001f" + (.class | ascii_downcase | gsub("[[:cntrl:]]"; "")) + "\n"' <<< "$windows" |
    rofi -dmenu -no-custom -show-icons -i -format i -p Windows -theme "$config/rofi/launcher.rasi" \
        -theme-str 'entry { placeholder: "Search windows…"; }') || exit 0
address=$(jq -er --argjson index "$choice" '.[$index].address' <<< "$windows")
hyprctl dispatch focuswindow "address:$address"
