#!/usr/bin/env bash
if [[ "${1:-}" == "toggle" ]]; then
  if pgrep -x wf-recorder >/dev/null 2>&1; then
    pkill -INT -x wf-recorder
    notify-send "Screen Recorder" "Saved recording to ~/Videos"
  else
    mkdir -p "$HOME/Videos"
    setsid wf-recorder -f "$HOME/Videos/rec_$(date +%Y%m%d_%H%M%S).mp4" >/dev/null 2>&1 < /dev/null &
    notify-send "Screen Recorder" "Recording started"
  fi
  pkill -RTMIN+12 waybar >/dev/null 2>&1 || true
  exit 0
fi

if pgrep -x wf-recorder >/dev/null 2>&1; then
  echo '{"text": "󰑊", "tooltip": "Recording (click to stop)", "class": "recording"}'
else
  echo '{"text": "󰕧", "tooltip": "Screen Record", "class": "inactive"}'
fi
