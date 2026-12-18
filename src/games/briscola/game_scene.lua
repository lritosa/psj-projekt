-- game scene - hand, opponents hand, deck and trump, card piles
-- only the UI, renders the controller view
local Viewport = require("src.core.viewport")
local SceneManager = require("src.core.scene_manager")
local Button = require("src.ui.button")
local Theme = require("src.ui.theme")
local CardImage = require("src.ui.card_image")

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

local function emptyView()
    return {
        phase = "waiting",
        turn = 0,
        localSeat = 1,
        deckCount = 0,
        trump = nil,
        trumpTaken = false,
        table = {},
        players = {},
        teams = {},
        message = "",
    }
end

function Game:enter(options)
    options = options or {}
    self.selected = nil

    local mode = options.mode or "bot"
    if mode == "host" then
        local HostController = require("src.games.briscola.lan_host")
        self.controller = HostController.new({ port = options.port })
    elseif mode == "client" then
        local ClientController = require("src.games.briscola.lan_client")
        self.controller = ClientController.new({
            address = options.address,
            port = options.port,
        })
    else
        local LocalController = require("src.games.briscola.controller_local")
        self.controller = LocalController.new({ botDelay = 0.8, trickDelay = 0.8 })
    end
    self.controller:start()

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

function Game:leave()
    if self.controller and self.controller.leave then
        self.controller:leave()
    end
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
    if self.controller then
        self.controller:update(dt)
    end
end

function Game:handLayout(cards, y)
    local count = #cards
    local spacing = math.min(CARD_W + 16, (Viewport.width - 120) / math.max(count, 1))
    local total = spacing * math.max(count - 1, 0)
    local startX = self.centerX - total / 2
    local layout = {}

    for index = 1, count do
        layout[index] = {
            index = index,
            card = cards[index],
            x = startX + (index - 1) * spacing,
            y = y,
            w = CARD_W,
            h = CARD_H,
        }
    end

    return layout
end

function Game:cardAt(x, y, hand)
    local layout = self:handLayout(hand, self.playerY)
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

    if button ~= 1 or not self.controller then
        return
    end

    local view = self.controller:getView()
    local localSeat = view.localSeat or 1
    local player = view.players[localSeat]
    local hand = (player and player.hand) or {}

    if not self.controller:canPlayCard() then
        return
    end

    local index = self:cardAt(x, y, hand)
    if not index then
        self.selected = nil
        return
    end

    if self.selected == index then
        local ok = self.controller:playCard(index)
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
    local view = (self.controller and self.controller:getView()) or emptyView()
    local localSeat = view.localSeat or 1

    local opponentSeat = nil
    for seat = 1, #view.players do
        if seat ~= localSeat then
            opponentSeat = seat
            break
        end
    end

    local localPlayer = view.players[localSeat] or { name = "You", hand = {}, team = 1 }
    local opponent = (opponentSeat and view.players[opponentSeat]) or { name = "Opponent", handCount = 0, team = 2 }

    -- title?
    love.graphics.setColor(Theme.colors.text)
    love.graphics.setFont(Theme.fonts.title)
    love.graphics.printf("Briscola", 0, 24, width, "center")

    love.graphics.setColor(Theme.colors.muted)
    love.graphics.setFont(Theme.fonts.body)
    love.graphics.printf(view.message or "", 0, 80, width, "center")

    -- card piles for each team
    local myTeam = view.teams[localPlayer.team] or { wonCount = 0 }
    local otherTeam = view.teams[opponent.team] or { wonCount = 0 }
    drawPile(self.pileLeftX, self.pileY, SMALL_W + 10, SMALL_H, localPlayer.name or "You", myTeam.wonCount or 0)
    drawPile(self.pileRightX, self.pileY, SMALL_W + 10, SMALL_H, opponent.name or "Opponent", otherTeam.wonCount or 0)

    -- deck
    if view.deckCount > 0 or not view.trumpTaken then
        if view.trump and not view.trumpTaken then
            local trumpImage = CardImage.forCard(view.trump.suit, view.trump.rank)
            trumpImage:draw(self.trumpX, self.trumpY, CARD_W, CARD_H, math.rad(90))
        end
        if view.deckCount > 0 then
            drawCardBack(self.deckX, self.deckY, CARD_W, CARD_H)
            love.graphics.setColor(Theme.colors.text)
            love.graphics.setFont(Theme.fonts.small)
            love.graphics.printf(tostring(view.deckCount), self.deckX - CARD_W / 2, self.deckY + CARD_H / 2 + 8, CARD_W, "center")
        end
    end

    -- player hand
    local hand = localPlayer.hand or {}
    local layout = self:handLayout(hand, self.playerY)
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
    local opponentCards = {}
    for i = 1, (opponent.handCount or 0) do
        opponentCards[i] = { back = true }
    end
    local opponentLayout = self:handLayout(opponentCards, self.opponentY)
    for _, item in ipairs(opponentLayout) do
        drawCardBack(item.x, item.y, item.w, item.h)
    end

    love.graphics.setColor(Theme.colors.muted)
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.printf(opponent.name or "Opponent", 0, self.opponentY + CARD_H / 2 + 10, width, "center")

    -- played cards
    for index, play in ipairs(view.table or {}) do
        local x = self.centerX + (index - (#view.table + 1) / 2) * (CARD_W + 24)
        local y = self.tableY
        local image = CardImage.forCard(play.card.suit, play.card.rank)
        image:draw(x, y, CARD_W, CARD_H)
        love.graphics.setColor(Theme.colors.muted)
        love.graphics.setFont(Theme.fonts.small)
        love.graphics.printf(play.name or "", x - CARD_W / 2, y + CARD_H / 2 + 8, CARD_W, "center")
    end

    love.graphics.setColor(Theme.colors.muted)
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.printf(localPlayer.name or "You", 0, self.playerY + CARD_H / 2 + 10, width, "center")

    self.back:draw()
end

return Game
