local assert = require("tests.framework.assertions")
local EventBus = require("src.core.event_bus")

local tests = {}

function tests.test_on_and_emit()
    EventBus.clear("test:basic")
    local received = nil
    EventBus.on("test:basic", function(val) received = val end)
    EventBus.emit("test:basic", "hello")
    assert.assertEquals("hello", received)
    EventBus.clear("test:basic")
end

function tests.test_multiple_args()
    EventBus.clear("test:args")
    local a, b, c
    EventBus.on("test:args", function(x, y, z) a, b, c = x, y, z end)
    EventBus.emit("test:args", 1, 2, 3)
    assert.assertEquals(1, a)
    assert.assertEquals(2, b)
    assert.assertEquals(3, c)
    EventBus.clear("test:args")
end

function tests.test_off_removes_callback()
    EventBus.clear("test:off")
    local count = 0
    local fn = function() count = count + 1 end
    EventBus.on("test:off", fn)
    EventBus.emit("test:off")
    assert.assertEquals(1, count)
    EventBus.off("test:off", fn)
    EventBus.emit("test:off")
    assert.assertEquals(1, count) -- should not increase
    EventBus.clear("test:off")
end

function tests.test_clear_removes_all()
    EventBus.clear("test:clear")
    local count = 0
    EventBus.on("test:clear", function() count = count + 1 end)
    EventBus.on("test:clear", function() count = count + 10 end)
    EventBus.emit("test:clear")
    assert.assertEquals(11, count)
    EventBus.clear("test:clear")
    EventBus.emit("test:clear")
    assert.assertEquals(11, count) -- should not change
end

function tests.test_independent_events()
    EventBus.clear("test:eventA")
    EventBus.clear("test:eventB")
    local a, b = 0, 0
    EventBus.on("test:eventA", function() a = a + 1 end)
    EventBus.on("test:eventB", function() b = b + 1 end)
    EventBus.emit("test:eventA")
    assert.assertEquals(1, a)
    assert.assertEquals(0, b)
    EventBus.emit("test:eventB")
    assert.assertEquals(1, a)
    assert.assertEquals(1, b)
    EventBus.clear("test:eventA")
    EventBus.clear("test:eventB")
end

return tests
