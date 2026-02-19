class_name PlayButton
extends Control
## Button to play back the composed musical phrase.

signal play_pressed


func _ready() -> void:
	print("[PlayButton] initialized")


func _on_pressed() -> void:
	play_pressed.emit()
	# TODO: trigger phrase playback via EventBus


func set_enabled(e: bool) -> void:
	pass  # TODO: toggle enabled/disabled visual state
