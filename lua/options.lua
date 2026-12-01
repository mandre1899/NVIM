require "nvchad.options"

-- add yours here!

local o = vim.o
local opt = vim.opt

-- Line numbers
o.number = true
o.relativenumber = true
o.cursorline = true
-- o.cursorlineopt = 'both' -- to enable cursorline!

-- Indentation
o.tabstop = 2
o.shiftwidth = 2
o.expandtab = true
o.softtabstop = 2
o.smartindent = true
o.autoindent = true

-- Search
o.ignorecase = true
o.smartcase = true
o.hlsearch = true
o.incsearch = true

-- UI
o.termguicolors = true
o.signcolumn = "yes"
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.colorcolumn = "120"
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldlevel = 99

-- Files
o.swapfile = false
o.backup = false
o.undofile = true

-- Performance
o.updatetime = 200
o.timeoutlen = 300

-- Split behavior
o.splitright = true
o.splitbelow = true

-- Completion
o.completeopt = "menuone,noinsert,noselect"
o.pumheight = 10

-- Show whitespace characters
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Better diffs
opt.diffopt:append "linematch:60"

-- Don't show the mode since we have a status line
o.showmode = false
