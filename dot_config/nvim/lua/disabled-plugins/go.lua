-- File: ~/.config/nvim/lua/plugins/go.lua
return {
  "ray-x/go.nvim",
  dependencies = {
    "ray-x/guihua.lua",
    "neovim/nvim-lspconfig",
    "nvim-treesitter/nvim-treesitter",
  },
  config = function()
    require("go").setup({
      -- Disable the plugin's default keymaps to keep your setup "suckless"
      lsp_keymaps = false,
      -- Use gopls for structural info
      lsp_cfg = true,
      -- Automatically format on save (optional, but standard for Go)
      lsp_gofumpt = false,
      run_in_floater = false, 
      -- Optional: Use the quickfix window for errors instead of a popup
      diagnostic = {
        hdlr = false,
    },
    })
    vim.cmd("cabbrev gr GoRun")
  end,
  -- Trigger loading ONLY on these events
  ft = { "go", "gomod" },
  cmd = { "GoRun", "GoBuild", "GoTest", "GoFix" },
  build = ':lua require("go.install").update_all_sync()'
}
