local prefix = require("prefix")
local function chord(key) return prefix .. ">" .. key end

local function working_directory(block_id)
  local process = rex.block.call("com.superlogical.terminal", "process", { block_id = block_id })
  return process and ((process.foreground or {}).cwd or (process.child or {}).cwd)
end

-- Open a shell where the source pane is working, including after a shell cd.
rex.action{
  name = "split_here",
  title = "Split in the current directory",
  args = { direction = "string" },
  run = function(ctx, args)
    assert(args.direction == "right" or args.direction == "down", "Choose right or down")
    local anchor = assert(ctx.block_id, "Select a terminal pane to split")
    local cwd = working_directory(anchor)
    if not cwd then
      return rex.client.queue("pane.split", { direction = args.direction })
    end
    return assert(rex.session.new_split{
      anchor_id = anchor,
      direction = args.direction == "right" and "horizontal" or "vertical",
      side = "after",
      focus = true,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        options = { cwd = cwd },
      },
    })
  end,
}

local function new_terminal_tab(cwd)
  return assert(rex.session.new_window{
    layout = rex.layout.block{
      flavor = "com.superlogical.terminal.shell",
      options = { cwd = cwd },
    },
  })
end

rex.action{
  name = "tab_here", title = "Open a tab in the current directory",
  run = function(ctx)
    local cwd = working_directory(assert(ctx.block_id, "Select a terminal pane first"))
    if not cwd then return rex.client.queue("client.tab.new") end
    return new_terminal_tab(cwd)
  end,
}

-- Ctrl+Q shortcuts
rex.bind(chord("c"), "tab_here")
rex.bind(chord("n"), "client.tab.next")
rex.bind(chord("p"), "client.tab.previous")
rex.bind(chord(","), "client.tab.rename")
rex.bind(chord("t"), "client.mode.enter", { name = "tab" })
for index = 1, 9 do
  rex.bind(chord(tostring(index)), "client.tab.goto", { index = index })
end
rex.bind(chord("/"), "client.find.open")
rex.bind(chord("shift+c"), "pane.copy_mode.enter")
rex.bind(chord(prefix), "pane.send_key", { key = prefix })
rex.bind(chord("["), "session.previous")
rex.bind(chord("]"), "session.next")
rex.bind(chord("v"), "split_here", { direction = "right" })
rex.bind(chord("shift+\\"), "split_here", { direction = "right" })
-- Match the physical JIS yen key even when the input source emits a backslash.
rex.bind(chord("[IntlYen]"), "split_here", { direction = "right" })
rex.bind(chord("shift+[IntlYen]"), "split_here", { direction = "right" })
rex.bind(chord("shift+[Backslash]"), "split_here", { direction = "right" })
rex.bind(chord("-"), "split_here", { direction = "down" })
rex.bind(chord("z"), "pane.zoom")
require("navigation")(chord)

-- Ghostty
rex.bind("ctrl+shift+=", "pane.balance")
rex.bind("cmd+n", "client.window.new")
rex.bind("cmd+0", "client.font.reset")
rex.bind("shift+cmd+\\", "split_here", { direction = "right" })
rex.bind("shift+cmd+-", "split_here", { direction = "down" })
rex.bind("alt+cmd+h", "pane.focus", { direction = "left" })
rex.bind("alt+cmd+j", "pane.focus", { direction = "down" })
rex.bind("alt+cmd+k", "pane.focus", { direction = "up" })
rex.bind("alt+cmd+l", "pane.focus", { direction = "right" })
rex.bind("ctrl+cmd+=", "pane.balance")
rex.bind("cmd+c", "pane.copy")
rex.bind("shift+cmd+c", "pane.copy")
rex.bind("ctrl+shift+up", "client.prompt.previous")
rex.bind("ctrl+shift+down", "client.prompt.next")
rex.bind("ctrl+cmd+u", "client.scroll.pages", { count = -0.5 })
rex.bind("ctrl+cmd+d", "client.scroll.pages", { count = 0.5 })

