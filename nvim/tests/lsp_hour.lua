-- Run in a fresh isolated HOME/XDG environment with Mason's bashls installed.
vim.api.nvim_exec_autocmds("UIEnter", { modeline = false })
vim.defer_fn(function()
  local ok, err = pcall(function()
    local marker = vim.fn.stdpath("state") .. "/lsp-last-enabled"
    assert(not vim.uv.fs_stat(marker), "test requires fresh Neovim state")
    local shell = vim.fn.tempname() .. ".sh"
    vim.fn.writefile({ "echo hello" }, shell)
    vim.cmd.edit(vim.fn.fnameescape(shell))
    local function attached()
      return #vim.lsp.get_clients({ bufnr = 0, name = "bashls" }) > 0
    end
    assert(vim.lsp.is_enabled("bashls"), "bashls config missing")
    assert(not vim.wait(500, attached), "bashls started without opt-in")
    assert(not package.loaded["copilot"], "Copilot started while opening a file")
    assert(not vim.lsp.inline_completion.is_enabled(), "inline Copilot enabled before opt-in")
    vim.cmd.normal(" cL")
    assert(vim.wait(10000, attached), "key did not attach bashls to the open file")
    local function inline_attached()
      local c = vim.lsp.get_clients({ name = "copilot", bufnr = 0, method = "textDocument/inlineCompletion" })[1]
      return c and vim.lsp.inline_completion.is_enabled({ bufnr = 0, client_id = c.id })
    end
    assert(vim.wait(10000, inline_attached), "inline Copilot did not attach to the open file")

    local function leave_two_seconds()
      local stamp = os.time() - 3598
      assert(vim.uv.fs_utime(marker, stamp, stamp))
      vim.api.nvim_exec_autocmds("FocusGained", { modeline = false })
    end
    leave_two_seconds()
    vim.cmd.LspHour()
    assert(vim.uv.fs_stat(marker).mtime.sec >= os.time() - 1, "expiry did not renew")
    assert(not vim.wait(2500, function()
      return not attached()
    end), "old timer stopped the renewed session")
    leave_two_seconds()
    assert(
      vim.wait(7000, function()
        return not attached()
      end),
      "bashls still attached after expiry"
    )
    vim.cmd.edit(vim.fn.fnameescape(shell))
    assert(not vim.wait(500, attached), "bashls restarted after expiry")
    assert(not inline_attached(), "inline Copilot still enabled after expiry")
    vim.cmd.LspHour()
    assert(vim.wait(10000, inline_attached), "inline Copilot did not restart")
    vim.fn.delete(shell)
  end)
  if not ok then
    io.stderr:write(tostring(err) .. "\n")
    vim.cmd("cquit 1")
  end
  io.stdout:write("lsp-hour-ok\n")
  vim.cmd("qa!")
end, 100)
