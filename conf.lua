function love.conf(t)
    t.identity = "sli_an_drui"
    t.version = "11.4"

    t.window.title = "Sli an Drui"
    t.window.width = 1280
    t.window.height = 720
    t.window.resizable = true
    t.window.vsync = 1
    t.window.minwidth = 640
    t.window.minheight = 360

    -- Enable needed modules
    t.modules.audio = true
    t.modules.event = true
    t.modules.graphics = true
    t.modules.image = true
    t.modules.keyboard = true
    t.modules.math = true
    t.modules.mouse = true
    t.modules.sound = true
    t.modules.system = true
    t.modules.timer = true
    t.modules.window = true

    -- Disable unneeded modules
    t.modules.joystick = false
    t.modules.physics = false
    t.modules.video = false
    t.modules.thread = false

    -- Detect test mode: minimize window
    for _, arg in ipairs(arg) do
        if arg == "--test" then
            t.window.width = 1
            t.window.height = 1
            break
        end
    end
end