-- Zellij (clear-defaults=true)
local modes = { "locked", "pane", "tab", "resize", "move", "scroll", "search", "session", "entersearch", "renametab", "renamepane", "tmux" }
for _, name in ipairs(modes) do
  rex.mode(name, { exclusive = true })
end

rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

local function bind_modes(names, key, action, args)
  for _, name in ipairs(names) do
    local binding = name == "" and key or name .. "/" .. key
    rex.bind(binding, action, args)
  end
end

-- locked
rex.bind("locked/ctrl+g", "client.mode.exit_all")

-- pane
rex.bind("pane/left", "pane.focus", { direction = "left" })
rex.bind("pane/down", "pane.focus", { direction = "down" })
rex.bind("pane/up", "pane.focus", { direction = "up" })
rex.bind("pane/right", "pane.focus", { direction = "right" })
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("pane/f", "then_normal", { action = "pane.zoom" })
rex.bind("pane/h", "pane.focus", { direction = "left" })
rex.bind("pane/j", "pane.focus", { direction = "down" })
rex.bind("pane/k", "pane.focus", { direction = "up" })
rex.bind("pane/l", "pane.focus", { direction = "right" })
rex.bind("pane/n", "then_normal", { action = "pane.split.auto" })
rex.bind("pane/ctrl+p", "client.mode.exit_all")
rex.bind("pane/r", "then_normal", { action = "pane.split", args = { direction = "right" } })

-- tab
rex.bind("tab/left", "client.tab.previous")
rex.bind("tab/down", "client.tab.next")
rex.bind("tab/up", "client.tab.previous")
rex.bind("tab/right", "client.tab.next")
rex.bind("tab/1", "then_normal", { action = "client.tab.goto", args = { index = 1 } })
rex.bind("tab/2", "then_normal", { action = "client.tab.goto", args = { index = 2 } })
rex.bind("tab/3", "then_normal", { action = "client.tab.goto", args = { index = 3 } })
rex.bind("tab/4", "then_normal", { action = "client.tab.goto", args = { index = 4 } })
rex.bind("tab/5", "then_normal", { action = "client.tab.goto", args = { index = 5 } })
rex.bind("tab/6", "then_normal", { action = "client.tab.goto", args = { index = 6 } })
rex.bind("tab/7", "then_normal", { action = "client.tab.goto", args = { index = 7 } })
rex.bind("tab/8", "then_normal", { action = "client.tab.goto", args = { index = 8 } })
rex.bind("tab/9", "then_normal", { action = "client.tab.goto", args = { index = 9 } })
rex.bind("tab/b", "then_normal", { action = "pane.move_to_new_tab" })
rex.bind("tab/h", "client.tab.previous")
rex.bind("tab/j", "client.tab.next")
rex.bind("tab/k", "client.tab.previous")
rex.bind("tab/l", "client.tab.next")
rex.bind("tab/n", "then_normal", { action = "client.tab.new" })
rex.bind("tab/ctrl+t", "client.mode.exit_all")
rex.bind("tab/x", "then_normal", { action = "client.tab.close" })

-- resize
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/ctrl+n", "client.mode.exit_all")

-- move
rex.bind("move/left", "pane.move", { direction = "left" })
rex.bind("move/down", "pane.move", { direction = "down" })
rex.bind("move/up", "pane.move", { direction = "up" })
rex.bind("move/right", "pane.move", { direction = "right" })
rex.bind("move/h", "pane.move", { direction = "left" })
rex.bind("move/ctrl+h", "client.mode.exit_all")
rex.bind("move/j", "pane.move", { direction = "down" })
rex.bind("move/k", "pane.move", { direction = "up" })
rex.bind("move/l", "pane.move", { direction = "right" })

-- search
rex.bind("search/n", "client.find.next")
rex.bind("search/p", "client.find.previous")

-- session
rex.bind("session/ctrl+o", "client.mode.exit_all")

