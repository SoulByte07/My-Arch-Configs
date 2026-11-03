-- User keybind overrides.
-- Add, override, or rebind keybinds here.
--
-- =============================================================================
-- KEYBIND RULES & SYNTAX
-- =============================================================================
-- • bind("MODS", "KEY", action, [options])
-- • unbind("MODS", "KEY")
--
-- Supported modifiers:
--   "SUPER", "SHIFT", "CTRL", "ALT", or combinations like "SUPER SHIFT", "SUPER ALT"
--
-- Actions:
--   • exec_cmd("command")       -> launches a terminal command or script
--   • dispatch("dispatcher", [arg]) -> triggers a Hyprland dispatcher (e.g. killactive, togglefloating)
--
-- =============================================================================
-- EXAMPLES
-- =============================================================================
--
-- NOTE ON LUA REBINDS:
--   Yes — same rule as Hyprlang applies in practice: if a key combo is already bound,
--   unbind("MODS", "KEY") first, then bind(...) it to the new action.
--   This keeps behavior explicit and avoids duplicate/conflicting binds.
--
-- 1. ADDING A BRAND NEW KEYBIND (combo not used by default):
--    bind("SUPER", "Z", exec_cmd("ghostty"), { description = "Launch Ghostty" })
--    bind("SUPER SHIFT", "V", exec_cmd("pavucontrol"), { description = "Audio Control" })
--    bind("SUPER", "X", dispatch("killactive"), { description = "Close active window" })
--
-- 2. OVERRIDING AN EXISTING COMBO WITH A DIFFERENT APP/COMMAND:
--    -- To replace what SUPER+Return opens (default: kitty):
--    unbind("SUPER", "Return")
--    bind("SUPER", "Return", exec_cmd("ghostty"), { description = "Launch Ghostty" })
--
-- 3. REBINDING / MOVING AN ACTION TO A NEW KEY COMBINATION:
--    -- Example: Move File Manager from SUPER+E to SUPER+F, and use SUPER+E for Emacs:
--    unbind("SUPER", "E")       -- unbind default file manager from SUPER+E
--    unbind("SUPER", "F")       -- unbind whatever SUPER+F was doing (default: fake fullscreen)
--    bind("SUPER", "F", exec_cmd("$HOME/.config/hypr/scripts/LaunchFileManager.sh '$files' '$term'"), { description = "File manager" })
--    bind("SUPER", "E", exec_cmd("emacsclient -c -a 'emacs'"), { description = "Launch Emacs" })
--
-- 4. REBINDING COMPOSITOR DISPATCHERS (e.g. workspace, fullscreen, floating):
--    unbind("SUPER", "Q")
--    bind("SUPER", "Q", dispatch("killactive"), { description = "Close active window" })
--    unbind("SUPER", "F") -- default fakefullscreen
--    bind("SUPER SHIFT", "F", dispatch("fullscreen", "0"), { description = "Toggle fullscreen" })
--    bind("SUPER ALT", "W", dispatch("workspace", "special:scratchpad"), { description = "Toggle scratchpad" })
--
-- 5. BIND OPTIONS (locked, repeating):
--    -- locked = true     -> runs even when lockscreen is active (e.g. media keys)
--    -- repeating = true  -> repeats when key is held down (e.g. volume / brightness)
--    bind("CTRL ALT", "bracketright", exec_cmd("$HOME/.config/hypr/scripts/Brightness.sh --inc"), { description = "Brightness up", repeating = true })
--    bind("", "XF86AudioMute", exec_cmd("$HOME/.config/hypr/scripts/Volume.sh --toggle"), { description = "Mute audio", locked = true })
--
-- =============================================================================
local user_keybinds_helper = nil
local submap_helper = nil
do
  local source = (debug.getinfo(1, "S") or {}).source or ""
  local source_path = source:match("^@(.+)$")
  local source_dir = source_path and source_path:match("^(.*)/[^/]+$") or nil
  local home = os.getenv("HOME") or ""

  -- Load a helper module from the first candidate path that defines what we
  -- expect. Each helper is loaded exactly once, so a local copy always wins
  -- over the shipped template and no module is executed twice.
  local function load_helper(file_name, validate)
    local candidate_paths = {
      source_dir and (source_dir .. "/../lua/" .. file_name) or nil,
      home ~= "" and (home .. "/.config/hypr/lua/" .. file_name) or nil,
      home ~= "" and (home .. "/.config/hypr/" .. file_name) or nil,
    }

    local tried_paths = {}
    for _, helper_path in ipairs(candidate_paths) do
      if helper_path then
        table.insert(tried_paths, helper_path)
        local f = io.open(helper_path, "r")
        if f then
          f:close()
          local loaded_ok, loaded_helpers = pcall(dofile, helper_path)
          if loaded_ok and type(loaded_helpers) == "table" and validate(loaded_helpers) then
            return loaded_helpers
          end
        end
      end
    end

    return nil, tried_paths
  end

  local tried_paths
  user_keybinds_helper, tried_paths = load_helper("user_keybinds_helper.lua", function(helpers)
    return helpers.bind ~= nil
  end)
  if not user_keybinds_helper then
    error("Failed to load user_keybinds_helper.lua from: " .. table.concat(tried_paths or {}, ", "))
  end

  -- submap_helper is optional: a missing or broken file must not take down all
  -- user keybinds, so it degrades to a warning and the keybinds below still load.
  submap_helper = load_helper("submap_helper.lua", function(helpers)
    return helpers.submap ~= nil
  end)
end

