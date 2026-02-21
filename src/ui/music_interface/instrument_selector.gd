class_name InstrumentSelector
extends Control
## UI for selecting the active musical instrument.

var selected_instrument: String = ""


func _ready() -> void:
	print("[InstrumentSelector] initialized")


func populate(instruments: Array) -> void:
	pass  # TODO: build instrument selection UI from array


func select(instrument_id: String) -> void:
	selected_instrument = instrument_id
	# TODO: update visual selection state


func get_selected() -> String:
	return selected_instrument
