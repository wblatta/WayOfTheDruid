class_name SliButton
extends BaseWidget
## Themed button widget for Sli an Drui.

signal button_pressed

@export var text: String = ""


func _ready() -> void:
	print("[SliButton] initialized")


func _on_pressed() -> void:
	button_pressed.emit()
	# TODO: implement press handling


func set_text(t: String) -> void:
	text = t
	# TODO: update displayed text


func set_disabled(d: bool) -> void:
	pass  # TODO: implement disabled state
