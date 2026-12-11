local TERMINAL_BROWSER = "/opt/homebrew/bin/terminal-browser"
local SHELL = "com.superlogical.terminal.shell"

local function clipboard_text()
  local result = rex.exec({ "/usr/bin/pbpaste" })
  if type(result) ~= "table" or not result.ok then
    return nil
  end
  local text = result.stdout:match("^%s*(.-)%s*$")
  if text == "" or text:find("%s") then
    return nil
  end
  return text
end

local function open_beside(ctx, url)
  if ctx.block_id == nil then
    error("Run this from a Rex pane; there is no focused pane to split.", 0)
  end
  local _, err = rex.session.new_split({
    anchor_id = ctx.block_id,
    direction = "horizontal",
    side = "after",
    focus = true,
    layout = {
      block = { flavor = SHELL, label = "browser", options = { command = { TERMINAL_BROWSER, "open", url } } },
    },
  })
  if err ~= nil then
    error("Could not open a browser pane: " .. tostring(err), 0)
  end
end

local function ask_for_url()
  local url = rex.ui.input({
    title = "Open in terminal-browser",
    placeholder = "URL, localhost:port, or path to an HTML file",
    value = clipboard_text(),
  })
  if url == nil or url == "" then
    return nil
  end
  return url
end

rex.action({
  name = "open_in_browser_pane",
  title = "Open URL in Browser Pane",
  description = "Opens a URL in terminal-browser beside the focused pane, asking for it when none is given.",
  category = "Browser",
  keywords = "browser url link web terminal-browser localhost open",
  args = { url = "string?" },
  run = function(ctx, args)
    local url = args.url or ask_for_url()
    if url ~= nil then
      open_beside(ctx, url)
    end
  end,
})

rex.action({
  name = "open_clipboard_in_browser_pane",
  title = "Open Clipboard in Browser Pane",
  description = "Opens the URL on the clipboard in terminal-browser beside the focused pane.",
  category = "Browser",
  keywords = "browser url link web terminal-browser localhost clipboard paste open",
  run = function(ctx)
    local url = clipboard_text() or ask_for_url()
    if url ~= nil then
      open_beside(ctx, url)
    end
  end,
})

rex.bind("ctrl+space>o", "open_in_browser_pane")
rex.bind("ctrl+space>shift+o", "open_clipboard_in_browser_pane")
