-- lua/plugins/oil.lua
return {
  "stevearc/oil.nvim",
  lazy = false,
  keys = {
    {
      "-",
      function()
        require("oil").toggle_float()
      end,
      desc = "Toggle Oil floating file manager",
    },
  },
  opts = {
    default_file_explorer = true,
  },
}
