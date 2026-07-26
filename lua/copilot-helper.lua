-- Copilot helper for processing comments as prompts
local M = {}

-- Get comment character for the current filetype
local function get_comment_marker()
  local ft = vim.bo.filetype
  local markers = {
    lua = "--",
    python = "#",
    javascript = "//",
    typescript = "//",
    tsx = "//",
    jsx = "//",
    go = "//",
    c = "//",
    cpp = "//",
    java = "//",
    rust = "//",
    vim = '"',
    sh = "#",
    bash = "#",
    zsh = "#",
    html = "<!--",
    css = "/*",
    scss = "//",
    svelte = "<!--",
  }
  return markers[ft] or "#"
end

-- Extract comment text from current line
local function extract_comment()
  local line = vim.fn.getline "."
  local marker = get_comment_marker()

  -- Remove leading whitespace
  line = line:gsub("^%s+", "")

  -- Check if line starts with comment marker
  if line:sub(1, #marker) == marker then
    local comment_text = line:sub(#marker + 1)
    comment_text = comment_text:gsub("^%s+", "") -- Remove leading whitespace after marker
    return comment_text
  end

  return nil
end

-- Send comment to Copilot as prompt
function M.comment_to_prompt()
  local comment = extract_comment()

  if not comment or comment == "" then
    vim.notify("No comment found on this line!", vim.log.levels.WARN)
    return
  end

  -- Trigger Copilot with the comment as context
  -- This uses Copilot's command to open the chat with the prompt
  vim.cmd("Copilot")

  -- Add a small delay, then insert the comment as the prompt
  vim.schedule(function()
    local keys = vim.api.nvim_replace_termcodes(comment .. "<CR>", true, false, true)
    vim.api.nvim_feedkeys(keys, "m", false)
  end)
end

-- Simpler approach: Just copy comment to clipboard and notify
function M.comment_to_copilot_chat()
  local comment = extract_comment()

  if not comment or comment == "" then
    vim.notify("No comment found on this line!", vim.log.levels.WARN)
    return
  end

  -- Copy to clipboard
  vim.fn.setreg("+", comment)
  vim.notify("Comment copied: " .. comment .. "\nPress: Copilot + /chat", vim.log.levels.INFO)
end

return M