local unlocked = { "", "pane", "tab", "resize", "move", "scroll", "search", "session", "entersearch", "renametab", "renamepane", "tmux" }
bind_modes(unlocked, "alt+left", "pane.focus", { direction = "left" })
bind_modes(unlocked, "alt+down", "pane.focus", { direction = "down" })
bind_modes(unlocked, "alt+up", "pane.focus", { direction = "up" })
bind_modes(unlocked, "alt+right", "pane.focus", { direction = "right" })
bind_modes(unlocked, "ctrl+g", "client.mode.enter", { name = "locked" })
bind_modes(unlocked, "alt+h", "pane.focus", { direction = "left" })
bind_modes(unlocked, "alt+i", "client.tab.move", { direction = "backward" })
bind_modes(unlocked, "alt+j", "pane.focus", { direction = "down" })
bind_modes(unlocked, "alt+k", "pane.focus", { direction = "up" })
bind_modes(unlocked, "alt+l", "pane.focus", { direction = "right" })
bind_modes(unlocked, "alt+n", "pane.split.auto")
bind_modes(unlocked, "alt+o", "client.tab.move", { direction = "forward" })

local enter_move = { "", "pane", "tab", "resize", "scroll", "search", "session", "entersearch", "renametab", "renamepane", "tmux" }
bind_modes(enter_move, "ctrl+h", "client.mode.enter", { name = "move" })

local enter_session = { "", "pane", "tab", "resize", "move", "scroll", "search", "entersearch", "renametab", "renamepane", "tmux" }
bind_modes(enter_session, "ctrl+o", "client.mode.enter", { name = "session" })

local enter_tmux = { "", "pane", "tab", "resize", "move", "session", "entersearch", "renametab", "renamepane" }
bind_modes(enter_tmux, "ctrl+b", "client.mode.enter", { name = "tmux" })

local enter_scroll = { "", "pane", "tab", "resize", "move", "session", "entersearch", "renametab", "renamepane", "tmux" }
bind_modes(enter_scroll, "ctrl+s", "client.mode.enter", { name = "scroll" })

local enter_tab = { "pane", "resize", "move", "scroll", "search", "session", "entersearch", "renametab", "renamepane", "tmux" }
bind_modes(enter_tab, "ctrl+t", "client.mode.enter", { name = "tab" })

local enter_pane = { "", "tab", "resize", "move", "scroll", "search", "session", "entersearch", "renametab", "renamepane", "tmux" }
bind_modes(enter_pane, "ctrl+p", "client.mode.enter", { name = "pane" })

local enter_resize = { "", "pane", "tab", "move", "scroll", "search", "session", "entersearch", "renametab", "renamepane", "tmux" }
bind_modes(enter_resize, "ctrl+n", "client.mode.enter", { name = "resize" })

local exit_on_enter = { "pane", "tab", "resize", "move", "scroll", "search", "session", "renametab", "renamepane", "tmux" }
bind_modes(exit_on_enter, "enter", "client.mode.exit_all")

local exit_on_escape = { "pane", "tab", "resize", "move", "scroll", "search", "session", "tmux" }
bind_modes(exit_on_escape, "esc", "client.mode.exit_all")

local pane_or_tmux = { "pane", "tmux" }
bind_modes(pane_or_tmux, "x", "then_normal", { action = "pane.close" })

local scroll_or_search = { "scroll", "search" }
bind_modes(scroll_or_search, "pagedown", "client.scroll.page_down")
bind_modes(scroll_or_search, "pageup", "client.scroll.page_up")
bind_modes(scroll_or_search, "left", "client.scroll.page_up")
bind_modes(scroll_or_search, "down", "client.scroll.lines", { count = 1 })
bind_modes(scroll_or_search, "up", "client.scroll.lines", { count = -1 })
bind_modes(scroll_or_search, "right", "client.scroll.page_down")
bind_modes(scroll_or_search, "ctrl+b", "client.scroll.page_up")
bind_modes(scroll_or_search, "ctrl+c", "then_normal", { action = "client.scroll.bottom" })
bind_modes(scroll_or_search, "d", "client.scroll.pages", { count = 0.5 })
bind_modes(scroll_or_search, "ctrl+f", "client.scroll.page_down")
bind_modes(scroll_or_search, "h", "client.scroll.page_up")
bind_modes(scroll_or_search, "j", "client.scroll.lines", { count = 1 })
bind_modes(scroll_or_search, "k", "client.scroll.lines", { count = -1 })
bind_modes(scroll_or_search, "l", "client.scroll.page_down")
bind_modes(scroll_or_search, "ctrl+s", "client.mode.exit_all")
bind_modes(scroll_or_search, "u", "client.scroll.pages", { count = -0.5 })

