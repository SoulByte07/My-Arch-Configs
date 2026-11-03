-- lua/plugins/markdown.lua
return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    cmd = { "RenderMarkdown" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "echasnovski/mini.icons",
    },
    opts = {
      anti_conceal = { enabled = true },
      file_types = { "markdown" },
    },
  },
  {
    "brianhuster/live-preview.nvim",
    cmd = { "LivePreview" },
    dependencies = { "echasnovski/mini.icons" },
    keys = {
      { "<leader>mp", "<cmd>LivePreview start<cr>", desc = "Start Browser Preview" },
      { "<leader>mc", "<cmd>LivePreview close<cr>", desc = "Close Browser Preview" },
    },
    opts = {
      port = 5555,
      browser = "chromium",
      sync_scroll = true,
      dynamic_root = true,
    },
  },
}
