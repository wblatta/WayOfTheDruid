class_name MapView
extends Node2D
## Top-down map view for overworld navigation.


func activate() -> void:
	# TODO: Show the map view, enable input handling
	visible = true


func deactivate() -> void:
	# TODO: Hide the map view, disable input handling
	visible = false


func _process(delta: float) -> void:
	# TODO: Update map view elements (player marker, fog of war, etc.)
	pass
