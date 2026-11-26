-- a collection of small useful methods
local Utils = {}

function Utils.isMobile()
    local os = love.system.getOS()
    return os == "Android" or os == "iOS"
end

function Utils.clamp(value, minValue, maxValue)
    return math.max(minValue, math.min(maxValue, value))
end

function Utils.lerp(a, b, t)
    return a + (b - a) * t
end

function Utils.easeOutCubic(t)
    local f = 1 - t
    return 1 - f * f * f
end

return Utils
