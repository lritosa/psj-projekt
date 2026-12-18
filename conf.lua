-- LÖVE configuration - https://love2d.org/wiki/Config_Files
function love.conf(t)
    t.identity = "briscola"
    t.version = "11.4"

    t.window.title = "Briscola"
    t.window.width = 450
    t.window.height = 800
    t.window.minwidth = 320
    t.window.minheight = 568
    t.window.resizable = true
    t.window.highdpi = true
    t.window.vsync = 1
    t.window.msaa = 0

    t.modules.joystick = false
    t.modules.physics = false
    t.modules.video = false
end
