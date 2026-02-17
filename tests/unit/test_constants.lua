local assert = require("tests.framework.assertions")
local Constants = require("src.core.constants")

local tests = {}

function tests.test_strain_values()
    assert.assertEquals("geantrai", Constants.STRAINS.GEANTRAI)
    assert.assertEquals("goltrai", Constants.STRAINS.GOLTRAI)
    assert.assertEquals("suantrai", Constants.STRAINS.SUANTRAI)
    assert.assertEquals("blight", Constants.STRAINS.BLIGHT)
    assert.assertEquals("none", Constants.STRAINS.NONE)
end

function tests.test_view_values()
    assert.assertEquals("map", Constants.VIEWS.MAP)
    assert.assertEquals("side", Constants.VIEWS.SIDE)
    assert.assertEquals("pov", Constants.VIEWS.POV)
end

function tests.test_blight_levels()
    assert.assertEquals("healthy", Constants.BLIGHT_LEVELS.HEALTHY)
    assert.assertEquals("fading", Constants.BLIGHT_LEVELS.FADING)
    assert.assertEquals("blighted", Constants.BLIGHT_LEVELS.BLIGHTED)
    assert.assertEquals("silent", Constants.BLIGHT_LEVELS.SILENT)
end

function tests.test_unknown_key_throws()
    assert.assertThrows(function()
        local _ = Constants.STRAINS.NONEXISTENT
    end, "Unknown strain key should throw")
end

function tests.test_immutable()
    assert.assertThrows(function()
        Constants.STRAINS.GEANTRAI = "changed"
    end, "Strains should be immutable")
end

function tests.test_dimensions()
    assert.assertEquals(320, Constants.GAME_WIDTH)
    assert.assertEquals(180, Constants.GAME_HEIGHT)
    assert.assertEquals(32, Constants.TILE_SIZE)
end

function tests.test_unknown_view_throws()
    assert.assertThrows(function()
        local _ = Constants.VIEWS.NONEXISTENT
    end, "Unknown view key should throw")
end

return tests
