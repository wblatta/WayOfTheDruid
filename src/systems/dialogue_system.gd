class_name DialogueSystem
extends Node

var active_dialogue: String = ""


func _ready() -> void:
	EventBus.dialogue_started.connect(_on_dialogue_started)
	EventBus.dialogue_choice_made.connect(_on_dialogue_choice_made)
	EventBus.dialogue_ended.connect(_on_dialogue_ended)
	print("[DialogueSystem] Initialized")


func _on_dialogue_started(id) -> void:
	# TODO: Handle external dialogue start events
	pass


func _on_dialogue_choice_made(index) -> void:
	# TODO: Handle external choice events
	pass


func _on_dialogue_ended() -> void:
	# TODO: Handle external dialogue end events
	pass


func start_dialogue(id: String) -> void:
	# TODO: Load dialogue data, set active_dialogue, emit dialogue_started
	pass


func make_choice(index: int) -> void:
	# TODO: Process player choice, advance dialogue, emit dialogue_choice_made
	pass


func end_dialogue() -> void:
	# TODO: Clean up active dialogue, emit dialogue_ended
	active_dialogue = ""


func get_current_text() -> String:
	# TODO: Return current dialogue line text
	return ""
