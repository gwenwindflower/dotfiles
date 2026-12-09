local home = os.getenv("HOME")
local data = os.getenv("XDG_DATA_HOME") or (home .. "/.local/share")

local ok, err = pcall(function()
  dofile(data .. "/nvim/lazy/rex-navigator.nvim/rex/navigator.lua").setup()
end)
if not ok then
  rex.log("warn", "rex-navigator: " .. tostring(err))
end
