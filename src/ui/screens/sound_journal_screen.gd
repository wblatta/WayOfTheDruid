class_name SoundJournalScreen
extends Control
## Sound journal screen for reviewing discovered melodies and phrases.


func _ready() -> void:
	print("[SoundJournalScreen] initialized")


func open() -> void:
	visible = true
	refresh_entries()
	# TODO: open with transition


func close() -> void:
	visible = false
	# TODO: close with transition


func refresh_entries() -> void:
	pass  # TODO: rebuild entry list from discovered sounds data
