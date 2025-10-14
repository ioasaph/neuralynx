local Debounce = class()

---@param duration number The duration of every debounce, in seconds
function Debounce:init(duration)
    self._duration = duration
    ---The timestamp the debounce will remain active until.
    self._until = -math.huge
end

---Refreshes the debounce with the initial duration.
function Debounce:debounce()
    self._until = os.clock() + self._duration
end

---@return boolean debounced Whether the debounce is currently active.
function Debounce:isDebounced()
    return os.clock() < self._until
end

return Debounce
