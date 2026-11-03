#!/usr/bin/env bash
# ==================================================
#  KoolDots (2026)
#  Project URL: https://github.com/LinuxBeginnings
#  License: GNU GPLv3
#  SPDX-License-Identifier: GPL-3.0-or-later
# ==================================================
# Unified Game Mode: Disables animations, decorations, wallpapers, and Waybar
# to maximize performance and minimize frame latency during gaming sessions.

set -u

HYPR_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
SCRIPTSDIR="$HYPR_DIR/scripts"
WAYBAR_DIR="$HYPR_DIR/waybar"
ROFI_DIR="$HYPR_DIR/rofi"
WALLPAPER_EFFECTS_DIR="$HYPR_DIR/wallpaper_effects"
CURRENT_WALLPAPER="$WALLPAPER_EFFECTS_DIR/.wallpaper_current"

notif="${XDG_CONFIG_HOME:-$HOME/.config}/swaync/images/ja.png"
if [ ! -f "$notif" ] && [ -f "$HYPR_DIR/swaync/images/ja.png" ]; then
    notif="$HYPR_DIR/swaync/images/ja.png"
fi

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/hypr"
mkdir -p "$STATE_DIR" 2>/dev/null || true

SWAP_STATE_FILE="$STATE_DIR/gamemode_prev_swappiness"
GOV_STATE_FILE="$STATE_DIR/gamemode_prev_governor"
XWAYLAND_STATE_FILE="$STATE_DIR/gamemode_xwayland_modified"

# Source wallpaper helpers if available
if [ -f "$SCRIPTSDIR/WallpaperCmd.sh" ]; then
    # shellcheck source=/dev/null
    . "$SCRIPTSDIR/WallpaperCmd.sh"
fi

# Detect whether animations are currently enabled
HYPRGAMEMODE=$(hyprctl getoption animations:enabled -j 2>/dev/null | jq -r '(.int // .bool // empty)' 2>/dev/null)
if [[ -z "$HYPRGAMEMODE" || "$HYPRGAMEMODE" == "null" ]]; then
    HYPRGAMEMODE=$(hyprctl getoption animations:enabled 2>/dev/null | awk 'NR==1{print $2}')
fi

# Function to safely kill any running wallpaper daemon
kill_wallpaper_daemons() {
    pkill -x swaybg 2>/dev/null || true
    rm -f "${XDG_RUNTIME_DIR:-/tmp}/hypr-swaybg.pid" 2>/dev/null || true
}

# Function to restore wallpaper using swaybg
restore_wallpaper() {
    local current_wall=""
    local candidates=(
        "$CURRENT_WALLPAPER"
        "$ROFI_DIR/.current_wallpaper"
        "$ROFI_DIR/.current_wallpaper_focused"
    )

    for cand in "${candidates[@]}"; do
        if [ -f "$cand" ]; then
            current_wall="$(readlink -f "$cand" 2>/dev/null || echo "$cand")"
            if [ -f "$current_wall" ]; then
                break
            fi
        fi
    done

    # Swaybg restoration
    if [ -n "$current_wall" ] && [ -f "$current_wall" ] && declare -f wallpaper_set >/dev/null 2>&1; then
        wallpaper_set "$current_wall" "$(wallpaper_resize_mode "$current_wall" 2>/dev/null || echo "fill")" >/dev/null 2>&1 &
    elif [ -x "${SCRIPTSDIR}/WallpaperDaemon.sh" ]; then
        "${SCRIPTSDIR}/WallpaperDaemon.sh" >/dev/null 2>&1 &
    fi

    if [ -x "${SCRIPTSDIR}/WallustSwww.sh" ]; then
        if [ -n "$current_wall" ] && [ -f "$current_wall" ]; then
            "${SCRIPTSDIR}/WallustSwww.sh" "$current_wall" >/dev/null 2>&1 &
        else
            "${SCRIPTSDIR}/WallustSwww.sh" >/dev/null 2>&1 &
        fi
    fi
}

# Function to stop Waybar cleanly (handling systemd unit or standalone process)
stop_waybar() {
    if command -v systemctl >/dev/null 2>&1 && systemctl --user is-active --quiet waybar.service 2>/dev/null; then
        systemctl --user stop waybar.service >/dev/null 2>&1 || true
    fi

    # Waybar catches SIGINT for clean shutdown; SIGTERM can be blocked in Hyprland child processes
    pkill -INT -x waybar >/dev/null 2>&1 || true
    pkill -INT -x '.waybar-wrapped' >/dev/null 2>&1 || true
    sleep 0.2

    # Force kill any lingering waybar processes
    killall -9 waybar .waybar-wrapped 2>/dev/null || true
    pkill -9 -x waybar 2>/dev/null || true
    pkill -9 -x '.waybar-wrapped' 2>/dev/null || true
}

# Function to restart / turn Waybar back on cleanly
start_waybar() {
    if [ -x "${SCRIPTSDIR}/WaybarStartup.sh" ]; then
        "${SCRIPTSDIR}/WaybarStartup.sh" --restart >/dev/null 2>&1 &
    elif command -v systemctl >/dev/null 2>&1 && systemctl --user cat waybar.service >/dev/null 2>&1; then
        systemctl --user restart waybar.service >/dev/null 2>&1 || true
    elif command -v waybar >/dev/null 2>&1; then
        waybar -c "$WAYBAR_DIR/config" -s "$WAYBAR_DIR/style.css" >/dev/null 2>&1 &
    fi
}

