class_name InstrumentSystem
extends Node

var unlocked_instruments: Array[String] = []
var active_instrument: String = ""


func _ready() -> void:
	print("[InstrumentSystem] Initialized")


func unlock_instrument(id: String) -> void:
	# TODO: Add instrument to unlocked list, emit instrument_unlocked
	pass


func set_active(id: String) -> void:
	# TODO: Set active_instrument if unlocked, emit instrument_changed
	pass


func get_instrument_data(id: String) -> Resource:
	# TODO: Load and return instrument resource from data
	return null


func is_unlocked(id: String) -> bool:
	# TODO: Check if instrument is in unlocked_instruments
	return id in unlocked_instruments
