-- lua/disabled-plugins/telescope.lua
return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope-ui-select.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
  },
  keys = {
    { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find Files" },
    { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live Grep" },
    { "<leader>fo", "<cmd>Telescope oldfiles<cr>", desc = "Old Files" },
    { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
    { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help Tags" },
  },
  opts = {
    defaults = {
      find_command = { "fd", "--type", "f", "--strip-cwd-prefix", "--hidden", "--exclude", ".git" },
      file_ignore_patterns = { "node_modules", ".git/", "dist/", "build/" },
      preview = {
        filesize_limit = 0.1,
        timeout = 200,
      },
      layout_strategy = "vertical",
      layout_config = {
        vertical = {
          mirror = true,
          height = 0.95,
          preview_height = 0.65,
        },
      },
    },
    extensions = {
      ["ui-select"] = {},
    },
  },
  config = function(_, opts)
    local telescope = require("telescope")
    telescope.setup(opts)
    pcall(telescope.load_extension, "ui-select")
    pcall(telescope.load_extension, "fzf")
  end,
}
