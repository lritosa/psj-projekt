local Codec = require("src.core.codec")

local ok, enet = pcall(require, "enet")
if not ok then enet = nil end

local Lan = {}

Lan.PORT = 22222

function Lan.randomPort()
    if love and love.math and love.math.random then
        return love.math.random(20000, 45000)
    end
    return math.random(20000, 45000)
end

local function normalizeEvent(event)
    local out = { kind = event.type, peer = event.peer }
    if event.type == "receive" then
        local message, err = Codec.decode(event.data)
        if not message then
            out.kind = "decode_error"
            out.error = err
        else
            out.message = message
        end
    end
    return out
end

function Lan.host(port)
    port = port or Lan.PORT
    local host, err = enet.host_create("*:" .. tostring(port))
    if not host then
        return nil, err or "Could not create host"
    end
    return { host = host, role = "host" }
end

function Lan.join(address, port)
    port = port or Lan.PORT
    local host, err = enet.host_create()
    if not host then
        return nil, err or "Could not create client"
    end
    local peer = host:connect(address .. ":" .. tostring(port))         -- TODO: handle invalid ip addresses/ports
    if not peer then
        pcall(function() host:flush() end)
        return nil, "Could not connect to " .. tostring(address)
    end
    return { host = host, peer = peer, role = "client" }
end

function Lan.poll(net, timeout)
    local events = {}
    if not net or not net.host then
        return events
    end

    local event = net.host:service(timeout or 0)
    while event do
        events[#events + 1] = normalizeEvent(event)
        event = net.host:service(0)
    end

    return events
end

function Lan.send(peer, message)
    if not peer then
        return false, "No peer"
    end
    local ok, data = pcall(Codec.encode, message)
    if not ok then
        return false, data
    end
    peer:send(data, 0, "reliable")
    return true
end

function Lan.broadcast(net, message)
    if not net or not net.host then
        return false, "No host"
    end
    local ok, data = pcall(Codec.encode, message)
    if not ok then
        return false, data
    end
    net.host:broadcast(data, 0, "reliable")
    return true
end

function Lan.disconnect(peer)
    if peer then
        peer:disconnect_later()
    end
end

function Lan.destroy(net)
    if not net or not net.host then
        return
    end
    if net.peer then
        pcall(function() net.peer:disconnect_now() end)
        net.peer = nil
    end
    pcall(function() net.host:flush() end)
    net.host = nil
end

return Lan
