return {
  -- Trouble: a pretty diagnostics panel
  {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = "Trouble",
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>",                              desc = "Diagnostics (Trouble)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",                 desc = "Buffer Diagnostics (Trouble)" },
      { "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>",                      desc = "Symbols (Trouble)" },
      { "<leader>cl", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",       desc = "LSP Definitions (Trouble)" },
      { "<leader>xL", "<cmd>Trouble loclist toggle<cr>",                                  desc = "Location List (Trouble)" },
      { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>",                                   desc = "Quickfix List (Trouble)" },
    },
    opts = {
      modes = {
        diagnostics = {
          auto_open = false,
          auto_close = false,
          preview = {
            type = "split",
            relative = "win",
            position = "right",
            size = 0.3,
          },
        },
      },
    },
  },

  -- Todo comments: highlight TODO, FIXME, HACK, etc.
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    event = { "BufReadPre", "BufNewFile" },
    keys = {
      { "<leader>xt", "<cmd>Trouble todo toggle<cr>",                                              desc = "Todo (Trouble)" },
      { "<leader>xT", "<cmd>Trouble todo toggle filter = {tag = {TODO,FIX,FIXME}}<cr>",           desc = "Todo/Fix/Fixme (Trouble)" },
      { "]t",         function() require("todo-comments").jump_next() end,                         desc = "Next todo comment" },
      { "[t",         function() require("todo-comments").jump_prev() end,                         desc = "Prev todo comment" },
    },
    opts = {
      signs = true,
      sign_priority = 8,
      keywords = {
        FIX  = { icon = " ", color = "error",   alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
        TODO = { icon = " ", color = "info" },
        HACK = { icon = " ", color = "warning" },
        WARN = { icon = " ", color = "warning", alt = { "WARNING", "XXX" } },
        PERF = { icon = " ",                   alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
        NOTE = { icon = " ", color = "hint",   alt = { "INFO" } },
        TEST = { icon = "⏲ ", color = "test",  alt = { "TESTING", "PASSED", "FAILED" } },
      },
    },
  },

  -- nvim-lint: async linting that supplements LSP diagnostics
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local lint = require "lint"

      lint.linters_by_ft = {
        javascript      = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescript      = { "typescriptreact" and "eslint_d" or "eslint_d" },
        typescriptreact = { "eslint_d" },
        vue             = { "eslint_d" },
        go              = { "golangcilint" },
      }

      -- Only run linters that are actually installed
      local function try_lint_safe()
        local names = lint._resolve_linter_by_ft(vim.bo.filetype)
        local available = vim.tbl_filter(function(name)
          return lint.linters[name] ~= nil
            and (vim.fn.executable(lint.linters[name].cmd or name) == 1)
        end, names)
        if #available > 0 then
          lint.try_lint(available)
        end
      end

      local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })
      vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave", "BufEnter" }, {
        group = lint_augroup,
        callback = try_lint_safe,
      })
    end,
  },

  -- lsp_lines: show diagnostics as virtual lines (much more readable)
  {
    "https://git.sr.ht/~whynothugo/lsp_lines.nvim",
    event = "LspAttach",
    config = function()
      require("lsp_lines").setup()
      -- lsp_lines replaces virtual_text; start with only-current-line mode
      vim.diagnostic.config {
        virtual_text  = false,
        virtual_lines = { only_current_line = true },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN]  = " ",
            [vim.diagnostic.severity.HINT]  = "󰠠 ",
            [vim.diagnostic.severity.INFO]  = " ",
          },
        },
        underline        = true,
        update_in_insert = false,
        severity_sort    = true,
        float = {
          focusable = false,
          style     = "minimal",
          border    = "rounded",
          source    = "always",
          header    = "",
          prefix    = "",
        },
      }
    end,
  },
}
