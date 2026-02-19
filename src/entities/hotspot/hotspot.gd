class_name Hotspot
extends Area2D
## An interactive environmental spot (examine, use, puzzle trigger, etc.).
## Click to walk Brigid there, then interact. Right-click to examine.

@export var hotspot_id: String = ""
@export var display_name: String = ""
@export var cursor_type: String = "interact"
@export var walk_to_position: Vector2 = Vector2.ZERO
@export var examine_text: String = ""

var _waiting_for_walk: bool = false


func _ready() -> void:
	input_pickable = true
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)
	EventBus.walk_completed.connect(_on_walk_completed)


func _on_mouse_entered() -> void:
	EventBus.hotspot_hovered.emit(hotspot_id, display_name, cursor_type)


func _on_mouse_exited() -> void:
	EventBus.hotspot_unhovered.emit()


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			# Walk to the hotspot, then interact
			var target := walk_to_position if walk_to_position != Vector2.ZERO else global_position
			EventBus.walk_to_requested.emit(target)
			_waiting_for_walk = true
			get_viewport().set_input_as_handled()
		elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			# Examine immediately
			EventBus.hotspot_clicked.emit(hotspot_id, "look")
			if examine_text != "":
				EventBus.ui_notification.emit(examine_text, 3.0)
			get_viewport().set_input_as_handled()


func _on_walk_completed() -> void:
	if _waiting_for_walk:
		_waiting_for_walk = false
		activate()


func activate() -> void:
	EventBus.hotspot_clicked.emit(hotspot_id, "use")
