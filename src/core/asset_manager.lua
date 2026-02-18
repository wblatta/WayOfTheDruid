-- Named-key asset registry for images, fonts, audio

local AssetManager = {}

local images = {}
local fonts = {}
local audio = {}

function AssetManager.loadImage(key, path)
    images[key] = love.graphics.newImage(path)
end

function AssetManager.getImage(key)
    local img = images[key]
    if not img then
        error("Image not found: " .. tostring(key))
    end
    return img
end

function AssetManager.loadFont(key, size, path)
    if path then
        fonts[key] = love.graphics.newFont(path, size)
    else
        fonts[key] = love.graphics.newFont(size)
    end
end

function AssetManager.getFont(key)
    local font = fonts[key]
    if not font then
        error("Font not found: " .. tostring(key))
    end
    return font
end

function AssetManager.loadAudio(key, path, sourceType)
    sourceType = sourceType or "static"
    audio[key] = love.audio.newSource(path, sourceType)
end

function AssetManager.getAudio(key)
    local src = audio[key]
    if not src then
        error("Audio not found: " .. tostring(key))
    end
    return src
end

function AssetManager.clear()
    images = {}
    fonts = {}
    audio = {}
end

return AssetManager
