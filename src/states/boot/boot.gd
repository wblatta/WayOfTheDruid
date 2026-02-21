extends Node2D

func _ready() -> void:
	GameManager.change_state(Constants.GAME_STATE.BOOT)
	print("[Boot] Starting Sli an Drui...")
	# Brief delay then transition to start menu
	await get_tree().create_timer(0.5).timeout
	SceneManager.change_scene("res://src/states/start_menu/start_menu.tscn", "fade")
