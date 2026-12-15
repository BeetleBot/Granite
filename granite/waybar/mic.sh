#!/usr/bin/env bash
if ! command -v wpctl >/dev/null; then
  echo '{"text": "󰍭", "tooltip": "Mic status unavailable (wpctl missing)", "class": "inactive"}'
  exit 0
fi
if [[ "${1:-}" == "toggle" ]]; then
  wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle >/dev/null 2>&1 || true
  pkill -RTMIN+11 waybar >/dev/null 2>&1 || true
  exit 0
fi

if ! volume=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null); then
  echo '{"text": "󰍭", "tooltip": "No microphone available", "class": "inactive"}'
elif [[ $volume == *MUTED* ]]; then
  echo '{"text": "󰍭", "tooltip": "Mic: Muted", "class": "muted"}'
else
  echo '{"text": "󰍬", "tooltip": "Mic: Live", "class": "inactive"}'
fi
