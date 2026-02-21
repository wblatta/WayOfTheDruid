class_name PuzzleSystem
extends Node

var active_puzzles: Dictionary = {}


func _ready() -> void:
	EventBus.music_correct_solution.connect(_on_correct_solution)
	EventBus.music_wrong_solution.connect(_on_wrong_solution)
	print("[PuzzleSystem] Initialized")


func _on_correct_solution(puzzle_id) -> void:
	# TODO: Mark puzzle solved, trigger rewards
	pass


func _on_wrong_solution(puzzle_id) -> void:
	# TODO: Handle failed attempt, track retry count
	pass


func register_puzzle(id: String, data: Dictionary) -> void:
	# TODO: Add puzzle definition to active_puzzles
	pass


func check_solution(puzzle_id: String, phrase: Array) -> bool:
	# TODO: Compare phrase against puzzle's expected solution
	return false


func get_puzzle(id: String) -> Dictionary:
	# TODO: Return puzzle data from active_puzzles
	return active_puzzles.get(id, {})


func complete_puzzle(id: String) -> void:
	# TODO: Mark puzzle complete, emit puzzle_completed, clean up
	pass
