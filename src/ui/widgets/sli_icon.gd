class_name SliIcon
extends BaseWidget
## Themed icon widget for Sli an Drui.

@export var icon_texture: Texture2D


func _ready() -> void:
	print("[SliIcon] initialized")


func set_icon(tex: Texture2D) -> void:
	icon_texture = tex
	# TODO: update displayed icon


func set_icon_color(c: Color) -> void:
	pass  # TODO: apply color modulation to icon
