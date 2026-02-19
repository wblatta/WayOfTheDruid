extends Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$PauseContent/ResumeButton.pressed.connect(_on_resume)
	$PauseContent/QuitButton.pressed.connect(_on_quit)
	$PauseContent/PauseTitle.add_theme_color_override("font_color", Color(0.88, 0.85, 0.78))
	print("[PauseMenu] Opened")

func _on_resume() -> void:
	get_tree().paused = false
	queue_free()

func _on_quit() -> void:
	get_tree().paused = false
	SceneManager.change_scene("res://src/states/start_menu/start_menu.tscn", "fade")
	queue_free()
