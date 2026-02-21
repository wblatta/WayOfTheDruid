## SaveManager — JSON-based save/load system.
## Autoloaded singleton. Writes save files to user://saves/.
extends Node

const SAVE_DIR: String = "user://saves/"


func _ready() -> void:
	_ensure_save_dir()

	# Connect to EventBus save/load requests.
	EventBus.game_save_requested.connect(_on_game_save_requested)
	EventBus.game_load_requested.connect(_on_game_load_requested)

	print("[SaveManager] Initialized")


## Persist [param data] as JSON into save slot [param slot].
## Returns [code]true[/code] on success.
func save_game(slot: int, data: Dictionary) -> bool:
	_ensure_save_dir()

	var path: String = _slot_path(slot)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("[SaveManager] Cannot open for writing: %s (error %d)" % [path, FileAccess.get_open_error()])
		return false

	var json_string: String = JSON.stringify(data, "\t")
	file.store_string(json_string)
	file.close()
	print("[SaveManager] Saved to slot %d" % slot)
	return true


## Load and return the Dictionary from save slot [param slot].
## Returns an empty Dictionary on any failure.
func load_game(slot: int) -> Dictionary:
	var path: String = _slot_path(slot)

	if not FileAccess.file_exists(path):
		push_warning("[SaveManager] No save file at: %s" % path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("[SaveManager] Cannot open for reading: %s (error %d)" % [path, FileAccess.get_open_error()])
		return {}

	var json_string: String = file.get_as_text()
	file.close()

	var json := JSON.new()
	var parse_err := json.parse(json_string)
	if parse_err != OK:
		push_error("[SaveManager] JSON parse error in slot %d: %s" % [slot, json.get_error_message()])
		return {}

	var result = json.data
	if result is Dictionary:
		print("[SaveManager] Loaded slot %d" % slot)
		return result

	push_error("[SaveManager] Save data in slot %d is not a Dictionary." % slot)
	return {}


## Check whether a save file exists for the given slot.
func has_save(slot: int) -> bool:
	return FileAccess.file_exists(_slot_path(slot))


## Delete the save file for [param slot]. Returns [code]true[/code] on success
## or if the file did not exist.
func delete_save(slot: int) -> bool:
	var path: String = _slot_path(slot)
	if not FileAccess.file_exists(path):
		return true
	var err := DirAccess.remove_absolute(path)
	if err != OK:
		push_error("[SaveManager] Failed to delete: %s" % path)
		return false
	print("[SaveManager] Deleted slot %d" % slot)
	return true


# ── Helpers ───────────────────────────────────────────────────────────────────

func _slot_path(slot: int) -> String:
	return SAVE_DIR + "save_%d.json" % slot


func _ensure_save_dir() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)


# ── EventBus handlers ────────────────────────────────────────────────────────

func _on_game_save_requested() -> void:
	# Default: save to slot 0 with an empty payload.
	# Downstream systems should populate the data before this fires,
	# or override this handler with richer logic.
	save_game(0, {})


func _on_game_load_requested(slot: int) -> void:
	load_game(slot)
