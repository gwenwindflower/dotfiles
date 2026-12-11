-- reload this config
rex.bind("ctrl+space>cmd+r", "client.config.reload")
-- free up keys for pass-through
rex.unbind("cmd+f") -- fish: launch yazi / nvim: launch yazi
rex.unbind("cmd+g") -- fish: launch lazygit / nvim: launch lazygit
rex.unbind("shift+cmd+g") -- fish: wt switch
rex.unbind("ctrl+cmd+f") -- fish: forward complete by token / navigate forward
-- rex.unbind("ctrl+cmd+b") -- fish: backward delete by token / navigate back
rex.unbind("alt+cmd+f") -- fish: launch Finder in cwd
rex.unbind("cmd+r") -- fish: refresh terminal in place
-- rex.unbind("shift+cmd+r") -- fish: refresh terminal and clear
-- rex.unbind("ctrl+cmd+r") -- fish: refresh terminal, clear, and go to home dir
rex.unbind("alt+cmd+w") -- close tab
-- panes
rex.bind("ctrl+space>z", "pane.zoom")
rex.bind("ctrl+cmd+enter", "pane.float")
rex.bind("shift+cmd+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>ctrl+v", "pane.split", { direction = "right" })
rex.bind("shift+cmd+-", "pane.split", { direction = "down" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })
rex.bind("ctrl+space>ctrl+s", "pane.split", { direction = "down" })
rex.bind("ctrl+cmd+j", "pane.move.down")
rex.bind("ctrl+cmd+k", "pane.move.up")
rex.bind("ctrl+cmd+h", "pane.move.left")
rex.bind("ctrl+cmd+l", "pane.move.right")
rex.bind("ctrl+space>d", "pane.close")
rex.bind("cmd+i", "pane.rename")
rex.bind("shift+cmd+o", "pane.go_to_directory")
rex.bind("ctrl+space>[", "pane.copy_mode.enter")
rex.bind("ctrl+down", "pane.resize", { direction = "down" })
rex.bind("ctrl+up", "pane.resize", { direction = "up" })
rex.bind("ctrl+left", "pane.resize", { direction = "left" })
rex.bind("ctrl+right", "pane.resize", { direction = "right" })
-- tabs
rex.bind("ctrl+space>c", "client.tab.new")
rex.bind("ctrl+cmd+i", "client.tab.rename")
rex.bind("ctrl+cmd+[", "client.tab.move", { direction = "backward" })
rex.bind("ctrl+cmd+]", "client.tab.move", { direction = "forward" })
rex.bind("ctrl+cmd+w", "client.tab.close")
rex.bind("ctrl+space>shift+d", "client.tab.close")
-- sessions
rex.bind("alt+cmd+n", "client.window.new")
rex.bind("shift+cmd+n", "session.new")
rex.bind("cmd+o", "session.switch")
rex.bind("ctrl+space>cmd+o", "open_project")
rex.bind("shift+cmd+k", "session.previous")
rex.bind("shift+cmd+j", "session.next")
rex.bind("shift+cmd+w", "session.close")
rex.bind("alt+cmd+r", "session.refresh")
-- client+terminal
rex.bind("cmd+/", "client.find.open")
rex.bind("cmd+k", "client.palette.toggle")
rex.bind("cmd+e", "com.superlogical.terminal.clear")
rex.bind("ctrl+shift+b", "client.prompt.previous")
rex.bind("ctrl+shift+f", "client.prompt.next")
rex.bind("cmd+[", "client.navigate.back")
rex.bind("cmd+]", "client.navigate.forward")

-- floating tools
rex.bind("ctrl+space>cmd+f", "floating_yazi")
rex.bind("ctrl+space>cmd+g", "floating_lazygit")
rex.bind("ctrl+space>shift+cmd+g", "floating_worktree")
rex.bind("ctrl+space>shift+g", "worktree_create")
rex.bind("ctrl+space>ctrl+g", "worktree_merge")
rex.bind("ctrl+space>alt+g", "worktree_remove")
rex.bind("ctrl+space>ctrl+m", "apply_dotfiles")
