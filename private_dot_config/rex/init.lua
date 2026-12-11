require("actions.open_project")
require("actions.browser_pane")
require("tools.floating_tools")
require("keys.keybinds")
require("modes.resize")
require("plugins.rex_navigator")

-- >>> leaf >>>
-- Managed by `leaf rex install`; `leaf rex uninstall` removes it.
-- plugin: f49552ee7f638a32
dofile("/Users/winnie/.config/rex/plugins/leaf/init.lua").setup({ bin = { "/opt/homebrew/bin/leaf" } })
-- open: idle classic
-- <<< leaf <<<
