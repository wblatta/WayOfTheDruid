class_name BaseWidget
extends Control
## Base class for all Sli an Drui UI widgets.

var widget_id: String = ""
var _is_active: bool = false


func _ready() -> void:
	pass  # TODO: base widget initialization


func activate() -> void:
	_is_active = true
	# TODO: implement activation logic


func deactivate() -> void:
	_is_active = false
	# TODO: implement deactivation logic


func is_active() -> bool:
	return _is_active
