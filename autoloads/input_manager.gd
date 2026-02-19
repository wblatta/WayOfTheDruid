## InputManager — Centralized input handling for global actions.
## Autoloaded singleton. Handles fullscreen toggle, pause, and provides
## coordinate-transform helpers for gameplay code.
extends Node


func _ready() -> void:
	print("[InputManager] Initialized")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fullscreen"):
		_toggle_fullscreen()
		get_viewport().set_input_as_handled()

	elif event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()

	elif event is InputEventMouseButton and event.pressed:
		_handle_mouse_click(event as InputEventMouseButton)


func _handle_mouse_click(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_LEFT:
		# Left-click: walk to position (hotspots handle themselves via input_event)
		var world_pos := get_world_position(event.position)
		EventBus.walk_to_requested.emit(world_pos)
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		# Right-click: examine is handled by hotspots via their own input_event
		pass


## Toggle between windowed and exclusive-fullscreen modes.
func _toggle_fullscreen() -> void:
	var current_mode := DisplayServer.window_get_mode()
	if current_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)


## Toggle the paused state of the scene tree and emit the matching signal.
func _toggle_pause() -> void:
	var tree := get_tree()
	if tree.paused:
		tree.paused = false
		EventBus.game_resumed.emit()
	else:
		tree.paused = true
		EventBus.game_paused.emit()


## Convert a screen-space position to world-space using the viewport canvas transform.
func get_world_position(screen_pos: Vector2) -> Vector2:
	var viewport := get_viewport()
	var canvas_transform := viewport.get_canvas_transform()
	return canvas_transform.affine_inverse() * screen_pos
