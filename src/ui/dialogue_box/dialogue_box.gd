class_name DialogueBox
extends Control
## Dialogue display box for NPC conversations and narrative text.

var _is_open: bool = false


func _ready() -> void:
	print("[DialogueBox] initialized")
	# TODO: connect to EventBus.dialogue_started
	# TODO: connect to EventBus.dialogue_ended


func show_text(text: String, speaker: String = "") -> void:
	pass  # TODO: display dialogue text with optional speaker name


func show_choices(choices: Array) -> void:
	pass  # TODO: present dialogue choices to the player


func _on_choice_selected(index: int) -> void:
	pass  # TODO: handle player choice selection


func open() -> void:
	_is_open = true
	visible = true
	# TODO: open with animation


func close() -> void:
	_is_open = false
	visible = false
	# TODO: close with animation
