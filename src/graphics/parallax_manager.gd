extends Node
class_name ParallaxManager
## Manages parallax scrolling background layers.


func _ready() -> void:
	print("[ParallaxManager] Initialized")


func add_layer(texture: Texture2D, speed: float) -> void:
	# TODO: Add a parallax layer with the given texture and scroll speed
	pass


func clear_layers() -> void:
	# TODO: Remove all parallax layers
	pass


func set_offset(offset: Vector2) -> void:
	# TODO: Set the scroll offset for all parallax layers
	pass
