class_name SliLabel
extends BaseWidget
## Themed label widget for Sli an Drui.

@export var text: String = ""


func _ready() -> void:
	print("[SliLabel] initialized")


func set_text(t: String) -> void:
	text = t
	# TODO: update displayed text


func set_color(c: Color) -> void:
	pass  # TODO: apply color to label
