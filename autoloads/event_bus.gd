## EventBus — Global signal hub for Sli an Drui.
## Autoloaded singleton. All inter-system communication flows through here
## so that systems remain decoupled from one another.
extends Node

# ===========================================================================
# Music System signals
# ===========================================================================
signal music_note_input(note: String, instrument_id: String)
signal music_phrase_updated(phrase: Array, strain: int)
signal music_play_requested(phrase: Array)
signal music_correct_solution(puzzle_id: String)
signal music_wrong_solution(puzzle_id: String)
signal music_strain_changed(old_strain: int, new_strain: int)
signal music_phrase_cleared()

# ===========================================================================
# Audio signals
# ===========================================================================
signal audio_play_note(note: String, instrument_id: String)
signal audio_play_phrase(phrase: Array, instrument_id: String)
signal audio_ambient_change(ambient_id: String, fade_time: float)
signal audio_sfx_play(sfx_id: String)

# ===========================================================================
# Blight System signals
# ===========================================================================
signal blight_state_changed(area_id: String, old_level: int, new_level: int)
signal blight_area_healed(area_id: String)
signal blight_area_corrupted(area_id: String)

# ===========================================================================
# Environment signals
# ===========================================================================
signal environment_response(response_type: String, data: Dictionary)
signal environment_effect_start(effect_id: String)
signal environment_effect_end(effect_id: String)

# ===========================================================================
# Dialogue signals
# ===========================================================================
signal dialogue_started(dialogue_id: String)
signal dialogue_choice_made(choice_index: int)
signal dialogue_ended(dialogue_id: String)

# ===========================================================================
# Inventory signals
# ===========================================================================
signal inventory_item_added(item_id: String)
signal inventory_item_removed(item_id: String)
signal inventory_item_used(item_id: String)

# ===========================================================================
# Creature signals
# ===========================================================================
signal creature_encountered(creature_id: String)
signal creature_state_changed(creature_id: String, new_state: String)

# ===========================================================================
# Adventure / Point-and-Click signals
# ===========================================================================
signal walk_to_requested(target_position: Vector2)
signal walk_completed()
signal hotspot_hovered(hotspot_id: String, display_name: String, cursor_type: String)
signal hotspot_unhovered()
signal hotspot_clicked(hotspot_id: String, action: String)
signal item_used_on(item_id: String, target_id: String)
signal cursor_changed(cursor_type: String)

# ===========================================================================
# Scene / Navigation signals
# ===========================================================================
signal scene_transition_requested(scene_path: String, transition: String)
signal scene_ready(scene_name: String)
signal view_change_requested(new_view: int)
signal view_changed(old_view: int, new_view: int)

# ===========================================================================
# Game State signals
# ===========================================================================
signal game_state_changed(old_state: int, new_state: int)
signal game_save_requested()
signal game_load_requested(slot: int)
signal game_paused()
signal game_resumed()

# ===========================================================================
# Skill signals
# ===========================================================================
signal skill_unlocked(skill_id: String)
signal skill_activated(skill_id: String)

# ===========================================================================
# UI signals
# ===========================================================================
signal ui_notification(message: String, duration: float)
signal ui_screen_opened(screen_name: String)
signal ui_screen_closed(screen_name: String)

# ===========================================================================
# Debug
# ===========================================================================
var debug_mode: bool = true


func _ready() -> void:
	if debug_mode:
		print("[EventBus] Initialized")


## Helper that prints signal traffic to the console when debug_mode is true.
func _emit_debug(signal_name: String, args: Array = []) -> void:
	if debug_mode:
		print("[EventBus] %s(%s)" % [signal_name, str(args)])
