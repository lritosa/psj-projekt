-- placeholder game scene with a button and a click animation
local Viewport = require("src.core.viewport")
local SceneManager = require("src.core.scene_manager")
local Button = require("src.ui.button")
local Theme = require("src.ui.theme")

local BACK_WIDTH = 260
local BACK_HEIGHT = 88

local Game = {}

function Game:layout()
    self.back.x = Viewport.anchorX(0.5, BACK_WIDTH)
    self.back.y = Viewport.anchorY(1, 0, -130)
end

function Game:enter()
    self.time = 0
    self.taps = 0
    self.effects = {}

    self.back = Button.new({
        x = 0,
        y = 0,
        w = BACK_WIDTH,
        h = BACK_HEIGHT,
        label = "Back",
        style = "secondary",
        onPress = function()
            SceneManager.switch("menu")
        end,
    })

    self:layout()
end

function Game:resize()
    self:layout()
end

function Game:leave()
    self.effects = {}
end

function Game:update(dt)
    self.time = self.time + dt

    for index = #self.effects, 1, -1 do
        local effect = self.effects[index]
        effect.age = effect.age + dt
        if effect.age > 0.6 then
            table.remove(self.effects, index)
        end
    end
end

function Game:draw()
    local width, height = Viewport.width, Viewport.height

    -- "table"
    love.graphics.setColor(0.055, 0.200, 0.165)
    love.graphics.rectangle("fill", 40, 110, width - 80, height - 340, 32, 32)

    love.graphics.setColor(Theme.colors.text)
    love.graphics.setFont(Theme.fonts.title)
    love.graphics.printf("game scene", 0, 170, width, "center")

    -- click counter display
    love.graphics.setColor(Theme.colors.primary)
    love.graphics.setFont(Theme.fonts.heading)
    love.graphics.printf(("Clicks: %d"):format(self.taps), 0, 720, width, "center")

    -- draw the click effects
    for _, effect in ipairs(self.effects) do
        local progress = effect.age / 0.6
        love.graphics.setColor(0.980, 0.753, 0.290, 1 - progress)
        love.graphics.setLineWidth(4)
        love.graphics.circle("line", effect.x, effect.y, 12 + progress * 70, 40)
    end

    self.back:draw()
end

function Game:pointerpressed(x, y, button)
    if self.back:pointerpressed(x, y, button) then
        return
    end

    local insideTable = x >= 40 and x <= Viewport.width - 40
        and y >= 110 and y <= Viewport.height - 230

    if insideTable then
        self.taps = self.taps + 1
        table.insert(self.effects, { x = x, y = y, age = 0 })
    end
end

function Game:pointerreleased(x, y, button)
    self.back:pointerreleased(x, y, button)
end

function Game:pointermoved(x, y)
    self.back:pointermoved(x, y)
end

function Game:keypressed(key)
    if key == "escape" then
        SceneManager.switch("menu")
    end
end

return Game
