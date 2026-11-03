-- lua/plugins/obsidian.lua
return {
  "obsidian-nvim/obsidian.nvim",
  version = "*",
  lazy = true,
  ft = "markdown",
  cmd = { "Obsidian" },
  event = {
    "BufReadPre " .. vim.fn.expand("~") .. "/04_Backups/0_Sync/Obsidian/Obsidian-Vault/**",
    "BufNewFile " .. vim.fn.expand("~") .. "/04_Backups/0_Sync/Obsidian/Obsidian-Vault/**",
  },
  keys = {
    { "<leader>on", "<cmd>Obsidian new<cr>", desc = "New Obsidian Note" },
    { "<leader>ot", "<cmd>Obsidian today<cr>", desc = "Open Today's Note" },
    { "<leader>oi", "<cmd>Obsidian template<cr>", desc = "Insert Obsidian Template" },
    { "<leader>os", "<cmd>Obsidian search<cr>", desc = "Search Obsidian Notes" },
    { "<leader>oq", "<cmd>Obsidian quick_switch<cr>", desc = "Quick Switch Note" },
    { "<leader>of", "<cmd>Obsidian follow_link<cr>", desc = "Obsidian: Visit/Follow Link" },
    { "<leader>ol", "<cmd>Obsidian link<cr>", mode = { "n", "v" }, desc = "Obsidian: Link Existing Note" },
    { "<leader>oL", "<cmd>Obsidian link_new<cr>", mode = { "n", "v" }, desc = "Obsidian: Link New Note" },
    { "<leader>ob", "<cmd>Obsidian backlinks<cr>", desc = "Obsidian: Show Backlinks" },
  },
  dependencies = {
    "nvim-lua/plenary.nvim",
    "saghen/blink.cmp",
    "ibhagwan/fzf-lua",
    "nvim-treesitter/nvim-treesitter",
  },
  opts = {
    workspaces = {
      {
        name = "personal",
        path = "~/04_Backups/0_Sync/Obsidian/Obsidian-Vault",
      },
    },
    legacy_commands = false,
    completion = {
      min_chars = 0, -- Show available notes immediately after typing '[['
    },
    picker = {
      name = "fzf-lua",
    },
    ui = {
      enable = false,
    },
    daily_notes = {
      folder = "Journal/Daily",
      date_format = "%Y-%m-%d",
    },
  },
}
