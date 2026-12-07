#!/usr/bin/env bash
if [[ "${1:-}" == "toggle" ]]; then
  swaync-client -d -sw >/dev/null 2>&1 || true
  pkill -RTMIN+10 waybar >/dev/null 2>&1 || true
  exit 0
fi

if [[ "$(swaync-client -D 2>/dev/null)" == "true" ]]; then
  echo '{"text": "󰂛", "tooltip": "Do Not Disturb: ON", "class": "active"}'
else
  echo '{"text": "󰂚", "tooltip": "Do Not Disturb: OFF", "class": "inactive"}'
fi
