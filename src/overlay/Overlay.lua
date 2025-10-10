local SubOverlayModuleList = require("overlay/sub/SubOverlayModuleList.lua")

local Overlay = class()

function Overlay:init(core)
    self._display = link.getUpgradeFunctions().overlay
    self._display.clearAll()

    self._moduleList = SubOverlayModuleList:new(self._display, core.getModuleGroups())
end

--- Updates all overlay elements and sends it to the client
function Overlay:update()
    self._display.send()
    self._moduleList:update()
end

return Overlay
