extends GutTest

func test_save_manager_exists():
	assert_not_null(SaveManager, "SaveManager autoload exists")

func test_save_and_load():
	var data = {"test_key": "test_value", "number": 42}
	var result = SaveManager.save_game(99, data)
	assert_true(result, "Save succeeds")

	var loaded = SaveManager.load_game(99)
	assert_eq(loaded.get("test_key"), "test_value", "Loaded data matches")
	assert_eq(loaded.get("number"), 42, "Loaded number matches")

	# Cleanup
	SaveManager.delete_save(99)

func test_has_save():
	SaveManager.save_game(98, {"test": true})
	assert_true(SaveManager.has_save(98), "Save exists")
	SaveManager.delete_save(98)
	assert_false(SaveManager.has_save(98), "Save deleted")

func test_load_nonexistent():
	var data = SaveManager.load_game(999)
	assert_eq(data.size(), 0, "Loading nonexistent save returns empty dict")
