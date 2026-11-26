#!/usr/bin/env bash

set -euo pipefail

if [ -n "${TMUX-}" ]; then
  exec tmux switch-client -t default 2>/dev/null || tmux new-session -A -s default -c "$HOME"
fi

exec tmux new-session -A -s default -c "$HOME"
