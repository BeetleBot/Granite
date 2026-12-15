#!/usr/bin/env bash
set -euo pipefail
config=${XDG_CONFIG_HOME:-$HOME/.config}
cpu_sample() {
    awk '/^cpu / {print $2+$3+$4+$5+$6+$7+$8+$9, $5+$6; exit}' /proc/stat
}
read -r total idle < <(cpu_sample)
sleep 0.3
read -r next_total next_idle < <(cpu_sample)
{
    if (( next_total > total )); then
        printf 'CPU          %d%%\n' "$((100 - 100*(next_idle-idle)/(next_total-total)))"
    fi
    free -h | awk 'NR==2 { print "Memory       " $3 " / " $2 }'
    df -h --output=used,size "$HOME" | awk 'NR==2 { print "Storage      " $1 " / " $2 }'
    for battery in /sys/class/power_supply/BAT*/capacity; do
        [[ -r $battery ]] && printf 'Battery      %s%%\n' "$(<"$battery")"
    done
    for zone in /sys/class/thermal/thermal_zone*; do
        if [[ -r $zone/temp && -r $zone/type ]]; then
            printf '%-12s %s°C\n' "$(<"$zone/type")" "$(($(<"$zone/temp") / 1000))"
        fi
    done
} | rofi -dmenu -no-custom -p System -theme "$config/rofi/menu.rasi" -theme-str 'element-text { font: "JetBrainsMono Nerd Font 10"; }' >/dev/null
