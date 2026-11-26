#!/usr/bin/env bash
# ==================================================
#  MangoWM - Wallust Color Generator Wrapper
# ==================================================

set -uo pipefail

wallpaper="${1:-}"
MANGO_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/mango"
EFFECTS_DIR="$MANGO_DIR/wallpaper_effects"
SCRIPTSDIR="$MANGO_DIR/scripts"
ROFI_DIR="$MANGO_DIR/rofi"

if [ -z "$wallpaper" ] && [ -f "$EFFECTS_DIR/.wallpaper_current" ]; then
    wallpaper="$EFFECTS_DIR/.wallpaper_current"
fi

if [ -z "$wallpaper" ] || [ ! -f "$wallpaper" ]; then
    exit 0
fi

# Load MangoWM Wallust arguments
if [ -f "$SCRIPTSDIR/WallustConfig.sh" ]; then
    # shellcheck source=/dev/null
    . "$SCRIPTSDIR/WallustConfig.sh"
fi

if command -v wallust >/dev/null 2>&1; then
    if [ "${#wallust_args[@]}" -gt 0 ]; then
        wallust "${wallust_args[@]}" run -s -q "$wallpaper" >/dev/null 2>&1 || true
    else
        wallust run -s -q "$wallpaper" >/dev/null 2>&1 || true
    fi
    # Keep theme colors synced
    if [[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/mango/mangobar/wallust/colors-waybar.css" ]]; then
        cp -f "${XDG_CONFIG_HOME:-$HOME/.config}/mango/mangobar/wallust/colors-waybar.css" "${XDG_CONFIG_HOME:-$HOME/.config}/mango/wallust/colors-waybar.css" 2>/dev/null || true
    fi
fi

# Synchronize Rofi links, reload Dunst, restart Mangobar for new colors, and reload MangoWM
if [[ -f "$EFFECTS_DIR/.wallpaper_current" ]]; then
    mkdir -p "$ROFI_DIR"
    ln -sf "$EFFECTS_DIR/.wallpaper_current" "$ROFI_DIR/.current_wallpaper" 2>/dev/null || true
    ln -sf "$EFFECTS_DIR/.wallpaper_current" "$ROFI_DIR/.current_wallpaper_focused" 2>/dev/null || true
fi

if command -v dunstctl >/dev/null 2>&1 && pgrep -x dunst >/dev/null 2>&1; then
    dunstctl reload >/dev/null 2>&1 || true
fi

# Cleanly restart Mangobar to parse newly generated Cairo CSS colors
pkill -x mangobar 2>/dev/null || true
mangobar -c "$MANGO_DIR/mangobar/config.jsonc" -s "$MANGO_DIR/mangobar/style.css" >/dev/null 2>&1 &

if [[ -z "${MANGO_INSTANCE_SIGNATURE:-}" || ! -S "${MANGO_INSTANCE_SIGNATURE:-}" ]]; then
    runtime_dir="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    for sock in "$runtime_dir"/mango-*.sock; do
        if [[ -S "$sock" ]]; then
            export MANGO_INSTANCE_SIGNATURE="$sock"
            break
        fi
    done
fi

if command -v mmsg >/dev/null 2>&1; then
    mmsg dispatch reload_config >/dev/null 2>&1 || true
fi

exit 0
