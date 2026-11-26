#!/bin/bash
# Event-driven notification — run only by tmux hooks
EVENT="$1"

# Get pane info via tmux format strings
PANE_ID=$(tmux display-message -p '#{pane_id}')
PWD_FULL=$(tmux display-message -p -t "$PANE_ID" '#{pane_current_path}')
PWD=$(echo "$PWD_FULL" | awk -F/ '{if(NF>3) print "../"$(NF-2)"/"$(NF-1)"/"$NF; else if(NF>2) print "../"$(NF-1)"/"$NF; else print $0}')
PID=$(tmux display-message -p -t "$PANE_ID" '#{pane_pid}')
# Get the actual command line (not just argv[0])
CMD=$(ps -o cmd= -p "$PID" 2>/dev/null | head -1 | sed 's/^ *//')
# Fallback to pane_current_command if ps fails
if [[ -z "$CMD" ]]; then
  CMD=$(tmux display-message -p -t "$PANE_ID" '#{pane_current_command}')
fi

if [[ "$EVENT" == "bell" ]]; then
  notify-send -u normal -i ~/.config/dunst/Icons/tmux.jpg -a "tmux bell" "󰝰 $PWD" "󰘳 $CMD"
elif [[ "$EVENT" == "activity" ]]; then
  notify-send -u low -i ~/.config/dunst/Icons/tmux.jpg -a "tmux activity" "󰝰 $PWD" "󰘳 $CMD"
fi
