#!/usr/bin/env bash
if [[ "${1:-}" == "toggle" ]]; then
  "$(dirname -- "${BASH_SOURCE[0]}")/../toggle_power.sh" >/dev/null 2>&1 || true
  pkill -RTMIN+8 waybar >/dev/null 2>&1 || true
  exit 0
fi

prof="$(powerprofilesctl get 2>/dev/null || echo balanced)"
case "$prof" in
  performance) echo '{"text": "󱐋", "tooltip": "Power: Performance", "class": "active"}' ;;
  power-saver) echo '{"text": "󰌪", "tooltip": "Power: Power Saver", "class": "saver"}' ;;
  *)           echo '{"text": "󰾅", "tooltip": "Power: Balanced", "class": "inactive"}' ;;
esac
