local M = {}

function M.open(dir)
  vim.cmd.CodeDiff({ args = { "--repo", dir } })
end

local function session()
  return require("codediff.ui.lifecycle").get_session(vim.api.nvim_get_current_tabpage())
end

local function pick_worktree(dir)
  local result = vim.system({ "git", "-C", dir, "worktree", "list", "--porcelain", "-z" }):wait()
  if result.code ~= 0 then
    vim.notify(vim.trim(result.stderr), vim.log.levels.WARN, { title = "CodeDiff" })
    return
  end

  local trees = {}
  for record in vim.gsplit(result.stdout, "\0\0", { plain = true, trimempty = true }) do
    local fields = vim.split(record, "\0", { plain = true })
    local path = fields[1]:match("^worktree (.+)$")
    if
      path
      and not vim.tbl_contains(fields, "bare")
      and not record:find("%zprunable")
      and vim.fn.isdirectory(path) == 1
    then
      local branch = record:match("%zbranch refs/heads/([^%z]+)")
      table.insert(trees, { path = path, branch = branch or "detached HEAD" })
    end
  end
  if #trees == 0 then
    vim.notify("No available worktrees", vim.log.levels.INFO, { title = "CodeDiff" })
    return
  end
  vim.ui.select(trees, {
    prompt = "Review worktree",
    format_item = function(tree)
      return tree.branch .. "  " .. vim.fn.fnamemodify(tree.path, ":~")
    end,
  }, function(tree)
    if tree then
      M.open(tree.path)
    end
  end)
end

function M.worktrees()
  local diff = session()
  pick_worktree((diff and diff.git_root) or vim.fs.root(0, ".git") or vim.fn.getcwd())
end

function M.projects()
  Snacks.picker.projects({
    title = "Review repository",
    confirm = function(picker, item)
      picker:close()
      if item then
        pick_worktree(item.file)
      end
    end,
  })
end

function M.setup_footer()
  local group = vim.api.nvim_create_augroup("CodeDiffReviewFooter", { clear = true })
  local previous

  local function restore()
    if previous then
      vim.go.statusline = previous.line
      vim.o.laststatus = previous.visibility
      previous = nil
    end
  end

  local function show()
    local diff = session()
    if not diff then
      return
    end
    previous = previous or { line = vim.go.statusline, visibility = vim.o.laststatus }
    local files = diff.panel and diff.panel.name == "explorer" and "  [f/]f File" or ""
    vim.go.statusline = " q Close  g? Help %< [c/]c Hunk" .. files .. "  Spc gw Worktree  Spc gW Repo"
    vim.o.laststatus = 3
  end

  vim.api.nvim_create_autocmd("User", { group = group, pattern = "CodeDiffOpen", callback = show })
  vim.api.nvim_create_autocmd("TabEnter", { group = group, callback = show })
  vim.api.nvim_create_autocmd("TabLeave", { group = group, callback = restore })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "CodeDiffClose",
    callback = function(event)
      if event.data.tabpage == vim.api.nvim_get_current_tabpage() then
        restore()
      end
    end,
  })
end

return M
