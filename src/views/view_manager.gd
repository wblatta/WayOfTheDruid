class_name ViewManager
extends Node
## Manages transitions between the three gameplay views (Map, Side, POV).

var current_view: int = Constants.VIEW.SIDE
var _views: Dictionary = {}


func _ready() -> void:
	# TODO: Connect to EventBus.view_change_requested
	pass


func register_view(view_type: int, view_node: Node) -> void:
	# TODO: Store the view node keyed by view_type
	_views[view_type] = view_node


func change_view(new_view: int) -> void:
	# TODO: Deactivate current view, activate new view, update current_view
	pass


func get_current_view() -> Node:
	# TODO: Return the active view node
	return _views.get(current_view)
