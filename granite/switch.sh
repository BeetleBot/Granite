#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GRANITE_ROOT="$(dirname "$SCRIPT_DIR")"
STATE_FILE="$SCRIPT_DIR/state"

source "$SCRIPT_DIR/palettes.sh"

CURRENT_MODE="dark"
CURRENT_ACCENT="quartz"
if [[ -f "$STATE_FILE" ]]; then
  source "$STATE_FILE"
fi

MODE="${1:-$CURRENT_MODE}"
ACCENT="${2:-$CURRENT_ACCENT}"

if [[ "$MODE" == "toggle" ]]; then
  if [[ "$CURRENT_MODE" == "dark" ]]; then
    MODE="light"
  else
    MODE="dark"
  fi
fi

load_granite_palette "$MODE" "$ACCENT"

cat > "$STATE_FILE" <<EOF
CURRENT_MODE="$MODE"
CURRENT_ACCENT="$ACCENT"
EOF

strip_hash() {
  echo "${1#\#}"
}

# Hyprland theme
mkdir -p "$GRANITE_ROOT/hypr/themes"
cat > "$GRANITE_ROOT/hypr/themes/colors.lua" <<EOF
return {
    active_border = "rgb($(strip_hash "$ACCENT"))",
    inactive_border = "rgb($(strip_hash "$BORDER"))",
    group_active = "rgb($(strip_hash "$ACCENT"))",
    group_inactive = "rgb($(strip_hash "$BORDER"))",
}
EOF

# Waybar colors
cat > "$GRANITE_ROOT/waybar/colors.css" <<EOF
@define-color bg0 $BG0;
@define-color bg1 $BG1;
@define-color bg2 $BG2;
@define-color bg_alpha $BG_ALPHA;
@define-color bg_glass $BG_GLASS;
@define-color border $BORDER;
@define-color fg0 $FG0;
@define-color fg1 $FG1;
@define-color fg2 $FG2;
@define-color accent $ACCENT;
@define-color accent_alt $ACCENT_ALT;
@define-color accent_fg $ACCENT_FG;
@define-color accent_soft $ACCENT_SOFT;
EOF

# Rofi colors
cat > "$GRANITE_ROOT/rofi/colors.rasi" <<EOF
* {
    bg0:         $BG0;
    bg1:         $BG1;
    bg2:         $BG2;
    bg-glass:    $BG_ALPHA;
    border:      $BORDER;
    fg0:         $FG0;
    fg1:         $FG1;
    fg2:         $FG2;
    accent:      $ACCENT;
    accent-alt:  $ACCENT_ALT;
    accent-fg:   $ACCENT_FG;
    accent-soft: $ACCENT_SOFT;
}
EOF

if [[ "$MODE" == "light" ]]; then
  C_RED="#c93b48";    C_BRED="#b02835"
  C_GREEN="#2e7d4f";  C_BGREEN="#22633d"
  C_YELLOW="#9c6b00"; C_BYELLOW="#7d5500"
  C_BLUE="#2b5ec7";   C_BBLUE="#1f49a3"
  C_CYAN="#1d7a82";   C_BCYAN="#145f66"
else
  C_RED="#e06c75";    C_BRED="#e88388"
  C_GREEN="#7ec699";  C_BGREEN="#95d3ac"
  C_YELLOW="#e5c07b"; C_BYELLOW="#ebd096"
  C_BLUE="#7aa2f7";   C_BBLUE="#93b4f9"
  C_CYAN="#6ec3c9";   C_BCYAN="#88d0d5"
fi

# Kitty theme
cat > "$GRANITE_ROOT/kitty/theme.conf" <<EOF
foreground            $FG0
background            $BG0
selection_foreground  $ACCENT_FG
selection_background  $ACCENT
cursor                $ACCENT
cursor_text_color     $ACCENT_FG
url_color             $ACCENT_ALT
active_tab_foreground $ACCENT_FG
active_tab_background $ACCENT
inactive_tab_foreground $FG1
inactive_tab_background $BG1
tab_bar_background    $BG0
active_border_color   $ACCENT
inactive_border_color $BORDER

color0  $BG1
color8  $FG2
color1  $C_RED
color9  $C_BRED
color2  $C_GREEN
color10 $C_BGREEN
color3  $C_YELLOW
color11 $C_BYELLOW
color4  $C_BLUE
color12 $C_BBLUE
color5  $ACCENT
color13 $ACCENT_ALT
color6  $C_CYAN
color14 $C_BCYAN
color7  $FG1
color15 $FG0
EOF

