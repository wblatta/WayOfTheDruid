extends Node
class_name ParticleManager
## Manages spawning and lifecycle of particle effects.

var _active_particles: Dictionary = {}


func _ready() -> void:
	print("[ParticleManager] Initialized")


func spawn_particles(id: String, position: Vector2, config: Dictionary) -> void:
	# TODO: Spawn a particle effect at the given position with configuration
	pass


func stop_particles(id: String) -> void:
	# TODO: Stop the particle effect with the given id
	pass


func clear_all() -> void:
	# TODO: Stop and remove all active particle effects
	pass
