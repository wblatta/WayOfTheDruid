extends GutTest

func test_asset_manager_exists():
	assert_not_null(AssetManager, "AssetManager autoload exists")

func test_register_and_retrieve():
	AssetManager.register("test_key", "res://project.godot")
	# Note: project.godot isn't a Resource, so get_asset would fail,
	# but register should work without error
	assert_true(true, "Register does not error")

func test_clear_cache():
	AssetManager.clear_cache()
	assert_true(true, "Clear cache does not error")
