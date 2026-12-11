local M = {}

function M.setup(directory)
  directory = directory or (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/rex/plugins/worktrunk"
  local function register(action, name, title)
    rex.action({
      name = name,
      title = title,
      category = "Worktrunk",
      args = action == "create" and { name = "string?" } or nil,
      run = function(ctx, args)
        local target = {
          session_id = ctx.session_id,
          block_id = ctx.block_id,
        }
        local cwd = assert(dofile(directory .. "/cwd.lua")(target), "Rex has no directory for this terminal")
        local command = { "sh", directory .. "/run.sh", directory, action, ctx.session_id, cwd }
        if action == "create" then
          local branch, reason, detail = args.name
          if not branch then
            branch, reason, detail = rex.ui.input({ title = title, placeholder = "Branch name", confirm = "Create" })
          end
          if not branch and reason == "cancelled" then
            return
          end
          assert(branch and branch:find("%S"), detail or reason or "Enter a branch name")
          table.insert(command, branch)
        end
        local result = assert(rex.session.new_layer({
          session_id = ctx.session_id,
          window_id = assert(rex.session.describe_block(target)).block.window_id,
          bounds = { 0.05, 0.05, 0.9, 0.9 },
          focus = true,
          layout = rex.layout.block({
            flavor = "com.superlogical.terminal.shell",
            options = { cwd = cwd, command = command, env = { WORKTRUNK_REX_CLIENT = ctx.client_id or false } },
          }),
        }))
        return result
      end,
    })
  end
  register("switch", "floating_worktree", "Switch Worktree")
  register("create", "worktree_create", "Create Worktree")
  register("merge", "worktree_merge", "Merge Current Worktree")
  register("remove", "worktree_remove", "Remove Current Worktree")
end

return M
