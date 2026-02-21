## SceneManager — Handles scene transitions with optional fade effects.
## Autoloaded singleton. Listens to EventBus.scene_transition_requested.
extends Node

## The currently active scene root (set after each transition).
var current_scene: Node = null

## Guard flag that prevents overlapping transitions.
var _transitioning: bool = false

## Full-screen ColorRect used as a fade overlay.
var _overlay: ColorRect = null

## Default fade duration in seconds.
const FADE_DURATION: float = 0.5


func _ready() -> void:
	# Create the transition overlay — full screen, black, fully transparent.
	_overlay = ColorRect.new()
	_overlay.color = Color(0.0, 0.0, 0.0, 0.0)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Use a CanvasLayer so the overlay renders on top of everything.
	var canvas_layer := CanvasLayer.new()
	canvas_layer.layer = 100
	add_child(canvas_layer)
	canvas_layer.add_child(_overlay)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)

	# Listen for transition requests from the EventBus.
	EventBus.scene_transition_requested.connect(_on_scene_transition_requested)

	print("[SceneManager] Initialized")


## Public entry point — begin a scene change with the given transition type.
func change_scene(path: String, transition: String = "fade") -> void:
	if _transitioning:
		push_warning("[SceneManager] Transition already in progress, ignoring request.")
		return

	_transitioning = true

	match transition:
		"fade":
			await _fade_transition(path)
		"cut", _:
			_cut_transition(path)

	_transitioning = false


# ── Transitions ───────────────────────────────────────────────────────────────

func _fade_transition(path: String) -> void:
	# Fade to black.
	var tween := create_tween()
	tween.tween_property(_overlay, "color:a", 1.0, FADE_DURATION)
	await tween.finished

	# Swap the scene.
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("[SceneManager] Failed to change scene to: %s" % path)
		_overlay.color.a = 0.0
		return

	# Wait one frame so the new scene tree is ready.
	await get_tree().process_frame

	current_scene = get_tree().current_scene
	EventBus.scene_ready.emit(path.get_file().get_basename())

	# Fade from black.
	var tween_out := create_tween()
	tween_out.tween_property(_overlay, "color:a", 0.0, FADE_DURATION)
	await tween_out.finished


func _cut_transition(path: String) -> void:
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("[SceneManager] Failed to change scene to: %s" % path)
		return
	current_scene = get_tree().current_scene
	EventBus.scene_ready.emit(path.get_file().get_basename())


# ── EventBus handler ──────────────────────────────────────────────────────────

func _on_scene_transition_requested(scene_path: String, transition: String) -> void:
	change_scene(scene_path, transition)
