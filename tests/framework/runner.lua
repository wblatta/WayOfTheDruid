local Runner = {}

-- Explicit list of test modules (Love2D can't glob)
local testModules = {
    "tests.unit.test_event_bus",
    "tests.unit.test_constants",
}

function Runner.run()
    local passed = 0
    local failed = 0
    local failures = {}

    print("========================================")
    print("Running tests...")
    print("========================================")

    for _, modulePath in ipairs(testModules) do
        local ok, testModule = pcall(require, modulePath)
        if not ok then
            failed = failed + 1
            table.insert(failures, {name = modulePath .. " (load)", err = testModule})
            print("  FAIL  " .. modulePath .. " (failed to load)")
        else
            for name, fn in pairs(testModule) do
                if type(fn) == "function" then
                    local testName = modulePath .. " :: " .. name
                    local success, err = pcall(fn)
                    if success then
                        passed = passed + 1
                        print("  PASS  " .. testName)
                    else
                        failed = failed + 1
                        table.insert(failures, {name = testName, err = err})
                        print("  FAIL  " .. testName)
                    end
                end
            end
        end
    end

    print("========================================")
    print(string.format("Results: %d passed, %d failed, %d total", passed, failed, passed + failed))

    if #failures > 0 then
        print("")
        print("Failures:")
        for _, f in ipairs(failures) do
            print("  " .. f.name)
            print("    " .. tostring(f.err))
        end
    end

    print("========================================")

    return passed, failed
end

return Runner
