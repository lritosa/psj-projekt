-- simple scene manager, scenes are tables with optional methods named
-- after the events below
local SceneManager = {
    scenes = {},
    current = nil,
    currentName = nil,
}

function SceneManager.register(name, scene)
    SceneManager.scenes[name] = scene
end

function SceneManager.switch(name, ...)
    local nextScene = SceneManager.scenes[name]
    if not nextScene then
        error(("Unknown scene '%s'"):format(name))
    end

    if SceneManager.current and SceneManager.current.leave then
        SceneManager.current:leave()
    end

    SceneManager.current = nextScene
    SceneManager.currentName = name

    if nextScene.enter then
        nextScene:enter(...)
    end
end

local function dispatch(name, ...)
    local scene = SceneManager.current
    if scene and scene[name] then
        scene[name](scene, ...)
    end
end

function SceneManager.update(dt)
    dispatch("update", dt)
end

function SceneManager.resize(width, height)
    dispatch("resize", width, height)
end

function SceneManager.draw()
    dispatch("draw")
end

function SceneManager.pointerpressed(x, y, button)
    dispatch("pointerpressed", x, y, button)
end

function SceneManager.pointerreleased(x, y, button)
    dispatch("pointerreleased", x, y, button)
end

function SceneManager.pointermoved(x, y)
    dispatch("pointermoved", x, y)
end

function SceneManager.keypressed(key)
    dispatch("keypressed", key)
end

function SceneManager.textinput(text)
    dispatch("textinput", text)
end

return SceneManager
