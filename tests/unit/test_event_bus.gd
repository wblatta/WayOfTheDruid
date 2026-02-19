extends GutTest

func test_event_bus_exists():
	assert_not_null(EventBus, "EventBus autoload exists")

func test_music_signals_exist():
	assert_true(EventBus.has_signal("music_note_input"), "Has music_note_input signal")
	assert_true(EventBus.has_signal("music_phrase_updated"), "Has music_phrase_updated signal")
	assert_true(EventBus.has_signal("music_play_requested"), "Has music_play_requested signal")
	assert_true(EventBus.has_signal("music_correct_solution"), "Has music_correct_solution signal")

func test_blight_signals_exist():
	assert_true(EventBus.has_signal("blight_state_changed"), "Has blight_state_changed signal")
	assert_true(EventBus.has_signal("blight_area_healed"), "Has blight_area_healed signal")

func test_scene_signals_exist():
	assert_true(EventBus.has_signal("scene_transition_requested"), "Has scene_transition_requested")
	assert_true(EventBus.has_signal("scene_ready"), "Has scene_ready")
	assert_true(EventBus.has_signal("view_change_requested"), "Has view_change_requested")

func test_game_state_signals_exist():
	assert_true(EventBus.has_signal("game_state_changed"), "Has game_state_changed signal")
	assert_true(EventBus.has_signal("game_paused"), "Has game_paused signal")

func test_debug_mode():
	assert_true(EventBus.debug_mode, "Debug mode is on by default")
