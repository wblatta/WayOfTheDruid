class_name NPC
extends CharacterBody2D
## A non-player character that can be spoken to.
## Click to walk to them and start dialogue. Right-click to examine.

@export var npc_id: String = ""
@export var dialogue_id: String = ""
@export var display_name: String = ""
@export var walk_to_position: Vector2 = Vector2.ZERO
@export var examine_text: String = ""

var _waiting_for_walk: bool = false

@onready var _interact_area: Area2D = $InteractArea


func _ready() -> void:
	_interact_area.input_pickable = true
	_interact_area.mouse_entered.connect(_on_mouse_entered)
	_interact_area.mouse_exited.connect(_on_mouse_exited)
	_interact_area.input_event.connect(_on_input_event)
	EventBus.walk_completed.connect(_on_walk_completed)


func _on_mouse_entered() -> void:
	EventBus.hotspot_hovered.emit(npc_id, display_name, "talk")


func _on_mouse_exited() -> void:
	EventBus.hotspot_unhovered.emit()


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			var target := walk_to_position if walk_to_position != Vector2.ZERO else global_position
			EventBus.walk_to_requested.emit(target)
			_waiting_for_walk = true
			get_viewport().set_input_as_handled()
		elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			if examine_text != "":
				EventBus.ui_notification.emit(examine_text, 3.0)
			get_viewport().set_input_as_handled()


func _on_walk_completed() -> void:
	if _waiting_for_walk:
		_waiting_for_walk = false
		interact()


func interact() -> void:
	if dialogue_id != "":
		EventBus.dialogue_started.emit(dialogue_id)
