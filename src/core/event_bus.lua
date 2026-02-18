-- Event bus wrapping HUMP Signal as a singleton

local Signal = require("lib.hump.signal")

local EventBus = {}
EventBus.debug = false

local signal = Signal.new()

function EventBus.on(event, fn)
    signal:register(event, fn)
end

function EventBus.emit(event, ...)
    if EventBus.debug then
        print("[EventBus] " .. event)
    end
    signal:emit(event, ...)
end

function EventBus.off(event, fn)
    signal:remove(event, fn)
end

function EventBus.clear(event)
    signal:clear(event)
end

return EventBus
