extends Control

const DebugSwitcherScene = preload("res://src/ui/debug/debug_scene_switcher.tscn")

func _ready() -> void:
	GameManager.change_state(Constants.GAME_STATE.MENU)
	# Style the labels
	$MenuContent/Title.add_theme_color_override("font_color", Color(0.83, 0.63, 0.09))
	$MenuContent/Subtitle.add_theme_color_override("font_color", Color(0.48, 0.62, 0.69))
	$MenuContent/NewGameButton.pressed.connect(_on_new_game_pressed)
	print("[StartMenu] Ready")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_scene_switcher"):
		_toggle_debug_switcher()


func _toggle_debug_switcher() -> void:
	if not GameManager.debug_mode:
		return
	var existing := get_node_or_null("DebugSceneSwitcher")
	if existing:
		return
	var switcher := DebugSwitcherScene.instantiate()
	add_child(switcher)


func _on_new_game_pressed() -> void:
	print("[StartMenu] New Game pressed")
	SceneManager.change_scene("res://src/states/gameplay/gameplay.tscn", "fade")
