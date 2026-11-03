-- File: lua/disabled-plugins/fugitive.lua
-- Backup of tpope/vim-fugitive
return {
  "tpope/vim-fugitive",
  cmd = { "G", "Git" },
  config = function()
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "fugitive",
      callback = function()
        vim.keymap.set("n", "a", "-", { remap = true, buffer = true, desc = "Stage/Unstage" })
        pcall(vim.keymap.del, "n", "-", { buffer = true })
      end,
    })
  end,
}
