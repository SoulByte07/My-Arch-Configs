-- File: lua/plugins/copilot.lua

return {
  "zbirenbaum/copilot.lua",
  cmd = "Copilot",
  keys = {
    {
      "<leader>ct",
      function()
        local lazy_cfg = require("lazy.core.config")
        local is_loaded = lazy_cfg.plugins["copilot.lua"] and lazy_cfg.plugins["copilot.lua"]._.loaded

        if not is_loaded then
          require("lazy").load({ plugins = { "copilot.lua" } })
          require("copilot.suggestion").toggle_auto_trigger()
          vim.notify("Copilot Suggestions: Enabled", vim.log.levels.INFO)
        else
          require("copilot.suggestion").toggle_auto_trigger()
          local is_auto = vim.b.copilot_suggestion_auto_trigger
          if is_auto then
            vim.notify("Copilot Suggestions: Enabled", vim.log.levels.INFO)
          else
            vim.notify("Copilot Suggestions: Disabled", vim.log.levels.WARN)
          end
        end
      end,
      desc = "Toggle Copilot Suggestions",
    },
  },
  config = function()
    require("copilot").setup({
      suggestion = {
        enabled = true,
        auto_trigger = false,
        debounce = 150,
        keymap = {
          accept = "<C-f>",  -- Ctrl + j (Accept/Yes)
          next = "<C-j>",    -- Ctrl + f (Next)
          prev = "<C-b>",    -- Ctrl + b (Prev)
          dismiss = "<C-g>", -- Ctrl + g (Exit/Dismiss)
        },
      },
      filetypes = {
        markdown = false, -- Saves battery & prevents distraction while writing notes
        gitcommit = false,
        gitrebase = false,
        ["."] = false,
      },
      panel = { enabled = false },
    })
  end,
}
