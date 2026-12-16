-- random bot - plays a random card from hand
local Bot = {}

function Bot.chooseMove(hand)
    local index = math.random(1, #hand)
    return index
end

return Bot
