-- fits the design area into any window, then expands the virtual
-- canvas to screen edges
-- makes the window responsive
local Viewport = {
    designWidth = 720,
    designHeight = 1280,

    width = 720,
    height = 1280,
    scale = 1,

    designX = 0,
    designY = 0,

    windowWidth = 0,
    windowHeight = 0,
}

function Viewport.init(width, height)
    Viewport.designWidth = width
    Viewport.designHeight = height
    Viewport.resize(love.graphics.getDimensions())
end

function Viewport.resize(windowWidth, windowHeight)
    if windowWidth <= 0 or windowHeight <= 0 then
        return
    end

    Viewport.windowWidth = windowWidth
    Viewport.windowHeight = windowHeight

    Viewport.scale = math.min(
        windowWidth / Viewport.designWidth,
        windowHeight / Viewport.designHeight
    )

    Viewport.width = windowWidth / Viewport.scale
    Viewport.height = windowHeight / Viewport.scale

    Viewport.designX = (Viewport.width - Viewport.designWidth) / 2
    Viewport.designY = (Viewport.height - Viewport.designHeight) / 2
end

-- convert a screen space (press/click) position to virtual coordinates 
function Viewport.toVirtual(x, y)
    if Viewport.scale <= 0 then
        return x, y
    end
    return x / Viewport.scale, y / Viewport.scale
end

function Viewport.anchorX(fraction, size, offset)
    return (Viewport.width - (size or 0)) * fraction + (offset or 0)
end

function Viewport.anchorY(fraction, size, offset)
    return (Viewport.height - (size or 0)) * fraction + (offset or 0)
end

function Viewport.begin()
    love.graphics.setScissor(
        0,
        0,
        math.ceil(Viewport.windowWidth),
        math.ceil(Viewport.windowHeight)
    )
    love.graphics.push()
    love.graphics.scale(Viewport.scale)
end

function Viewport.finish()
    love.graphics.pop()
    love.graphics.setScissor()
end

return Viewport
