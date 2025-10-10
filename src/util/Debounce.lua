local Debounce = class()

function Debounce:init(duration)
    self._duration = duration
    self._until = -math.huge
end

function Debounce:debounce()
    self._until = os.clock() + self._duration
end

function Debounce:isDebounced()
    return os.clock() < self._until
end

return Debounce
