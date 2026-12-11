local root = rex.args.path
local function call(method, args)
  args.session_id = rex.session_id
  return assert(rex.call(method, args))
end

if rex.args.mode == "dock" then
  local branch = rex.exec({ "git", "-C", root, "branch", "--show-current" })
  local label = branch and branch.ok and branch.stdout:match("^(.-)\n$")
  local window = call("session.new_window", {
    window_label = (label and label ~= "" and label or root:match("[^/]+$")):sub(1, 128),
    focus = false,
    layout = rex.layout.block({ flavor = "com.superlogical.terminal.shell", options = { cwd = root } }),
  })
  local anchor = window.block_ids[1]
  local moved, err = rex.call("session.move_block", {
    session_id = rex.session_id,
    block_id = rex.block_id,
    anchor_block_id = anchor,
  })
  call("block.close", { block_id = anchor })
  assert(moved, err)
  call("session.focus_block", { block_id = rex.block_id })
  local client = os.getenv("WORKTRUNK_REX_CLIENT")
  if client and client ~= "" then
    local selected, select_err = rex.call("client.perform", {
      client_id = client,
      session_id = rex.session_id,
      block_id = rex.block_id,
      action = "session.select",
      args = { session_id = rex.session_id, window_id = window.window_id },
    })
    if not selected then
      io.stderr:write("Could not select the worktree tab: " .. tostring(select_err) .. "\n")
    end
  end
else
  local directory = dofile(rex.args.plugin .. "/cwd.lua")
  local members = {}
  local previous = rex.args.members or {}
  if type(previous) == "string" then
    previous = assert(rex.json.decode(previous))
  end
  local failures = {}
  for _, block in ipairs(call("session.list_blocks", {}).blocks) do
    if block.creator_name == "com.superlogical.terminal" and block.block_id ~= rex.block_id then
      local args = { session_id = rex.session_id, block_id = block.block_id }
      local path = directory(args)
      local inside = path and (path == root or path:sub(1, #root + 1) == root .. "/")
      if rex.args.mode == "members" then
        if inside then
          members[block.block_id] = true
        end
      elseif inside or (previous[block.block_id] and (not path or path:sub(1, #rex.args.trash) == rex.args.trash)) then
        local closed, err = rex.call("block.close", args)
        if not closed then
          table.insert(failures, tostring(err))
        end
      end
    end
  end
  assert(#failures == 0, table.concat(failures, "\n"))
  if rex.args.mode == "members" then
    return members
  end
end
