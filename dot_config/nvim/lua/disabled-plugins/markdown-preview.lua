-- File: lua/plugins/markdown-preview.lua
return {
  "iamcco/markdown-preview.nvim",
  -- lazy = false, 
  build = "cd app && yarn install",
  config = function()
    -- Lock the previewer to markdown files
    vim.g.mkdp_filetypes = { "markdown" }
    vim.g.mkdp_auto_start = 0
    
    -- Map the key globally so it is always ready
    vim.keymap.set("n", "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", { desc = "Markdown Preview Toggle" })
  end,
}
