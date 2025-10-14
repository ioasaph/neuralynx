local Overlay = require("overlay/Overlay.lua")

local ModuleTrigger = require("util/Enum.lua").ModuleTrigger

local Core = class()
Core.TICK_IN_SECONDS = 0.05

---The owner of the programme, AKA: the player who ran the script.
Core._Owner = link.getInfo()
---The ID of the current tick timer.
Core._TickTimer = -1
---Every (enabled) module group.
Core._ModuleGroups = {
    require("module/group/GroupMovement.lua")
}

---Starts the programme and event loop.
function Core.start()
    Core._Overlay = Overlay:new(Core)
    Core._tick()

    Core.sendMessage("Welcome to Neuralynx &d<3")

    while (true) do
        local data = { os.pullEvent() }
        local event = table.remove(data, 1)

        if (event == "timer") then
            local id = data[1]
            if (id == Core._TickTimer) then -- Indefinitely keep the script alive and tick modules
                Core._tick()
            end
        elseif (event == "chat_message") then
            local username, message = table.unpack(data)
            if (username == Core._Owner.name) then
                Core._parseCommand(message)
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

---Ticks the programme and queues another tick.
function Core._tick()
    for _, group in pairs(Core._ModuleGroups) do
        for _, module in pairs(group:getModules()) do
            if (module:getTrigger() == ModuleTrigger.Toggle and module:isEnabled()) then
                module:run()
            end
        end
    end

    Core._Overlay:update()
    Core._TickTimer = os.startTimer(Core.TICK_IN_SECONDS)
end

---Parses a message into a command and executes it.
---@param message string The raw message to parse
function Core._parseCommand(message)
    local prefix = '.'

    if (#message == 1 or message:sub(1, 1) ~= prefix) then
        return
    end

    local args = { }
    for arg in message:sub(2):gmatch("%S+") do
        args[#args + 1] = arg
    end

    local command = table.remove(args, 1):lower()

    if (command == "module") then
        local moduleName = ((args[1] == nil) and ("") or args[1])

        for _, group in pairs(Core._ModuleGroups) do
            for _, module in pairs(group:getModules()) do
                if (module:getName():lower() == moduleName) then
                    if (module:getTrigger() == ModuleTrigger.Invoke) then
                        Core.sendMessage(string.format("Running module %s", module:getName()))
                        module:run()
                        return
                    else
                        Core.sendMessage(string.format("Enabling module %s", module:getName()))
                        module:setEnabled(not module:isEnabled())
                        return
                    end
                end
            end
        end

        Core.sendMessage("&cNo such module.")
    else
        Core.sendMessage("&cNo such command.")
    end
end

---Sends the given player or the owner of the programme a private chat message.<br><br>
---The character `&` is automatically replaced with the chat format character in the given message.<br>
---See [Formatting codes](https://minecraft.wiki/w/Formatting_codes) on the Minecraft wiki for available formatting.
---@param message string The message to send
---@param playerName string? The username of the player to send the message to, or the owner by default
function Core.sendMessage(message, playerName)
    link.getUpgradeFunctions().chatty.sendMessageToPlayer(
        Core._format(string.format("&r&7%s", message)),
        playerName or Core._Owner.name,
        Core._format("&3&lNeuralynx &8-"),
        " >"
    )
end

function Core._format(message)
    local formattingEscape = '\167'
    local formattingSymbol = '&'

    return message:gsub(formattingSymbol, formattingEscape)
end

function Core.getModuleGroups()
    return Core._ModuleGroups
end

return Core
