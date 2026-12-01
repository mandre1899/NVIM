require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

local typescript_clients = {
  ["typescript-tools"] = true,
  ts_ls = true,
  vtsls = true,
}

local function pick_lsp_response(responses)
  local fallback

  for client_id, response in pairs(responses or {}) do
    local result = response.result
    local has_result = result ~= nil and (type(result) ~= "table" or not vim.tbl_isempty(result))
    if has_result then
      fallback = fallback or { client_id = client_id, result = result }
      local client = vim.lsp.get_client_by_id(client_id)
      if client and typescript_clients[client.name] then
        return result, client_id
      end
    end
  end

  return fallback and fallback.result, fallback and fallback.client_id
end

local function read_uri_lines(uri)
  local path = vim.uri_to_fname(uri)
  local bufnr = vim.fn.bufnr(path)

  if bufnr > 0 and vim.api.nvim_buf_is_loaded(bufnr) then
    return vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  end

  local ok, lines = pcall(vim.fn.readfile, path)
  return ok and lines or nil
end

local function declaration_start(line)
  if not line then
    return
  end

  local text = vim.trim(line)
  return text:match "^interface%s+"
    or text:match "^export%s+interface%s+"
    or text:match "^declare%s+interface%s+"
    or text:match "^export%s+declare%s+interface%s+"
    or text:match "^type%s+"
    or text:match "^export%s+type%s+"
    or text:match "^class%s+"
    or text:match "^export%s+class%s+"
end

