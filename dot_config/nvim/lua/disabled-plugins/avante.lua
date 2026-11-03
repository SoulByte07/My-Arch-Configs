-- File: lua/plugins/avante.lua

return {
  {
    "yetone/avante.nvim",
    cmd = {
      "AvanteAsk",
      "AvanteBuild",
      "AvanteEdit",
      "AvanteRefresh",
      "AvanteSwitchProvider",
      "AvanteChat",
      "AvanteToggle",
      "AvanteClear",
    },
    keys = {
      { "<leader>aa", function() require("avante.api").ask() end, desc = "Avante: Ask", mode = { "n", "v" } },
      { "<leader>at", function() require("avante.api").toggle() end, desc = "Avante: Toggle", mode = "n" },
      { "<leader>ae", function() require("avante.api").edit() end, desc = "Avante: Edit", mode = { "n", "v" } },
      { "<leader>af", function() require("avante.api").focus() end, desc = "Avante: Focus", mode = "n" },
      { "<leader>ar", function() require("avante.api").refresh() end, desc = "Avante: Refresh", mode = "n" },
      { "<leader>an", function() require("avante.api").new() end, desc = "Avante: New Chat", mode = "n" },
    },
    version = false,
    build = "make",
    opts = {
      provider = "copilot",
      auto_suggestions_provider = "copilot",
      providers = {
        copilot = {
          endpoint = "https://api.githubcopilot.com",
          timeout = 30000,
        },
        ollama = {
          endpoint = "http://127.0.0.1:11434",
          model = "deepseek-r1:8b",
          timeout = 30000,
          is_env_set = function()
            return true
          end,
        },
        ollama = {
          endpoint = "http://127.0.0.1:11434",
          model = "granite4.2:3b",
          timeout = 30000,
          is_env_set = function()
            return true
          end,
        },
      },
      behaviour = {
        auto_suggestions = false,
        auto_set_highlight_group = true,
        auto_set_keymaps = true,
        auto_apply_diff_after_generation = false,
        support_paste_from_clipboard = false,
      },
      windows = {
        position = "right",
        wrap = true,
        width = 30,
        edit = {
          start_insert = true,
        },
        ask = {
          start_insert = true,
        },
      },
      diff = {
        autojump = true,
        override_timeoutlen = 500,
      },
    },
    dependencies = {
      { "ColinKennedy/mega.cmdparse", dependencies = { "ColinKennedy/mega.logging" } },
      "nvim-treesitter/nvim-treesitter",
      "stevearc/dressing.nvim",
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "zbirenbaum/copilot.lua",
      {
        "HakonHarnes/img-clip.nvim",
        event = "VeryLazy",
        opts = {
          default = {
            embed_image_as_base64 = false,
            prompt_for_file_name = false,
            drag_and_drop = {
              insert_mode = true,
            },
          },
        },
      },
      {
        "MeanderingProgrammer/render-markdown.nvim",
        opts = {
          file_types = { "markdown", "Avante" },
        },
        ft = { "markdown", "Avante" },
      },
    },
  },
}
