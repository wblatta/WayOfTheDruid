class_name SatchelScreen
extends Control
## Inventory/satchel screen for viewing collected items.


func _ready() -> void:
	print("[SatchelScreen] initialized")


func open() -> void:
	visible = true
	refresh_items()
	# TODO: open with transition


func close() -> void:
	visible = false
	# TODO: close with transition


func refresh_items() -> void:
	pass  # TODO: rebuild item grid from inventory data
