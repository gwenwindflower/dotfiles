local root = os.getenv("HOME") .. "/dev"

local function project_title(cwd)
  return cwd == root and "dev" or cwd:sub(#root + 2)
end

rex.action({
  name = "open_project",
  title = "Open Project…",
  category = "Session",
  keywords = "git repository repo launcher",
  run = function(ctx)
    if ctx.server then
      error("Switch to a local Rex session to open a project from ~/dev", 0)
    end

    local scan, scan_err = rex.exec({
      "fd",
      "--hidden",
      "--no-ignore",
      "--prune",
      "--type",
      "d",
      "--type",
      "f",
      "--glob",
      "--print0",
      ".git",
      root,
    }, {
      env = { PATH = (os.getenv("PATH") or "/usr/bin:/bin") .. ":/opt/homebrew/bin:/usr/local/bin" },
      timeout = 10,
    })
    if not scan then
      error("Could not scan ~/dev with fd: " .. scan_err, 0)
    end
    if not scan.ok then
      local reason = scan.timed_out and "scan timed out" or scan.stderr
      error("Could not scan ~/dev: " .. reason, 0)
    end

    local items = {}
    for marker in scan.stdout:gmatch("([^%z]+)%z") do
      local cwd = marker:gsub("/%.git/?$", "")
      items[#items + 1] = {
        id = cwd,
        title = project_title(cwd),
        icon = "folder",
      }
    end
    if #items == 0 then
      error("No Git checkouts found under ~/dev", 0)
    end
    table.sort(items, function(a, b)
      return a.title < b.title
    end)

    local cwd, reason, detail = rex.ui.pick({
      title = "Open Project",
      placeholder = "Search Git repositories in ~/dev",
      items = items,
    })
    if not cwd then
      if reason == "cancelled" then
        return
      end
      error("Could not pick a project: " .. (detail or reason), 0)
    end

    local checkout = rex.exec({ "git", "-C", cwd, "rev-parse", "--show-prefix" }, { timeout = 5 })
    if not checkout or not checkout.ok or checkout.stdout ~= "\n" then
      error("Could not open " .. cwd .. " as a Git checkout", 0)
    end

    local session, create_err = rex.call("session.create", {
      label = project_title(cwd),
      initial_windows = {
        {
          layout = rex.layout.block({
            flavor = "com.superlogical.terminal.shell",
            options = { cwd = cwd },
          }),
        },
      },
    })
    if not session then
      error("Could not create the project session: " .. create_err, 0)
    end
    if ctx.client_id then
      rex.client.queue("session.select", { session_id = session.session_id })
    end
    return session
  end,
})
