class_name PhraseBar
extends Control
## Displays the current musical phrase being composed.

var _phrase: Array = []


func _ready() -> void:
	print("[PhraseBar] initialized")
	# TODO: connect to EventBus.music_phrase_updated


func _on_phrase_updated(phrase: Array, strain: String) -> void:
	_phrase = phrase
	# TODO: update visual phrase display with strain coloring


func clear() -> void:
	_phrase.clear()
	# TODO: clear visual phrase display


func get_phrase() -> Array:
	return _phrase
