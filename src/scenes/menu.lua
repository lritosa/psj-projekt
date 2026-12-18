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
local BUTTON_GAP = 118

local CARD_SUIT = "denari"
local CARD_RANK = 1
local CARD_MAX_WIDTH = 190
local CARD_MAX_HEIGHT = 320

local function randomPort()
    if love and love.math and love.math.random then
        return love.math.random(20000, 45000)
    end
    return math.random(20000, 45000)
end

local function pointInRect(x, y, rx, ry, rw, rh)
    return x >= rx and x <= rx + rw and y >= ry and y <= ry + rh
end

function Menu:layout()
    local width = Viewport.width
    local x = Viewport.anchorX(0.5, BUTTON_WIDTH)
    local y = Viewport.anchorY(1, 0, -560)

    for index, button in ipairs(self.buttons or {}) do
        button.x = x
        button.y = y + (index - 1) * BUTTON_GAP
    end

    self.titleY = Viewport.anchorY(0, 0, 260)
    self.subtitleY = Viewport.anchorY(0, 0, 360)
    self.inputW = 420
    self.inputH = 60
    self.inputX = (width - self.inputW) / 2
    self.ipY = Viewport.anchorY(0, 0, 470)
    self.portY = self.ipY + 110
    self.statusY = self.portY + 76
end

function Menu:enter()
    self.time = 0
    self.buttons = {}
    self.card = CardImage.forCard(CARD_SUIT, CARD_RANK)
    self.address = self.address or "192.168.1."
    self.portText = self.portText or tostring(randomPort())
    self.activeField = "address"
    self.status = "Host picks a random port automatically. For Join, enter host IP + port."

    self.buttons[1] = Button.new({
        x = 0, y = 0, w = BUTTON_WIDTH, h = BUTTON_HEIGHT,
        label = "Play vs Bot",
        onPress = function()
            SceneManager.switch("game", { mode = "bot" })
        end,
    })

    self.buttons[2] = Button.new({
        x = 0, y = 0, w = BUTTON_WIDTH, h = BUTTON_HEIGHT,
        label = "Host LAN",
        onPress = function()
            SceneManager.switch("game", { mode = "host" })
        end,
    })

    self.buttons[3] = Button.new({
        x = 0, y = 0, w = BUTTON_WIDTH, h = BUTTON_HEIGHT,
        label = "Join LAN",
        onPress = function()
            local port = tonumber(self.portText)
            if self.address == "" then
                self.status = "Enter host IP address"
                return
            end
            if not port then
                self.status = "Enter a valid port"
                return
            end
            SceneManager.switch("game", { mode = "client", address = self.address, port = port })
        end,
    })

    self.buttons[4] = Button.new({
        x = 0, y = 0, w = BUTTON_WIDTH, h = BUTTON_HEIGHT,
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

local function drawInput(label, value, x, y, w, h, active)
    love.graphics.setColor(Theme.colors.muted)
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.printf(label, 0, y - 28, Viewport.width, "center")

    love.graphics.setColor(0.12, 0.16, 0.24)
    love.graphics.rectangle("fill", x, y, w, h, 10, 10)
    love.graphics.setColor(active and Theme.colors.primary or Theme.colors.muted)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", x, y, w, h, 10, 10)
    love.graphics.setColor(Theme.colors.text)
    love.graphics.setFont(Theme.fonts.body)
    local suffix = active and "|" or ""
    love.graphics.printf(value .. suffix, x + 14, y + 14, w - 28, "left")
end

function Menu:draw()
    local width = Viewport.width

    -- moving card, for testing screen edges
    local cardX = (self.time * 300) % width
    local cardY = (self.time * 500) % Viewport.height
    self.card:draw(cardX, cardY, CARD_MAX_WIDTH, CARD_MAX_HEIGHT)

    love.graphics.setColor(Theme.colors.text)
    love.graphics.setFont(Theme.fonts.display)
    love.graphics.printf("BRISCOLA", 0, self.titleY, width, "center")

    love.graphics.setColor(Theme.colors.muted)
    love.graphics.setFont(Theme.fonts.body)
    love.graphics.printf("1v1 LAN", 0, self.subtitleY, width, "center")

    drawInput("Host IP", self.address, self.inputX, self.ipY, self.inputW, self.inputH, self.activeField == "address")
    drawInput("Port", self.portText, self.inputX, self.portY, self.inputW, self.inputH, self.activeField == "port")

    for _, button in ipairs(self.buttons) do
        button:draw()
    end
end

function Menu:pointerpressed(x, y, button)
    if button == 1 then
        if pointInRect(x, y, self.inputX, self.ipY, self.inputW, self.inputH) then
            self.activeField = "address"
            return
        end
        if pointInRect(x, y, self.inputX, self.portY, self.inputW, self.inputH) then
            self.activeField = "port"
            return
        end
    end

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
    if key == "escape" and not Utils.isMobile() then
        love.event.quit()
        return
    end

    if key == "tab" then
        self.activeField = (self.activeField == "address") and "port" or "address"
        return
    end

    if key == "backspace" then
        if self.activeField == "address" then
            self.address = self.address:sub(1, -2)
        else
            self.portText = self.portText:sub(1, -2)
        end
        return
    end

    if key == "return" or key == "kpenter" then
        self.buttons[3].onPress()
        return
    end
end

function Menu:textinput(text)
    if self.activeField == "port" then
        if #self.portText >= 5 then return end
        if text:match("^%d$") then
            self.portText = self.portText .. text
        end
        return
    end

    if #self.address >= 64 then return end
    if text:match("^[%d%.%:a-zA-Z%-]$") then
        self.address = self.address .. text
    end
end

return Menu
