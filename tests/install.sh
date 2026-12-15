#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export XDG_CONFIG_HOME="$sandbox/config with spaces"
mkdir -p -- "$XDG_CONFIG_HOME/hypr"
printf '%s\n' original > "$XDG_CONFIG_HOME/hypr/original"
ln -s -- "$sandbox/missing" "$XDG_CONFIG_HOME/rofi"

for mode in copy symlink; do
    bash "$repo/install.sh" --configs-only "--$mode"
    test -f "$XDG_CONFIG_HOME/hypr/hyprland.lua"
    if [[ $mode == symlink ]]; then
        test -L "$XDG_CONFIG_HOME/hypr"
    else
        test ! -L "$XDG_CONFIG_HOME/hypr"
    fi
    bash "$repo/uninstall.sh"
    test "$(<"$XDG_CONFIG_HOME/hypr/original")" = original
    test "$(readlink -- "$XDG_CONFIG_HOME/rofi")" = "$sandbox/missing"
    test ! -e "$XDG_CONFIG_HOME/waybar"
done

# Fail after Hyprland is deployed and Waybar's original directory is backed up.
mkdir -- "$sandbox/bin" "$XDG_CONFIG_HOME/waybar"
touch -- "$XDG_CONFIG_HOME/waybar/original"
cat > "$sandbox/bin/mv" <<'MOCK'
#!/usr/bin/env bash
for argument in "$@"; do
    [[ $argument != */.granite-install/stage/waybar ]] || exit 1
done
exec /usr/bin/mv "$@"
MOCK
chmod +x -- "$sandbox/bin/mv"
if PATH="$sandbox/bin:$PATH" bash "$repo/install.sh" --configs-only --copy; then
    printf '%s\n' 'Expected injected deployment failure.' >&2
    exit 1
fi
test -f "$XDG_CONFIG_HOME/waybar/original"
test -f "$XDG_CONFIG_HOME/hypr/original"
test ! -e "$XDG_CONFIG_HOME/.granite-install"
