class_name SkillTree
extends Node

var unlocked_skills: Array[String] = []


func _ready() -> void:
	EventBus.skill_unlocked.connect(_on_skill_unlocked)
	print("[SkillTree] Initialized")


func _on_skill_unlocked(id) -> void:
	# TODO: Handle external skill unlock events
	pass


func unlock_skill(id: String) -> void:
	# TODO: Add skill to unlocked list, emit skill_unlocked
	pass


func is_unlocked(id: String) -> bool:
	# TODO: Check if skill is in unlocked_skills
	return id in unlocked_skills


func get_skill_data(id: String) -> Dictionary:
	# TODO: Load skill definition from data tables
	return {}


func get_available_skills() -> Array:
	# TODO: Return skills whose prerequisites are met but not yet unlocked
	return []
