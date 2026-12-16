-- rules for briscola
-- getting points for cards and determining trick winner
local Rules = {}

local STRENGTH = {
    [2] = 1,
    [4] = 2,
    [5] = 3,
    [6] = 4,
    [7] = 5,
    [11] = 6,
    [12] = 7,
    [13] = 8,
    [3] = 9,
    [1] = 10,
}

local POINTS = {
    [1] = 11,
    [3] = 10,
    [13] = 4,
    [12] = 3,
    [11] = 2,
}

function Rules.points(card)
    return POINTS[card.rank] or 0
end

function Rules.strength(card)
    return STRENGTH[card.rank] or 0
end

function Rules.cardPoints(cards)
    local total = 0
    for _, card in ipairs(cards) do
        total = total + Rules.points(card)
    end
    return total
end

-- returns the winning play
-- should work for more than two players, not yet tested
function Rules.trickWinner(plays, trumpSuit)
    local leadSuit = plays[1].card.suit
    local best = plays[1]

    for index = 2, #plays do
        local play = plays[index]
        local card = play.card
        local bestCard = best.card

        local cardTrump = card.suit == trumpSuit
        local bestTrump = bestCard.suit == trumpSuit

        local wins = false
        if cardTrump and not bestTrump then
            wins = true
        elseif cardTrump and bestTrump then
            wins = Rules.strength(card) > Rules.strength(bestCard)
        elseif not cardTrump and not bestTrump and card.suit == bestCard.suit then
            wins = Rules.strength(card) > Rules.strength(bestCard)
        elseif not cardTrump and not bestTrump and card.suit == leadSuit and bestCard.suit ~= leadSuit then
            wins = true
        end

        if wins then
            best = play
        end
    end

    return best
end

return Rules
