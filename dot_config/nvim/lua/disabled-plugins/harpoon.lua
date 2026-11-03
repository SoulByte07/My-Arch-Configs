-- lua/disabled-plugins/harpoon.lua
return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  dependencies = { "nvim-lua/plenary.nvim" },
  keys = {
    {
      "<leader>a",
      function()
        local harpoon = require("harpoon")
        local list = harpoon:list()
        local current_file = vim.api.nvim_buf_get_name(0)

        if current_file == "" then
          vim.notify("Harpoon: Cannot pin an unnamed buffer", vim.log.levels.WARN, { title = "Harpoon" })
          return
        end

        local item = list.config.create_list_item(list.config)
        local found_idx = nil

        -- Check if current file is already pinned
        for i = 1, list:length() do
          local it = list.items[i]
          if it and list.config.equals(it, item) then
            found_idx = i
            break
          end
        end

        if found_idx then
          -- File is already pinned: REMOVE and re-compact list
          list:remove_at(found_idx)

          -- Compact list so numbering stays contiguous 1..N with no gaps
          local compacted = {}
          for _, it in pairs(list.items) do
            if it ~= nil then
              table.insert(compacted, it)
            end
          end
          list.items = compacted
          list._length = #compacted

          vim.notify(
            string.format("Harpoon: Unpinned '%s' (%d/5 remaining)", vim.fn.expand("%:t"), list._length),
            vim.log.levels.INFO,
            { title = "Harpoon" }
          )
        else
          -- File is NOT pinned: verify 5-pin ceiling then ADD
          local current_count = 0
          for _, it in pairs(list.items) do
            if it ~= nil then
              current_count = current_count + 1
            end
          end

          if current_count >= 5 then
            vim.notify("Harpoon: Maximum of 5 pins reached!", vim.log.levels.WARN, { title = "Harpoon" })
            return
          end

          list:add(item)
          vim.notify(
            string.format("Harpoon: Pinned '%s' (%d/5)", vim.fn.expand("%:t"), list:length()),
            vim.log.levels.INFO,
            { title = "Harpoon" }
          )
        end
      end,
      desc = "Harpoon Toggle Pin (Max 5)",
    },
    {
      "<C-e>",
      function()
        local harpoon = require("harpoon")
        harpoon.ui:toggle_quick_menu(harpoon:list())
      end,
      desc = "Harpoon Toggle Quick Menu",
    },
    { "<M-1>", function() require("harpoon"):list():select(1) end, desc = "Harpoon Pin 1" },
    { "<M-2>", function() require("harpoon"):list():select(2) end, desc = "Harpoon Pin 2" },
    { "<M-3>", function() require("harpoon"):list():select(3) end, desc = "Harpoon Pin 3" },
    { "<M-4>", function() require("harpoon"):list():select(4) end, desc = "Harpoon Pin 4" },
    { "<M-5>", function() require("harpoon"):list():select(5) end, desc = "Harpoon Pin 5" },
    -- Fallback mappings for terminals recognizing <A-*>
    { "<A-1>", function() require("harpoon"):list():select(1) end, desc = "Harpoon Pin 1" },
    { "<A-2>", function() require("harpoon"):list():select(2) end, desc = "Harpoon Pin 2" },
    { "<A-3>", function() require("harpoon"):list():select(3) end, desc = "Harpoon Pin 3" },
    { "<A-4>", function() require("harpoon"):list():select(4) end, desc = "Harpoon Pin 4" },
    { "<A-5>", function() require("harpoon"):list():select(5) end, desc = "Harpoon Pin 5" },
  },
  config = function(_, opts)
    local harpoon = require("harpoon")
    harpoon:setup(opts)

    -- Auto-compact list whenever items are removed (e.g. from the UI quick menu)
    harpoon:extend({
      REMOVE = function(cx)
        local list = cx.list
        local compacted = {}
        for _, it in pairs(list.items) do
          if it ~= nil then
            table.insert(compacted, it)
          end
        end
        list.items = compacted
        list._length = #compacted
      end,
    })
  end,
}
