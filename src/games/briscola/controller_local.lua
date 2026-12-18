local Session = require("src.games.briscola.session")

local LocalController = {}
LocalController.__index = LocalController

function LocalController.new(options)
    options = options or {}
    local self = setmetatable({}, LocalController)
    self.localSeat = options.localSeat or 1
    self.session = Session.new({
        botDelay = options.botDelay or 0.8,
        trickDelay = options.trickDelay or 0.8,
        players = options.players,
    })
    self._started = false
    return self
end

function LocalController:start()
    if self._started then
        return true
    end
    self.session:start()
    self._started = true
    return true
end

function LocalController:update(dt)
    self.session:update(dt)
end

function LocalController:canPlayCard()
    return self.session:canPlay(self.localSeat)
end

function LocalController:playCard(index)
    if not self:canPlayCard() then
        return false, "Not your turn"
    end
    return self.session:playCard(self.localSeat, index)
end

function LocalController:getView()
    local view = self.session:view(self.localSeat)
    view.mode = "bot"
    return view
end

function LocalController:leave()
end

return LocalController