-- entersearch
rex.bind("entersearch/ctrl+c", "client.mode.enter", { name = "scroll" })
rex.bind("entersearch/esc", "client.mode.enter", { name = "scroll" })
rex.bind("entersearch/enter", "client.mode.enter", { name = "search" })

local renaming = { "renametab", "renamepane" }
bind_modes(renaming, "ctrl+c", "client.mode.exit_all")

-- tmux
rex.bind("tmux/left", "then_normal", { action = "pane.focus", args = { direction = "left" } })
rex.bind("tmux/down", "then_normal", { action = "pane.focus", args = { direction = "down" } })
rex.bind("tmux/up", "then_normal", { action = "pane.focus", args = { direction = "up" } })
rex.bind("tmux/right", "then_normal", { action = "pane.focus", args = { direction = "right" } })
rex.bind("tmux/shift+'", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("tmux/shift+5", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("tmux/[", "client.mode.enter", { name = "scroll" })
rex.bind("tmux/ctrl+b", "then_normal", { action = "pane.send_key", args = { key = "ctrl+b" } })
rex.bind("tmux/c", "then_normal", { action = "client.tab.new" })
rex.bind("tmux/h", "then_normal", { action = "pane.focus", args = { direction = "left" } })
rex.bind("tmux/j", "then_normal", { action = "pane.focus", args = { direction = "down" } })
rex.bind("tmux/k", "then_normal", { action = "pane.focus", args = { direction = "up" } })
rex.bind("tmux/l", "then_normal", { action = "pane.focus", args = { direction = "right" } })
rex.bind("tmux/n", "then_normal", { action = "client.tab.next" })
rex.bind("tmux/o", "pane.focus_next")
rex.bind("tmux/p", "then_normal", { action = "client.tab.previous" })
rex.bind("tmux/z", "then_normal", { action = "pane.zoom" })

-- The base keymap also works before the optional plugins are installed.
local config_dir = os.getenv("HOME") .. "/.config/rex"
local function installed(path)
  local file = io.open(path, "rb")
  if not file then return false end
  file:close()
  return true
end

if installed(config_dir .. "/rexdiff_toggle.lua") then
  require("rexdiff")
end

local lazygit_plugin = os.getenv("HOME") .. "/ghq/github.com/nwiizo/rex-lazygit/lazygit.lua"
if installed(lazygit_plugin) then
  assert(loadfile(lazygit_plugin))(prefix)
end

local nvim_plugin = os.getenv("HOME") .. "/ghq/github.com/nwiizo/workspace_2026/tools/rex-nvim/nvim.lua"
if installed(nvim_plugin) then
  local load_nvim = assert(loadfile(nvim_plugin))
  -- Put the executable first, followed by arguments such as "-u" and an init.lua path.
  load_nvim({ "nvim" })
  rex.bind(chord("ctrl+v"), "nvim")
end

local fingers_dir = config_dir .. "/plugins/rex-fingers"
local fingers_module = fingers_dir .. "/lua/rex-fingers/init.lua"
if installed(fingers_module) then
  local fingers = dofile(fingers_module)
  fingers.setup{
    binary = fingers_dir .. "/bin/rex-fingers",
    key = chord("y"),
    -- Keep ordinary typing and IME composition in the terminal.
    overlay = "float",
    window_key = false,
  }
end
