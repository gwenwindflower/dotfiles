local home = os.getenv("HOME")

local function focused_terminal_cwd(ctx)
  local location, err = rex.block.call("com.superlogical.terminal", "pwd", {
    session_id = ctx.session_id,
    block_id = ctx.block_id,
  })
  if not location then
    error(err or "Rex returned no terminal location", 0)
  end
  local cwd = location.pwd or ""
  local path = cwd:match("^file://[^/]*(/.*)$")
  if path then
    cwd = path:gsub("%%(%x%x)", function(hex)
      return string.char(tonumber(hex, 16))
    end)
  end
  if cwd:sub(1, 1) ~= "/" then
    error("The focused terminal has no working directory", 0)
  end
  return cwd
end

local function floating_tool(name, title, command, cwd)
  rex.action({
    name = name,
    title = title,
    run = function(ctx)
      local layer, open_err = rex.session.new_layer({
        bounds = { 0.05, 0.05, 0.9, 0.9 },
        focus = true,
        layout = rex.layout.block({
          flavor = "com.superlogical.terminal.shell",
          options = { command = command, cwd = cwd or focused_terminal_cwd(ctx) },
        }),
      })
      if open_err then
        error(open_err, 0)
      end
      return layer
    end,
  })
end

floating_tool("floating_yazi", "Open Yazi", { "yazi" })
floating_tool("floating_lazygit", "Open Lazygit", { "lazygit" })
floating_tool("floating_worktree", "Switch Worktree", { "wt", "switch", "-x", "fish" })
floating_tool("apply_dotfiles", "Apply Dotfiles", { home .. "/.config/herdr/apply-dotfiles" }, home)
