local Gamestate = require("lib.hump.gamestate")
local Game = require("src.core.game")

local Boot = {}

function Boot:enter()
    Game.setup()

    -- Load default fonts
    Game.assetManager.loadFont("small", 8)
    Game.assetManager.loadFont("medium", 10)
    Game.assetManager.loadFont("large", 16)
end

function Boot:update(dt)
    Gamestate.switch(require("src.states.start_menu"))
end

function Boot:draw()
end

return Boot
