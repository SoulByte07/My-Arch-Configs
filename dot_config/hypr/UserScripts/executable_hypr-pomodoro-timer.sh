#!/bin/bash
# Minimal Suspend Pomodoro
# Input: ./pomo.sh 25
# Expected Output: Completes work timer, asks to suspend, sleeps laptop, resumes timer on manual wake.

WORK_MINS=${1:-25}
SKIP_REMINDER_MINS=3
ROFI_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/rofi/config.rasi"

while true; do
    # 1. Work Phase
    sleep $(( WORK_MINS * 60 ))
    
    while true; do
        # 2. Break Prompt
        notify-send -a "Pomodoro Timer" "Take a break."
        sleep 5
        CHOICE=$(echo -e "Yes\nSkip\nNo" | rofi -dmenu \
            -p "Pomodoro Timer: break?" \
            -config "$ROFI_CONFIG" \
        )
        if [[ "$CHOICE" == "Yes" ]]; then
            # Launch lock screen so it's secure when you wake it up
            hyprlock &
            sleep 2
            
            # Put the system to sleep
            systemctl suspend
            
            # --- SCRIPT PAUSES HERE ---
            notify-send -u low -a "Pomodoro Timer" "Welcome Back"
            break # Exit break loop and start new work phase
        elif [[ "$CHOICE" == "Skip" ]]; then
            # Remind to take a break after a short delay
            notify-send -u low -a "Pomodoro Timer" "Break skipped. Reminder in ${SKIP_REMINDER_MINS} min."
            sleep $(( SKIP_REMINDER_MINS * 60 ))
            # Loop repeats, showing break prompt again
        else
            # Quit the pomodoro timer (for "No" or escaping)
            notify-send -u low -a "Pomodoro Timer" "Pomodoro stopped."
            exit 0
        fi
    done
done
