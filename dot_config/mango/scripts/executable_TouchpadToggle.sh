#!/usr/bin/env bash
# ==================================================
# Touchpad Toggle for MangoWM (Wayland)
# Toggles touchpad inhibit state via /sys/class/.../inhibited
# Requires write permission on /sys/.../inhibited (setup via udev rule)
# ==================================================

# Hardcoded touchpad device path - update if your device name changes
TOUCHPAD_PATH="/sys/bus/i2c/devices/i2c-SYNA2BA6:00/0018:06CB:CE2D.0001/input/input10/inhibited"

# Check if device path exists
if [[ ! -f "$TOUCHPAD_PATH" ]]; then
    echo "Error: Touchpad device not found at $TOUCHPAD_PATH" >&2
    exit 1
fi

# Read current inhibit state
current_state=$(cat "$TOUCHPAD_PATH")

# Toggle state: 0=enabled, 1=disabled
if [[ "$current_state" == "0" ]]; then
    # Enable touchpad (write 1 = disable, so write 0 = enable)
    # Actually: writing 1 inhibits/disables, writing 0 enables
    # But the attribute is called "inhibited" - 1 means inhibited (disabled), 0 means enabled
    # Let's invert: if current is 0 (enabled), write 1 to disable; if 1 (disabled), write 0 to enable
    echo "1" > "$TOUCHPAD_PATH"
    new_state="󰅜 Disabled"
    icon="/home/soul/.config/swaync/icons/touchpad-off.png"
    # label="Touchpad Disabled"
else
    # Disable touchpad (write 0 to enable)
    echo "0" > "$TOUCHPAD_PATH"
    new_state=" Enabled"
    icon="/home/soul/.config/swaync/icons/touchpad-on.png"
    # label="Touchpad Enabled"
fi

# Send notification
notify-send -e \
    -a "󰟸 Touchpad Toggle" \
    -h string:x-canonical-private-synchronous:touchpad_toggle \
    -u low \
    -i "$icon" \
    "$new_state"