# SwayNC colors
cat > "$GRANITE_ROOT/swaync/colors.css" <<EOF
@define-color bg0 $BG0;
@define-color bg1 $BG1;
@define-color bg2 $BG2;
@define-color bg_glass $BG_ALPHA;
@define-color border $BORDER;
@define-color fg0 $FG0;
@define-color fg1 $FG1;
@define-color fg2 $FG2;
@define-color accent $ACCENT;
@define-color accent_alt $ACCENT_ALT;
@define-color accent_fg $ACCENT_FG;
@define-color accent_soft $ACCENT_SOFT;
EOF

# GTK CSS
cat > "$GRANITE_ROOT/gtk/gtk.css" <<EOF
@define-color accent_color $ACCENT;
@define-color accent_bg_color $ACCENT;
@define-color accent_fg_color $ACCENT_FG;
@define-color window_bg_color $BG0;
@define-color window_fg_color $FG0;
@define-color view_bg_color $BG1;
@define-color view_fg_color $FG0;
@define-color headerbar_bg_color $BG1;
@define-color headerbar_fg_color $FG0;
@define-color card_bg_color $BG1;
@define-color card_fg_color $FG0;
@define-color popover_bg_color $BG1;
@define-color popover_fg_color $FG0;
@define-color borders $BORDER;
EOF

# GTK settings.ini
DARK_PREF=1
[[ "$MODE" == "light" ]] && DARK_PREF=0
cat > "$GRANITE_ROOT/gtk/settings.ini" <<EOF
[Settings]
gtk-theme-name=$GTK_THEME
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=Inter 11
gtk-application-prefer-dark-theme=$DARK_PREF
EOF

# Cava config
cat > "$GRANITE_ROOT/cava/config" <<EOF
[general]
framerate = 60
bars = 32
sensitivity = 100

[output]
method = ncurses

[color]
gradient = 1
gradient_count = 3
gradient_color_1 = '$ACCENT_ALT'
gradient_color_2 = '$ACCENT'
gradient_color_3 = '$FG0'

[smoothing]
monstercat = 1
waves = 0
EOF

# Reload live services if running
command -v hyprctl >/dev/null 2>&1 && {
  hyprctl reload >/dev/null 2>&1 || true
  hyprctl keyword general:col.active_border "rgb($(strip_hash "$ACCENT"))" >/dev/null 2>&1 || true
}
if pgrep -x waybar >/dev/null 2>&1; then
  pkill -x waybar || true
  while pgrep -x waybar >/dev/null 2>&1; do sleep 0.05; done
fi
setsid waybar >/dev/null 2>&1 < /dev/null &
command -v swaync-client >/dev/null 2>&1 && swaync-client -rs >/dev/null 2>&1 || true
command -v gsettings >/dev/null 2>&1 && {
  gsettings set org.gnome.desktop.interface color-scheme "$COLOR_SCHEME" >/dev/null 2>&1 || true
  gsettings set org.gnome.desktop.interface gtk-theme "$GTK_THEME" >/dev/null 2>&1 || true
}

if command -v fish >/dev/null 2>&1; then
  mkdir -p "$HOME/.config/fish/conf.d"
  if [[ "$MODE" == "light" ]]; then
    cat > "$HOME/.config/fish/conf.d/99-granite.fish" <<'FISHEOF'
set -g fish_color_normal 1a1c20
set -g fish_color_command 2b5ec7
set -g fish_color_param 1a1c20
set -g fish_color_option 2e7d4f
set -g fish_color_quote 9c6b00
set -g fish_color_error c93b48
set -g fish_color_autosuggestion 848b99
FISHEOF
  else
    cat > "$HOME/.config/fish/conf.d/99-granite.fish" <<'FISHEOF'
set -g fish_color_normal eceef2
set -g fish_color_command 7aa2f7
set -g fish_color_param eceef2
set -g fish_color_option 7ec699
set -g fish_color_quote e5c07b
set -g fish_color_error e06c75
set -g fish_color_autosuggestion 6e7482
FISHEOF
  fi
fi

pgrep -x kitty >/dev/null 2>&1 && pkill -USR1 -x kitty || true
