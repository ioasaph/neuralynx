local Module = require("module/Module.lua")
local ModuleGroup = require("module/group/ModuleGroup.lua")

local ModuleTrigger = require("util/Enum.lua").ModuleTrigger

return ModuleGroup:new("Movement", {
    Module:new("Anti-Trap", ModuleTrigger.Toggle, { }, function()
        local launch = link.getUpgradeFunctions().kinetic.launch
        local info = link.getInfo()

        if (info.isInPowderedSnow) then
            launch(0.0, -90.0, 3.0)
        end
    end)
})
