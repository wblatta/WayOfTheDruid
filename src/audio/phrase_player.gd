extends Node
class_name PhrasePlayer
## Plays back musical phrases as sequenced note events.

var _playing: bool = false


func _ready() -> void:
	print("[PhrasePlayer] Initialized")
	EventBus.audio_play_phrase.connect(_on_play_phrase)


func _on_play_phrase(phrase: Array, instrument_id: String) -> void:
	# TODO: Handle phrase playback request from the event bus
	pass


func play_phrase(phrase: Array, instrument_id: String, tempo: float) -> void:
	# TODO: Play the given phrase with the specified instrument and tempo
	pass


func stop() -> void:
	# TODO: Stop the currently playing phrase
	pass


func is_playing() -> bool:
	# TODO: Return whether a phrase is currently being played
	return _playing
