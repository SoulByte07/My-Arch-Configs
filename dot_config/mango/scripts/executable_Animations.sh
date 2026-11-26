#!/usr/bin/env bash
# ==================================================
#  MangoWM - Animations Theme Selector
# ==================================================

set -uo pipefail

MANGO_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/mango"
ANIMATIONS_DIR="$MANGO_DIR/config/animations"
TARGET_FILE="$MANGO_DIR/config/animation.conf"
ROFI_THEME="$MANGO_DIR/rofi/config-Animations.rasi"
msg="Select Animation Preset for MangoWM"

if pidof rofi >/dev/null 2>&1; then
    pkill -x rofi 2>/dev/null || true
fi

if [[ ! -d "$ANIMATIONS_DIR" ]]; then
    notify-send -u critical "Animations" "Directory not found: $ANIMATIONS_DIR"
    exit 1
fi

mapfile -t presets < <(find -L "$ANIMATIONS_DIR" -maxdepth 1 -type f -name "*.conf" -printf "%f\n" | sed 's/\.conf$//' | sort -V)

if [[ "${#presets[@]}" -eq 0 ]]; then
    notify-send -u low "Animations" "No animation presets found in $ANIMATIONS_DIR"
    exit 0
fi

# Sync focused wallpaper link for Rofi if available
if [[ -x "$MANGO_DIR/scripts/RofiFocusedWallpaperLink.sh" ]]; then
    bash "$MANGO_DIR/scripts/RofiFocusedWallpaperLink.sh" >/dev/null 2>&1 || true
fi

# Launch Rofi menu
if [[ -f "$ROFI_THEME" ]]; then
    chosen=$(printf '%s\n' "${presets[@]}" | rofi -i -dmenu -config "$ROFI_THEME" -mesg "$msg")
else
    chosen=$(printf '%s\n' "${presets[@]}" | rofi -i -dmenu -p "Animations" -mesg "$msg")
fi

if [[ -z "$chosen" ]]; then
    exit 0
fi

chosen_path="$ANIMATIONS_DIR/$chosen.conf"
if [[ ! -f "$chosen_path" ]]; then
    notify-send -u critical "Animations" "Preset file not found: $chosen.conf"
    exit 1
fi

# Apply the preset
cp -f "$chosen_path" "$TARGET_FILE"
notify-send -u low "MangoWM Animations" "Applied preset: $chosen"

# Ensure MANGO_INSTANCE_SIGNATURE is set for IPC & reload compositor config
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
