local TableUtil = class()

---Checks whether the table contains the given value.
---@param t any[] The table to search
---@param value any The value to match against
---@return boolean found Whether the table contains the given value
function TableUtil.contains(t, value)
    for _, v in pairs(t) do
        if (v == value) then
            return true
        end
    end

    return false
end

return TableUtil
