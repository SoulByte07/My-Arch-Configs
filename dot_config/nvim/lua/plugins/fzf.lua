-- lua/plugins/fzf.lua
return {
  "ibhagwan/fzf-lua",
  dependencies = {
    "echasnovski/mini.icons",
  },
  cmd = "FzfLua",
  keys = {
    { "<leader>ff", "<cmd>FzfLua files<cr>", desc = "Find Files (fzf)" },
    { "<leader>fg", "<cmd>FzfLua live_grep<cr>", desc = "Live Grep (fzf)" },
    { "<leader>fr", "<cmd>FzfLua oldfiles<cr>", desc = "Old Files (fzf)" },
    { "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Buffers (fzf)" },
    { "<leader>fh", "<cmd>FzfLua help_tags<cr>", desc = "Help Tags (fzf)" },
  },
  opts = {
    "telescope",
    winopts = {
      height = 0.95,
      width = 0.95,
      preview = {
        layout = "vertical",
        vertical = "down:65%",
      },
    },
  },
  config = function(_, opts)
    local fzf = require("fzf-lua")
    fzf.setup(opts)
    fzf.register_ui_select()
  end,
}
