local Gamestate = require("lib.hump.gamestate")
local Game = require("src.core.game")

local StartMenu = {}

local GAME_WIDTH = 320
local GAME_HEIGHT = 180

-- Button definition
local button = {
    x = GAME_WIDTH / 2 - 50,
    y = 110,
    w = 100,
    h = 20,
    hover = false,
}

local function pointInRect(px, py, rx, ry, rw, rh)
    return px >= rx and px <= rx + rw and py >= ry and py <= ry + rh
end

function StartMenu:enter()
end

function StartMenu:update(dt)
end

function StartMenu:draw()
    local palette = Game.palette

    -- Dark background
    love.graphics.clear(palette.ui.background)

    -- Title: "Sli an Drui" in gold
    local largeFont = Game.assetManager.getFont("large")
    love.graphics.setFont(largeFont)
    love.graphics.setColor(palette.ui.title_gold)
    local title = "Sli an Drui"
    local titleW = largeFont:getWidth(title)
    love.graphics.print(title, math.floor(GAME_WIDTH / 2 - titleW / 2), 40)

    -- Subtitle in silver
    local mediumFont = Game.assetManager.getFont("medium")
    love.graphics.setFont(mediumFont)
    love.graphics.setColor(palette.ui.title_silver)
    local subtitle = "Way of the Druid"
    local subtitleW = mediumFont:getWidth(subtitle)
    love.graphics.print(subtitle, math.floor(GAME_WIDTH / 2 - subtitleW / 2), 65)

    -- New Game button
    if button.hover then
        love.graphics.setColor(palette.ui.button_hover)
    else
        love.graphics.setColor(palette.ui.button)
    end
    love.graphics.rectangle("fill", button.x, button.y, button.w, button.h)

    -- Button border
    love.graphics.setColor(palette.ui.title_silver)
    love.graphics.rectangle("line", button.x, button.y, button.w, button.h)

    -- Button text
    local smallFont = Game.assetManager.getFont("small")
    love.graphics.setFont(smallFont)
    love.graphics.setColor(palette.ui.text)
    local btnText = "New Game"
    local btnTextW = smallFont:getWidth(btnText)
    local btnTextH = smallFont:getHeight()
    love.graphics.print(btnText,
        math.floor(button.x + button.w / 2 - btnTextW / 2),
        math.floor(button.y + button.h / 2 - btnTextH / 2))

    love.graphics.setColor(1, 1, 1, 1)
end

function StartMenu:keypressed(key)
    if key == "return" or key == "kpenter" then
        Gamestate.switch(require("src.states.gameplay"))
    end
end

function StartMenu:gameMousepressed(x, y, btn)
    if btn == 1 and pointInRect(x, y, button.x, button.y, button.w, button.h) then
        Gamestate.switch(require("src.states.gameplay"))
    end
end

function StartMenu:gameMousemoved(x, y, dx, dy)
    button.hover = pointInRect(x, y, button.x, button.y, button.w, button.h)
end

return StartMenu
