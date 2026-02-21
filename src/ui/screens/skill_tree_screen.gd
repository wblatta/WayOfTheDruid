class_name SkillTreeScreen
extends Control
## Skill tree screen for Brigid's abilities and progression.


func _ready() -> void:
	print("[SkillTreeScreen] initialized")


func open() -> void:
	visible = true
	refresh_skills()
	# TODO: open with transition


func close() -> void:
	visible = false
	# TODO: close with transition


func refresh_skills() -> void:
	pass  # TODO: rebuild skill tree from player progression data
