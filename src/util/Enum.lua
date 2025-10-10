---Creates an enum.
---@param ... string The members of the enum
---@return table enum The newly-created enum with members mapped to ordinal values and vice versa
local function createEnum(...)
    local enum = { }

    for ordinal, member in pairs({...}) do
        enum[ordinal] = member
        enum[member] = ordinal
    end

    return enum
end

return {
    ModuleTrigger = createEnum(
        "Invoke", -- Manual trigger by using a command
        "Toggle", -- Automatic trigger every tick, if it is activated
        "Event" -- Automatic trigger by given events, if it is activated
    ),
    ScrollDirection = createEnum("Up", "Down")
}
