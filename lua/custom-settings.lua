local lspconfig = require("lspconfig")

lspconfig.clangd.setup {
  cmd = { "clangd", "--header-insertion=never" },
  filetypes = { "c", "cpp", "objc", "objcpp" },
}

vim.opt.expandtab = false   -- use real tabs, not spaces
vim.opt.tabstop = 4         -- how wide a tab appears
vim.opt.shiftwidth = 4      -- indentation width
vim.opt.softtabstop = 0     -- make <Tab> insert a real tab

vim.opt.list = true
vim.opt.listchars = {
  tab = "»·",      -- shows tabs as »·
  trail = "·",     -- trailing spaces
  space = "·",     -- normal spaces
  nbsp = "␣",      -- non-breaking space
  eol = "↴",       -- end of line
}
