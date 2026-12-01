require "nvchad.autocmds"

local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

-- Clear the obsolete Git sync autocmd when reloading an existing session.
augroup("git_tree_sync", { clear = true })

-- Resolve merged plugin options so parser installation also includes local additions.
vim.api.nvim_create_user_command("TSInstallAll", function()
  local spec = require("lazy.core.config").plugins["nvim-treesitter"]
  local opts = require("lazy.core.plugin").values(spec, "opts", false)
  require("nvim-treesitter").install(opts.ensure_installed)
end, { force = true })

-- ── Language-specific editing ─────────────────────────────────────────────────
autocmd("FileType", {
  group = augroup("go_indent", { clear = true }),
  pattern = { "go", "gomod", "gowork" },
  callback = function(event)
    vim.bo[event.buf].expandtab = false
    vim.bo[event.buf].tabstop = 4
    vim.bo[event.buf].shiftwidth = 4
    vim.bo[event.buf].softtabstop = 0
  end,
})

autocmd("FileType", {
  group = augroup("web_indent", { clear = true }),
  pattern = { "vue", "html", "css", "scss", "less", "javascript", "javascriptreact", "typescript", "typescriptreact" },
  callback = function(event)
    vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

-- ── General ──────────────────────────────────────────────────────────────────
-- Highlight on yank
autocmd("TextYankPost", {
  group = augroup("highlight_yank", { clear = true }),
  callback = function()
    vim.hl.on_yank { higroup = "IncSearch", timeout = 150 }
  end,
})

-- Close certain windows with q
autocmd("FileType", {
  group = augroup("close_with_q", { clear = true }),
  pattern = {
    "help",
    "lspinfo",
    "man",
    "notify",
    "qf",
    "query",
    "spectre_panel",
    "startuptime",
    "tsplayground",
    "PlenaryTestPopup",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
  end,
})

-- Auto-resize splits on window resize
autocmd("VimResized", {
  group = augroup("resize_splits", { clear = true }),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd "tabdo wincmd ="
    vim.cmd("tabnext " .. current_tab)
  end,
})