local exec_cmd = user_keybinds_helper.exec_cmd
local dispatch = user_keybinds_helper.dispatch
local bind = user_keybinds_helper.bind
local unbind = user_keybinds_helper.unbind
local submap = submap_helper and submap_helper.submap or nil
if not submap then
  print("[WARN] submap_helper.lua was not found; the submap.* helpers are unavailable. "
    .. "Copy config/hypr/lua/submap_helper.lua to ~/.config/hypr/lua/ to enable them.")
end

-- ============================================================================
-- Personal keybinds
-- Ported from the previous UserConfigs/UserKeybinds.conf
-- ============================================================================

local home = os.getenv("HOME") or ""
local userscripts = home .. "/.config/hypr/UserScripts"

-- Launch tools selector (rofi)
bind("SUPER", "S", exec_cmd(userscripts .. "/tools-manager.sh"), { description = "launch tools selector" })

-- Fuzzel
bind("SUPER SHIFT", "D", exec_cmd("fuzzel"), { description = "fuzzel app launcher" })

-- App launcher (Rofi with dynamic theme)
bind(
  "SUPER", "D", exec_cmd("$HOME/.config/hypr/scripts/RofiLauncher.sh"), { description = "app launcher" }
)

-- Television cheat sheet
-- bind(
--   "SUPER",
--   "C",
--   exec_cmd('foot --app-id=floating_center_1by5 bash -c ' .. userscripts .. '/tv-cheat-sheet.sh'),
--   { description = "television cheat sheet" }
-- )

-- Snippets
bind(
  "SUPER SHIFT",
  "C",
  exec_cmd('foot --app-id=floating_center_1by5 bash -c ' .. userscripts .. '/snippets-insert.sh'),
  { description = "insert snippet" }
)

-- Screenshot menu
bind("", "Print", exec_cmd(userscripts .. "/screenshot-menu.sh"), { description = "screenshot menu" })

-- Bookmarks menu
bind("SUPER SHIFT", "M", exec_cmd(userscripts .. "/bookmarks-menu.sh"), { description = "bookmarks menu" })

-- System Monitor via Notification
bind("SUPER", "M", exec_cmd(userscripts .. "/SystemMonitor.sh"), { description = "System Monitor via Notification" })

-- ============================================================================
-- Vim-style focus movement: SUPER + H/J/K/L
-- (these chords were previously used by upstream, so unbind first)
-- ============================================================================
unbind("SUPER", "H")
unbind("SUPER", "J")
unbind("SUPER", "K")
unbind("SUPER", "L")

bind("SUPER", "H", dispatch("movefocus", "l"), { description = "focus left" })
bind("SUPER", "J", dispatch("movefocus", "d"), { description = "focus down" })
bind("SUPER", "K", dispatch("movefocus", "u"), { description = "focus up" })
bind("SUPER", "L", dispatch("movefocus", "r"), { description = "focus right" })

-- Help / cheat sheet moved off SUPER+H (freed for vim movement above)
bind("SUPER CTRL", "H", exec_cmd(home .. "/.config/hypr/scripts/KeyHints.sh"), { description = "help / cheat sheet" })

-- ============================================================================
-- Passthrough keyboard into a VM
-- CTRL+Escape enters the submap, releasing CTRL+Escape leaves it.
-- Add the keys you want forwarded to the VM inside the body below.
-- ============================================================================
-- if submap then
--   submap.auto.release("passthru", "CTRL + escape", function()
--     -- Example: forward a key to the VM while passthru is active
--     -- bind("F1", exec_cmd("hyprctl dispatch exec ..."))
--   end)
-- end

-- Unmap blur and opacity toggles
unbind("SUPER ALT", "O")
unbind("SUPER CTRL", "O")

-- Manual config reload
bind("SUPER SHIFT", "R", exec_cmd("hyprctl reload"), { description = "reload Hyprland configuration" })

-- Quick lock and suspend
bind("SUPER ALT", "L", exec_cmd("loginctl lock-session && sleep 2 && systemctl suspend"), { description = "lock and suspend immediately" })

-- ============================================================================
-- Layout Switching & Scrolling Layout (Niri-style)
-- ============================================================================
-- Toggle between Scrolling (Niri) and Master layouts on SUPER+SPACE (removes floating toggle)
unbind("SUPER", "SPACE")
bind("SUPER", "SPACE", exec_cmd("$HOME/.config/hypr/scripts/ChangeLayout.sh toggle"), { description = "toggle layout (scrolling / master)" })

-- Niri-style Column & Window controls
bind("SUPER SHIFT", "H", dispatch("layoutmsg", "move -col"), { description = "move column left (scrolling)" })
bind("SUPER SHIFT", "L", dispatch("layoutmsg", "move +col"), { description = "move column right (scrolling)" })
bind("SUPER ALT", "H", dispatch("layoutmsg", "swapcol l"), { description = "swap column left (scrolling)" })
bind("SUPER ALT", "L", dispatch("layoutmsg", "swapcol r"), { description = "swap column right (scrolling)" })

-- Column width cycling (Niri preset switch)
unbind("SUPER", "R")
bind("SUPER", "R", exec_cmd("bash $HOME/.config/hypr/scripts/ScrollCycleColumnWidth.sh"), { description = "cycle column width preset (scrolling)" })

-- Column grouping (consume/expel windows like Niri)
bind("SUPER", "bracketleft", dispatch("layoutmsg", "consume"), { description = "consume window into column (scrolling)" })
bind("SUPER", "bracketright", dispatch("layoutmsg", "promote"), { description = "expel window from column (scrolling)" })

-- Center active column in viewport
bind("SUPER ALT", "C", dispatch("layoutmsg", "center"), { description = "center active column (scrolling)" })



