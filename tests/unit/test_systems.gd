extends GutTest

# Tests that each system can be instantiated without errors

func test_music_system():
	var system = MusicSystem.new()
	assert_not_null(system, "MusicSystem instantiates")
	system.queue_free()

func test_instrument_system():
	var system = InstrumentSystem.new()
	assert_not_null(system, "InstrumentSystem instantiates")
	system.queue_free()

func test_sound_journal():
	var system = SoundJournal.new()
	assert_not_null(system, "SoundJournal instantiates")
	system.queue_free()

func test_puzzle_system():
	var system = PuzzleSystem.new()
	assert_not_null(system, "PuzzleSystem instantiates")
	system.queue_free()

func test_blight_system():
	var system = BlightSystem.new()
	assert_not_null(system, "BlightSystem instantiates")
	system.queue_free()

func test_environment_response():
	var system = EnvironmentResponse.new()
	assert_not_null(system, "EnvironmentResponse instantiates")
	system.queue_free()

func test_skill_tree():
	var system = SkillTree.new()
	assert_not_null(system, "SkillTree instantiates")
	system.queue_free()

func test_dialogue_system():
	var system = DialogueSystem.new()
	assert_not_null(system, "DialogueSystem instantiates")
	system.queue_free()

func test_inventory_system():
	var system = InventorySystem.new()
	assert_not_null(system, "InventorySystem instantiates")
	system.queue_free()

func test_creature_encounter():
	var system = CreatureEncounter.new()
	assert_not_null(system, "CreatureEncounter instantiates")
	system.queue_free()
