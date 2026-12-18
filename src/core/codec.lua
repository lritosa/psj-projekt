-- codec for network messages, wrapper for binser
-- binser is in src/lib/binser.lua
local binser = require("src.lib.binser")
-- local binser = require "binser"

local Codec = {}

function Codec.encode(value)
    return binser.serialize(value)
end

function Codec.decode(s)
    if type(s) ~= "string" then
        return nil, "Expected string"
    end

    local ok, value = pcall(binser.deserializeN, s, 1)
    if not ok then
        return nil, value
    end

    if type(value) ~= "table" then
        return nil, "Expected table message"
    end

    return value
end

return Codec
