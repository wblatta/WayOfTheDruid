extends Control

func _ready() -> void:
	GameManager.change_state(Constants.GAME_STATE.MENU)
	# Style the labels
	$MenuContent/Title.add_theme_color_override("font_color", Color(0.83, 0.63, 0.09))
	$MenuContent/Subtitle.add_theme_color_override("font_color", Color(0.48, 0.62, 0.69))
	$MenuContent/NewGameButton.pressed.connect(_on_new_game_pressed)
	print("[StartMenu] Ready")

func _on_new_game_pressed() -> void:
	print("[StartMenu] New Game pressed")
	SceneManager.change_scene("res://src/states/gameplay/gameplay.tscn", "fade")
