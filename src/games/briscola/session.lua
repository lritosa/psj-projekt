-- session is the layer between the UI and the "backend" that dictates the flow of the
-- game and handles sending plays to bot/opponent (only bot for now)
local Deck = require("src.games.briscola.deck")
local Rules = require("src.games.briscola.rules")
local RandomBot = require("src.games.briscola.bots.random")

local Session = {}
Session.__index = Session

local function defaultPlayers()
    return {
        { name = "You", kind = "human", team = 1 },
        { name = "Bot",  kind = "bot",   team = 2, bot = RandomBot },
    }
end

function Session.new(options)
    options = options or {}

    local self = setmetatable({}, Session)
    self.players = {}
    self.teams = {}

    local players = options.players or defaultPlayers()
    for index, player in ipairs(players) do
        self.players[index] = {
            name = player.name or ("Player " .. index),
            kind = player.kind or "human",
            team = player.team or index,
            bot = player.bot,
            hand = {},
        }
        self.teams[self.players[index].team] = self.teams[self.players[index].team]
            or { won = {}, points = 0 }
    end

    self.botDelay = options.botDelay or 0.8
    self.trickDelay = options.trickDelay or 0.8

    self.deck = {}
    self.trump = nil
    self.trumpTaken = false
    self.table = {}
    self.turn = 1
    self.botTimer = 0
    self.trickTimer = 0
    self.phase = "play"     -- play, trick or finished
    self.message = ""

    return self
end

function Session:start()
    self.deck = Deck.shuffle(Deck.build())
    self.table = {}
    self.phase = "play"
    self.trickTimer = 0
    self.botTimer = 0
    self.message = "Your turn"

    for _, team in pairs(self.teams) do
        team.won = {}
        team.points = 0
    end
    for _, player in ipairs(self.players) do
        player.hand = {}
    end

    -- deal 3 cards to each player
    for _ = 1, 3 do
        for _, player in ipairs(self.players) do
            player.hand[#player.hand + 1] = Deck.draw(self.deck)
        end
    end

    self.trump = Deck.draw(self.deck)
    self.trumpTaken = false
    self.turn = 1
end

function Session:currentPlayer()
    return self.players[self.turn]
end

function Session:isHumanTurn()
    local player = self:currentPlayer()
    return self.phase == "play" and player and player.kind == "human"
end

function Session:teamPoints(teamId)
    local team = self.teams[teamId]
    return team and team.points or 0
end

local function drawFromStock(self)
    if #self.deck > 0 then
        return Deck.draw(self.deck)
    end
    if not self.trumpTaken and self.trump then
        self.trumpTaken = true
        return self.trump
    end
    return nil
end

local function finishTrick(self)
    local winner = Rules.trickWinner(self.table, self.trump.suit)
    local team = self.teams[winner.team]

    for _, play in ipairs(self.table) do
        team.won[#team.won + 1] = play.card
        team.points = team.points + Rules.points(play.card)
    end

    self.table = {}
    self.turn = winner.seat

    -- Draw cards: winner first, then the others in seat order.
    if not self.trumpTaken or #self.deck > 0 then
        for offset = 0, #self.players - 1 do
            local seat = ((self.turn - 1 + offset) % #self.players) + 1
            local card = drawFromStock(self)
            if card then
                local hand = self.players[seat].hand
                hand[#hand + 1] = card
            end
        end
    end

    if self:isGameOver() then
        self.phase = "finished"
        self.message = self:resultMessage()
        return
    end

    self.phase = "play"
    self.botTimer = 0
    self.message = self.players[self.turn].name .. "'s turn"
end

function Session:isGameOver()
    if #self.deck > 0 or not self.trumpTaken then
        return false
    end
    for _, player in ipairs(self.players) do
        if #player.hand > 0 then
            return false
        end
    end
    return true
end

function Session:resultMessage()
    local team1 = self:teamPoints(1)
    local team2 = self:teamPoints(2)
    if team1 > team2 then
        return ("You win! %d - %d"):format(team1, team2)
    elseif team2 > team1 then
        return ("Bot wins! %d - %d"):format(team2, team1)
    end
    return ("Draw! %d - %d"):format(team1, team2)
end

function Session:playCard(seat, cardIndex)
    local player = self.players[seat]
    if not player then
        return false, "Unknown player"
    end
    if self.phase ~= "play" or seat ~= self.turn then
        return false, "Not this player's turn"
    end

    local card = table.remove(player.hand, cardIndex)
    if not card then
        return false, "Invalid card"
    end

    self.table[#self.table + 1] = {
        seat = seat,
        team = player.team,
        name = player.name,
        card = card,
    }

    self.botTimer = 0

    if #self.table == #self.players then
        self.phase = "trick"
        self.trickTimer = 0
        self.message = "..."
    else
        self.turn = (self.turn % #self.players) + 1
        self.message = self.players[self.turn].name .. "'s turn"
    end

    return true
end

-- routes bot turns to the bot module
function Session:update(dt)
    if self.phase == "trick" then
        self.trickTimer = self.trickTimer + dt
        if self.trickTimer >= self.trickDelay then
            finishTrick(self)
        end
        return
    end

    if self.phase ~= "play" then
        return
    end

    local player = self:currentPlayer()
    if not player or player.kind ~= "bot" then
        return
    end

    self.botTimer = self.botTimer + dt
    if self.botTimer < self.botDelay then
        return
    end

    local bot = player.bot or RandomBot
    local cardIndex = bot.chooseMove(player.hand, self)
    if cardIndex then
        self:playCard(self.turn, cardIndex)
    end
end

return Session
