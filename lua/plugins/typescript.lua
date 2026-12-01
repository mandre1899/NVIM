return {
  -- Refactors, source definitions, and file renames for both TS and Vue.
  {
    "yioneko/nvim-vtsls",
    lazy = true,
  },

  -- Enhanced completion with snippets + signature help
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-nvim-lsp-signature-help",
      "hrsh7th/cmp-copilot",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
      "rafamadriz/friendly-snippets",
    },
    config = function()
      local cmp = require "cmp"
      local luasnip = require "luasnip"
      local defaults = require "nvchad.configs.cmp"

      require("luasnip.loaders.from_vscode").lazy_load()
      luasnip.filetype_extend("vue", { "html", "javascript", "typescript", "css" })

      cmp.setup(vim.tbl_deep_extend("force", defaults, {
        preselect = cmp.PreselectMode.None,
        completion = { completeopt = "menu,menuone,noinsert,noselect" },
        performance = {
          debounce = 30,
          fetching_timeout = 1000,
        },

        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },

        mapping = cmp.mapping.preset.insert {
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-n>"] = cmp.mapping.select_next_item(),
          ["<C-p>"] = cmp.mapping.select_prev_item(),
          ["<C-d>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<CR>"] = cmp.mapping.confirm { select = false },
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        },

        sources = cmp.config.sources({
          { name = "nvim_lsp", priority = 1000 },
          { name = "copilot", priority = 900 },
          { name = "luasnip", priority = 750 },
          { name = "nvim_lsp_signature_help" },
          { name = "nvim_lua" },
          { name = "path", priority = 500 },
        }, {
          { name = "buffer", priority = 250 },
        }),

        formatting = {
          format = function(entry, vim_item)
            vim_item = defaults.formatting.format(entry, vim_item)
            vim_item.menu = ({
              nvim_lsp = "[LSP]",
              copilot = "[Copilot]",
              luasnip = "[Snip]",
              buffer = "[Buf]",
              path = "[Path]",
              nvim_lua = "[Lua]",
              nvim_lsp_signature_help = "[Signature]",
            })[entry.source.name]
            return vim_item
          end,
        },

        experimental = {
          ghost_text = false, -- Copilot already provides inline suggestions.
        },
      }))
    end,
  },
}
