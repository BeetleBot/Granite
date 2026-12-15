#!/usr/bin/env bash
frames=('▂▅▇▃' '▄▇▄▂' '▇▃▂▅' '▃▂▅▇')
while true; do
    if [[ $(playerctl status 2>/dev/null) == Playing ]]; then
        for frame in "${frames[@]}"; do
            printf '%s\n' "$frame"
            sleep 0.25
        done
    else
        printf '\n'
        sleep 2
    fi
done
