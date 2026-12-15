#!/usr/bin/env bash
if ! command -v rofimoji >/dev/null; then
    notify-send "Emoji Picker" "Install rofimoji to use the emoji picker."
    exit 1
fi
exec rofimoji --action type --skin-tone ask --max-recent 0 --prompt Emoji
