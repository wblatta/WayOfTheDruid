class_name HUD
extends CanvasLayer
## Main heads-up display overlay for Sli an Drui.


func _ready() -> void:
	print("[HUD] initialized")


func show_notification(message: String, duration: float = 3.0) -> void:
	pass  # TODO: display timed notification


func update_strain_indicator(strain: String) -> void:
	pass  # TODO: update strain/tonal family indicator


func update_blight_indicator(level: float) -> void:
	pass  # TODO: update blight corruption indicator


func show() -> void:
	visible = true
	# TODO: show HUD with transition


func hide() -> void:
	visible = false
	# TODO: hide HUD with transition
