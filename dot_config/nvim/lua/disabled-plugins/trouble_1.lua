-- lua/plugins/trouble.lua
return {
  "folke/trouble.nvim",
  cmd = { "Trouble" },
  dependencies = {
    "echasnovski/mini.icons",
  },
  keys = {
    {
      "<leader>xx",
      "<cmd>Trouble diagnostics toggle focus=true<cr>",
      desc = "Diagnostics (Trouble)",
    },
    {
      "<leader>xd",
      "<cmd>Trouble diagnostics toggle filter.buf=0 focus=true<cr>",
      desc = "Buffer Diagnostics (Trouble)",
    },
    {
      "<leader>cs",
      "<cmd>Trouble symbols toggle focus=true<cr>",
      desc = "Symbols Outline (Trouble)",
    },
    {
      "<leader>cl",
      "<cmd>Trouble lsp toggle focus=true win.position=right<cr>",
      desc = "LSP References / Definitions (Trouble)",
    },
    {
      "<leader>xQ",
      "<cmd>Trouble qflist toggle focus=true<cr>",
      desc = "Quickfix List (Trouble)",
    },
  },
  opts = {
    focus = true,
    modes = {
      diagnostics = {
        auto_open = false,
      },
    },
  },
}
