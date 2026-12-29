-- Run from the repository root: nvim --headless -u NONE -l config/nvim/tests/external_changes.lua
vim.o.swapfile = false
vim.o.autoread = true
dofile("config/nvim/lua/config/autocmds.lua")

local root = vim.fn.tempname()
vim.fn.mkdir(root, "p")
local messages = {}
vim.notify = function(message)
  messages[#messages + 1] = message
end

local function equal(actual, expected)
  assert(vim.deep_equal(actual, expected), "expected " .. vim.inspect(expected) .. ", got " .. vim.inspect(actual))
end

local function open_file(name, lines, no_eol)
  local path = root .. "/" .. name
  assert(vim.fn.writefile(lines, path, no_eol and "b" or "") == 0)
  vim.cmd.edit(vim.fn.fnameescape(path))
  messages = {}
  return path
end

local function external_write(path, lines, no_eol)
  messages = {}
  assert(vim.fn.writefile(lines, path, no_eol and "b" or "") == 0)
  vim.cmd.checktime()
  assert(
    vim.wait(2000, function()
      return #messages > 0
    end),
    "external change was not handled"
  )
end

local ok, err = pcall(function()
  local idle_path = open_file("idle.txt", { "before" })
  assert(vim.fn.writefile({ "after an idle edit" }, idle_path) == 0)
  assert(
    vim.wait(4000, function()
      return vim.api.nvim_get_current_line() == "after an idle edit"
    end),
    "external edit was not loaded without input"
  )

  local base = { "first", "two", "three", "four", "five", "six", "seven", "eight", "last", "" }
  local path = open_file("blank-line.txt", base)
  vim.api.nvim_buf_set_lines(0, 0, 1, false, { "local first" })
  local local_lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local external = vim.deepcopy(base)
  external[9] = "external last"
  external_write(path, external)
  local expected = vim.deepcopy(external)
  expected[1] = "local first"
  equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), expected)
  equal(vim.fn.readfile(path), external)
  assert(vim.bo.modified, "merged buffer should remain unsaved")
  vim.cmd.undo()
  equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), local_lines)
  vim.cmd("bwipeout!")

  path = open_file("conflict.txt", { "original" })
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "local version" })
  external_write(path, { "external version" })
  local merged = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  for _, value in ipairs({ "<<<<<<<", "local version", "original", "external version", ">>>>>>>" }) do
    assert(merged:find(value, 1, true), "conflict lost " .. value)
  end
  equal(vim.fn.readfile(path), { "external version" })
  external_write(path, { "next external version" })
  merged = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  for _, value in ipairs({ "local version", "next external version" }) do
    assert(merged:find(value, 1, true), "repeated edit lost " .. value)
  end
  vim.cmd("bwipeout!")

  table.remove(base)
  table.remove(external)
  path = open_file("no-final-newline.txt", base, true)
  vim.api.nvim_buf_set_lines(0, 0, 1, false, { "local first" })
  external_write(path, external, true)
  equal(
    vim.api.nvim_buf_get_lines(0, 0, -1, false),
    { "local first", "two", "three", "four", "five", "six", "seven", "eight", "external last" }
  )
  assert(not vim.bo.endofline, "merge should preserve the missing final newline")
  external[9] = "final disk edit"
  external_write(path, external)
  assert(vim.bo.endofline, "merge should load the new final newline")
  expected = vim.deepcopy(external)
  expected[1] = "local first"
  equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), expected)

  -- Save immediately after an external write with a distinct timestamp.
  external[9] = "disk edit just before save"
  assert(vim.fn.writefile(external, path) == 0)
  local mtime = os.time() + 5
  assert(vim.uv.fs_utime(path, mtime, mtime))
  vim.cmd.write()
  expected[9] = external[9]
  equal(vim.fn.readfile(path), expected)
  vim.cmd("bwipeout!")

  path = open_file("conflict-before-save.txt", { "original" })
  vim.api.nvim_buf_set_lines(0, 0, 1, false, { "unsaved edit" })
  assert(vim.fn.writefile({ "concurrent disk edit" }, path) == 0)
  assert(vim.uv.fs_utime(path, mtime, mtime))
  assert(not pcall(vim.cmd.write), "a newly discovered conflict should remain unsaved")
  equal(vim.fn.readfile(path), { "concurrent disk edit" })
  assert(vim.bo.modified and vim.api.nvim_buf_get_lines(0, 0, 1, false)[1]:find("<<<<<<<", 1, true))
  vim.cmd("bwipeout!")
end)

vim.fn.delete(root, "rf")
if not ok then
  error(err)
end
print("external-changes-ok")
