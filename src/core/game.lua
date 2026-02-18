-- Game singleton holding refs to all core systems

local Game = {}

function Game.setup()
    Game.constants = require("src.core.constants")
    Game.palette = require("src.core.palette")
    Game.eventBus = require("src.core.event_bus")
    Game.assetManager = require("src.core.asset_manager")

    Game.eventBus.debug = true
end

return Game
