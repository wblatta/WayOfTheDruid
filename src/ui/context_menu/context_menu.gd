class_name ContextMenu
extends Control
## Context-sensitive radial or popup menu for interactions.

var _options: Array = []


func _ready() -> void:
	print("[ContextMenu] initialized")


func show_at(position: Vector2, options: Array) -> void:
	_options = options
	global_position = position
	visible = true
	# TODO: populate and display context options


func hide_menu() -> void:
	_options.clear()
	visible = false
	# TODO: hide with animation


func _on_option_selected(index: int) -> void:
	pass  # TODO: handle option selection and emit result
