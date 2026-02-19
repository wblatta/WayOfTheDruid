class_name POVView
extends Node2D
## First-person point-of-view for close-up interactions and puzzles.


func activate() -> void:
	# TODO: Show the POV view, enable input handling
	visible = true


func deactivate() -> void:
	# TODO: Hide the POV view, disable input handling
	visible = false


func _process(delta: float) -> void:
	# TODO: Update close-up scene elements
	pass
