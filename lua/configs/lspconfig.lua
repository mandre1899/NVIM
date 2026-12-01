require("nvchad.configs.lspconfig").defaults()

vim.lsp.config("*", {
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
  -- Preserve semantic highlighting; NvChad's default on_init disables it.
  on_init = function() end,
})

-- Neovim 0.12's native :lsp command makes nvim-lspconfig skip this alias.
if vim.fn.exists ":LspInfo" ~= 2 then
  vim.api.nvim_create_user_command("LspInfo", "checkhealth vim.lsp", {
    desc = "Show LSP status",
  })
end

-- ── Configure diagnostic display ─────────────────────────────────────────────
vim.diagnostic.config {
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.HINT] = "󰠠 ",
      [vim.diagnostic.severity.INFO] = " ",
    },
  },
  underline = true,
  update_in_insert = false,
  virtual_text = false,
  virtual_lines = { current_line = true },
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
-- go.nvim provides test/struct/tag tools; native LSP owns the gopls client.
vim.lsp.config("gopls", {
  settings = {
    gopls = {
      analyses = {
        unusedparams = true,
      },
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
      semanticTokens = true,
      matcher = "Fuzzy",
      directoryFilters = { "-node_modules", "-.git" },
    },
  },
})

-- ── C / C++ ──────────────────────────────────────────────────────────────────
local clangd_fallback_flags = { "-std=c++17" }
local qtpaths = vim.fn.exepath "qtpaths6"
if qtpaths == "" then
  qtpaths = vim.fn.exepath "qtpaths"
end

if qtpaths ~= "" then
  local function qt_path(name)
    return vim.trim(vim.fn.system { qtpaths, "--query", name })
  end

  local qt_headers = qt_path "QT_INSTALL_HEADERS"
  local qt_libs = qt_path "QT_INSTALL_LIBS"
  local qt_modules = { "QtCore", "QtGui", "QtWidgets" }

  if vim.v.shell_error == 0 and qt_headers ~= "" and qt_libs ~= "" then
    vim.list_extend(clangd_fallback_flags, { "-DQT_CORE_LIB", "-DQT_GUI_LIB", "-DQT_WIDGETS_LIB" })

    for _, module in ipairs(qt_modules) do
      local framework_headers = vim.fs.joinpath(qt_libs, module .. ".framework", "Headers")
      local module_headers = vim.fs.joinpath(qt_headers, module)
      local include_path = vim.uv.fs_stat(framework_headers) and framework_headers or module_headers
      if vim.uv.fs_stat(include_path) then
        table.insert(clangd_fallback_flags, "-I" .. include_path)
      end
    end

    if vim.uv.fs_stat(vim.fs.joinpath(qt_libs, "QtWidgets.framework")) then
      table.insert(clangd_fallback_flags, "-F" .. qt_libs)
    else
      table.insert(clangd_fallback_flags, "-I" .. qt_headers)
    end
  end
end

vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
    "--header-insertion=iwyu",
    "--function-arg-placeholders=true",
  },
  init_options = {
    fallbackFlags = clangd_fallback_flags,
  },
})

-- ── HTML ─────────────────────────────────────────────────────────────────────
vim.lsp.config("html", {
  settings = { html = { suggest = { html5 = true } } },
})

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
    "html",
    "css",
    "scss",
    "less",
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "vue",
  },
  settings = {
    tailwindCSS = {
      classFunctions = { "clsx", "cn", "cva", "cx", "tv" },
      experimental = {
        classRegex = {
          { "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
          { "cx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
          { "tv\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
        },
      },
      validate = true,
    },
  },
})

-- ── Emmet ─────────────────────────────────────────────────────────────────────
vim.lsp.config("emmet_language_server", {
  filetypes = {
    "html",
    "css",
    "scss",
    "less",
    "javascriptreact",
    "typescriptreact",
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
      schemas = require("schemastore").json.schemas(),
    },
  },
})

-- ── YAML ──────────────────────────────────────────────────────────────────────
vim.lsp.config("yamlls", {
  settings = {
    yaml = {
      schemaStore = { enable = false, url = "" },
      schemas = require("schemastore").yaml.schemas(),
      validate = true,
      hover = true,
      completion = true,
    },
  },
})

