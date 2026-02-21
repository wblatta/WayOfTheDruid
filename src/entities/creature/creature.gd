class_name Creature
extends CharacterBody2D
## A mythical creature that reacts to the druid's music.

@export var creature_id: String = ""
var state: String = "idle"


func interact() -> void:
	# TODO: Begin creature-specific interaction sequence
	pass


func update_state(new_state: String) -> void:
	# TODO: Transition creature behaviour to the new state
	state = new_state


func _on_music_heard(strain: String) -> void:
	# TODO: React to a musical strain (geantrai, goltrai, suantrai)
	pass
