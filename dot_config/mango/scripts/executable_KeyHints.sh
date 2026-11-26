#!/usr/bin/env bash
# ==================================================
#  MangoWM - Quick Keybinding Cheat Sheet
# ==================================================

# Check if rofi or yad is running and kill them if they are
pkill -x rofi 2>/dev/null || true
pkill -x yad 2>/dev/null || true

# If yad is not installed, fallback to KeyBinds.sh
if ! command -v yad >/dev/null 2>&1; then
    exec "${XDG_CONFIG_HOME:-$HOME/.config}/mango/scripts/KeyBinds.sh"
fi

GDK_BACKEND=wayland yad \
  --center \
  --title="MangoWM Quick Cheat Sheet" \
  --no-buttons \
  --list \
  --column=Key: \
  --column=Action: \
  --column=Description: \
  --timeout-indicator=bottom \
  "ESC" "Close this cheat sheet" "Dismiss popup" \
  "󰣇 Super + Space" "Toggle Tiling / Scroller" "Switch layout between Tile and Scroller" \
  "󰣇 Super + Enter" "Terminal" "Launch foot terminal" \
  "󰣇 Super + d" "App Launcher" "Fast fuzzel application menu" \
  "󰣇 Super + Shift + d" "Rofi Launcher" "Rofi application launcher" \
  "󰣇 Super + e" "File Manager" "Open file manager (pcmanfm)" \
  "󰣇 Super + \` (grave)" "Overview" "Toggle window overview grid" \
  "󰣇 Super + q" "Close Window" "Close currently focused window" \
  "󰣇 Super + Shift + q" "Kill Window" "Force kill active client" \
  "󰣇 Super + f" "Maximize" "Toggle maximize active window" \
  "󰣇 Super + Shift + f" "Fullscreen" "Toggle true fullscreen" \
  "󰣇 Super + w" "Wallpaper Selector" "Interactive wallpaper browser (swaybg)" \
  "󰣇 Super + v" "Clipboard Manager" "Search cliphist history via Rofi" \
  "󰣇 Super + Ctrl + b" "Toggle MangoBar" "Hide or show status bar" \
  "󰣇 Super + Alt + b" "MangoBar Themes" "Switch between 50 bar styles" \
  "󰣇 Super + Shift + a" "Animation Switcher" "Choose MangoWM animation curve" \
  "󰣇 Super + Shift + g" "Game Mode" "Toggle compositor effects on/off" \
  "󰣇 Super + Shift + k" "Search Keybinds" "Full interactive keybind search" \
  "󰣇 Super + Shift + r" "Full Reload" "Reload MangoWM compositor and bar" \
  "󰣇 Super + Ctrl + p" "Power Menu" "Open wlogout lock/suspend/shutdown" \
  "󰣇 Super + 1..9" "Workspaces" "Switch to tag 1 through 9" \
  "󰣇 Super + Shift + 1..9" "Move Window" "Move active window to tag 1..9"
