class_name Brigid
extends CharacterBody2D
## The player character — a young druid navigating a blighted land through music.
## Pure point-and-click adventure movement: click anywhere to walk there
## via NavigationAgent2D pathfinding (LucasArts style).

const WALK_SPEED: float = 60.0

var _facing_right: bool = true
var _navigating: bool = false

@onready var _visual: Node2D = $Visual
@onready var _nav_agent: NavigationAgent2D = $NavigationAgent2D


func _ready() -> void:
	_nav_agent.path_desired_distance = 2.0
	_nav_agent.target_desired_distance = 2.0
	_nav_agent.navigation_finished.connect(_on_navigation_finished)
	EventBus.walk_to_requested.connect(_on_walk_to_requested)


func _physics_process(_delta: float) -> void:
	if _navigating:
		var next_pos := _nav_agent.get_next_path_position()
		var direction := global_position.direction_to(next_pos)
		velocity = direction * WALK_SPEED
	else:
		velocity = Vector2.ZERO

	_update_facing()
	move_and_slide()


func walk_to(target: Vector2) -> void:
	_nav_agent.target_position = target
	_navigating = true


func _on_walk_to_requested(target_position: Vector2) -> void:
	walk_to(target_position)


func _on_navigation_finished() -> void:
	_navigating = false
	velocity = Vector2.ZERO
	EventBus.walk_completed.emit()


func _update_facing() -> void:
	if velocity.x > 0.5:
		_facing_right = true
	elif velocity.x < -0.5:
		_facing_right = false

	if _visual:
		_visual.scale.x = 1.0 if _facing_right else -1.0


func get_state_name() -> String:
	if absf(velocity.x) > 0.5 or absf(velocity.y) > 0.5:
		return "walk"
	return "idle"


func interact() -> void:
	# TODO: Trigger interaction with nearest hotspot
	pass


func play_instrument(instrument_id: String) -> void:
	# TODO: Open music interface for the given instrument
	pass
