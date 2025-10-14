local SubOverlay = require("overlay/sub/SubOverlay.lua")

local SubOverlayModuleList = SubOverlay:extend()
SubOverlayModuleList.WIDTH_PER_LETTER = 5.0

SubOverlayModuleList.COLOUR_ENABLED = 0x3366CC
SubOverlayModuleList.COLOUR_DISABLED = 0xFFFFFF

SubOverlayModuleList.INITIAL_OFFSET_X = 10.0
SubOverlayModuleList.INITIAL_OFFSET_Y = 10.0

---@param display table The current Link overlay reference
---@param groups table The module groups in use by the programme
function SubOverlayModuleList:init(display, groups)
    self._display = display
    self._list = { }

    local maxLength = 16 -- The length of the longest group/module name
    for _, group in pairs(groups) do
        maxLength = math.max(maxLength, #group:getName())
        for _, module in pairs(group:getModules()) do
            maxLength = math.max(maxLength, #module:getName())
        end
    end

    -- TODO: Refactor into smaller methods, and implement a more user-friendly wrapper for Link HUD elements
    local width = maxLength*SubOverlayModuleList.WIDTH_PER_LETTER
    local offsetY = SubOverlayModuleList.INITIAL_OFFSET_Y
    for _, group in pairs(groups) do
        local groupName = group:getName()
        self._display.addOrUpdateRectElement(string.format("Group%sBg", groupName), SubOverlayModuleList.INITIAL_OFFSET_X, offsetY, width, 35, 0x101010, 100)
        self._display.addOrUpdateTextElement(string.format("Group%sFg", groupName), groupName, SubOverlayModuleList.INITIAL_OFFSET_X, offsetY, 0xFFFFFF, 1.25)

        offsetY = offsetY + 35.0

        for _, module in pairs(group:getModules()) do
            local moduleName = module:getName()

            local index = #self._list + 1
            local data = { key = string.format("Module%sFg", moduleName), module = module }
            data.params = { data.key, moduleName, SubOverlayModuleList.INITIAL_OFFSET_X, offsetY, SubOverlayModuleList.COLOUR_DISABLED, 0.75 }

            self._display.addOrUpdateRectElement(string.format("Module%sBg", moduleName), SubOverlayModuleList.INITIAL_OFFSET_X, offsetY, width, 25, ((index - 1) % 2 == 0) and 0x1C1C1C or 0x1F1F1F, 65)
            self._display.addOrUpdateTextElement(table.unpack(data.params))

            self._list[index] = data
            offsetY = offsetY + 25.0
        end
    end
end

function SubOverlayModuleList:update()
    for _, entry in pairs(self._list) do
        -- Update text colour to match its state
        entry.params[5] = entry.module.enabled and SubOverlayModuleList.COLOUR_ENABLED or SubOverlayModuleList.COLOUR_DISABLED
        self._display.addOrUpdateTextElement(table.unpack(entry.params))
    end
end

return SubOverlayModuleList
