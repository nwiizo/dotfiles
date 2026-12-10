local M = {}
local marker = vim.fn.stdpath("state") .. "/lsp-last-enabled"
local deadline = 0
local timer = assert(vim.uv.new_timer())

function M.active()
  return os.time() < deadline
end

local function attach_open_buffers()
  if not M.active() then
    return
  end
  vim.lsp.codelens.enable(true)
  vim.lsp.inline_completion.enable(true)
  if not package.loaded.copilot then
    require("lazy").load({ plugins = { "copilot.lua" } })
  elseif require("copilot.client").is_disabled() then
    vim.cmd.Copilot("enable")
  end
  -- Let Neovim match filetypes and workspace roots using the configured servers.
  local names = vim.tbl_map(function(config)
    return config.name
  end, vim.lsp.get_configs({ enabled = true }))
  if #names > 0 then
    vim.lsp.enable(names)
  end
  -- These plugins start their own clients outside vim.lsp.enable().
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local name = vim.api.nvim_buf_get_name(buf)
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buftype == "" and name ~= "" then
      if vim.bo[buf].filetype == "rust" and vim.fn.executable("rust-analyzer") == 1 then
        vim.api.nvim_buf_call(buf, function()
          if vim.fn.exists(":RustAnalyzer") == 2 then
            vim.cmd.RustAnalyzer("start")
          end
        end)
      elseif vim.bo[buf].filetype == "toml" and vim.fs.basename(name) == "Cargo.toml" and package.loaded["crates"] then
        vim.api.nvim_buf_call(buf, require("crates.lsp").start_server)
      end
    end
  end
end

local function refresh()
  local previous = deadline
  local now = os.time()
  local stat = vim.uv.fs_stat(marker)
  deadline = stat and stat.mtime.sec + 3600 or 0
  timer:stop()
  if deadline > now then
    timer:start((deadline - now) * 1000, 0, vim.schedule_wrap(refresh))
    if previous <= now then
      if vim.v.vim_did_enter == 1 then
        attach_open_buffers()
      else
        vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = attach_open_buffers })
      end
    end
  else
    deadline = 0
    if previous > 0 then
      vim.lsp.inline_completion.enable(false)
      vim.lsp.codelens.enable(false)
      if package.loaded.copilot and not require("copilot.panel").is_open() then
        vim.cmd.Copilot("disable")
      end
      for _, client in ipairs(vim.lsp.get_clients({ _uninitialized = true })) do
        if client.name ~= "copilot" then
          client:stop(client.exit_timeout)
        end
      end
    end
  end
end

function M.enable()
  vim.fn.mkdir(vim.fs.dirname(marker), "p")
  vim.fn.writefile({}, marker)
  refresh()
  vim.notify("LSP 有効期限 " .. os.date("%H:%M:%S", deadline))
end

function M.setup()
  -- FileType handlers and asynchronous root detection both reach this entry point.
  local start = vim.lsp.start
  vim.lsp.start = function(config, opts)
    if config.name == "copilot" or M.active() then
      return start(config, opts)
    end
  end
  refresh()
  vim.api.nvim_create_autocmd({ "FocusGained", "VimResume" }, { callback = refresh })
  vim.api.nvim_create_user_command("LspHour", M.enable, { desc = "Enable LSP for one hour" })
end

return M
