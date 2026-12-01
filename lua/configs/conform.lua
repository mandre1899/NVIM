local function vue_attribute_args(_, ctx)
  if vim.bo[ctx.buf].filetype == "vue" then
    return { "--single-attribute-per-line", "--bracket-same-line=false" }
  end
  return {}
end

local options = {
  formatters = {
    clang_format = {
      prepend_args = {
        "--style={BasedOnStyle: InheritParentConfig, AllowShortEnumsOnASingleLine: false, AllowShortFunctionsOnASingleLine: None}",
      },
    },
    prettierd = { prepend_args = vue_attribute_args },
    prettier = { prepend_args = vue_attribute_args },
  },

  formatters_by_ft = {
    lua = { "stylua" },
    c = { "clang_format" },
    cpp = { "clang_format" },
    -- Organize imports first; gofumpt has the final say on formatting.
    go = { "goimports", "gofumpt" },
    -- JS/TS: prefer prettierd (daemon) for speed, fallback to prettier
    javascript = { "prettierd", "prettier", stop_after_first = true },
    javascriptreact = { "prettierd", "prettier", stop_after_first = true },
    typescript = { "prettierd", "prettier", stop_after_first = true },
    typescriptreact = { "prettierd", "prettier", stop_after_first = true },
    -- Prettier includes native support for complete Vue SFCs.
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
    mdx = { "prettierd", "prettier", stop_after_first = true },
  },

  default_format_opts = {
    timeout_ms = 3000,
    lsp_format = "fallback",
  },

  -- One save hook gives ESLint fixes a deterministic order before Prettier.
  -- Conform resolves project-local Prettier and respects the project's config.
  format_on_save = function(bufnr)
    if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
      return
    end

    -- Keep save-time fixes and formatting out of active diff/merge panes.
    for _, winid in ipairs(vim.fn.win_findbuf(bufnr)) do
      if vim.wo[winid].diff then
        return
      end
    end

    local eslint = vim.lsp.get_clients({ bufnr = bufnr, name = "eslint" })[1]
    if eslint then
      local result, err = eslint:request_sync("workspace/executeCommand", {
        command = "eslint.applyAllFixes",
        arguments = {
          {
            uri = vim.uri_from_bufnr(bufnr),
            version = vim.lsp.util.buf_versions[bufnr],
          },
        },
      }, 2000, bufnr)
      if err or (result and result.err) then
        vim.notify("ESLint fix on save: " .. vim.inspect(err or result.err), vim.log.levels.WARN)
      end
    end

    return { timeout_ms = 3000, lsp_format = "fallback" }
  end,
}

return options
