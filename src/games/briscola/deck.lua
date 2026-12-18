-- deck creation, shuffling and drawing from deck

local Card = require("src.games.briscola.card")

local Deck = {}

function Deck.build()
    local cards = {}
    for _, suit in ipairs(Card.suits) do
        for _, rank in ipairs(Card.ranks) do
            cards[#cards + 1] = Card.new(suit, rank)
        end
    end
    return cards
end

function Deck.shuffle(cards, rng)
    rng = rng or math.random
    for index = #cards, 2, -1 do
        local swap = rng(1, index)
        cards[index], cards[swap] = cards[swap], cards[index]
    end
    return cards
end

function Deck.draw(cards)
    return table.remove(cards)
end

return Deck
