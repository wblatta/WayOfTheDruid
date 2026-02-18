local Assertions = {}

function Assertions.assertEquals(expected, actual, msg)
    if expected ~= actual then
        error((msg or "assertEquals") .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual), 2)
    end
end

function Assertions.assertTrue(value, msg)
    if not value then
        error((msg or "assertTrue") .. ": expected true, got " .. tostring(value), 2)
    end
end

function Assertions.assertFalse(value, msg)
    if value then
        error((msg or "assertFalse") .. ": expected false, got " .. tostring(value), 2)
    end
end

function Assertions.assertNil(value, msg)
    if value ~= nil then
        error((msg or "assertNil") .. ": expected nil, got " .. tostring(value), 2)
    end
end

function Assertions.assertNotNil(value, msg)
    if value == nil then
        error((msg or "assertNotNil") .. ": expected non-nil value", 2)
    end
end

function Assertions.assertTableEquals(expected, actual, msg)
    msg = msg or "assertTableEquals"
    if type(expected) ~= "table" or type(actual) ~= "table" then
        error(msg .. ": both values must be tables", 2)
    end
    for k, v in pairs(expected) do
        if actual[k] ~= v then
            error(msg .. ": key '" .. tostring(k) .. "' expected " .. tostring(v) .. ", got " .. tostring(actual[k]), 2)
        end
    end
    for k, v in pairs(actual) do
        if expected[k] == nil then
            error(msg .. ": unexpected key '" .. tostring(k) .. "' with value " .. tostring(v), 2)
        end
    end
end

function Assertions.assertThrows(fn, msg)
    local ok, err = pcall(fn)
    if ok then
        error((msg or "assertThrows") .. ": expected function to throw, but it did not", 2)
    end
    return err
end

function Assertions.assertApproxEquals(expected, actual, tolerance, msg)
    tolerance = tolerance or 0.001
    if math.abs(expected - actual) > tolerance then
        error((msg or "assertApproxEquals") .. ": expected ~" .. tostring(expected) .. ", got " .. tostring(actual) .. " (tolerance: " .. tostring(tolerance) .. ")", 2)
    end
end

return Assertions