local function extract_type_declaration(lines, type_line)
  local start_line
  for line = type_line + 1, math.max(1, type_line - 50), -1 do
    if declaration_start(lines[line]) then
      start_line = line
      break
    end
  end

  if not start_line then
    return
  end

  local declaration = {}
  local depth = 0
  local opened = false
  local quote
  local block_comment = false

  for line = start_line, math.min(#lines, start_line + 100) do
    local text = lines[line]
    local index = 1

    while index <= #text do
      local char = text:sub(index, index)
      local next_char = text:sub(index + 1, index + 1)

      if block_comment then
        if char == "*" and next_char == "/" then
          block_comment = false
          index = index + 2
        else
          index = index + 1
        end
      elseif quote then
        if char == "\\" then
          index = index + 2
        elseif char == quote then
          quote = nil
          index = index + 1
        else
          index = index + 1
        end
      elseif char == "/" and next_char == "/" then
        break
      elseif char == "/" and next_char == "*" then
        block_comment = true
        index = index + 2
      elseif char == "'" or char == '"' or char == "`" then
        quote = char
        index = index + 1
      elseif char == "{" then
        depth = depth + 1
        opened = true
        index = index + 1
      elseif char == "}" and opened then
        depth = depth - 1
        index = index + 1
        if depth == 0 then
          declaration[#declaration + 1] = text
          return declaration
        end
      else
        index = index + 1
      end
    end

    declaration[#declaration + 1] = text
  end
end

local function hover_with_type_details()
  local bufnr = vim.api.nvim_get_current_buf()
  local supported_filetypes = {
    javascript = true,
    javascriptreact = true,
    typescript = true,
    typescriptreact = true,
    vue = true,
  }

  if not supported_filetypes[vim.bo[bufnr].filetype] then
    return vim.lsp.buf.hover()
  end

  local winid = vim.api.nvim_get_current_win()
  local cursor = vim.api.nvim_win_get_cursor(winid)
  local changedtick = vim.api.nvim_buf_get_changedtick(bufnr)
  local function still_current()
    return vim.api.nvim_win_is_valid(winid)
      and vim.api.nvim_get_current_win() == winid
      and vim.api.nvim_win_get_buf(winid) == bufnr
      and vim.api.nvim_buf_get_changedtick(bufnr) == changedtick
      and vim.deep_equal(vim.api.nvim_win_get_cursor(winid), cursor)
  end

  local function params(client)
    return vim.lsp.util.make_position_params(winid, client.offset_encoding)
  end

  -- Preserve expanded type hovers without blocking the editor on two LSP requests.
  vim.lsp.buf_request_all(bufnr, "textDocument/hover", params, function(responses)
    if not still_current() then
      return
    end
    local hover_result, hover_client_id = pick_lsp_response(responses)
    if not hover_result or not hover_result.contents then
      return vim.lsp.buf.hover()
    end

    local function show(result)
      if still_current() then
        vim.lsp.handlers.hover(nil, result, {
          bufnr = bufnr,
          client_id = hover_client_id,
          method = "textDocument/hover",
        }, { border = "rounded", max_width = 100, max_height = 30 })
      end
    end

    local hover_lines = vim.lsp.util.convert_input_to_markdown_lines(hover_result.contents)
    local hover_text = table.concat(hover_lines, "\n")
    local is_variable = hover_text:match "const%s+[%w_$]+"
      or hover_text:match "let%s+[%w_$]+"
      or hover_text:match "var%s+[%w_$]+"

    if not is_variable then
      return show(hover_result)
    end

    vim.lsp.buf_request_all(bufnr, "textDocument/typeDefinition", params, function(type_responses)
      if not still_current() then
        return
      end
      local type_result = pick_lsp_response(type_responses)
      local location = type(type_result) == "table" and (type_result[1] or type_result)
      local uri = location and (location.uri or location.targetUri)
      local range = location and (location.targetSelectionRange or location.range)
      local lines = uri and read_uri_lines(uri)
      local declaration = lines and range and extract_type_declaration(lines, range.start.line)
      if not declaration then
        return show(hover_result)
      end

      vim.list_extend(hover_lines, { "", "**Type definition**", "", "```typescript" })
      vim.list_extend(hover_lines, declaration)
      vim.list_extend(hover_lines, { "```" })
      show { contents = table.concat(hover_lines, "\n") }
    end)
  end)
end

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")
map("n", "<leader>e", "<cmd>NvimTreeFocus<cr><cmd>NvimTreeRefresh<cr>", { desc = "Focus and refresh file tree" })

-- Save with Ctrl+S
map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>", { desc = "Save file" })

-- ── LSP ──────────────────────────────────────────────────────────────────────
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
map("n", "gi", vim.lsp.buf.implementation, { desc = "Go to implementation" })
map("n", "gy", vim.lsp.buf.type_definition, { desc = "Go to type definition" })
map("n", "gr", vim.lsp.buf.references, { desc = "References" })
map("n", "K", hover_with_type_details, { desc = "Hover documentation / expand type" })
map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>ce", "<cmd>LspEslintFixAll<cr>", { desc = "ESLint: fix all" })
map("i", "<C-g><C-s>", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
map({ "n", "x" }, "<leader>lf", function()
  require("conform").format { async = true }
end, { desc = "Format file or selection" })
map("n", "<leader>uf", function()
  vim.b.disable_autoformat = not vim.b.disable_autoformat
  vim.notify("Format on save: " .. (vim.b.disable_autoformat and "off" or "on"))
end, { desc = "Toggle format on save (buffer)" })

-- Diagnostics navigation
map("n", "]d", function()
  vim.diagnostic.jump { count = 1, float = true }
end, { desc = "Next diagnostic" })
map("n", "[d", function()
  vim.diagnostic.jump { count = -1, float = true }
end, { desc = "Prev diagnostic" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Show diagnostic" })

-- ── Go ───────────────────────────────────────────────────────────────────────
map("n", "<leader>gt", "<cmd>GoTest<cr>", { desc = "Go: run tests" })
map("n", "<leader>gT", "<cmd>GoTestFile<cr>", { desc = "Go: test file" })
map("n", "<leader>gn", "<cmd>GoTestFunc<cr>", { desc = "Go: test nearest function" })
map("n", "<leader>gc", "<cmd>GoCoverage<cr>", { desc = "Go: coverage" })
map("n", "<leader>gi", "<cmd>GoImport<cr>", { desc = "Go: organize imports" })
map("n", "<leader>gfd", "<cmd>GoCmt<cr>", { desc = "Go: add function description template" })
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

-- ── TypeScript / Vue ──────────────────────────────────────────────────────────
map("n", "<leader>to", "<cmd>VtsExec organize_imports<cr>", { desc = "TS/Vue: organize imports" })
map("n", "<leader>ta", "<cmd>VtsExec add_missing_imports<cr>", { desc = "TS/Vue: add missing imports" })
map("n", "<leader>tu", "<cmd>VtsExec remove_unused_imports<cr>", { desc = "TS/Vue: remove unused imports" })
map("n", "<leader>tf", "<cmd>VtsExec fix_all<cr>", { desc = "TS/Vue: fix all" })
map("n", "<leader>tr", "<cmd>VtsExec rename_file<cr>", { desc = "TS/Vue: rename file and update imports" })
map("n", "<leader>tc", "<cmd>VtsExec goto_project_config<cr>", { desc = "TS/Vue: open tsconfig" })
map("n", "gS", "<cmd>VtsExec goto_source_definition<cr>", { desc = "TS/Vue: go to source definition" })

-- ── Inlay hints toggle ────────────────────────────────────────────────────────
map("n", "<leader>ih", function()
  local bufnr = vim.api.nvim_get_current_buf()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = bufnr }, { bufnr = bufnr })
end, { desc = "Toggle inlay hints" })

-- ── Native diagnostic lines toggle ────────────────────────────────────────────
map("n", "<leader>ll", function()
  local enabled = vim.diagnostic.config().virtual_lines
  vim.diagnostic.config {
    virtual_lines = not enabled and { current_line = true } or false,
    virtual_text = enabled and { spacing = 4, source = "if_many" } or false,
  }
end, { desc = "Toggle diagnostic lines / inline text" })