-- ── ESLint ────────────────────────────────────────────────────────────────────
vim.lsp.config("eslint", {
  settings = {
    -- Let the project's ESLint version select flat or legacy config.
    workingDirectory = { mode = "auto" },
    format = false,
  },
})

-- ── Stylelint ────────────────────────────────────────────────────────────────
vim.lsp.config("stylelint_lsp", {
  filetypes = { "css", "less", "scss", "vue" },
  settings = {
    stylelint = { validate = { "css", "less", "scss", "vue" } },
  },
})

-- ── Vue + TypeScript ──────────────────────────────────────────────────────────
-- A shared TypeScript project powers .ts/.js and Vue <script> blocks, component
-- imports, props, and template expressions. vue_ls owns embedded HTML/CSS.
local vue_language_server_path = require("mason.settings").current.install_root_dir
  .. "/packages/vue-language-server/node_modules/@vue/language-server"

local vue_typescript_plugin = {
  name = "@vue/typescript-plugin",
  location = vue_language_server_path,
  languages = { "vue" },
  configNamespace = "typescript",
  enableForWorkspaceTypeScriptVersions = true,
}

local typescript_settings = {
  updateImportsOnFileMove = { enabled = "always" },
  suggest = {
    autoImports = true,
    completeFunctionCalls = true,
    includeAutomaticOptionalChainCompletions = true,
  },
  preferences = {
    includePackageJsonAutoImports = "on",
    importModuleSpecifier = "shortest",
  },
  inlayHints = {
    parameterNames = {
      enabled = "literals",
      suppressWhenArgumentMatchesName = true,
    },
    parameterTypes = { enabled = true },
    variableTypes = {
      enabled = false,
      suppressWhenTypeMatchesName = true,
    },
    propertyDeclarationTypes = { enabled = false },
    functionLikeReturnTypes = { enabled = true },
    enumMemberValues = { enabled = true },
  },
}

vim.lsp.config("vtsls", {
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, { "pnpm-lock.yaml", "yarn.lock", "package-lock.json", "bun.lock", "bun.lockb" })
      or vim.fs.root(bufnr, { "tsconfig.json", "jsconfig.json", "package.json", ".git" })
      or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
    local deno_root = vim.fs.root(bufnr, { "deno.json", "deno.jsonc", "deno.lock" })
    if root and not (deno_root and #deno_root >= #root) then
      on_dir(root)
    end
  end,
  settings = {
    typescript = typescript_settings,
    javascript = vim.deepcopy(typescript_settings),
    vtsls = {
      autoUseWorkspaceTsdk = true,
      enableMoveToFileCodeAction = true,
      experimental = {
        completion = {
          enableServerSideFuzzyMatch = true,
        },
      },
      tsserver = {
        globalPlugins = { vue_typescript_plugin },
      },
    },
  },
})

vim.lsp.config("vue_ls", {
  filetypes = { "vue" },
  -- Keep nvim-lspconfig's on_init: it installs the tsserver/request bridge.
  on_attach = function(client)
    client.server_capabilities.inlayHintProvider = false
  end,
})

local lsp_group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
  group = lsp_group,
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client then
      return
    end

    if vim.tbl_contains({ "vtsls", "vue_ls", "eslint", "stylelint_lsp" }, client.name) then
      -- Prettier owns web formatting; lint fixes run before it in Conform.
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end

    if client.name == "clangd" then
      vim.keymap.set("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", {
        buffer = args.buf,
        desc = "C/C++: switch source/header",
      })
    end

    if
      vim.tbl_contains({ "gopls", "vtsls", "clangd" }, client.name) and client:supports_method "textDocument/inlayHint"
    then
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
    end
  end,
})

vim.api.nvim_set_hl(0, "@lsp.type.component", { link = "@type", default = true })

-- This is the sole activation list; installing other Mason tools won't start them.
vim.lsp.enable {
  "clangd",
  "gopls",
  "cssls",
  "html",
  "tailwindcss",
  "emmet_language_server",
  "jsonls",
  "yamlls",
  "eslint",
  "stylelint_lsp",
  "vtsls",
  "vue_ls",
}
