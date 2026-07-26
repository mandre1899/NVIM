local options = {
  formatters_by_ft = {
    lua = { "stylua" },
    -- Go: use gofumpt (stricter gofmt) + goimports for import organization
    go = { "gofumpt", "goimports" },
    -- JS/TS: prefer prettierd (daemon) for speed, fallback to prettier
    javascript = { "prettierd", "prettier", stop_after_first = true },
    javascriptreact = { "prettierd", "prettier", stop_after_first = true },
    typescript = { "prettierd", "prettier", stop_after_first = true },
    typescriptreact = { "prettierd", "prettier", stop_after_first = true },
    -- Vue: prettier with vue plugin
    vue = { "prettierd", "prettier", stop_after_first = true },
    -- Web markup & styles
    html = { "prettierd", "prettier", stop_after_first = true },
    css = { "prettierd", "prettier", stop_after_first = true },
    scss = { "prettierd", "prettier", stop_after_first = true },
    less = { "prettierd", "prettier", stop_after_first = true },
    -- Data formats
    json = { "prettierd", "prettier", stop_after_first = true },
    jsonc = { "prettierd", "prettier", stop_after_first = true },
    yaml = { "prettierd", "prettier", stop_after_first = true },
    -- Markdown
    markdown = { "prettierd", "prettier", stop_after_first = true },
    ["markdown.mdx"] = { "prettierd", "prettier", stop_after_first = true },
  },

  format_on_save = {
    timeout_ms = 500,
    lsp_fallback = true,
  },

  -- Custom formatter options
  formatters = {
    prettier = {
      prepend_args = { "--single-quote", "--jsx-single-quote" },
    },
    prettierd = {
      env = {
        PRETTIERD_DEFAULT_CONFIG = vim.fn.expand "~/.prettierrc",
      },
    },
  },
}

return options
