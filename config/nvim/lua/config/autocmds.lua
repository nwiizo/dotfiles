-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

-- Reconcile agent writes with the last version read by Neovim.
local external_changes = vim.api.nvim_create_augroup("nwiizo_external_changes", { clear = true })
local baselines = {}
local pending_reloads = {}
local merge_warnings = {}

local function is_mergeable_buffer(buf)
  if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_buf_is_loaded(buf) then
    return false
  end

  local bo = vim.bo[buf]
  local encoding = bo.fileencoding
  return bo.buftype == ""
    and bo.modifiable
    and not bo.binary
    and (encoding == "" or encoding:lower() == "utf-8")
    and vim.api.nvim_buf_get_name(buf) ~= ""
end

local function buffer_lines(buf)
  return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
end

local function snapshot(buf)
  return { lines = buffer_lines(buf), endofline = vim.bo[buf].endofline }
end

local function merge_external_change(local_lines, base_lines, external_lines)
  local paths = { vim.fn.tempname(), vim.fn.tempname(), vim.fn.tempname() }
  local inputs = { local_lines, base_lines, external_lines }

  for index, path in ipairs(paths) do
    local ok, status = pcall(vim.fn.writefile, inputs[index], path)
    if not ok or status ~= 0 then
      for _, temp_path in ipairs(paths) do
        vim.fn.delete(temp_path)
      end
      return nil, false, "failed to create merge input"
    end
  end

  local ok, result = pcall(function()
    return vim
      .system({
        "git",
        "merge-file",
        "--stdout",
        "--diff3",
        "-L",
        "Neovim (unsaved)",
        "-L",
        "common base",
        "-L",
        "AI agent (disk)",
        paths[1],
        paths[2],
        paths[3],
      }, { text = true })
      :wait()
  end)

  for _, path in ipairs(paths) do
    vim.fn.delete(path)
  end

  if not ok then
    return nil, false, tostring(result)
  end

  if result.signal ~= 0 or result.code < 0 or result.code > 127 then
    local message = vim.trim(result.stderr or "")
    return nil, false, message ~= "" and message or "git merge-file failed"
  end

  local merged = vim.split(result.stdout or "", "\n", { plain = true })
  if merged[#merged] == "" then
    table.remove(merged)
  end
  return merged, result.code > 0, nil
end

local function apply_merged_lines(buf, merged)
  local current = buffer_lines(buf)
  local hunks = vim.text.diff(table.concat(current, "\n") .. "\n", table.concat(merged, "\n") .. "\n", {
    algorithm = "histogram",
    result_type = "indices",
  })

  vim.api.nvim_buf_call(buf, function()
    -- Close the user's current undo block before recording the merge as one step.
    vim.go.undolevels = vim.go.undolevels
    local first = true
    for index = #hunks, 1, -1 do
      local hunk = hunks[index]
      local start = hunk[1] - (hunk[2] > 0 and 1 or 0)
      local replacement = {}
      if hunk[4] > 0 then
        replacement = vim.list_slice(merged, hunk[3], hunk[3] + hunk[4] - 1)
      end

      if not first then
        pcall(vim.cmd.undojoin)
      end
      vim.api.nvim_buf_set_lines(buf, start, start + hunk[2], false, replacement)
      first = false
    end
  end)
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
  group = external_changes,
  callback = function(args)
    if is_mergeable_buffer(args.buf) and vim.fn.bufnr(args.match) == args.buf then
      baselines[args.buf] = snapshot(args.buf)
    end
  end,
  desc = "Remember the common base for external-change merges",
})

vim.api.nvim_create_autocmd("BufUnload", {
  group = external_changes,
  callback = function(args)
    baselines[args.buf] = nil
    pending_reloads[args.buf] = nil
    merge_warnings[args.buf] = nil
  end,
})

for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if is_mergeable_buffer(buf) and not vim.bo[buf].modified then
    baselines[buf] = snapshot(buf)
  end
end

vim.api.nvim_create_autocmd("FileChangedShell", {
  group = external_changes,
  callback = function(args)
    local buf = args.buf
    vim.v.fcs_choice = ""
    if vim.v.fcs_reason == "deleted" then
      vim.notify("File was deleted on disk; kept the open buffer", vim.log.levels.WARN)
    elseif not vim.bo[buf].modified then
      vim.v.fcs_choice = "reload"
    elseif is_mergeable_buffer(buf) and baselines[buf] and vim.fn.executable("git") == 1 then
      pending_reloads[buf] = { base = baselines[buf], unsaved = snapshot(buf) }
      -- A native reload also acknowledges the disk timestamp for the next :write.
      vim.v.fcs_choice = "reload"
    else
      vim.notify("Automatic merge unavailable; kept unsaved edits", vim.log.levels.WARN)
    end
  end,
})

vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = external_changes,
  callback = function(args)
    local buf = args.buf
    local pending = pending_reloads[buf]
    pending_reloads[buf] = nil
    if not pending or vim.bo[buf].modified then
      return
    end

    local disk = snapshot(buf)
    local base, unsaved = pending.base, pending.unsaved
    -- Restore the pre-reload text first so one Undo can reverse the merge.
    apply_merged_lines(buf, unsaved.lines)
    vim.bo[buf].endofline = unsaved.endofline
    local merged, conflicted, err = merge_external_change(unsaved.lines, base.lines, disk.lines)
    if not merged then
      -- A failed merge must still leave both versions available after the reload.
      merged = { "<<<<<<< Neovim (unsaved)" }
      vim.list_extend(merged, unsaved.lines)
      table.insert(merged, "=======")
      vim.list_extend(merged, disk.lines)
      table.insert(merged, ">>>>>>> AI agent (disk)")
      conflicted = true
    end
    apply_merged_lines(buf, merged)
    if unsaved.endofline == base.endofline then
      vim.bo[buf].endofline = disk.endofline
    end
    if conflicted then
      merge_warnings[buf] = err or "External change has conflicts; both versions were kept with conflict markers"
      vim.notify(merge_warnings[buf], vim.log.levels.WARN)
    else
      vim.notify("Merged external change with unsaved edits", vim.log.levels.INFO)
    end
  end,
})

-- CursorHold fires only once while idle. Keep checking even when no key is pressed.
if vim.g.nwiizo_external_change_timer then
  vim.fn.timer_stop(vim.g.nwiizo_external_change_timer)
end
vim.g.nwiizo_external_change_timer = vim.fn.timer_start(1000, function()
  vim.cmd.checktime()
end, { ["repeat"] = -1 })

vim.api.nvim_create_autocmd("BufWritePre", {
  group = external_changes,
  nested = true,
  callback = function(args)
    if vim.fn.bufnr(args.match) == args.buf then
      merge_warnings[args.buf] = nil
      vim.cmd(args.buf .. "checktime")
      -- If this write just discovered a conflict, leave it unsaved for review.
      if merge_warnings[args.buf] then
        error(merge_warnings[args.buf], 0)
      end
    end
  end,
  desc = "Pick up external edits that arrived just before saving",
})

-- Replace LazyVim's prose policy: wrap text, but keep Japanese free of spell warnings.
pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_wrap_spell")
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("nwiizo_prose", { clear = true }),
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" then
      return
    end
    local prose = vim.tbl_contains({ "text", "plaintex", "typst", "gitcommit", "markdown" }, vim.bo[event.buf].filetype)
    -- New code buffers must not inherit wrapping from the previous prose buffer.
    vim.opt_local.wrap = prose
    if prose then
      vim.opt_local.spell = false
    end
  end,
  desc = "Wrap prose without enabling spell check; leave code unwrapped",
})
