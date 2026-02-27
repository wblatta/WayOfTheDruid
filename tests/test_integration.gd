extends SceneTree
## Integration test for asset pipeline and creature system

func _initialize():
	# Wait one frame for autoloads to be ready
	await create_timer(0.1).timeout
	run_tests()

func _init():
	_initialize()

func run_tests():
	var sep := "============================================================"
	print("\n" + sep)
	print("INTEGRATION TEST - Asset Pipeline & Creature System")
	print(sep + "\n")

	var tests_passed := 0
	var tests_total := 0

	# Test 1: AssetManager Integration
	print("TEST 1: AssetManager loads generated assets")
	tests_total += 1
	var bg_forest = AssetManager.get_asset("bg_forest_clearing")
	var brigid_idle = AssetManager.get_asset("brigid_idle_front")
	var creature_wolf = AssetManager.get_asset("creature_wolf")

	if bg_forest and brigid_idle and creature_wolf:
		print("  ✓ All test assets loaded successfully")
		print("    - Background: %dx%d" % [bg_forest.get_width(), bg_forest.get_height()])
		print("    - Brigid sprite: %dx%d" % [brigid_idle.get_width(), brigid_idle.get_height()])
		print("    - Creature: %dx%d" % [creature_wolf.get_width(), creature_wolf.get_height()])
		tests_passed += 1
	else:
		print("  ✗ FAILED: Assets not loaded")
		if not bg_forest: print("    - Missing: bg_forest_clearing")
		if not brigid_idle: print("    - Missing: brigid_idle_front")
		if not creature_wolf: print("    - Missing: creature_wolf")

	# Test 2: All 17 creatures registered
	print("\nTEST 2: All creature sprites registered")
	tests_total += 1
	var creature_ids := [
		"bee", "hare", "crow", "snake",
		"fox", "wolf", "boar", "crane", "eagle", "owl", "salmon",
		"stag", "bear", "wolfhound", "white_mare", "bull", "dragon"
	]
	var missing_creatures := []
	for creature_id in creature_ids:
		var asset = AssetManager.get_asset("creature_" + creature_id)
		if not asset:
			missing_creatures.append(creature_id)

	if missing_creatures.is_empty():
		print("  ✓ All 17 creature sprites registered")
		tests_passed += 1
	else:
		print("  ✗ FAILED: %d creatures missing" % missing_creatures.size())
		for c in missing_creatures:
			print("    - Missing: %s" % c)

	# Test 3: Creature resource files exist
	print("\nTEST 3: Creature resource files loadable")
	tests_total += 1
	var test_creatures := ["bee", "wolf", "stag", "dragon"]
	var loaded_count := 0
	for creature_id in test_creatures:
		var resource = load("res://data/creatures/%s.tres" % creature_id)
		if resource:
			loaded_count += 1
			print("  ✓ %s.tres loaded: %s" % [creature_id, resource.creature_name])
		else:
			print("  ✗ %s.tres failed to load" % creature_id)

	if loaded_count == test_creatures.size():
		tests_passed += 1

	# Test 4: Brigid scene with AnimatedSprite2D
	print("\nTEST 4: Brigid scene uses AnimatedSprite2D")
	tests_total += 1
	var brigid_scene = load("res://src/entities/brigid/brigid.tscn")
	if brigid_scene:
		var brigid_instance = brigid_scene.instantiate()
		var visual = brigid_instance.get_node_or_null("Visual")
		if visual and visual is AnimatedSprite2D:
			print("  ✓ Brigid uses AnimatedSprite2D")
			print("    - Animations: %s" % [visual.sprite_frames.get_animation_names()])
			tests_passed += 1
		else:
			print("  ✗ FAILED: Visual node is not AnimatedSprite2D")
		brigid_instance.queue_free()
	else:
		print("  ✗ FAILED: Could not load brigid.tscn")

	# Test 5: CreatureEncounter system
	print("\nTEST 5: CreatureEncounter system functional")
	tests_total += 1
	var encounter_system = CreatureEncounter.new()
	if encounter_system:
		print("  ✓ CreatureEncounter instantiates")
		# Load a test creature data
		var wolf_data = load("res://data/creatures/wolf.tres")
		if wolf_data:
			print("  ✓ Creature data loadable: %s" % wolf_data.creature_name)
			print("    - Type: %d" % wolf_data.encounter_type)
			print("    - Difficulty: %d plays" % wolf_data.difficulty_plays_required)
			print("    - Outcomes: %d possible" % wolf_data.possible_outcomes.size())
			tests_passed += 1
		else:
			print("  ✗ Could not load test creature data")
		encounter_system.free()
	else:
		print("  ✗ FAILED: CreatureEncounter not available")

	# Summary
	print("\n" + sep)
	print("TEST SUMMARY: %d/%d tests passed" % [tests_passed, tests_total])
	print(sep)

	if tests_passed == tests_total:
		print("✓✓✓ ALL TESTS PASSED ✓✓✓\n")
	else:
		print("⚠ %d test(s) failed\n" % (tests_total - tests_passed))

	quit(0 if tests_passed == tests_total else 1)
