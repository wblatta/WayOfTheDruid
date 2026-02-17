-- Frozen enum tables that error on unknown keys or mutation

local function makeEnum(name, values)
    local enum = {}
    for k, v in pairs(values) do
        enum[k] = v
    end

    return setmetatable({}, {
        __index = function(_, key)
            if enum[key] ~= nil then
                return enum[key]
            end
            error("Unknown " .. name .. " key: " .. tostring(key))
        end,
        __newindex = function(_, key, _)
            error(name .. " is immutable, cannot set key: " .. tostring(key))
        end,
        __pairs = function()
            return pairs(enum)
        end,
    })
end

local Constants = {}

Constants.STRAINS = makeEnum("STRAINS", {
    GEANTRAI = "geantrai",
    GOLTRAI = "goltrai",
    SUANTRAI = "suantrai",
    BLIGHT = "blight",
    NONE = "none",
})

Constants.VIEWS = makeEnum("VIEWS", {
    MAP = "map",
    SIDE = "side",
    POV = "pov",
})

Constants.BLIGHT_LEVELS = makeEnum("BLIGHT_LEVELS", {
    HEALTHY = "healthy",
    FADING = "fading",
    BLIGHTED = "blighted",
    SILENT = "silent",
})

Constants.GAME_WIDTH = 320
Constants.GAME_HEIGHT = 180
Constants.TILE_SIZE = 32

return Constants
