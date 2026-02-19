class_name SliSlider
extends BaseWidget
## Themed slider widget for Sli an Drui.

signal value_changed(new_value: float)

@export var min_value: float = 0.0
@export var max_value: float = 1.0
@export var value: float = 0.5


func _ready() -> void:
	print("[SliSlider] initialized")


func set_value(v: float) -> void:
	value = clampf(v, min_value, max_value)
	value_changed.emit(value)
	# TODO: update slider visual


func get_value() -> float:
	return value
