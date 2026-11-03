# Comprehensive Neovim Documentation (`lazy.nvim` Architecture)

This documentation describes the modular configuration structure for **Neovim** using the **`lazy.nvim`** plugin manager. It organizes settings into clean, dedicated Lua modules under `~/.config/nvim/`.

---

## 1. Directory Structure & Bootstrap

`lazy.nvim` automatically loads individual plugin specifications placed inside the `lua/plugins/` directory.

### File Tree Layout
```
~/.config/nvim/
├── init.lua                   # Main entry point
└── lua/
    ├── config/
    │   ├── keymaps.lua        # Core & custom keybindings
    │   ├── options.lua        # Editor options & UI settings
    │   └── lazy.lua           # lazy.nvim bootstrapper & setup
    └── plugins/
        ├── catppuccin.lua     # Catppuccin Mocha theme & highlights
        ├── blink.lua          # Blink.cmp completion engine & snippets
        ├── conform.lua        # Code formatting (<leader>cf)
        ├── copilot.lua        # GitHub Copilot AI suggestions (<leader>ct)
        ├── flash.lua          # Rapid cursor jump navigation (f)
        ├── harpoon.lua        # Quick file pin toggling (<leader>a, Alt+1..5)
        ├── lsp.lua            # LSP config, Mason & diagnostic handlers
        ├── lualine.lua        # Statusline styled with Catppuccin utility
        ├── markdown.lua       # In-buffer rendering + live browser preview
        ├── mini.lua           # Mini.pairs & Mini.hipatterns (TODO/colors)
        ├── noice.lua          # Clean cmdline, messages & notify integration
        ├── obsidian.lua       # Obsidian note-taking & vault workflow
        ├── oil.lua            # Oil directory buffer & floating editor (-)
        ├── surround.lua       # Fast surroundings management (ys, ds, cs)
        ├── telescope.lua      # Telescope fuzzy finder (fzf-native, ui-select)
        ├── treesitter.lua     # AST syntax parsing & highlights
        └── trouble.lua        # Diagnostics & quickfix drawer (<leader>xx, <leader>xd)
```

### `init.lua`
```lua
if vim.loader then vim.loader.enable() end

require("config.options")
require("config.lazy")
require("config.keymaps")
```

### `lua/config/lazy.lua`
```lua
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  { import = "plugins" },
}, {
  defaults = { lazy = true },
  checker = { enabled = true, notify = false },
  performance = {
    cache = { enabled = true },
    reset_packpath = true,
    rtp = {
      reset = true,
      disabled_plugins = {
        "gzip", "matchit", "matchparen", "netrwPlugin",
        "tarPlugin", "tohtml", "tutor", "zipPlugin",
      },
    },
  },
  change_detection = { enabled = false, notify = false },
})
```

---

## 2. Plugin Specifications (`lua/plugins/`)

### 1. `catppuccin.lua`
Configures the **Catppuccin** color scheme (`mocha`) with transparency, lualine, and UI integrations:
```lua
return {
  "catppuccin/nvim",
  name = "catppuccin",
  lazy = false,
  priority = 1000,
  config = function()
    require("catppuccin").setup({
      flavour = "mocha",
      transparent_background = true,
      custom_highlights = function(colors)
        return {
          LineNr = { fg = colors.subtext0 },
        }
      end,
      integrations = {
        blink_cmp = true,
        treesitter = true,
        notify = true,
        mini = true,
        telescope = { enabled = true },
      },
    })
    vim.cmd.colorscheme("catppuccin-mocha")
  end,
}
```

---

### 2. `blink.lua`
Implements **`blink.cmp`**, a fast Rust-fuzzy autocompletion engine with snippet and LSP integration:
```lua
return {
  "saghen/blink.cmp",
  version = "*",
  event = { "InsertEnter" },
  dependencies = { "rafamadriz/friendly-snippets" },
  opts = {
    keymap = {
      preset = "default",
      ["<CR>"] = { "select_and_accept", "fallback" },
    },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },
    fuzzy = { implementation = "prefer_rust" },
  },
}
```

---

### 3. `conform.lua`
Configures **`conform.nvim`** for asynchronous buffer formatting on `<leader>cf`:
```lua
return {
  "stevearc/conform.nvim",
  cmd = { "ConformInfo" },
  keys = {
    {
      "<leader>cf",
      function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
      mode = { "n", "v" },
      desc = "Format buffer",
    },
  },
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      javascript = { "prettier" },
      typescript = { "prettier" },
      markdown = { "prettier" },
      json = { "prettier" },
      yaml = { "prettier" },
    },
  },
}
```

---

### 4. `copilot.lua`
Provides **GitHub Copilot** ghost-text suggestions, loaded strictly on-demand on `<leader>ct` or `:Copilot`:
```lua
return {
  "zbirenbaum/copilot.lua",
  cmd = "Copilot",
  keys = {
    {
      "<leader>ct",
      function() require("copilot.suggestion").toggle_auto_trigger() end,
      desc = "Toggle Copilot Suggestions",
    },
  },
}
```

---

### 5. `flash.lua`
Enables fast motion and cursor navigation across visible buffers, loaded strictly on-demand when `f` is pressed:
```lua
return {
  "folke/flash.nvim",
  keys = {
    { "f", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash Jump" },
  },
  opts = {},
}
```

---

### 6. `harpoon.lua`
Provides fast pin toggling, contiguous 1..5 indexing, and immediate access via `Alt+1`..`Alt+5`:
```lua
return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  dependencies = { "nvim-lua/plenary.nvim" },
  -- <leader>a: Toggle pin (adds unpinned, removes pinned; auto-compacts indices 1..5)
  -- <C-e>: Toggle quick menu window
  -- Alt+1..5 (<M-1>..<M-5>): Navigate directly to Pin 1..5
}
```

