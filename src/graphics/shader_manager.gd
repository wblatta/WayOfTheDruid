extends Node
class_name ShaderManager
## Applies and manages shader materials on nodes.

var _active_shaders: Dictionary = {}


func _ready() -> void:
	print("[ShaderManager] Initialized")


func apply_shader(node: CanvasItem, shader_path: String) -> void:
	# TODO: Load and apply a shader from the given path to the node
	pass


func remove_shader(node: CanvasItem) -> void:
	# TODO: Remove the active shader from the given node
	pass


func set_shader_param(node: CanvasItem, param: String, value: Variant) -> void:
	# TODO: Set a shader parameter on the node's active shader material
	pass
