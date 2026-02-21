extends Node
class_name TransitionEffects
## Provides screen transition effects between scenes and views.


func _ready() -> void:
	print("[TransitionEffects] Initialized")


func fade_in(duration: float) -> void:
	# TODO: Fade the screen in from black over the given duration
	pass


func fade_out(duration: float) -> void:
	# TODO: Fade the screen out to black over the given duration
	pass


func dissolve(duration: float) -> void:
	# TODO: Apply a dissolve transition effect over the given duration
	pass


func wipe(direction: Vector2, duration: float) -> void:
	# TODO: Apply a directional wipe transition over the given duration
	pass
