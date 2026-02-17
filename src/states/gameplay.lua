local Game = require("src.core.game")

local Gameplay = {}

local GAME_WIDTH = 320
local GAME_HEIGHT = 180

function Gameplay:enter()
    Game.eventBus.emit("test:ping")
end

function Gameplay:update(dt)
end

function Gameplay:draw()
    local palette = Game.palette

    -- Purple sky
    love.graphics.setColor(palette.getColor("suantrai", "mid"))
    love.graphics.rectangle("fill", 0, 0, GAME_WIDTH, 120)

    -- Green ground
    love.graphics.setColor(palette.getColor("geantrai", "green"))
    love.graphics.rectangle("fill", 0, 120, GAME_WIDTH, 60)

    -- Gold "Brigid" square
    love.graphics.setColor(palette.getColor("geantrai", "light"))
    love.graphics.rectangle("fill", GAME_WIDTH / 2 - 16, 120 - 32, 32, 32)

    -- Debug text overlay
    local smallFont = Game.assetManager.getFont("small")
    love.graphics.setFont(smallFont)
    love.graphics.setColor(palette.ui.text)
    love.graphics.print("Gameplay - placeholder", 4, 4)
    love.graphics.print("ESC to quit, F11 fullscreen", 4, 14)

    love.graphics.setColor(1, 1, 1, 1)
end

return Gameplay
