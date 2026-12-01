local actions = require "diffview.actions"

local function choose_both()
  local view = require("diffview.lib").get_current_view()
  if not view then
    return
  end

  local main = view.cur_layout:get_main_win()
  if not main:is_valid() or not main.file:is_valid() then
    return
  end

  local bufnr = main.file.bufnr
  local _, conflict =
    require("diffview.vcs.utils").parse_conflicts(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), main.id)
  if not conflict then
    return
  end

  -- Diffview's "all" also includes BASE for diff3/zdiff3 markers. Keep only
  -- OURS followed by THEIRS so "both" works the same with every conflict style.
  local lines = vim.list_extend(vim.deepcopy(conflict.ours.content or {}), conflict.theirs.content or {})
  vim.api.nvim_buf_set_lines(bufnr, conflict.first - 1, conflict.last, false, lines)
  vim.api.nvim_win_set_cursor(main.id, { math.min(conflict.first, vim.api.nvim_buf_line_count(bufnr)), 0 })
end

return {
  enhanced_diff_hl = true,
  use_icons = true,
  show_help_hints = true,
  view = {
    default = { winbar_info = true },
    merge_tool = {
      -- OURS and THEIRS above a full-width, editable LOCAL result.
      layout = "diff3_mixed",
      disable_diagnostics = true,
      winbar_info = true,
    },
  },
  file_panel = {
    listing_style = "tree",
    win_config = { position = "left", width = 32 },
  },
  hooks = {
    diff_buf_win_enter = function()
      vim.opt_local.colorcolumn = ""
      vim.opt_local.list = false
      vim.opt_local.relativenumber = false
      vim.opt_local.fillchars:append { diff = "╱" }
    end,
  },
  keymaps = {
    view = {
      -- Keep the existing LSP code-action mapping available.
      ["<leader>ca"] = false,
      { "n", "<leader>mo", actions.conflict_choose "ours", { desc = "Merge: choose ours" } },
      { "n", "<leader>mt", actions.conflict_choose "theirs", { desc = "Merge: choose theirs" } },
      { "n", "<leader>mb", choose_both, { desc = "Merge: keep both (ours, then theirs)" } },
      { "n", "<leader>mB", actions.conflict_choose "base", { desc = "Merge: choose base" } },
      { "n", "<leader>mx", actions.conflict_choose "none", { desc = "Merge: remove conflict contents" } },
      { "n", "<leader>mn", actions.next_conflict, { desc = "Merge: next conflict" } },
      { "n", "<leader>mp", actions.prev_conflict, { desc = "Merge: previous conflict" } },
      { "n", "<leader>me", actions.focus_files, { desc = "Merge: focus file list" } },
      { "n", "<leader>mf", actions.toggle_files, { desc = "Merge: toggle file list" } },
      { "n", "<leader>ml", actions.cycle_layout, { desc = "Merge: cycle layout" } },
      { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Merge: close visual resolver" } },
    },
    file_panel = {
      { "n", "<cr>", actions.focus_entry, { desc = "Open file and focus the editable result" } },
      { "n", "<2-LeftMouse>", actions.focus_entry, { desc = "Open file and focus the editable result" } },
      { "n", "<leader>mn", actions.next_conflict, { desc = "Merge: next conflict" } },
      { "n", "<leader>mp", actions.prev_conflict, { desc = "Merge: previous conflict" } },
      { "n", "<leader>me", actions.focus_files, { desc = "Merge: focus file list" } },
      { "n", "<leader>mf", actions.toggle_files, { desc = "Merge: toggle file list" } },
      { "n", "<leader>ml", actions.cycle_layout, { desc = "Merge: cycle layout" } },
      { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Merge: close visual resolver" } },
    },
    file_history_panel = {
      { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close file history" } },
    },
  },
}
