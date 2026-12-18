local Viewport = require("src.core.viewport")
local SceneManager = require("src.core.scene_manager")
local Input = require("src.core.input")
local Theme = require("src.ui.theme")

local Menu = require("src.scenes.menu")
local Game = require("src.games.briscola.game_scene")


function love.load()
    love.graphics.setDefaultFilter("linear", "linear", 8)

    Theme.load()

    Viewport.init(720, 1280)

    SceneManager.register("menu", Menu)
    SceneManager.register("game", Game)

    SceneManager.switch("menu")
end

function love.update(dt)
    SceneManager.update(dt)
end

function love.draw()
    love.graphics.clear(Theme.colors.bg)

    Viewport.begin()
    SceneManager.draw()
    Viewport.finish()
end

function love.resize(width, height)
    Viewport.resize(width, height)
    SceneManager.resize(width, height)
end

function love.mousepressed(x, y, button, istouch)
    Input.mousepressed(x, y, button, istouch)
end

function love.mousereleased(x, y, button, istouch)
    Input.mousereleased(x, y, button, istouch)
end

function love.mousemoved(x, y, dx, dy, istouch)
    Input.mousemoved(x, y, istouch)
end

-- only the first active touch drives the UI
function love.touchpressed(id, x, y)
    Input.touchpressed(id, x, y)
end

function love.touchmoved(id, x, y)
    Input.touchmoved(id, x, y)
end

function love.touchreleased(id, x, y)
    Input.touchreleased(id, x, y)
end

function love.keypressed(key)
    Input.keypressed(key)
end

function love.textinput(text)
    Input.textinput(text)
end

function love.focus(focused)
    if not focused then
        Input.reset()
    end
end
