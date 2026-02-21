class_name SoundJournal
extends Node

var discovered_phrases: Array[Dictionary] = []


func _ready() -> void:
	print("[SoundJournal] Initialized")


func record_phrase(phrase: Array, strain: int) -> void:
	# TODO: Store phrase with strain and timestamp, emit journal_updated
	pass


func get_entries() -> Array:
	# TODO: Return copy of discovered_phrases
	return discovered_phrases.duplicate()


func has_phrase(phrase: Array) -> bool:
	# TODO: Check if phrase already exists in discovered_phrases
	return false
