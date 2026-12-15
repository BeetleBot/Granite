#!/bin/bash

# audio switcher for rofi
# handles device switching and moving streams

rofi_cmd=(rofi -dmenu -no-custom -theme "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/menu.rasi")
if ! current_sink=$(pactl get-default-sink); then
    notify-send "Audio Output" "No PulseAudio-compatible server is available."
    exit 1
fi

# get sinks with names and descriptions
menu=$(pactl list sinks | awk '
/Name:/ {name=$2}
/Description:/ {
    desc="";
    for(i=2;i<=NF;i++) desc=desc $i " ";
    print name "|" desc
}
')

options=""
while IFS="|" read -r name desc; do
    if [ "$name" = "$current_sink" ]; then
        options+="● $desc\n"
    else
        options+="  $desc\n"
    fi
done <<< "$menu"

chosen=$(printf "%b" "$options" | "${rofi_cmd[@]}" -format i -p "Audio Output") || exit 0

[[ $chosen =~ ^[0-9]+$ ]] || exit 0
mapfile -t sinks <<< "$menu"
sink=${sinks[$chosen]%%|*}

if [ -n "$sink" ]; then
    pactl set-default-sink "$sink"
    
    # move existing streams to the new device
    pactl list short sink-inputs | awk '{print $1}' | while read input; do
        pactl move-sink-input "$input" "$sink"
    done
fi