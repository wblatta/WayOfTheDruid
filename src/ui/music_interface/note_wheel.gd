class_name NoteWheel
extends Control
## Radial note selection wheel for music input.

var _notes: Array = []


func _ready() -> void:
	print("[NoteWheel] initialized")


func set_notes(notes: Array) -> void:
	_notes = notes
	# TODO: rebuild wheel segments from notes array


func _on_note_selected(note: String) -> void:
	pass  # TODO: emit note input event via EventBus


func highlight_note(note: String) -> void:
	pass  # TODO: visually highlight the given note segment
