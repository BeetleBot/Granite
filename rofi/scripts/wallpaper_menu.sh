#!/usr/bin/env bash

# wallpaper gallery for rofi
# uses awww-daemon to set wallpapers with transitions

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/granite"
mkdir -p -- "$state_dir" || exit 1
CONFIG_FILE="$state_dir/wallpaper_dir"
legacy_file="${XDG_CONFIG_HOME:-$HOME/.config}/rofi/wallpaper_dir"
if [[ ! -f $CONFIG_FILE && -f $legacy_file ]]; then
    cp -- "$legacy_file" "$CONFIG_FILE" || exit 1
fi
NOTIFY_TITLE="Wallpaper"

if ! pgrep -x "awww-daemon" > /dev/null; then
    awww-daemon &
fi

# wide gallery view for wallpapers
THEME_GALLERY="
    configuration { show-icons: true; } 
    window { width: 90%; anchor: center; location: center; padding: 20px; } 
    mainbox { background-color: transparent; children: [ inputbar, listview ]; }
    entry { placeholder: \"Wallpapers...\"; }
    listview { 
        margin: 10px 0px 0px 0px;
        columns: 6; lines: 1; 
        flow: horizontal;
        fixed-height: true; fixed-columns: true; 
        cycle: false; layout: vertical;
        spacing: 20px;
        background-color: transparent;
    } 
    element { orientation: vertical; padding: 20px; spacing: 15px; border-radius: 12px; } 
    element-icon { enabled: true; size: 200px; horizontal-align: 0.5; background-color: transparent; } 
    element-text { horizontal-align: 0.5; vertical-align: 0.5; expand: true; background-color: transparent; } 
    element selected { background-color: @accent-soft; text-color: @accent; } 
    textbox { text-color: @accent; } 
"

pick_dir() {
    local script_dir=$(dirname "$(readlink -f "$0")")
    local result
    result=$("$script_dir/dir_picker.sh" "$HOME")
    if [ $? -eq 0 ]; then
        echo "$result"
    else
        exit 1
    fi
}

# check for directory config
if [ ! -f "$CONFIG_FILE" ]; then
    INIT_DIR=$(pick_dir)
    if [ -n "$INIT_DIR" ]; then echo "$INIT_DIR" > "$CONFIG_FILE"; else exit; fi
fi

WALL_DIR=$(cat "$CONFIG_FILE")

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/rofi"
[ ! -d "$config_dir" ] && config_dir="$(dirname "$(readlink -f "$0")")/.."

# build the list and show rofi
CHOSEN=$( (
    echo -en "Change the Directory\0icon\x1ffolder\n"
    find "$WALL_DIR" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.gif" -o -iname "*.webp" -o -iname "*.bmp" \) -printf "%f|%p\n" | sort | awk -F'|' '{printf "%s\0icon\x1f%s\n", $1, $2}'
) | rofi -dmenu -i -p "Wallpapers" -theme "$config_dir/menu.rasi" -theme-str "$THEME_GALLERY")

if [ -z "$CHOSEN" ]; then
    exit
elif [ "$CHOSEN" == "Change the Directory" ]; then
    NEW_DIR=$(pick_dir)
    if [ -n "$NEW_DIR" ]; then
        echo "$NEW_DIR" > "$CONFIG_FILE"
        exec "$0"
    fi
else
    FULL_PATH="$WALL_DIR/$CHOSEN"
    notify-send "$NOTIFY_TITLE" "Setting wallpaper..."
    awww img "$FULL_PATH" --transition-type grow --transition-step 90 --transition-fps 60
    mkdir -p -- "$HOME/.cache/granite"
    ln -sfnT -- "$FULL_PATH" "$HOME/.cache/granite/current-wallpaper"
    if command -v matugen >/dev/null 2>&1; then
        scheme=$(sed -n 's/^matugen_scheme=//p' "${XDG_CONFIG_HOME:-$HOME/.config}/granite-local/ui.conf" 2>/dev/null | tail -n 1)
        matugen image "$FULL_PATH" -m dark -t "${scheme:-scheme-fidelity}" --fallback-color "#6e7482" --source-color-index 0 >/dev/null 2>&1 || true
    fi
fi
