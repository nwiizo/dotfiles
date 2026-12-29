-- Run with the isolated HOME/XDG setup in maintenance.md.
local function run()
  local dir = vim.fn.tempname()
  vim.fn.mkdir(dir, "p")
  local repo, linked = dir .. "/app", dir .. "/login changes"
  local function git(...)
    local result = vim.system({ "git", ... }):wait()
    assert(result.code == 0, result.stderr)
  end
  git("init", "-q", repo)
  git(
    "-C",
    repo,
    "-c",
    "user.name=Test",
    "-c",
    "user.email=test@example.invalid",
    "commit",
    "--allow-empty",
    "-qm",
    "base"
  )
  git("-C", repo, "worktree", "add", "-qb", "login", linked)
  local other = dir .. "/other-project"
  git("clone", "-q", repo, other)
  vim.fn.writefile({ "other change" }, other .. "/review.txt")
  vim.fn.writefile({ "new" }, repo .. "/review.txt")
  vim.fn.writefile({ "changed" }, linked .. "/review.txt")

  local function keys(input)
    vim.api.nvim_feedkeys(vim.keycode(input), "mx", false)
  end
  local function wait_for_view(path)
    local function opened()
      local session = require("codediff.ui.lifecycle").get_session(vim.api.nvim_get_current_tabpage())
      return session
        and vim.uv.fs_realpath(session.git_root) == vim.uv.fs_realpath(path)
        and vim.fn.maparg("q", "n") ~= ""
    end
    assert(vim.wait(4000, opened), "wrong CodeDiff repository: " .. path)
  end
  local function check_footer()
    local line = vim.api.nvim_eval_statusline(vim.o.statusline, {}).str
    assert(vim.o.laststatus == 3 and line:find("q Close", 1, true), "CodeDiff shortcut footer missing")
    assert(line:find("gw", 1, true) and line:find("g?", 1, true), "missing worktree/help hints")
  end

  vim.o.columns = 130
  local origin = vim.api.nvim_get_current_tabpage()
  local old_status, old_line = vim.o.laststatus, vim.go.statusline
  vim.cmd.CodeDiff({ args = { "--repo", repo } })
  wait_for_view(repo)
  check_footer()

  local function choose(pattern, source)
    local filter = source and { source = source } or {}
    assert(
      vim.wait(3000, function()
        return Snacks.picker.get(filter)[1] ~= nil
      end),
      "picker missing: " .. pattern
    )
    local picker = Snacks.picker.get(filter)[1]
    picker.input:set(pattern)
    picker:find()
    assert(
      vim.wait(3000, function()
        return picker:current() and picker:current().text:find(pattern, 1, true)
      end),
      "candidate missing: " .. pattern
    )
    picker:action("confirm")
  end
  -- Headless startup does not trigger UIEnter, which normally installs the Snacks selector.
  vim.ui.select = Snacks.picker.select
  local first = vim.api.nvim_get_current_tabpage()
  keys("<Space>gw")
  choose("login changes")
  wait_for_view(linked)
  check_footer()
  keys("gT")
  assert(vim.api.nvim_get_current_tabpage() == first, "previous review lost")
  check_footer()
  keys("gT")
  assert(vim.api.nvim_get_current_tabpage() == origin, "editor tab lost")
  assert(vim.o.laststatus == old_status and vim.go.statusline == old_line, "editor statusline not restored")
  keys("gt")
  wait_for_view(repo)
  check_footer()
  keys("q")
  vim.api.nvim_set_current_tabpage(vim.api.nvim_list_tabpages()[2])
  wait_for_view(linked)
  check_footer()

  -- Select a different repository without depending on a user's ghq list.
  Snacks.config.picker.sources.projects.projects = { other }
  keys("<Space>gW")
  choose("other-project", "projects")
  choose("other-project")
  wait_for_view(other)
  check_footer()
  keys("q")
  wait_for_view(linked)
  check_footer()
  keys("q")
  assert(vim.o.laststatus == old_status and vim.go.statusline == old_line, "footer left behind on close")
  vim.fn.delete(dir, "rf")
end

local ok, err = xpcall(run, debug.traceback)
if not ok then
  io.stderr:write(err .. "\n")
  vim.cmd.cquit()
end
print("codediff-review-ok")
vim.cmd("qa!")
