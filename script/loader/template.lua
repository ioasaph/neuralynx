local base64 = _LIB("base64")

local ERR_MODULE_NOT_FOUND = 'Could not find module %s'
local ERR_MODULE_REQUIRE = 'Could not load module %s\\n%s'

local resources = setmetatable({ _decoded = { }, _encoded = { } }, {
    __index = function(self, path)
        local resource = self._decoded[path]

        if (resource == nil) then
            local encoded = self._encoded[path]
            if (encoded ~= nil) then
                resource = string.char(table.unpack(base64.decode(encoded)))
                self._decoded[path] = resource
                self._encoded[path] = nil
            end
        end

        return resource
    end
})

local cache = { }
local modules

local function require(path)
    local cached = cache[path]

    if (cached ~= nil) then
        return cached
    end

    local module = modules[path]
    assert(module ~= nil, string.format(ERR_MODULE_NOT_FOUND, path))

    local ok, value = pcall(module)
    assert(ok, string.format(ERR_MODULE_REQUIRE, path, value))

    cache[path] = value or true
    return value
end
