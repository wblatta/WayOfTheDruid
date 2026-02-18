local push = require("lib.push")
local Gamestate = require("lib.hump.gamestate")
local flux = require("lib.flux")

local GAME_WIDTH = 320
local GAME_HEIGHT = 180

-- Detect test mode
local testMode = false
for _, a in ipairs(arg) do
    if a == "--test" then
        testMode = true
        break
    end
end

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")

    if testMode then
        local runner = require("tests.framework.runner")
        local passed, failed = runner.run()
        if failed > 0 then
            love.event.quit(1)
        else
            love.event.quit(0)
        end
        return
    end

    local windowWidth, windowHeight = love.graphics.getDimensions()
    push:setupScreen(GAME_WIDTH, GAME_HEIGHT, windowWidth, windowHeight, {
        fullscreen = false,
        resizable = true,
        pixelperfect = false,
    })

    Gamestate.switch(require("src.states.boot"))
end

function love.update(dt)
    flux.update(dt)
    local current = Gamestate.current()
    if current and current.update then
        current:update(dt)
    end
end

function love.draw()
    push:start()
    local current = Gamestate.current()
    if current and current.draw then
        current:draw()
    end
    push:finish()
end

function love.resize(w, h)
    push:resize(w, h)
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    elseif key == "f11" then
        push:switchFullscreen()
    end
    local current = Gamestate.current()
    if current and current.keypressed then
        current:keypressed(key)
    end
end

function love.mousepressed(x, y, button)
    local gameX, gameY = push:toGame(x, y)
    if gameX and gameY then
        local current = Gamestate.current()
        if current and current.gameMousepressed then
            current:gameMousepressed(gameX, gameY, button)
        end
    end
end

function love.mousemoved(x, y, dx, dy)
    local gameX, gameY = push:toGame(x, y)
    if gameX and gameY then
        local current = Gamestate.current()
        if current and current.gameMousemoved then
            current:gameMousemoved(gameX, gameY, dx, dy)
        end
    end
end
