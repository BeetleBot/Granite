#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
scripts=(./*.sh granite/*.sh granite/waybar/*.sh rofi/scripts/*.sh tests/*.sh)
for script in "${scripts[@]}"; do bash -n "$script"; done
shellcheck --severity=error "${scripts[@]}"
if command -v rofi >/dev/null; then
    for theme in rofi/*.rasi; do rofi -rasi-validate "$PWD/$theme"; done
fi
luac -p hypr/hyprland.lua
for config in waybar/config.jsonc fastfetch/config.jsonc swaync/config.json; do
    python3 -m json.tool "$config" >/dev/null
done
bash tests/install.sh
test_config=$(mktemp -d)
trap 'rm -rf -- "$test_config"' EXIT
XDG_CONFIG_HOME="$test_config" lua tests/hypr.lua
mkdir -- "$test_config/granite-local"
printf 'focus=on\n' > "$test_config/granite-local/ui.conf"
XDG_CONFIG_HOME="$test_config" lua tests/hypr.lua focus
printf 'blur=on\n' > "$test_config/granite-local/ui.conf"
XDG_CONFIG_HOME="$test_config" lua tests/hypr.lua blur
