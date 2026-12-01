local M = {}
local running = false

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = "PR conflicts" })
end

function M.resolve()
  if running then
    notify "A PR conflict operation is already running"
    return
  end

  local buffer = require("octo.utils").get_current_buffer()
  local review = require("octo.reviews").get_current_review()
  local pr = buffer and buffer:isPullRequest() and buffer or review and review.pull_request
  local cwd = vim.fn.getcwd()
  running = true

  -- Keep network operations asynchronous while expressing the Git steps in order.
  local thread
  local function resume(...)
    local ok, err = coroutine.resume(thread, ...)
    if not ok or coroutine.status(thread) == "dead" then
      running = false
    end
    if not ok then
      notify(tostring(err), vim.log.levels.ERROR)
    end
  end

  local function run(args, allow_failure)
    vim.system(args, { cwd = cwd, text = true }, vim.schedule_wrap(resume))
    local result = coroutine.yield()
    if result.code ~= 0 and not allow_failure then
      error(table.concat(args, " ") .. "\n" .. (result.stderr or "") .. (result.stdout or ""), 0)
    end
    return vim.trim(result.stdout or ""), result
  end

  local function git(...)
    return run(vim.list_extend({ "git" }, { ... }))
  end

  local function check_buffers()
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
      if vim.bo[bufnr].modified and vim.bo[bufnr].buftype == "" then
        error("Save your modified file buffers before resolving PR conflicts", 0)
      end
    end
  end

  thread = coroutine.create(function()
    check_buffers()
    cwd = git("rev-parse", "--show-toplevel")
    for _, state in ipairs {
      "MERGE_HEAD",
      "rebase-merge",
      "rebase-apply",
      "CHERRY_PICK_HEAD",
      "REVERT_HEAD",
      "sequencer",
    } do
      local path = git("rev-parse", "--path-format=absolute", "--git-path", state)
      if vim.uv.fs_stat(path) then
        error("Finish or abort the current Git operation first; use <leader>mm to reopen its resolver", 0)
      end
    end
    if git("status", "--porcelain") ~= "" then
      error("Commit or stash working-tree changes before resolving PR conflicts", 0)
    end

    local args = { "gh", "pr", "view" }
    if pr then
      vim.list_extend(args, { tostring(pr.number), "--repo", pr.repo })
    end
    vim.list_extend(args, { "--json", "url,state,baseRefName,headRefOid" })
    local json = run(args)
    local data = vim.json.decode(json)
    if data.state ~= "OPEN" then
      error("This pull request is not open", 0)
    end
    local repo_url = data.url:match "^(https://.-)/pull/%d+"
    if not repo_url then
      error("Cannot determine the PR's base repository from " .. data.url, 0)
    end

    notify "Checking out the PR and fetching its base branch…"
    run { "gh", "pr", "checkout", data.url }
    -- Refuse a diverged/local-ahead checkout rather than merging into unrelated work.
    if git("rev-parse", "HEAD") ~= data.headRefOid then
      error("Local HEAD differs from the PR head. Sync the PR branch, then retry", 0)
    end
    git("fetch", "--no-tags", repo_url .. ".git", "refs/heads/" .. data.baseRefName)
    local base = git("rev-parse", "FETCH_HEAD")
    check_buffers()
    if git("status", "--porcelain") ~= "" then
      error("Working-tree changes appeared during checkout/fetch; commit or stash them, then retry", 0)
    end
    -- Leave clean merges uncommitted too, so the user can inspect before publishing.
    local _, merge = run({ "git", "merge", "--no-commit", "--no-ff", "--no-edit", base }, true)
    local conflicts = git("diff", "--name-only", "--diff-filter=U")
    if merge.code ~= 0 and conflicts == "" then
      error((merge.stderr or "") .. (merge.stdout or ""), 0)
    end

    vim.cmd "checktime"
    vim.cmd("DiffviewOpen -C=" .. vim.fn.fnameescape(cwd))
    vim.cmd "DiffviewFocusFiles"
    if conflicts ~= "" then
      notify "Resolve and save conflicts, stage the files, then git commit and git push. OURS = PR; THEIRS = base branch."
    else
      notify "No conflicts. Inspect the diff; if a merge is pending, git commit and git push to update the PR."
    end
  end)
  resume()
end

return M