# Check if animations are enabled:
# If "true" or "1", Gamemode is currently inactive -> ENABLE Gamemode
if [ "$HYPRGAMEMODE" = "true" ] || [ "$HYPRGAMEMODE" = "1" ]; then
    # 1. Enable XWayland if it was disabled in user config (required by games/wine)
    user_settings_lua="$HYPR_DIR/UserConfigs/user_settings.lua"
    system_settings_conf="$HYPR_DIR/configs/SystemSettings.conf"

    if [ -f "$user_settings_lua" ] && grep -qE 'xwayland\s*=\s*\{\s*enabled\s*=\s*false' "$user_settings_lua"; then
        sed -i '/xwayland = {/,/}/ s/enabled = false/enabled = true/' "$user_settings_lua"
        touch "$XWAYLAND_STATE_FILE"
    elif [ -f "$system_settings_conf" ] && grep -qE 'xwayland\s*\{\s*enabled\s*=\s*false' "$system_settings_conf"; then
        sed -i '/xwayland {/,/^}/ s/enabled = false/enabled = true/' "$system_settings_conf"
        touch "$XWAYLAND_STATE_FILE"
    fi

    # Dispatch runtime XWayland enable directly to memory (no disruptive hyprctl reload on enable)
    hyprctl keyword xwayland:enabled 1 >/dev/null 2>&1 || true
    hyprctl keyword xwayland:force_zero_scaling 1 >/dev/null 2>&1 || true
    hyprctl eval "hl.config({ xwayland = { enabled = true, force_zero_scaling = true } })" >/dev/null 2>&1 || true

    # 2. Apply Hyprland GameMode Optimizations (Animations off, blur off, shadow off, gaps 0, border 1, opacity 1.0)
    # Native Lua configuration for KoolDots
    hyprctl eval "hl.config({ 
        animations = { enabled = false },
        decoration = { shadow = { enabled = false }, blur = { enabled = false }, rounding = 0, active_opacity = 1.0, inactive_opacity = 1.0 },
        general = { gaps_in = 0, gaps_out = 0, border_size = 1 }
    })" >/dev/null 2>&1 || true
    hyprctl eval "hl.window_rule({ name = 'gamemode-opacity', match = { class = '.*' }, opacity = 1.0 })" >/dev/null 2>&1 || true

    # Standard keyword dispatch for maximum compatibility across versions
    hyprctl --batch "\
        keyword animations:enabled 0;\
        keyword decoration:shadow:enabled 0;\
        keyword decoration:drop_shadow 0;\
        keyword decoration:blur:enabled 0;\
        keyword general:gaps_in 0;\
        keyword general:gaps_out 0;\
        keyword general:border_size 1;\
        keyword decoration:rounding 0;\
        keyword decoration:active_opacity 1.0;\
        keyword decoration:inactive_opacity 1.0" >/dev/null 2>&1 || true

    # 3. Kill wallpaper daemon to free VRAM and CPU cycles
    kill_wallpaper_daemons

    # 4. Turn off Waybar
    stop_waybar

    # 5. Save previous swappiness and CPU governor, then apply performance tuning
    if [ -r /proc/sys/vm/swappiness ]; then
        cat /proc/sys/vm/swappiness > "$SWAP_STATE_FILE" 2>/dev/null || true
    fi
    if [ -r /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor ]; then
        cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor > "$GOV_STATE_FILE" 2>/dev/null || true
    fi
    sudo -n sysctl vm.swappiness=10 >/dev/null 2>&1 || true
    sudo -n cpupower frequency-set -g performance >/dev/null 2>&1 || true

    notify-send -e -u low -i "$notif" " Gamemode:" " enabled"
    sleep 0.1
    exit 0

else
    # Gamemode is currently active -> DISABLE Gamemode

    # 1. Restore XWayland config if it was modified when enabling gamemode
    if [ -f "$XWAYLAND_STATE_FILE" ]; then
        user_settings_lua="$HYPR_DIR/UserConfigs/user_settings.lua"
        system_settings_conf="$HYPR_DIR/configs/SystemSettings.conf"
        if [ -f "$user_settings_lua" ]; then
            sed -i '/xwayland = {/,/}/ s/enabled = true/enabled = false/' "$user_settings_lua"
        fi
        if [ -f "$system_settings_conf" ]; then
            sed -i '/xwayland {/,/^}/ s/enabled = true/enabled = false/' "$system_settings_conf"
        fi
        rm -f "$XWAYLAND_STATE_FILE" 2>/dev/null || true
    fi

    # 2. Reload Hyprland configuration (restores animations, shadows, blur, rounding, gaps, opacity)
    hyprctl reload >/dev/null 2>&1 || true

    # 3. Restore swappiness and CPU scaling governor
    prev_swappiness="180"
    if [ -f "$SWAP_STATE_FILE" ]; then
        prev_swappiness="$(cat "$SWAP_STATE_FILE" 2>/dev/null || echo "180")"
        rm -f "$SWAP_STATE_FILE" 2>/dev/null || true
    fi
    sudo -n sysctl "vm.swappiness=${prev_swappiness}" >/dev/null 2>&1 || true

    prev_governor="powersave"
    if [ -f "$GOV_STATE_FILE" ]; then
        prev_governor="$(cat "$GOV_STATE_FILE" 2>/dev/null || echo "powersave")"
        rm -f "$GOV_STATE_FILE" 2>/dev/null || true
    fi
    sudo -n cpupower frequency-set -g "${prev_governor}" >/dev/null 2>&1 || true

    # 4. Restore wallpaper
    restore_wallpaper

    # 5. Turn Waybar back on
    start_waybar

    # 6. Refresh UI components (swaync, cava, dock, etc.)
    sleep 0.3
    if [ -x "${SCRIPTSDIR}/Refresh.sh" ]; then
        "${SCRIPTSDIR}/Refresh.sh" >/dev/null 2>&1 &
    fi

    notify-send -e -u low -i "$notif" " Gamemode:" " disabled"
    exit 0
fi
