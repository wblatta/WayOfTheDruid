class_name StoryScrollScreen
extends Control
## Story scroll screen for reading narrative entries and lore.


func _ready() -> void:
	print("[StoryScrollScreen] initialized")


func open() -> void:
	visible = true
	# TODO: open with transition


func close() -> void:
	visible = false
	# TODO: close with transition


func show_entry(id: String) -> void:
	pass  # TODO: display the story entry with the given id