---

### 7. `lsp.lua`
Configures **Mason**, **`mason-lspconfig`**, and **`nvim-lspconfig`** with `blink.cmp` capabilities and sleek rounded floating borders (`hover`, `signatureHelp`):
```lua
return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPost", "BufNewFile" },
  dependencies = {
    { "williamboman/mason.nvim", opts = { ensure_installed = { "stylua", "prettier" } } },
    "williamboman/mason-lspconfig.nvim",
    "saghen/blink.cmp",
  },
  -- Automatically provisions lua_ls, ts_ls, html, gopls
  -- Configures gd, gr, K (with rounded borders), <leader>ca, <leader>rn, <leader>gl
}
```

---

### 7. `lualine.lua`
Statusline UI plugin styled with Catppuccin's official lualine utility (`require("catppuccin.utils.lualine")("mocha")`), seamlessly respecting transparent background:
```lua
return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  dependencies = { "echasnovski/mini.icons" },
  init = function()
    local ok, mini_icons = pcall(require, "mini.icons")
    if ok then mini_icons.mock_nvim_web_devicons() end
  end,
  opts = function()
    local catppuccin_theme = require("catppuccin.utils.lualine")("mocha")
    return {
      sections = {
        lualine_x = {
          {
            "searchcount",
            icon = "",
            separator = { left = "", right = "" },
          },
          { "diagnostics" },
        },
      },
    }
  end,
}
```

---

### 8. `markdown.lua`
Combines **`render-markdown.nvim`** (in-buffer rendering) with **`live-preview.nvim`** (browser live preview on `<leader>mp`):
```lua
return {
  { "MeanderingProgrammer/render-markdown.nvim", ft = { "markdown" } },
  { "brianhuster/live-preview.nvim", cmd = { "LivePreview" }, keys = { { "<leader>mp", "<cmd>LivePreview start<cr>" } } },
}
```

---

### 9. `mini.lua`
Lightweight auto-pairing with **`mini.pairs`** and comment/TODO/hex highlighter with **`mini.hipatterns`**:
```lua
return {
  { "echasnovski/mini.pairs", event = "InsertEnter", opts = {} },
  { "echasnovski/mini.hipatterns", event = "VeryLazy" },
}
```

---

### 10. `noice.lua`
Modern floating command-line popup, clean notifications, and messages:
```lua
return {
  "folke/noice.nvim",
  event = "VeryLazy",
  dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
  opts = {
    cmdline = { view = "cmdline_popup" },
    messages = { enabled = true, view = "mini" },
    lsp = { progress = { enabled = false } },
    presets = { command_palette = true, long_message_to_split = true },
  },
}
```

---

### 11. `obsidian.lua`
Personal knowledge-base integration for Obsidian vaults:
```lua
return {
  "epwalsh/obsidian.nvim",
  version = "*",
  lazy = true,
  opts = {
    workspaces = {
      { name = "personal", path = "~/04_Backups/0_Sync/Obsidian/Obsidian-Vault" },
    },
  },
}
```

---

### 12. `oil.lua`
File manager that treats directory structures as standard editable buffers:
```lua
return {
  "stevearc/oil.nvim",
  cmd = "Oil",
  keys = {
    { "-", function() require("oil").toggle_float() end, desc = "Toggle Oil floating file manager" },
  },
  opts = { default_file_explorer = true },
}
```

---

### 13. `surround.lua`
Adds, changes, and removes surrounding brackets, quotes, and tags:
```lua
return {
  "kylechui/nvim-surround",
  version = "*",
  keys = { "ys", "ds", "cs", { "S", mode = "x" } },
  opts = {},
}
```

---

### 14. `telescope.lua`
Fuzzy finder for files, live grep, open buffers, and symbols:
```lua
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
    { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
    { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help Tags" },
  },
}
```

---

### 15. `treesitter.lua`
AST syntax parser and highlight engine (supporting both classic `master` and Neovim 0.12 `main` rewrite):
```lua
return {
  "nvim-treesitter/nvim-treesitter",
  event = { "BufReadPost", "BufNewFile" },
  cmd = { "TSUpdate", "TSInstall" },
  build = ":TSUpdate",
  config = function()
    local parsers = { "bash", "go", "javascript", "jsdoc", "lua", "markdown", "markdown_inline", "python", "regex", "typescript", "vim", "vimdoc" }
    local ok, configs = pcall(require, "nvim-treesitter.configs")
    if ok then
      configs.setup({ ensure_installed = parsers, highlight = { enable = true }, indent = { enable = true } })
    else
      local ts = require("nvim-treesitter")
      ts.setup({})
      pcall(ts.install, parsers)
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("TreesitterAutoStart", { clear = true }),
        callback = function(args) pcall(vim.treesitter.start, args.buf) end,
      })
    end
  end,
}
```

---

### 16. `trouble.lua`
Provides a clean, filterable diagnostic drawer and LSP references panel:
```lua
return {
  "folke/trouble.nvim",
  cmd = { "Trouble" },
  dependencies = { "echasnovski/mini.icons" },
  -- <leader>xx: Toggle workspace diagnostics
  -- <leader>xd: Toggle current buffer diagnostics
  -- <leader>cs: Toggle symbols outline
  -- <leader>cl: Toggle LSP references/definitions
  -- <leader>xQ: Toggle quickfix list
}
```

