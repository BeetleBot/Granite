#!/bin/bash

dir="$HOME/.config/rofi"
[ ! -d "$dir" ] && dir="$(dirname "$(readlink -f "$0")")/.."
rofi_cmd="rofi -dmenu -i -p UI -theme $dir/menu.rasi"

hypr_cfg="$HOME/.config/hypr/hyprland.lua"

if sed -n '/blur = {/,/}/p' "$hypr_cfg" | grep -q 'enabled = true'; then
    blur_state="ON"
else
    blur_state="OFF"
fi

if pgrep -x waybar >/dev/null; then
    waybar_state="ON"
else
    waybar_state="OFF"
fi

if grep -q 'hl\.animation({.*enabled = true' "$hypr_cfg"; then
    anim_state="ON"
else
    anim_state="OFF"
fi

if sed -n '/general = {/,/col = {/p' "$hypr_cfg" | grep -q 'gaps_in = 15'; then
    gaps_state="Loose"
else
    gaps_state="Tight"
fi

if [ "$waybar_state" = "OFF" ] && sed -n '/general = {/,/col = {/p' "$hypr_cfg" | grep -q 'gaps_in = 0'; then
    focus_state="ON"
else
    focus_state="OFF"
fi

if grep -q 'screen_shader = ".*nightlight\.glsl"' "$hypr_cfg"; then
    shader_state="Night Light"
elif grep -q 'screen_shader = ".*grayscale\.glsl"' "$hypr_cfg"; then
    shader_state="Grayscale"
elif grep -q 'screen_shader = ".*crt\.glsl"' "$hypr_cfg"; then
    shader_state="Retro CRT"
elif grep -q 'screen_shader = ".*filmgrain\.glsl"' "$hypr_cfg"; then
    shader_state="Film Grain"
else
    shader_state="Normal"
fi

actions="Toggle Blur ($blur_state)
Toggle Waybar ($waybar_state)
Toggle Animations ($anim_state)
Toggle Gaps ($gaps_state)
Screen Shader ($shader_state)
Focus Mode ($focus_state)"

selection=$(printf "%s" "$actions" | $rofi_cmd)

case "$selection" in
    "Toggle Blur"*)
        if [ "$blur_state" = "ON" ]; then
            sed -i '/blur = {/,/}/ s/enabled = true/enabled = false/' "$hypr_cfg"
            sed -i 's/active_opacity = [0-9.]*/active_opacity = 1.0/' "$hypr_cfg"
            sed -i 's/inactive_opacity = [0-9.]*/inactive_opacity = 1.0/' "$hypr_cfg"
            notify-send "UI Menu" "Blur OFF"
        else
            sed -i '/blur = {/,/}/ s/enabled = false/enabled = true/' "$hypr_cfg"
            sed -i 's/active_opacity = [0-9.]*/active_opacity = 0.85/' "$hypr_cfg"
            sed -i 's/inactive_opacity = [0-9.]*/inactive_opacity = 0.75/' "$hypr_cfg"
            notify-send "UI Menu" "Blur ON"
        fi
        hyprctl reload
        ;;
    "Toggle Waybar"*)
        if [ "$waybar_state" = "ON" ]; then
            pkill -x waybar
            notify-send "UI Menu" "Waybar OFF"
        else
            nohup waybar >/dev/null 2>&1 &
            notify-send "UI Menu" "Waybar ON"
        fi
        ;;
    "Toggle Animations"*)
        if [ "$anim_state" = "ON" ]; then
            sed -i '/hl\.animation(/ s/enabled = true/enabled = false/' "$hypr_cfg"
            notify-send "UI Menu" "Animations OFF"
        else
            sed -i '/hl\.animation(/ s/enabled = false/enabled = true/' "$hypr_cfg"
            notify-send "UI Menu" "Animations ON"
        fi
        hyprctl reload
        ;;
    "Toggle Gaps"*)
        if [ "$gaps_state" = "Loose" ]; then
            sed -i '/general = {/,/col = {/ s/gaps_in = [0-9]*/gaps_in = 4/' "$hypr_cfg"
            sed -i '/general = {/,/col = {/ s/gaps_out = [0-9]*/gaps_out = 6/' "$hypr_cfg"
            notify-send "UI Menu" "Gaps: Tight"
        else
            sed -i '/general = {/,/col = {/ s/gaps_in = [0-9]*/gaps_in = 15/' "$hypr_cfg"
            sed -i '/general = {/,/col = {/ s/gaps_out = [0-9]*/gaps_out = 20/' "$hypr_cfg"
            notify-send "UI Menu" "Gaps: Loose"
        fi
        hyprctl reload
        ;;
    "Screen Shader"*)
        shader_choice=$(printf "Normal\nNight Light\nGrayscale\nRetro CRT\nFilm Grain" | $rofi_cmd)
        case "$shader_choice" in
            "Normal")
                sed -i 's|screen_shader = ".*"|screen_shader = ""|' "$hypr_cfg"
                notify-send "UI Menu" "Shader: Normal"
                ;;
            "Night Light")
                sed -i 's|screen_shader = ".*"|screen_shader = "~/.config/hypr/shaders/nightlight.glsl"|' "$hypr_cfg"
                notify-send "UI Menu" "Shader: Night Light"
                ;;
            "Grayscale")
                sed -i 's|screen_shader = ".*"|screen_shader = "~/.config/hypr/shaders/grayscale.glsl"|' "$hypr_cfg"
                notify-send "UI Menu" "Shader: Grayscale"
                ;;
            "Retro CRT")
                sed -i 's|screen_shader = ".*"|screen_shader = "~/.config/hypr/shaders/crt.glsl"|' "$hypr_cfg"
                notify-send "UI Menu" "Shader: Retro CRT"
                ;;
            "Film Grain")
                sed -i 's|screen_shader = ".*"|screen_shader = "~/.config/hypr/shaders/filmgrain.glsl"|' "$hypr_cfg"
                notify-send "UI Menu" "Shader: Film Grain"
                ;;
        esac
        hyprctl reload
        ;;
    "Focus Mode"*)
        if [ "$focus_state" = "OFF" ]; then
            pkill -x waybar
            sed -i '/general = {/,/col = {/ s/gaps_in = [0-9]*/gaps_in = 0/' "$hypr_cfg"
            sed -i '/general = {/,/col = {/ s/gaps_out = [0-9]*/gaps_out = 0/' "$hypr_cfg"
            sed -i '/blur = {/,/}/ s/enabled = true/enabled = false/' "$hypr_cfg"
            sed -i 's/active_opacity = [0-9.]*/active_opacity = 1.0/' "$hypr_cfg"
            sed -i 's/inactive_opacity = [0-9.]*/inactive_opacity = 1.0/' "$hypr_cfg"
            notify-send "UI Menu" "Focus Mode ON"
        else
            nohup waybar >/dev/null 2>&1 &
            sed -i '/general = {/,/col = {/ s/gaps_in = [0-9]*/gaps_in = 15/' "$hypr_cfg"
            sed -i '/general = {/,/col = {/ s/gaps_out = [0-9]*/gaps_out = 20/' "$hypr_cfg"
            sed -i '/blur = {/,/}/ s/enabled = false/enabled = true/' "$hypr_cfg"
            sed -i 's/active_opacity = [0-9.]*/active_opacity = 0.85/' "$hypr_cfg"
            sed -i 's/inactive_opacity = [0-9.]*/inactive_opacity = 0.75/' "$hypr_cfg"
            notify-send "UI Menu" "Focus Mode OFF"
        fi
        hyprctl reload
        ;;
esac
