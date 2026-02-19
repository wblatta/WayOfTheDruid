class_name MusicSystem
extends Node

var current_phrase: Array = []
var current_strain: int = Constants.STRAIN.GEANTRAI


func _ready() -> void:
	EventBus.music_note_input.connect(_on_note_input)
	EventBus.music_play_requested.connect(_on_play_requested)
	EventBus.music_phrase_cleared.connect(clear_phrase)
	print("[MusicSystem] Initialized")


func _on_note_input(note, instrument_id) -> void:
	# TODO: Append note to current_phrase, emit phrase_updated
	pass


func _on_play_requested(phrase) -> void:
	# TODO: Validate phrase, classify strain, emit correct/wrong solution
	pass


func classify_strain(phrase) -> int:
	# TODO: Analyze phrase intervals/rhythm to determine strain type
	return Constants.STRAIN.GEANTRAI


func validate_phrase(phrase) -> bool:
	# TODO: Check phrase against active puzzle requirements
	return false


func clear_phrase() -> void:
	# TODO: Reset current_phrase and emit phrase_updated
	current_phrase.clear()
