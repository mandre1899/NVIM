require("nvchad.configs.lspconfig").defaults()

-- ── Configure diagnostic display ─────────────────────────────────────────────
vim.diagnostic.config {
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN]  = " ",
      [vim.diagnostic.severity.HINT]  = "󰠠 ",
      [vim.diagnostic.severity.INFO]  = " ",
    },
  },
  underline = true,
  update_in_insert = false,
  virtual_text = {
    spacing = 4,
    source = "if_many",
    prefix = "●",
  },
  float = {
    focusable = false,
    style = "minimal",
    border = "rounded",
    source = "always",
    header = "",
    prefix = "",
  },
}

-- ── Go (gopls) ────────────────────────────────────────────────────────────────
-- go.nvim manages test/struct/tag tools but NOT LSP (lsp_cfg=false) to avoid
-- its broken codelens code in Neovim 0.11. We configure gopls here directly.
vim.lsp.config("gopls", {
  settings = {
    gopls = {
      analyses = {
        useany = true,
        unusedvariable = true,
        shadow = false,
      },
      -- Disable codelenses that would trigger go.nvim's broken refresh path
      codelenses = {
        generate = false,
        gc_details = false,
        test = false,
        tidy = false,
        vendor = false,
      },
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        compositeLiteralTypes = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
      usePlaceholders = true,
      completeUnimported = true,
      staticcheck = true,
      gofumpt = true,
      matcher = "Fuzzy",
    },
  },
})

-- ── Basic servers (use defaults) ──────────────────────────────────────────────
-- html, cssls have no special config needed
local basic_servers = { "html", "cssls" }
vim.lsp.enable(basic_servers)

-- ── CSS / SCSS ────────────────────────────────────────────────────────────────
vim.lsp.config("cssls", {
  settings = {
    css = {
      validate = true,
      lint = { unknownAtRules = "ignore" },
    },
    scss = {
      validate = true,
      lint = { unknownAtRules = "ignore" },
    },
    less = { validate = true },
  },
})

-- ── Tailwind CSS ─────────────────────────────────────────────────────────────
vim.lsp.config("tailwindcss", {
  filetypes = {
    "html", "css", "scss",
    "javascript", "javascriptreact",
    "typescript", "typescriptreact",
    "vue",
  },
  settings = {
    tailwindCSS = {
      experimental = {
        classRegex = {
          { "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
          { "cx\\(([^)]*)\\)",  "(?:'|\"|`)([^']*)(?:'|\"|`)" },
          { "tv\\(([^)]*)\\)",  "[\"'`]([^\"'`]*).*?[\"'`]" },
        },
      },
      validate = true,
    },
  },
})

-- ── Emmet ─────────────────────────────────────────────────────────────────────
vim.lsp.config("emmet_language_server", {
  filetypes = {
    "html", "css", "scss",
    "javascript", "javascriptreact",
    "typescript", "typescriptreact",
    "vue",
  },
  init_options = {
    html = {
      options = {
        ["bem.enabled"] = true,
      },
    },
  },
})

-- ── JSON ──────────────────────────────────────────────────────────────────────
vim.lsp.config("jsonls", {
  settings = {
    json = {
      validate = { enable = true },
      -- schemas will be populated by schemastore when it loads
    },
  },
  on_attach = function(client, bufnr)
    -- Try to add schemastore schemas if available
    local ok, schemastore = pcall(require, "schemastore")
    if ok then
      client.config.settings.json.schemas = schemastore.json.schemas()
      client.notify("workspace/didChangeConfiguration", { settings = client.config.settings })
    end
  end,
})

-- ── YAML ──────────────────────────────────────────────────────────────────────
vim.lsp.config("yamlls", {
  settings = {
    yaml = {
      schemaStore = { enable = false, url = "" },
      validate = true,
      hover = true,
      completion = true,
    },
  },
  on_attach = function(client, _)
    local ok, schemastore = pcall(require, "schemastore")
    if ok then
      client.config.settings.yaml.schemas = schemastore.yaml.schemas()
      client.notify("workspace/didChangeConfiguration", { settings = client.config.settings })
    end
  end,
})

-- ── ESLint ────────────────────────────────────────────────────────────────────
vim.lsp.config("eslint", {
  settings = {
    packageManager = "npm",
    experimental = { useFlatConfig = false },
  },
  on_attach = function(_, bufnr)
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = bufnr,
      command = "EslintFixAll",
    })
  end,
})

-- ── Stylelint ────────────────────────────────────────────────────────────────
vim.lsp.config("stylelint_lsp", {
  filetypes = { "css", "less", "scss", "vue" },
})

-- ── Volar (Vue) ───────────────────────────────────────────────────────────────
vim.lsp.config("volar", {
  filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
  init_options = {
    vue = {
      hybridMode = false,
    },
  },
})

-- Enable all configured servers (mason-lspconfig handles ts_ls, eslint, etc. via automatic_enable)
vim.lsp.enable {
  "gopls",
  "cssls",
  "html",
  "tailwindcss",
  "emmet_language_server",
  "jsonls",
  "yamlls",
  "eslint",
  "stylelint_lsp",
  "volar",
}

-- ts_ls is intentionally NOT enabled here: typescript-tools.nvim manages
-- the TypeScript LSP client to avoid duplicate clients on TS/JS/Vue files.

-- read :h vim.lsp.config for changing options of lsp servers
