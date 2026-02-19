extends Node
class_name AmbientSystem
## Manages ambient background audio with crossfade transitions.

var current_ambient: String = ""


func _ready() -> void:
	print("[AmbientSystem] Initialized")
	EventBus.audio_ambient_change.connect(_on_ambient_change)


func _on_ambient_change(ambient_id: String, fade_time: float) -> void:
	# TODO: Handle ambient change request from the event bus
	pass


func play_ambient(id: String, fade_time: float) -> void:
	# TODO: Start playing the specified ambient audio with fade-in
	pass


func stop_ambient(fade_time: float) -> void:
	# TODO: Stop the current ambient audio with fade-out
	pass
