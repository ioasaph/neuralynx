local ModuleGroup = class()

---@param name string The name of the module group
---@param modules table The table of modules that are part of this category
function ModuleGroup:init(name, modules)
    self._name = name
    self._modules = modules
end

function ModuleGroup:getName()
    return self._name
end

function ModuleGroup:getModules()
    return self._modules
end

return ModuleGroup
