#!/usr/bin/env bash
set -euo pipefail
region=$(slurp) || exit 0
pictures=$(xdg-user-dir PICTURES 2>/dev/null || printf '%s/Pictures' "$HOME")
mkdir -p -- "$pictures/Screenshots"
file=$(mktemp "$pictures/Screenshots/Granite-XXXXXXXX.png")
if ! grim -g "$region" "$file"; then
    rm -f -- "$file"
    exit 1
fi
if command -v satty >/dev/null; then
    exec satty --filename "$file" --output-filename "$file"
elif command -v gimp >/dev/null; then
    exec gimp "$file"
fi
notify-send 'Screenshot saved' "$file"
