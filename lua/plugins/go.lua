return {
  -- Mason auto-install Go tools
  {
    "williamboman/mason.nvim",
    opts = {
      ensure_installed = {
        "gopls",
        "gofumpt",
        "goimports",
        "golangci-lint",
        "delve", -- Go debugger
      },
    },
  },

  -- Go LSP via mason-lspconfig
  {
    "williamboman/mason-lspconfig.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "gopls" })
    end,
  },

  -- Enhanced Go development
  {
    "ray-x/go.nvim",
    dependencies = {
      "ray-x/guihua.lua",
      "neovim/nvim-lspconfig",
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      require("go").setup({
        go = "go",
        goimports = "gopls",
        gofmt = "gofumpt",
        max_line_len = 120,
        tag_transform = false,
        test_dir = "",
        comment_placeholder = "   ",
        lsp_cfg = true, -- configure gopls
        lsp_gofumpt = true,
        lsp_on_attach = true,
        lsp_keymaps = false, -- use our own mappings
        diagnostic = {
          hdlr = true,
          underline = true,
          virtual_text = { space = 0, prefix = "■" },
          signs = true,
          update_in_insert = false,
        },
        lsp_document_formatting = true,
        -- Disable go.nvim's codelens: it passes a boolean to vim.lsp.codelens.refresh()
        -- which Neovim 0.11+ expects to be a table, causing a BufWritePre error.
        -- Native codelens is enabled separately via autocmd below.
        lsp_codelens = false,
        lsp_inlay_hints = {
          enable = false, -- use native vim.lsp.inlay_hint instead
        },
        gopls_cmd = { "gopls" },
        gopls_remote_auto = true,
        -- Test settings
        test_runner = "go",
        run_in_floaterm = false,
        floaterm = {
          postion = "auto",
          width = 0.45,
          height = 0.98,
          title_colors = "nord",
        },
      })
    end,
    event = { "CmdlineEnter" },
    ft = { "go", "gomod", "gowork", "gotmpl" },
    build = ':lua require("go.install").update_all_sync()',
  },

  -- DAP for debugging
  {
    "mfussenegger/nvim-dap",
    optional = true,
  },

  {
    "leoluz/nvim-dap-go",
    ft = "go",
    dependencies = {
      "mfussenegger/nvim-dap",
      "rcarriga/nvim-dap-ui",
    },
    config = function()
      require("dap-go").setup({
        dap_configurations = {
          {
            type = "go",
            name = "Attach remote",
            mode = "remote",
            request = "attach",
          },
        },
        delve = {
          path = "dlv",
          initialize_timeout_sec = 20,
          port = "${port}",
          args = {},
          build_flags = "",
        },
      })
    end,
  },

  -- DAP UI
  {
    "rcarriga/nvim-dap-ui",
    dependencies = {
      "mfussenegger/nvim-dap",
      "nvim-neotest/nvim-nio",
    },
    config = function()
      local dap = require "dap"
      local dapui = require "dapui"
      dapui.setup()
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end
    end,
  },

  -- Go test UI
  {
    "nvim-neotest/neotest",
    optional = true,
    dependencies = {
      "nvim-neotest/neotest-go",
    },
    opts = {
      adapters = {
        ["neotest-go"] = {
          args = { "-count=1", "-timeout=60s", "-race", "-cover" },
        },
      },
    },
  },
}
