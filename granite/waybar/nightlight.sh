#!/usr/bin/env bash
if [[ "${1:-}" == "toggle" ]]; then
  if pgrep -x hyprsunset >/dev/null 2>&1; then
    pkill -x hyprsunset
  else
    setsid hyprsunset -t 4500 >/dev/null 2>&1 < /dev/null &
  fi
  pkill -RTMIN+9 waybar >/dev/null 2>&1 || true
  exit 0
fi

if pgrep -x hyprsunset >/dev/null 2>&1; then
  echo '{"text": "󰖔", "tooltip": "Night Light: ON", "class": "active"}'
else
  echo '{"text": "󰖙", "tooltip": "Night Light: OFF", "class": "inactive"}'
fi
