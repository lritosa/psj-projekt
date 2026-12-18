local Lan = require("src.net.lan")

local DEFAULT_PORT = 22222

local ClientController = {}
ClientController.__index = ClientController

function ClientController.new(options)
    options = options or {}
    local self = setmetatable({}, ClientController)
    self.address = options.address or "127.0.0.1"
    self.port = options.port or DEFAULT_PORT
    self.localSeat = nil
    self.net = nil
    self.peer = nil
    self.status = "Connecting to " .. self.address .. ":" .. tostring(self.port) .. "..."
    self.state = nil
    self.connected = false
    return self
end

function ClientController:start()
    local net, err = Lan.join(self.address, self.port)
    if not net then
        self.status = "Connection error: " .. tostring(err)
        return false
    end
    self.net = net
    self.peer = net.peer
    Lan.send(self.peer, { type = "hello", name = "Guest" })
    return true
end

function ClientController:update(dt)
    if not self.net then
        return
    end

    local events = Lan.poll(self.net, 0)
    for _, event in ipairs(events) do
        if event.kind == "connect" then
            self.connected = true
            self.status = "Connected, waiting for game..."
        elseif event.kind == "receive" and event.message then
            local msg = event.message
            if msg.type == "welcome" then
                if not msg.ok then
                    self.status = "Rejected: " .. tostring(msg.reason or "unknown")
                else
                    self.localSeat = msg.seat
                    self.status = "Connected"
                end
            elseif msg.type == "state" and msg.state then
                self.state = msg.state
                self.localSeat = self.state.localSeat or self.localSeat
                self.status = self.state.message or self.status
            elseif msg.type == "bye" then
                self.status = "Host left"
                self.connected = false
            elseif msg.type == "error" then
                self.status = "Error: " .. tostring(msg.reason)
            end
        elseif event.kind == "disconnect" then
            self.connected = false
            if self.state and self.state.phase ~= "finished" then
                self.status = "Disconnected from host"
            end
        end
    end
end

function ClientController:canPlayCard()
    local state = self.state
    return state ~= nil
        and state.phase == "play"
        and self.localSeat ~= nil
        and state.turn == self.localSeat
end

function ClientController:playCard(index)
    if not self:canPlayCard() then
        return false, "Not your turn"
    end
    local ok, err = Lan.send(self.peer, { type = "play", index = index })
    if not ok then
        self.status = "Send failed: " .. tostring(err)
        return false, err
    end
    return true
end

function ClientController:getView()
    if not self.state then
        return {
            phase = "waiting",
            turn = 0,
            localSeat = self.localSeat or 2,
            deckCount = 0,
            trump = nil,
            trumpTaken = false,
            table = {},
            players = {
                { name = "Host", kind = "remote", team = 1, handCount = 0 },
                { name = "You", kind = "human", team = 2, hand = {}, handCount = 0 },
            },
            teams = { [1] = { wonCount = 0 }, [2] = { wonCount = 0 } },
            message = self.status,
            mode = "client",
            status = self.status,
        }
    end

    local view = self.state
    view.mode = "client"
    view.status = self.status
    if not self.connected and view.phase ~= "finished" then
        view.message = self.status
    end
    return view
end

function ClientController:leave()
    if self.peer then
        Lan.send(self.peer, { type = "bye", reason = "client_left" })
        Lan.disconnect(self.peer)
        self.peer = nil
    end
    Lan.destroy(self.net)
    self.net = nil
end

return ClientController
