local Lan = require("src.net.lan")
local Session = require("src.games.briscola.session")

local HostController = {}
HostController.__index = HostController

local function makeSession()
    return Session.new({
        botDelay = 0.8,
        trickDelay = 0.8,
        players = {
            { name = "You", kind = "human", team = 1 },
            { name = "Friend", kind = "remote", team = 2 },
        },
    })
end

function HostController.new(options)
    options = options or {}
    local self = setmetatable({}, HostController)
    self.port = options.port or Lan.randomPort()
    self.localSeat = 1
    self.remoteSeat = 2
    self.net = nil
    self.peer = nil
    self.session = nil
    self.status = "Starting host..."
    self.lastSnapshot = ""
    return self
end

function HostController:start()
    local attempts = { self.port }
    for _ = 1, 10 do
        attempts[#attempts + 1] = Lan.randomPort()
    end

    local lastErr
    for _, port in ipairs(attempts) do
        local net, err = Lan.host(port)
        if net then
            self.net = net
            self.port = port
            self.status = "Waiting for player on port " .. tostring(self.port) .. "..."
            return true
        end
        lastErr = err
    end

    self.status = "Host error: " .. tostring(lastErr)
    return false
end

local function snapshot(state)
    local t = state.table
    local last = t[#t]
    local lastCard = last and last.card and (last.card.suit .. last.card.rank) or "-"
    local w1 = (state.teams[1] and state.teams[1].wonCount) or 0
    local w2 = (state.teams[2] and state.teams[2].wonCount) or 0
    return table.concat({
        state.phase or "",
        state.turn or "",
        state.deckCount or "",
        state.trumpTaken and "1" or "0",
        #t,
        lastCard,
        w1,
        w2,
        state.message or "",
    }, "|")
end

function HostController:sendState()
    if not self.net or not self.peer or not self.session then
        return
    end
    Lan.send(self.peer, {
        type = "state",
        state = self.session:view(self.remoteSeat),
    })
end

function HostController:maybeBroadcast()
    if not self.session then return end
    local view = self.session:view(self.localSeat)
    local mark = snapshot(view)
    if mark ~= self.lastSnapshot then
        self.lastSnapshot = mark
        self:sendState()
    end
end

function HostController:update(dt)
    if self.net then
        local events = Lan.poll(self.net, 0)
        for _, event in ipairs(events) do
            if event.kind == "connect" and not self.peer then
                self.peer = event.peer
                self.session = makeSession()
                self.session:start()
                self.status = "Connected"
                Lan.send(self.peer, {
                    type = "welcome",
                    ok = true,
                    seat = self.remoteSeat,
                })
                self:sendState()
                self.lastSnapshot = snapshot(self.session:view(self.localSeat))
            elseif event.kind == "connect" and self.peer then
                Lan.send(event.peer, { type = "welcome", ok = false, reason = "game_full" })
                Lan.disconnect(event.peer)
            elseif event.kind == "receive" and event.peer == self.peer and event.message then
                local msg = event.message
                if msg.type == "hello" then
                    -- no-op
                elseif msg.type == "play" and self.session then
                    local ok = self.session:playCard(self.remoteSeat, msg.index)
                    if ok then
                        self:sendState()
                        self.lastSnapshot = snapshot(self.session:view(self.localSeat))
                    end
                elseif msg.type == "bye" then
                    self.status = "Player left"
                    self.peer = nil
                end
            elseif event.kind == "disconnect" and event.peer == self.peer then
                self.status = "Player disconnected"
                self.peer = nil
            end
        end
    end

    if self.session then
        self.session:update(dt)
        self:maybeBroadcast()
    end
end

function HostController:canPlayCard()
    return self.session ~= nil and self.peer ~= nil and self.session:canPlay(self.localSeat)
end

function HostController:playCard(index)
    if not self:canPlayCard() then
        return false, "Not your turn"
    end
    local ok, err = self.session:playCard(self.localSeat, index)
    if ok then
        self:sendState()
        self.lastSnapshot = snapshot(self.session:view(self.localSeat))
    end
    return ok, err
end

function HostController:getView()
    if not self.session then
        return {
            phase = "waiting",
            turn = 0,
            localSeat = self.localSeat,
            deckCount = 0,
            trump = nil,
            trumpTaken = false,
            table = {},
            players = {
                { name = "You", kind = "human", team = 1, hand = {}, handCount = 0 },
                { name = "Friend", kind = "remote", team = 2, handCount = 0 },
            },
            teams = { [1] = { wonCount = 0 }, [2] = { wonCount = 0 } },
            message = self.status,
            mode = "host",
            status = self.status,
        }
    end

    local view = self.session:view(self.localSeat)
    view.mode = "host"
    view.status = self.status
    if self.peer == nil and view.phase ~= "finished" then
        view.message = self.status
    end
    return view
end

function HostController:leave()
    if self.peer then
        Lan.send(self.peer, { type = "bye", reason = "host_left" })
        Lan.disconnect(self.peer)
        self.peer = nil
    end
    Lan.destroy(self.net)
    self.net = nil
end

return HostController
