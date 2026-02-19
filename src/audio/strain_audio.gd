extends Node
class_name StrainAudio
## Handles strain-specific ambient audio, reacting to musical strain changes.

var current_strain: int = Constants.STRAIN.GEANTRAI


func _ready() -> void:
	print("[StrainAudio] Initialized")
	EventBus.music_strain_changed.connect(_on_strain_changed)


func _on_strain_changed(old_strain: int, new_strain: int) -> void:
	# TODO: Handle transition between musical strains
	pass


func play_strain_ambient(strain: int) -> void:
	# TODO: Play the ambient audio associated with the given strain
	pass


func stop_strain_ambient() -> void:
	# TODO: Stop the currently playing strain ambient audio
	pass
