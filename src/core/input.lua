-- translates touches/clicks to virtual coordinates and sends
-- events to SceneManager
local Viewport = require("src.core.viewport")
local SceneManager = require("src.core.scene_manager")

local Input = {
    activeTouch = nil,
}

local function dispatch(method, x, y, ...)
    local vx, vy = Viewport.toVirtual(x, y)
    SceneManager[method](vx, vy, ...)
end

function Input.mousepressed(x, y, button, istouch)
    if istouch then return end
    dispatch("pointerpressed", x, y, button)
end

function Input.mousereleased(x, y, button, istouch)
    if istouch then return end
    dispatch("pointerreleased", x, y, button)
end

function Input.mousemoved(x, y, istouch)
    if istouch then return end
    dispatch("pointermoved", x, y)
end

function Input.touchpressed(id, x, y)
    if Input.activeTouch ~= nil then return end
    Input.activeTouch = id
    dispatch("pointerpressed", x, y, 1)
end

function Input.touchmoved(id, x, y)
    if id ~= Input.activeTouch then return end
    dispatch("pointermoved", x, y)
end

function Input.touchreleased(id, x, y)
    if id ~= Input.activeTouch then return end
    Input.activeTouch = nil
    dispatch("pointerreleased", x, y, 1)
end

function Input.keypressed(key)
    SceneManager.keypressed(key)
end

function Input.textinput(text)
    SceneManager.textinput(text)
end

function Input.reset()
    Input.activeTouch = nil
end

return Input
