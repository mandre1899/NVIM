require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- Save with Ctrl+S
map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>", { desc = "Save file" })

-- ── LSP ──────────────────────────────────────────────────────────────────────
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
map("n", "gi", vim.lsp.buf.implementation, { desc = "Go to implementation" })
map("n", "gr", vim.lsp.buf.references, { desc = "References" })
map("n", "K", vim.lsp.buf.hover, { desc = "Hover documentation" })
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>lf", function()
  require("conform").format { async = true, lsp_fallback = true }
end, { desc = "Format file" })

-- Diagnostics navigation
map("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
map("n", "[d", vim.diagnostic.goto_prev, { desc = "Prev diagnostic" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Show diagnostic" })

-- ── Go ───────────────────────────────────────────────────────────────────────
map("n", "<leader>gt", "<cmd>GoTest<cr>", { desc = "Go: run tests" })
map("n", "<leader>gT", "<cmd>GoTestFile<cr>", { desc = "Go: test file" })
map("n", "<leader>gc", "<cmd>GoCoverage<cr>", { desc = "Go: coverage" })
map("n", "<leader>gi", "<cmd>GoImport<cr>", { desc = "Go: organize imports" })
map("n", "<leader>gfs", "<cmd>GoFillStruct<cr>", { desc = "Go: fill struct" })
map("n", "<leader>gat", "<cmd>GoAddTag<cr>", { desc = "Go: add struct tags" })
map("n", "<leader>gae", "<cmd>GoIfErr<cr>", { desc = "Go: add if err" })

-- ── DAP (Debug) ───────────────────────────────────────────────────────────────
map("n", "<leader>db", "<cmd>DapToggleBreakpoint<cr>", { desc = "Debug: toggle breakpoint" })
map("n", "<leader>dc", "<cmd>DapContinue<cr>", { desc = "Debug: continue" })
map("n", "<leader>do", "<cmd>DapStepOver<cr>", { desc = "Debug: step over" })
map("n", "<leader>di", "<cmd>DapStepInto<cr>", { desc = "Debug: step into" })
map("n", "<leader>dO", "<cmd>DapStepOut<cr>", { desc = "Debug: step out" })
map("n", "<leader>dq", "<cmd>DapTerminate<cr>", { desc = "Debug: terminate" })
map("n", "<leader>du", function()
  require("dapui").toggle()
end, { desc = "Debug: toggle UI" })

-- ── TypeScript ────────────────────────────────────────────────────────────────
map("n", "<leader>to", "<cmd>TSToolsOrganizeImports<cr>", { desc = "TS: organize imports" })
map("n", "<leader>ta", "<cmd>TSToolsAddMissingImports<cr>", { desc = "TS: add missing imports" })
map("n", "<leader>tu", "<cmd>TSToolsRemoveUnusedImports<cr>", { desc = "TS: remove unused imports" })
map("n", "<leader>tf", "<cmd>TSToolsFixAll<cr>", { desc = "TS: fix all" })
map("n", "<leader>tr", "<cmd>TSToolsRenameFile<cr>", { desc = "TS: rename file" })

-- ── Inlay hints toggle ────────────────────────────────────────────────────────
map("n", "<leader>ih", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })

-- ── lsp_lines toggle ─────────────────────────────────────────────────────────
map("n", "<leader>ll", function()
  require("lsp_lines").toggle()
end, { desc = "Toggle lsp_lines" })

