class_name CreatureEncounter
extends Node
## Manages creature encounters with dynamic music-based resolution.
##
## Each encounter randomly assigns which musical strain(s) the creature
## responds to. Player must experiment or use knowledge to find the right approach.

## Active encounters: creature_id -> encounter state
var active_encounters: Dictionary = {}

## RNG for assigning random music responses
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	EventBus.creature_encountered.connect(_on_creature_encountered)
	EventBus.creature_state_changed.connect(_on_creature_state_changed)
	EventBus.music_phrase_completed.connect(_on_music_phrase_completed)
	print("[CreatureEncounter] Initialized")


## Start a new creature encounter
func start_encounter(creature_id: String, creature_data: CreatureData) -> void:
	if active_encounters.has(creature_id):
		push_warning("[CreatureEncounter] Encounter already active: %s" % creature_id)
		return

	# Randomly assign which strain(s) this creature responds to
	var responding_strains := _assign_random_strains(creature_data)

	# Create encounter state
	var encounter := {
		"creature_id": creature_id,
		"data": creature_data,
		"responding_strains": responding_strains,  # Array of Constants.STRAIN values
		"plays_remaining": creature_data.difficulty_plays_required,
		"state": "active",
		"attempts": 0,
		"outcome": null
	}

	active_encounters[creature_id] = encounter
	EventBus.creature_encountered.emit(creature_id)

	print("[CreatureEncounter] Started: %s (responds to: %s)" % [
		creature_id,
		_strain_names(responding_strains)
	])


## Assign random strain(s) that creature responds to
func _assign_random_strains(creature_data: CreatureData) -> Array:
	var strains := []
	var num_strains := 1

	# Larger/harder creatures may require multiple strains
	match creature_data.size:
		CreatureData.Size.SMALL:
			num_strains = 1
		CreatureData.Size.MEDIUM:
			num_strains = _rng.randi_range(1, 2)
		CreatureData.Size.LARGE:
			num_strains = _rng.randi_range(2, 3)

	# Available strains
	var available := [
		Constants.STRAIN.GEANTRAI,
		Constants.STRAIN.GOLTRAI,
		Constants.STRAIN.SUANTRAI
	]

	# Pick random strains
	available.shuffle()
	for i in range(num_strains):
		strains.append(available[i])

	return strains


## Handle music phrase completion near creature
func _on_music_phrase_completed(phrase_data: Dictionary) -> void:
	# Check if any active encounters are in range
	# TODO: This needs position checking - for now just process all active
	for creature_id in active_encounters.keys():
		_process_music_attempt(creature_id, phrase_data)


## Process a music attempt against active encounter
func _process_music_attempt(creature_id: String, phrase_data: Dictionary) -> void:
	var encounter: Dictionary = active_encounters[creature_id]
	if encounter.state != "active":
		return

	encounter.attempts += 1

	# Check if played strain matches what creature responds to
	var played_strain: int = phrase_data.get("strain", -1)
	var responding_strains: Array = encounter.responding_strains

	if played_strain in responding_strains:
		# Correct strain!
		encounter.plays_remaining -= 1

		if encounter.plays_remaining <= 0:
			# Encounter resolved successfully
			_resolve_encounter(creature_id, true)
		else:
			# Progress made, need more plays
			EventBus.creature_state_changed.emit(creature_id, "responding")
			print("[CreatureEncounter] %s responded positively (%d plays remaining)" % [
				creature_id,
				encounter.plays_remaining
			])
	else:
		# Wrong strain - no progress
		EventBus.creature_state_changed.emit(creature_id, "ignoring")
		print("[CreatureEncounter] %s did not respond to strain" % creature_id)

		# Too many failed attempts?
		if encounter.attempts >= 5:
			_resolve_encounter(creature_id, false)


## Resolve encounter (success or failure)
func _resolve_encounter(creature_id: String, success: bool) -> void:
	var encounter: Dictionary = active_encounters[creature_id]
	var data: CreatureData = encounter.data

	if success:
		# Randomly select outcome from possible outcomes
		var outcome: CreatureData.Outcome
		if data.possible_outcomes.is_empty():
			outcome = CreatureData.Outcome.RETURNS_NORMAL
		else:
			outcome = data.possible_outcomes[_rng.randi_range(0, data.possible_outcomes.size() - 1)]

		encounter.outcome = outcome
		encounter.state = "resolved_success"

		# Handle outcome
		match outcome:
			CreatureData.Outcome.COMPANION:
				EventBus.creature_calmed.emit(creature_id, [])
				# TODO: Add to companion system
				print("[CreatureEncounter] %s joined as companion!" % creature_id)

			CreatureData.Outcome.DISAPPEARS:
				EventBus.creature_fled.emit(creature_id)
				print("[CreatureEncounter] %s returned to the wild" % creature_id)

			CreatureData.Outcome.LEAVES_ITEM:
				if data.item_drop:
					EventBus.inventory_item_added.emit(data.item_drop, 1)
				print("[CreatureEncounter] %s left item: %s" % [creature_id, data.item_drop])

			CreatureData.Outcome.TEACHES_PHRASE:
				if data.phrase_to_teach:
					# TODO: Add phrase to journal
					pass
				print("[CreatureEncounter] %s taught a phrase!" % creature_id)

			CreatureData.Outcome.RETURNS_NORMAL:
				print("[CreatureEncounter] %s calmed and returned to normal" % creature_id)

	else:
		# Failure - creature flees or becomes more aggressive
		encounter.state = "resolved_failure"
		EventBus.creature_fled.emit(creature_id)
		print("[CreatureEncounter] %s fled after too many failed attempts" % creature_id)

	# Clean up after delay
	await get_tree().create_timer(2.0).timeout
	end_encounter(creature_id)


## End encounter and clean up
func end_encounter(creature_id: String) -> void:
	if active_encounters.has(creature_id):
		active_encounters.erase(creature_id)
		print("[CreatureEncounter] Ended encounter: %s" % creature_id)


## Get current encounter state
func get_encounter(creature_id: String) -> Dictionary:
	return active_encounters.get(creature_id, {})


## Check if encounter is active
func is_encounter_active(creature_id: String) -> bool:
	return active_encounters.has(creature_id)


## External event handlers
func _on_creature_encountered(creature_id: String) -> void:
	# External encounter start - handled by start_encounter()
	pass


func _on_creature_state_changed(creature_id: String, state: String) -> void:
	# External state change
	pass


## Helper to get strain names for debugging
func _strain_names(strains: Array) -> String:
	var names := []
	for strain in strains:
		match strain:
			Constants.STRAIN.GEANTRAI:
				names.append("Geantrai")
			Constants.STRAIN.GOLTRAI:
				names.append("Goltrai")
			Constants.STRAIN.SUANTRAI:
				names.append("Suantrai")
	return ", ".join(names)
