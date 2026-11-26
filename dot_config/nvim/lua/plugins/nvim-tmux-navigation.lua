-- File: lua/plugins/nvim-tmux-navigation.lua

return {
  "alexghergh/nvim-tmux-navigation",
  lazy = false, -- Load on startup so keymaps work inside tmux
  config = function()
    local nvim_tmux_nav = require("nvim-tmux-navigation")
    nvim_tmux_nav.setup({
      disable_when_zoomed = true, -- Avoid pane switching when tmux pane is zoomed
      keybindings = {
        left = "<C-h>",
        down = "<C-j>",
        up = "<C-k>",
        right = "<C-l>",
      },
    })
  end,
}
