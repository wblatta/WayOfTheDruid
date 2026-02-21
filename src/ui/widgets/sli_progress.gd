class_name SliProgress
extends BaseWidget
## Themed progress bar widget for Sli an Drui.

@export var max_value: float = 100.0
@export var value: float = 0.0


func _ready() -> void:
	print("[SliProgress] initialized")


func set_value(v: float) -> void:
	value = clampf(v, 0.0, max_value)
	# TODO: update progress bar visual


func set_max(m: float) -> void:
	max_value = m
	# TODO: update progress bar scale


func get_ratio() -> float:
	if max_value == 0.0:
		return 0.0
	return value / max_value
