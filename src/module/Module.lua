local TableUtil = require("util/TableUtil.lua")

local Module = class()

---@param name string The name of the module
---@param trigger number The trigger of the module, see the `ModuleTrigger` enum
---@param events string[]? The event filter of the module
---@param action function The action to perform when the module is triggered
function Module:init(name, trigger, events, action)
    self._name = name
    self._trigger = trigger
    self._events = events
    self._action = action

    self._enabled = false
end

---Performs the action associated with the module, given that it passes the event filter.
---If the event filter is nil or empty, it will always run.
---@param event string? The event that triggered the module to run
---@param data any[]? The data associated with the event
function Module:run(event, data)
    if (self._events and #self._events > 0) then
        if (not TableUtil.contains(self._events, event)) then
            return
        end
    end

    self._action(event, data)
end

function Module:getName()
    return self._name
end

function Module:getTrigger()
    return self._trigger
end

function Module:isEnabled()
    return self._enabled
end

---@param state boolean
function Module:setEnabled(state)
    self._enabled = state
end

return Module
