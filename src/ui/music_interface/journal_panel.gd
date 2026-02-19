class_name JournalPanel
extends Control
## Panel for viewing discovered melodies and musical knowledge.


func _ready() -> void:
	print("[JournalPanel] initialized")


func populate(entries: Array) -> void:
	pass  # TODO: build journal entry list from array


func show_entry(index: int) -> void:
	pass  # TODO: display the selected journal entry


func refresh() -> void:
	pass  # TODO: reload entries from game data
