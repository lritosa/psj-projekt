-- card helpers
local Card = {}

Card.suits = { "denari", "coppe", "spade", "bastoni" }
Card.ranks = { 1, 2, 3, 4, 5, 6, 7, 11, 12, 13 }

function Card.new(suit, rank)
    return { suit = suit, rank = rank }
end

function Card.equals(a, b)
    return a and b and a.suit == b.suit and a.rank == b.rank
end

function Card.label(card)
    return tostring(card.rank) .. " of " .. card.suit
end

function Card.imagePath(card)
    return ("assets/images/triestine/%s_%s.jpg"):format(card.suit, card.rank)
end

return Card
