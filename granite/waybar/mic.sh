#!/usr/bin/env bash
if [[ "${1:-}" == "toggle" ]]; then
  wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle >/dev/null 2>&1 || true
  pkill -RTMIN+11 waybar >/dev/null 2>&1 || true
  exit 0
fi

if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -q MUTED; then
  echo '{"text": "󰍭", "tooltip": "Mic: Muted", "class": "muted"}'
else
  echo '{"text": "󰍬", "tooltip": "Mic: Live", "class": "inactive"}'
fi
