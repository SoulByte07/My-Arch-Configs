-- lua/plugins/flash.lua
return {
  "folke/flash.nvim",
  cmd = "Flash",
  keys = {
    {
      "f",
      mode = { "n", "x" },
      function()
        require("flash").jump()
      end,
      desc = "Flash Jump",
    },
  },
  opts = {
    modes = {
      char = {
        enabled = false, -- Disable flash from overriding native f/t character search
      },
    },
  },
}
