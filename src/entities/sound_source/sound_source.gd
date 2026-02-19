class_name SoundSource
extends Node2D
## An environmental sound emitter placed in the world.

@export var source_id: String = ""
@export var audio_stream: AudioStream
@export var bus: StringName = &"Ambient"


func play() -> void:
	# TODO: Start the AudioStreamPlayer2D
	pass


func stop() -> void:
	# TODO: Stop the AudioStreamPlayer2D
	pass


func set_volume(db: float) -> void:
	# TODO: Set volume_db on the AudioStreamPlayer2D
	pass
