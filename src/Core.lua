local ModuleTrigger = require("util/Enum.lua").ModuleTrigger

local Core = class()
Core.TICK_IN_SECONDS = 0.05

Core._TickTimer = -1
Core._ModuleGroups = {
    require("module/group/GroupMovement.lua")
}

---Ticks the programme and queues another tick.
function Core._tick()
    for _, group in pairs(Core._ModuleGroups) do
        for _, module in pairs(group:getModules()) do
            if (module:getTrigger() == ModuleTrigger.Toggle and module:isEnabled()) then
                module:run()
            end
        end
    end

    Core._TickTimer = os.startTimer(Core.TICK_IN_SECONDS)
end

---Starts the programme and event loop.
function Core.start()
    Core._tick()

    while (true) do
        local data = { os.pullEvent() }
        local event = table.remove(data, 1)

        if (event == "timer") then
            local id = data[1]
            if (id == Core._TickTimer) then -- Indefinitely keep the script alive and tick modules
                Core._tick()
            end
        end

        for _, group in pairs(Core._ModuleGroups) do
            for _, module in pairs(group:getModules()) do
                if (module:getTrigger() == ModuleTrigger.Event and module:isEnabled()) then
                    module:run(event, data)
                end
            end
        end
    end
end

return Core
