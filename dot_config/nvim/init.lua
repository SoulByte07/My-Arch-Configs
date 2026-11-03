-- ~/.config/nvim/init.lua
if vim.loader then
  vim.loader.enable()
end

require("config.options")
require("config.lazy")
require("config.keymaps")

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if vim.fn.argc() == 0 then
      vim.schedule(function()
        vim.cmd("Oil")
      end)
    end
  end,
  once = true,
})
