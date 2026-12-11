local LEAF = "/opt/homebrew/bin/leaf"
local SHELL = "com.superlogical.terminal.shell"

rex.action({
  name = "open_in_browser_pane",
  title = "Open URL in Browser Pane",
  description = "Opens a URL in a leaf browser pane beside the focused pane.",
  category = "Browser",
  keywords = "browser url link web terminal-browser leaf localhost",
  args = { url = "string" },
  run = function(ctx, args)
    local layout = {
      block = { flavor = SHELL, label = "browser", options = { command = { LEAF, "browser", args.url } } },
    }
    if ctx.block_id == nil then
      local _, err = rex.session.new_window({ label = "browser", layout = layout, focus = true })
      if err ~= nil then
        error("Could not open a browser tab: " .. tostring(err), 0)
      end
      return
    end
    local _, err = rex.session.new_split({
      anchor_id = ctx.block_id,
      direction = "horizontal",
      side = "after",
      focus = true,
      layout = layout,
    })
    if err ~= nil then
      error("Could not open a browser pane: " .. tostring(err), 0)
    end
  end,
})
