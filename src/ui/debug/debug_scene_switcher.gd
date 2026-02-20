extends Control

## Debug overlay that lets developers jump to any scene with F2 + click/number key.
## Gated behind GameManager.debug_mode — does nothing in release builds.

const SCENES: Array = [
	{ "key": "1", "name": "Boot", "path": "res://src/states/boot/boot.tscn" },
	{ "key": "2", "name": "Start Menu", "path": "res://src/states/start_menu/start_menu.tscn" },
	{ "key": "3", "name": "Forest (Act I)", "path": "res://src/states/gameplay/gameplay.tscn" },
	{ "key": "4", "name": "Blighted Grove (II)", "path": "" },
	{ "key": "5", "name": "Luthier's Workshop (II)", "path": "" },
	{ "key": "6", "name": "River of Memory (II)", "path": "" },
	{ "key": "7", "name": "Cnoc na Si Approach (III)", "path": "" },
	{ "key": "8", "name": "Cnoc na Si Roots (III)", "path": "" },
	{ "key": "9", "name": "Restoration (III)", "path": "" },
	{ "key": "0", "name": "Forest Return (Epilogue)", "path": "" },
]

const FONT_SIZE := 8
const TITLE_FONT_SIZE := 10

var _buttons: Array[Button] = []
var _message_label: Label = null
var _message_timer: float = 0.0
var _was_paused: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_was_paused = get_tree().paused
	get_tree().paused = true
	set_anchors_preset(PRESET_FULL_RECT)
	_build_ui()
	print("[DebugSceneSwitcher] Opened with %d scenes" % SCENES.size())


func _build_ui() -> void:
	# Dark overlay
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.82)
	add_child(overlay)

	# Main layout
	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(PRESET_FULL_RECT)
	vbox.offset_left = 4
	vbox.offset_top = 1
	vbox.offset_right = -4
	vbox.offset_bottom = -1
	vbox.add_theme_constant_override("separation", 0)
	add_child(vbox)

	# Title row
	var title := Label.new()
	title.text = "SCENE SWITCHER (F2)"
	title.add_theme_font_size_override("font_size", TITLE_FONT_SIZE)
	title.add_theme_color_override("font_color", Palette.UI_TEXT_GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	# Scene buttons
	var current_path := _get_current_scene_path()
	for i in range(SCENES.size()):
		var entry: Dictionary = SCENES[i]
		var btn := Button.new()
		var is_placeholder: bool = entry["path"] == ""
		var is_current: bool = entry["path"] != "" and entry["path"] == current_path

		if is_placeholder:
			btn.text = " %s  %s" % [entry["key"], entry["name"]]
			btn.add_theme_color_override("font_color", Palette.UI_TEXT_DIM)
			btn.add_theme_color_override("font_disabled_color", Palette.UI_TEXT_DIM)
			btn.disabled = true
		elif is_current:
			btn.text = " %s  %s  <" % [entry["key"], entry["name"]]
			btn.add_theme_color_override("font_color", Palette.GEANTRAI_BRIGHT_GOLD)
		else:
			btn.text = " %s  %s" % [entry["key"], entry["name"]]
			btn.add_theme_color_override("font_color", Palette.UI_TEXT_LIGHT)

		btn.flat = true
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size", FONT_SIZE)
		var empty_style := StyleBoxEmpty.new()
		btn.add_theme_stylebox_override("normal", empty_style)
		btn.add_theme_stylebox_override("hover", empty_style)
		btn.add_theme_stylebox_override("pressed", empty_style)
		btn.add_theme_stylebox_override("disabled", empty_style)
		btn.add_theme_stylebox_override("focus", empty_style)
		btn.pressed.connect(_on_scene_button_pressed.bind(i))
		vbox.add_child(btn)
		_buttons.append(btn)

	# Message label
	_message_label = Label.new()
	_message_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_message_label.add_theme_color_override("font_color", Palette.UI_TEXT_DIM)
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_message_label)


func _get_current_scene_path() -> String:
	var current := get_tree().current_scene
	if current and current.scene_file_path != "":
		return current.scene_file_path
	return ""


func _process(delta: float) -> void:
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0:
			_message_label.text = ""


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_scene_switcher"):
		_close()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var key_event := event as InputEventKey
		var key: int = key_event.keycode
		var index := -1
		if key >= KEY_1 and key <= KEY_9:
			index = key - KEY_1
		elif key == KEY_0:
			index = 9

		if index >= 0 and index < SCENES.size():
			_on_scene_button_pressed(index)
			get_viewport().set_input_as_handled()


func _on_scene_button_pressed(index: int) -> void:
	var entry: Dictionary = SCENES[index]
	if entry["path"] == "":
		_show_message("Not built yet")
		return

	if entry["path"] == _get_current_scene_path():
		_show_message("Already here")
		return

	print("[DebugSceneSwitcher] Jumping to: %s" % entry["name"])
	get_tree().paused = false
	SceneManager.change_scene(entry["path"], "fade")
	queue_free()


func _show_message(text: String) -> void:
	_message_label.text = text
	_message_timer = 2.0


func _close() -> void:
	get_tree().paused = _was_paused
	queue_free()
