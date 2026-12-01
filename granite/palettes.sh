#!/usr/bin/env bash

load_granite_palette() {
  local mode="${1:-dark}"
  local accent="${2:-quartz}"

  if [[ "$mode" == "light" ]]; then
    BG0="#eff0f2"
    BG1="#f7f8fa"
    BG2="#e4e6eb"
    BG_ALPHA="rgba(247, 248, 250, 0.82)"
    BG_GLASS="rgba(239, 240, 242, 0.76)"
    BORDER="#cfd3dc"
    FG0="#1a1c20"
    FG1="#4e5460"
    FG2="#848b99"
    GTK_THEME="Breeze"
    COLOR_SCHEME="prefer-light"
  else
    BG0="#141518"
    BG1="#1c1e22"
    BG2="#25282e"
    BG_ALPHA="rgba(28, 30, 34, 0.82)"
    BG_GLASS="rgba(20, 21, 24, 0.76)"
    BORDER="#343840"
    FG0="#eceef2"
    FG1="#a6abb8"
    FG2="#6e7482"
    GTK_THEME="Breeze-Dark"
    COLOR_SCHEME="prefer-dark"
  fi

  case "$accent" in
    quartz)
      if [[ "$mode" == "light" ]]; then
        ACCENT="#7c4dff"
        ACCENT_ALT="#6534e0"
        ACCENT_FG="#ffffff"
        ACCENT_SOFT="rgba(124, 77, 255, 0.14)"
      else
        ACCENT="#b894f6"
        ACCENT_ALT="#9d74e8"
        ACCENT_FG="#141518"
        ACCENT_SOFT="rgba(184, 148, 246, 0.16)"
      fi
      ;;
    amber)
      if [[ "$mode" == "light" ]]; then
        ACCENT="#c77800"
        ACCENT_ALT="#a66300"
        ACCENT_FG="#ffffff"
        ACCENT_SOFT="rgba(199, 120, 0, 0.14)"
      else
        ACCENT="#f2c057"
        ACCENT_ALT="#d9a53b"
        ACCENT_FG="#141518"
        ACCENT_SOFT="rgba(242, 192, 87, 0.16)"
      fi
      ;;
    cobalt)
      if [[ "$mode" == "light" ]]; then
        ACCENT="#2b5ec7"
        ACCENT_ALT="#1f49a3"
        ACCENT_FG="#ffffff"
        ACCENT_SOFT="rgba(43, 94, 199, 0.14)"
      else
        ACCENT="#7aa2f7"
        ACCENT_ALT="#5d87e6"
        ACCENT_FG="#141518"
        ACCENT_SOFT="rgba(122, 162, 247, 0.16)"
      fi
      ;;
    jade)
      if [[ "$mode" == "light" ]]; then
        ACCENT="#2e7d4f"
        ACCENT_ALT="#22633d"
        ACCENT_FG="#ffffff"
        ACCENT_SOFT="rgba(46, 125, 79, 0.14)"
      else
        ACCENT="#7ec699"
        ACCENT_ALT="#62b080"
        ACCENT_FG="#141518"
        ACCENT_SOFT="rgba(126, 198, 153, 0.16)"
      fi
      ;;
    terracotta)
      if [[ "$mode" == "light" ]]; then
        ACCENT="#c94a38"
        ACCENT_ALT="#a83828"
        ACCENT_FG="#ffffff"
        ACCENT_SOFT="rgba(201, 74, 56, 0.14)"
      else
        ACCENT="#e88373"
        ACCENT_ALT="#d46857"
        ACCENT_FG="#141518"
        ACCENT_SOFT="rgba(232, 131, 115, 0.16)"
      fi
      ;;
    slate)
      if [[ "$mode" == "light" ]]; then
        ACCENT="#1d7a82"
        ACCENT_ALT="#145f66"
        ACCENT_FG="#ffffff"
        ACCENT_SOFT="rgba(29, 122, 130, 0.14)"
      else
        ACCENT="#6ec3c9"
        ACCENT_ALT="#52aab0"
        ACCENT_FG="#141518"
        ACCENT_SOFT="rgba(110, 195, 201, 0.16)"
      fi
      ;;
    *)
      if [[ "$mode" == "light" ]]; then
        ACCENT="#7c4dff"
        ACCENT_ALT="#6534e0"
        ACCENT_FG="#ffffff"
        ACCENT_SOFT="rgba(124, 77, 255, 0.14)"
      else
        ACCENT="#b894f6"
        ACCENT_ALT="#9d74e8"
        ACCENT_FG="#141518"
        ACCENT_SOFT="rgba(184, 148, 246, 0.16)"
      fi
      ;;
  esac
}
