return {
  -- GitHub Copilot inline autocompletion
  {
    "github/copilot.vim",
    lazy = false,
    init = function()
      -- Keep <Tab> available for nvim-cmp and LuaSnip before Copilot loads.
      vim.g.copilot_no_tab_map = true
    end,
    config = function()
      -- Reserve <C-k> exclusively for accepting Copilot suggestions.
      vim.keymap.set({ "n", "v", "x", "s", "o", "c", "t" }, "<C-k>", "<Nop>", {
        silent = true,
        desc = "Reserved for Copilot",
      })

      local function map_copilot_accept()
        vim.keymap.set("i", "<C-k>", function()
          return vim.fn["copilot#Accept"] "\r"
        end, {
          expr = true,
          replace_keycodes = false,
          desc = "Copilot: accept suggestion",
        })
      end

      map_copilot_accept()

      local group = vim.api.nvim_create_augroup("copilot_accept_mapping", { clear = true })
      vim.api.nvim_create_autocmd("InsertEnter", {
        group = group,
        callback = function()
          vim.schedule(map_copilot_accept)
        end,
      })
    end,
  },

  {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd = "ConformInfo",
    opts = require "configs.conform",
  },

  -- Load capabilities and Mason's PATH before enabling any language server.
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    event = false,
    dependencies = {
      "mason-org/mason.nvim",
      "hrsh7th/cmp-nvim-lsp",
      "b0o/schemastore.nvim",
      "yioneko/nvim-vtsls",
    },
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- Keep the tree's Git decorations current after external Git commands.
  {
    "nvim-tree/nvim-tree.lua",
    opts = function(_, opts)
      opts.filesystem_watchers = opts.filesystem_watchers or {}
      opts.filesystem_watchers.enable = true
      opts.git = opts.git or {}
      opts.git.enable = true
    end,
  },

  -- Treesitter: syntax highlighting for all supported languages
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    cmd = false,
    event = false,
    build = ":TSUpdate",
    opts = {
      ensure_installed = {
        "vim",
        "lua",
        "vimdoc",
        "html",
        "css",
        "c",
        "cpp",
        "cmake",
        "go",
        "gomod",
        "gowork",
        "gosum",
        "typescript",
        "tsx",
        "javascript",
        "jsdoc",
        "vue",
        "json",
        "yaml",
        "toml",
        "bash",
        "markdown",
        "markdown_inline",
        "regex",
        "scss",
        "sql",
      },
    },
    config = function(plugin, opts)
      vim.opt.rtp:prepend(plugin.dir .. "/runtime")
      local treesitter = require "nvim-treesitter"
      treesitter.setup { install_dir = vim.fn.stdpath "data" .. "/site" }
      vim.treesitter.language.register("json", "jsonc")
      if vim.fn.executable "tree-sitter" == 1 then
        treesitter.install(opts.ensure_installed)
      end
    end,
  },
}
