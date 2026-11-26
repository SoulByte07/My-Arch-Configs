#!/usr/bin/env bash
# ==================================================
#  MangoWM - Interactive Searchable Keybinds
# ==================================================

pkill -x rofi 2>/dev/null || true

BIND_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/mango/bind.conf"
ROFI_THEME="${XDG_CONFIG_HOME:-$HOME/.config}/mango/rofi/config-keybinds.rasi"

if [ ! -f "$BIND_CONF" ]; then
    notify-send -u low "MangoWM Keybinds" "Config not found at $BIND_CONF"
    exit 1
fi

# Parse bindings into human-readable table
KEYBINDS_OUTPUT=$(python3 - <<'EOF'
import os, re

bind_file = os.path.expanduser("~/.config/mango/config/bind.conf")
if not os.path.exists(bind_file):
    bind_file = os.path.expanduser("~/.config/mango/bind.conf")
if not os.path.exists(bind_file):
    exit(0)

friendly_commands = {
    "switch_layout": "Toggle Tiling / Scroller",
    "killclient": "Close Active Window",
    "reload_config": "Reload Configuration",
    "toggleoverview": "Toggle Overview",
    "togglefullscreen": "Toggle Fullscreen",
    "togglemaximizescreen": "Toggle Maximize",
    "toggle_special_tag": "Toggle Scratchpad",
    "tag_special_tag": "Move Window to Scratchpad",
    "incnmaster,1": "Increase Master Window Count",
    "incnmaster,-1": "Decrease Master Window Count",
    "zoom": "Promote Window to Master",
    "viewtoleft": "Switch to Left Tag",
    "viewtoright": "Switch to Right Tag",
    "tagtoleft": "Move Window to Left Tag",
    "tagtoright": "Move Window to Right Tag",
}

entries = []
with open(bind_file, "r") as f:
    for line in f:
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        
        if line.startswith("bind="):
            parts = line[5:].split(",", 3)
            if len(parts) >= 3:
                mod = parts[0].replace("SUPER", "󰣇 Super").replace("CTRL", "Ctrl").replace("SHIFT", "Shift").replace("ALT", "Alt").replace("none", "")
                key = parts[1]
                combo = f"{mod} + {key}".strip(" +") if mod else key
                cmd = parts[2]
                args = parts[3] if len(parts) > 3 else ""
                
                # Format friendly action
                full_cmd = f"{cmd},{args}".rstrip(",")
                if full_cmd in friendly_commands:
                    desc = friendly_commands[full_cmd]
                elif cmd in friendly_commands:
                    desc = friendly_commands[cmd]
                elif cmd == "view":
                    tag_id = args.split(",")[0]
                    desc = f"Switch to Workspace {tag_id}"
                elif cmd == "tag":
                    tag_id = args.split(",")[0]
                    desc = f"Move Window to Workspace {tag_id}"
                elif cmd == "tagsilent":
                    tag_id = args.split(",")[0]
                    desc = f"Move Window Silently to Workspace {tag_id}"
                elif cmd == "focusdir":
                    desc = f"Focus Window ({args})"
                elif cmd == "move_client":
                    desc = f"Move Window ({args})"
                elif cmd == "exchange_client":
                    desc = f"Swap Window ({args})"
                elif cmd == "resizewin":
                    desc = f"Resize Window ({args})"
                elif cmd == "spawn":
                    if "scripts/" in args or "UserScripts/" in args:
                        script_name = os.path.basename(args.split()[0] if " " not in args else [x for x in args.split() if x.endswith(".sh") or "/" in x][0])
                        script_name = os.path.basename(script_name).replace(".sh", "")
                        desc = f"Run Script: {script_name}"
                    elif "foot" in args:
                        desc = "Open Terminal (foot)"
                    elif "fuzzel" in args:
                        desc = "Application Launcher (fuzzel)"
                    elif "pcmanfm" in args or "thunar" in args:
                        desc = "File Manager"
                    elif "xdg-open" in args:
                        desc = "Open Web Browser"
                    else:
                        desc = f"Launch: {args}"
                elif cmd == "spawn_shell":
                    desc = f"Execute: {args}"
                else:
                    desc = f"{cmd} {args}".strip()
                
                entries.append((combo, desc))

max_combo_len = max([len(c) for c, d in entries] + [20])
for combo, desc in entries:
    print(f"{combo:<{max_combo_len}} │  {desc}")
EOF
)

if [ "${1:-}" = "--dry-run" ]; then
    printf "%s\n" "$KEYBINDS_OUTPUT"
    exit 0
fi

# Update Rofi wallpaper background link if needed
if [ -x "${XDG_CONFIG_HOME:-$HOME/.config}/mango/scripts/RofiFocusedWallpaperLink.sh" ]; then
    "${XDG_CONFIG_HOME:-$HOME/.config}/mango/scripts/RofiFocusedWallpaperLink.sh" >/dev/null 2>&1 || true
fi

msg='⌨️  MangoWM Keybindings (Type to search, ESC to exit)'
printf "%s\n" "$KEYBINDS_OUTPUT" | rofi -dmenu -i -config "$ROFI_THEME" -mesg "$msg"
