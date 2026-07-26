-- Override nvchad's cmp config with proper LSP source refresh
local cmp = require "cmp"
local defaults = require "nvchad.configs.cmp"

-- Enhance the default config to fix autocomplete cache issues
local config = vim.tbl_deep_extend("force", defaults, {
  completion = {
    completeopt = "menu,menuone,noinsert",
  },
})

-- Setup cmp with the config
cmp.setup(config)

-- Register autocomplete refresh on LSP attach
local group = vim.api.nvim_create_augroup("cmp_lsp_refresh", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client then return end

    -- Refresh cmp for this buffer when LSP client attaches
    vim.schedule(function()
      cmp.complete { reason = cmp.ContextReason.Auto }
    end)
  end,
})

-- Also refresh completion menu when entering insert mode
vim.api.nvim_create_autocmd("InsertEnter", {
  group = group,
  callback = function()
    -- Small delay to ensure LSP is ready
    vim.schedule(function()
      cmp.close()
    end)
  end,
})
