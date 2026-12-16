-- game scene - hand, opponents hand, deck and trump, card piles
-- only the UI, connects to game logic via session
local Viewport = require("src.core.viewport")
local SceneManager = require("src.core.scene_manager")
local Button = require("src.ui.button")
local Theme = require("src.ui.theme")
local CardImage = require("src.ui.card_image")
local Session = require("src.games.briscola.session")

local Game = {}

local CARD_W = 112
local CARD_H = 162
local SMALL_W = 74
local SMALL_H = 108

local backImage

local function drawCardBack(x, y, w, h)
    backImage = backImage or CardImage.new("assets/images/triestine/back.jpg")
    backImage:draw(x, y, w, h)
end

local function drawPile(x, y, w, h, label, count)
    if count > 0 then
        backImage:draw(x, y, w, h)
    end
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.setColor(1, 0, 1, 1)
    love.graphics.printf(label, x - w / 2, y - 18, w, "center")
    love.graphics.printf(tostring(count) .. " cards", x - w / 2, y + 6, w, "center")
end

function Game:enter()
    self.session = Session.new({
        botDelay = 0.8,
        trickDelay = 0.8,
    })
    self.session:start()
    self.selected = nil

    self.back = Button.new({
        x = 0, y = 0, w = 140, h = 56,
        label = "Menu",
        style = "secondary",
        onPress = function()
            SceneManager.switch("menu")
        end,
    })
    self:layout()
end

function Game:layout()
    local width = Viewport.width
    local height = Viewport.height

    self.back.x = Viewport.anchorX(0, 0, 20)
    self.back.y = Viewport.anchorY(1, 0, -76)

    self.centerX = width / 2
    self.tableY = height * 0.46

    self.playerY = height - 180
    self.opponentY = 150

    self.deckX = width - 110
    self.deckY = self.tableY
    self.trumpX = width - 180
    self.trumpY = self.tableY + 18

    self.pileLeftX = 90
    self.pileRightX = 190
    self.pileY = self.tableY
end

function Game:resize()
    self:layout()
end

function Game:update(dt)
    self.session:update(dt)
end

function Game:handLayout(player, y, faceDown)
    local cards = player.hand
    local spacing = math.min(CARD_W + 16, (Viewport.width - 120) / math.max(#cards, 1))
    local total = spacing * math.max(#cards - 1, 0)
    local startX = self.centerX - total / 2
    local layout = {}

    for index, card in ipairs(cards) do
        layout[index] = {
            index = index,
            card = card,
            x = startX + (index - 1) * spacing,
            y = y,
            w = CARD_W,
            h = CARD_H,
            faceDown = faceDown,
        }
    end

    return layout
end

function Game:cardAt(x, y)
    local player = self.session.players[1]
    local layout = self:handLayout(player, self.playerY, false)
    for index = #layout, 1, -1 do
        local item = layout[index]
        if x >= item.x - item.w / 2 and x <= item.x + item.w / 2
            and y >= item.y - item.h / 2 and y <= item.y + item.h / 2 then
            return item.index
        end
    end
    return nil
end

function Game:pointerpressed(x, y, button)
    if self.back:pointerpressed(x, y, button) then
        return
    end

    if button ~= 1 or not self.session:isHumanTurn() then
        return
    end

    local index = self:cardAt(x, y)
    if not index then
        self.selected = nil
        return
    end

    if self.selected == index then
        local ok = self.session:playCard(1, index)
        if ok then
            self.selected = nil
        end
    else
        self.selected = index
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

function Game:draw()
    local width = Viewport.width
    local session = self.session

    -- title?
    love.graphics.setColor(Theme.colors.text)
    love.graphics.setFont(Theme.fonts.title)
    love.graphics.printf("Briscola", 0, 24, width, "center")

    love.graphics.setColor(Theme.colors.muted)
    love.graphics.setFont(Theme.fonts.body)
    love.graphics.printf(session.message, 0, 80, width, "center")

    -- card piles for each team
    local team1 = session.teams[1] or { won = {} }
    local team2 = session.teams[2] or { won = {} }
    drawPile(self.pileLeftX, self.pileY, SMALL_W + 10, SMALL_H, "You", #team1.won)
    drawPile(self.pileRightX, self.pileY, SMALL_W + 10, SMALL_H, "Bot", #team2.won)

    -- deck
    if #session.deck > 0 or not session.trumpTaken then
        if session.trump and not session.trumpTaken then
            local trumpImage = CardImage.forCard(session.trump.suit, session.trump.rank)
            trumpImage:draw(self.trumpX, self.trumpY, CARD_W, CARD_H, math.rad(90))
        end
        if #session.deck > 0 then
            drawCardBack(self.deckX, self.deckY, CARD_W, CARD_H)
            love.graphics.setColor(Theme.colors.text)
            love.graphics.setFont(Theme.fonts.small)
            love.graphics.printf(tostring(#session.deck), self.deckX - CARD_W / 2, self.deckY + CARD_H / 2 + 8, CARD_W, "center")
        end
    end

    -- player hand
    local player = session.players[1]
    local layout = self:handLayout(player, self.playerY, false)
    for _, item in ipairs(layout) do
        local lift = (self.selected == item.index) and -24 or 0
        local image = CardImage.forCard(item.card.suit, item.card.rank)

        if self.selected == item.index then
            love.graphics.setColor(1, 0.9, 0.4, 0.35)
            love.graphics.rectangle("fill", item.x - item.w / 2 - 6, item.y + lift - item.h / 2 - 6, item.w + 12, item.h + 12, 12, 12)
        end

        image:draw(item.x, item.y + lift, item.w, item.h)
    end

    -- opponent hand
    local opponent = session.players[2]
    local opponentLayout = self:handLayout(opponent, self.opponentY, true)
    for _, item in ipairs(opponentLayout) do
        drawCardBack(item.x, item.y, item.w, item.h)
    end

    love.graphics.setColor(Theme.colors.muted)
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.printf(opponent.name, 0, self.opponentY + CARD_H / 2 + 10, width, "center")

    -- played cards
    for index, play in ipairs(session.table) do
        local x = self.centerX + (index - (#session.table + 1) / 2) * (CARD_W + 24)
        local y = self.tableY
        local image = CardImage.forCard(play.card.suit, play.card.rank)
        image:draw(x, y, CARD_W, CARD_H)
        love.graphics.setColor(Theme.colors.muted)
        love.graphics.setFont(Theme.fonts.small)
        love.graphics.printf(play.name, x - CARD_W / 2, y + CARD_H / 2 + 8, CARD_W, "center")
    end

    love.graphics.setColor(Theme.colors.muted)
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.printf(player.name, 0, self.playerY + CARD_H / 2 + 10, width, "center")

    self.back:draw()
end

return Game
