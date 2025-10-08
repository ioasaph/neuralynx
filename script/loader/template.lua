local base64 = _LIB("base64")
local class = _LIB("class")

local modules, resources
local cache = { }

---Loads a module in the bundle, or fetches its cached value.
---@param path string The absolute path to the module
---@return any? value The return value of the module
local function require(path)
    local cached = cache[path]

    if (cached ~= nil) then
        return cached
    end

    local module = modules[path]
    assert(module ~= nil, string.format("Could not find module %s", path))

    local ok, value = pcall(module)
    assert(ok, string.format("Could not load module %s\n%s", path, value))

    cache[path] = value or true
    return value
end

---Load a resource in the bundle.
---@param path string The absolute path to the resource
---@param asString? boolean Whether the resource should be decoded as a string
---@return table<number>|string resource The resource in either its byte or string representation
local function loadResource(path, asString)
    asString = asString == nil and false or asString

    local resource = resources[path]
    assert(resource ~= nil, string.format("Could not find resource %s", path))

    resource = base64.decode(resource)
    if (asString) then
        resource = string.char(table.unpack(resource))
    end

    return resource
end
