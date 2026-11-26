-- the menu scene, the app starts on this scene
local Viewport = require("src.core.viewport")
local SceneManager = require("src.core.scene_manager")
local Utils = require("src.core.utils")
local Button = require("src.ui.button")
local Theme = require("src.ui.theme")
local CardImage = require("src.ui.card_image")

local Menu = {}

local BUTTON_WIDTH = 400
local BUTTON_HEIGHT = 96
local BUTTON_GAP = 124

local CARD_SUIT = "denari"
local CARD_RANK = 1
local CARD_MAX_WIDTH = 190
local CARD_MAX_HEIGHT = 320

function Menu:layout()
    local x = Viewport.anchorX(0.5, BUTTON_WIDTH)
    local y = Viewport.anchorY(1, 0, -500)

    for index, button in ipairs(self.buttons or {}) do
        button.x = x
        button.y = y + (index - 1) * BUTTON_GAP
    end

    self.titleY = Viewport.anchorY(0, 0, 500)
    self.subtitleY = Viewport.anchorY(0, 0, 610)
    self.footerY = Viewport.anchorY(1, 0, -58)
end

function Menu:enter()
    self.time = 0
    self.buttons = {}
    self.card = CardImage.forCard(CARD_SUIT, CARD_RANK)

    self.buttons[1] = Button.new({
        x = 0,
        y = 0,
        w = BUTTON_WIDTH,
        h = BUTTON_HEIGHT,
        label = "Play",
        onPress = function()
            SceneManager.switch("game")
        end,
    })

    self.buttons[2] = Button.new({
        x = 0,
        y = 0,
        w = BUTTON_WIDTH,
        h = BUTTON_HEIGHT,
        label = "Quit",
        style = "secondary",
        onPress = function()
            love.event.quit()
        end,
    })

    self:layout()
end

function Menu:resize()
    self:layout()
end

function Menu:update(dt)
    self.time = self.time + dt
end

function Menu:draw()
    local width, height = Viewport.width, Viewport.height

    -- moving card, for testing screen edges
    local cardX = (self.time * 300) % width
    local cardY = (self.time * 500) % height
    self.card:draw(cardX, cardY, CARD_MAX_WIDTH, CARD_MAX_HEIGHT)

    -- title and subtitle
    love.graphics.setColor(Theme.colors.text)
    love.graphics.setFont(Theme.fonts.display)
    love.graphics.printf("BRISCOLA", 0, self.titleY, width, "center")

    love.graphics.setColor(Theme.colors.muted)
    love.graphics.setFont(Theme.fonts.body)
    love.graphics.printf("menu scene", 0, self.subtitleY, width, "center")

    -- buttons
    for _, button in ipairs(self.buttons) do
        button:draw()
    end
end

function Menu:pointerpressed(x, y, button)
    for _, item in ipairs(self.buttons) do
        if item:pointerpressed(x, y, button) then
            return
        end
    end
end

function Menu:pointerreleased(x, y, button)
    for _, item in ipairs(self.buttons) do
        if item:pointerreleased(x, y, button) then
            return
        end
    end
end

function Menu:pointermoved(x, y)
    for _, item in ipairs(self.buttons) do
        item:pointermoved(x, y)
    end
end

function Menu:keypressed(key)
    if key == "return" or key == "space" or key == "kpenter" then
        SceneManager.switch("game")
    elseif key == "escape" and not Utils.isMobile() then
        love.event.quit()
    end
end

return Menu
