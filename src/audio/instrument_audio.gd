extends Node
class_name InstrumentAudio
## Loads and plays individual instrument note samples.

var _note_cache: Dictionary = {}


func _ready() -> void:
	print("[InstrumentAudio] Initialized")
	EventBus.audio_play_note.connect(_on_play_note)


func _on_play_note(note: String, instrument_id: String) -> void:
	# TODO: Handle note playback request from the event bus
	pass


func load_instrument_samples(instrument_id: String) -> void:
	# TODO: Preload all note samples for the given instrument
	pass


func get_note_stream(note: String, instrument_id: String) -> AudioStream:
	# TODO: Return the AudioStream for a specific note and instrument
	pass
