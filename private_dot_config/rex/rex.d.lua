---@meta

---@class Rex
rex = {}

---@class Rex.ActionContext
---@field session_id? string
---@field block_id? string
---@field client_id? string
---@field origin? string
---@field server? string

---@class Rex.Action
---@field name string
---@field title string
---@field run fun(ctx: Rex.ActionContext, args: table): any
---@field description? string
---@field category? string
---@field keywords? string
---@field args? table
---@field repeats? boolean

---@class Rex.KeyEvent
---@field keybinding string
---@field prefix? string[]

---@alias Rex.KeyHandler fun(ctx: Rex.ActionContext, event: Rex.KeyEvent): boolean?

---@param key string
---@param action string
---@param args? table
---@overload fun(key: string, handler: Rex.KeyHandler)
function rex.bind(key, action, args) end

---@param key string
---@param target? string|Rex.KeyHandler
---@overload fun(binding: table): integer
---@return integer
function rex.unbind(key, target) end

---@class Rex.ModeOptions
---@field exclusive? boolean Defaults to false.

---Declare a key mode and set its options during config load.
---@param name string
---@param options? Rex.ModeOptions
function rex.mode(name, options) end

---@param action Rex.Action
function rex.action(action) end

rex.block = {}

---@param creator string
---@param method string
---@param args? table
---@return table<string, any>? result
---@return string? error
function rex.block.call(creator, method, args) end

---@class Rex.BlockOptions
---@field flavor string
---@field options? table
---@field label? string

rex.layout = {}

---@param block Rex.BlockOptions
---@return table layout
function rex.layout.block(block) end

---@class Rex.LayerOptions
---@field session_id? string
---@field window_id? string
---@field bounds number[] Horizontal position, vertical position, width, and height, as fractions of the window.
---@field layout table
---@field focus? boolean
---@field idempotency_key? string

rex.session = {}

---@param layer Rex.LayerOptions
---@return table<string, any>? result
---@return string? error
function rex.session.new_layer(layer) end

---@param level "debug"|"info"|"warn"|"error"
---@param message string
---@overload fun(message: string)
function rex.log(level, message) end
