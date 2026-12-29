-- The Mac client owns the key mode. A short-lived Rex script times its expiry.
local function marker(client)
  assert(client and client:match("^client:[%x%-]+$"), "Pane navigation needs a Rex client")
  local tmp = assert(os.getenv("TMPDIR"), "Cannot find the user's temporary directory")
  return tmp .. "/rex-pane-navigation-" .. client
end

local function activity(path, token)
  local file = io.open(path, "r")
  if not file then return end
  local size
  if file:read("*l") == token then size = file:seek("end") end
  file:close()
  return size
end

if rex.args and rex.args.watch then
  local client, token = rex.args.watch, rex.args.token
  local path = marker(client)
  local previous, idle_ticks = activity(path, token), 0
  while previous do
    rex.sleep(0.1)
    local size = activity(path, token)
    if not size then return end
    idle_ticks = size == previous and idle_ticks + 1 or 0
    if idle_ticks >= 7 then
      assert(rex.client.perform{ client_id = client, action = "client.mode.exit" })
      return
    end
    previous = size
  end
  return
end

return function(chord)
  rex.mode("navigate", { exclusive = true })
  rex.action{
    name = "navigate_pane", title = "Navigate between panes", repeats = true,
    args = { direction = "string", start = "boolean?" },
    run = function(ctx, args)
      local path = marker(ctx.client_id)
      if args.start then
        local token = os.tmpname()
        local file = assert(io.open(token, "w"))
        assert(file:write(token, "\n"))
        assert(file:close())
        assert(os.rename(token, path))
        local cli = "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"
        local script = os.getenv("HOME") .. "/.config/rex/navigation.lua"
        assert(rex.exec.start({ cli, "--autostart=false", "do", script,
          "watch=" .. ctx.client_id, "token=" .. token }, { detach = true }))
        rex.client.queue("client.mode.enter", { name = "navigate" })
      else
        local file = assert(io.open(path, "a"))
        assert(file:write("."))
        assert(file:close())
      end
      rex.client.queue("pane.focus", { direction = args.direction, wrap = false })
    end,
  }
  rex.action{
    name = "stop_pane_navigation", title = "Finish navigating panes",
    run = function(ctx)
      os.remove(marker(ctx.client_id))
      rex.client.queue("client.mode.exit")
    end,
  }
  for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    for _, move_key in ipairs({ key, direction }) do
      rex.bind(chord(move_key), "navigate_pane", { direction = direction, start = true })
      rex.bind("navigate/" .. move_key, "navigate_pane", { direction = direction })
    end
    rex.bind(chord("shift+" .. key), "pane.resize", { direction = direction })
  end
  rex.bind("navigate/esc", "stop_pane_navigation")
end
