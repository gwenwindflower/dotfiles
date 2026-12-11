return function(target)
  local terminal = "com.superlogical.terminal"
  local process = rex.block.call(terminal, "process", target)
  local cwd = process and process.foreground and process.foreground.cwd
  if cwd and cwd:sub(1, 1) == "/" then
    return cwd
  end
  local location = rex.block.call(terminal, "pwd", target)
  local path = location and location.pwd and location.pwd:match("^file://[^/]*(/.*)$")
  if path then
    return (path:gsub("%%(%x%x)", function(hex)
      return string.char(tonumber(hex, 16))
    end))
  end
end
