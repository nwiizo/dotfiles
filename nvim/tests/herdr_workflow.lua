-- Run with the actual config and isolated HOME/XDG directories (maintenance.md).
-- Only Herdr I/O is replaced; lazy loading, commands, windows, and Incline are real.
local ok, err = pcall(function()
  local spec = assert(require("lazy.core.config").plugins["herdr.nvim"], "herdr.nvim spec missing")
  assert(spec.dir == vim.fn.expand("~/ghq/github.com/nwiizo/herdr.nvim"), "Wrong local checkout")
  vim.opt.runtimepath:prepend(spec.dir)
  local state = require("herdr.state")
  state.start = function() end
  require("lazy").load({ plugins = { "herdr.nvim", "incline.nvim" } })
  local herdr = require("herdr")
  local board = require("herdr.board")
  local client = require("herdr.client")
  client.read = function(_, _, callback)
    callback("Review complete; ready for your next instruction.")
  end

  for _, mode in ipairs({ "n", "t" }) do
    assert(vim.fn.maparg("<C-g>", mode):lower() == "<cmd>herdr<cr>", "Herdr key missing in " .. mode)
  end
  assert(vim.fn.exists(":HerdrHealth") == 2, "Health command missing")
  assert(type(require("herdr.health").check) == "function", "Health module missing")
  local refreshed = 0
  local incline = require("incline")
  local refresh = incline.refresh
  incline.refresh = function()
    refreshed = refreshed + 1
  end
  state._accept({
    agents = {
      {
        terminal_id = "test-terminal",
        target = "test-pane",
        pane_id = "test-pane",
        workspace_id = "test-workspace",
        name = "reviewer",
        registered_name = "reviewer",
        kind = "codex",
        status = "done",
        revision = 1,
        cwd = vim.fn.getcwd(),
      },
    },
    workspaces = { { workspace_id = "test-workspace", label = "herdr.nvim" } },
  })
  incline.refresh = refresh
  assert(refreshed > 0, "HerdrUpdated did not refresh Incline")
  assert(herdr.statusline() == "Herdr ✓1", "Renamed status component missing")
  local origin = vim.api.nvim_get_current_win()
  vim.o.columns = 160
  vim.o.lines = 45
  vim.cmd("Herdr")
  assert(board.is_open(), "Herdr command did not open the board")
  assert(vim.bo[board._buffer()].filetype == "herdr", "Wrong board filetype")
  local window = vim.fn.bufwinid(board._buffer())
  assert(window == vim.api.nvim_get_current_win(), "Board did not receive focus")
  local before = vim.api.nvim_win_get_config(window)
  assert(before.zindex < 50 and before.width > 0 and before.height > 0, "Invalid board geometry")
  vim.o.columns = vim.o.columns + 10
  vim.api.nvim_exec_autocmds("VimResized", { modeline = false })
  assert(vim.fn.bufwinid(board._buffer()) == window, "Resize replaced the board window")
  assert(
    vim.wait(1000, function()
      return vim.api.nvim_win_get_config(window).width > before.width
    end),
    "Resize did not resize the board"
  )
  vim.cmd("Herdr")
  assert(not board.is_open(), "Herdr command did not close the board")
  assert(vim.api.nvim_get_current_win() == origin, "Closing the board lost the editor window")
  state.stop()
end)
if not ok then
  io.stderr:write(tostring(err) .. "\n")
  vim.cmd.cquit()
else
  io.stdout:write("herdr-workflow-ok: lazy loading, keys, events, status, health module, board resize and return\n")
  vim.cmd("qa!")
end
