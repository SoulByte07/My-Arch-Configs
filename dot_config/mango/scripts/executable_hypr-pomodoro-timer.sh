#!/usr/bin/env bash
# ==================================================
#  MangoWM - Pomodoro Timer with Smart Suspend
# ==================================================

# Prevent duplicate background timers
for pid in $(pgrep -f "hypr-pomodoro-timer.sh"); do
    if [ "$pid" != "$$" ]; then
        kill "$pid" 2>/dev/null || true
    fi
done

WORK_MINS=${1:-25}
SKIP_REMINDER_MINS=${2:-3}
ROFI_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/mango/rofi/config.rasi"

# notify-send -a "Pomodoro Timer" -u low "Pomodoro Started" "Timer set for ${WORK_MINS} minutes."

while true; do
    # 1. Work Phase (25 minutes)
    sleep $(( WORK_MINS * 60 ))
    
    while true; do
        # 2. Break Prompt
        notify-send -a "Pomodoro Timer" -u normal -i ~/.config/dunst/Icons/pomodoro.png "Time for a break!"
        sleep 5
        CHOICE=$(echo -e "Yes\nSkip\nNo" | rofi -dmenu \
            -p "Take a break?" \
            -config "$ROFI_CONFIG" 2>/dev/null || true)
        
        case "$CHOICE" in
            "Yes")
                # Turn on hyprlock and suspend
                bash "${XDG_CONFIG_HOME:-$HOME/.config}/mango/scripts/LockScreen.sh" &
                sleep 1
                systemctl suspend
                
                # --- SCRIPT PAUSES HERE UNTIL SYSTEM WAKES UP ---
                notify-send -u low -a "Pomodoro Timer" -i ~/.config/dunst/Icons/pomodoro.png "Welcome back! Starting ${WORK_MINS} min cycle."
                break # Exit break prompt loop and restart work phase
                ;;
            "Skip")
                # Defer break and remind in 3 minutes
                notify-send -u low -i ~/.config/dunst/Icons/pomodoro.png -a "Pomodoro Timer" "Break deferred. Reminder in ${SKIP_REMINDER_MINS} minutes."
                sleep $(( SKIP_REMINDER_MINS * 60 ))
                ;;
            *)
                # No or Esc / dismissed: Reset the clock to work cycle
                notify-send -u low -i ~/.config/dunst/Icons/pomodoro.png -a "Pomodoro Timer" "Clock reset. Starting fresh ${WORK_MINS} min cycle."
                break # Exit break prompt loop and restart work phase
                ;;
        esac
    done
done
