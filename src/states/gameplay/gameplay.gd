extends Node2D

var _note_index: int = 0
var _side_view: SideView
var _cursor_type: String = "walk"
var _cursor_target: String = ""
var _message_timer: float = 0.0

const SideViewScene = preload("res://src/views/side_view/side_view.tscn")
const DebugSwitcherScene = preload("res://src/ui/debug/debug_scene_switcher.tscn")

# Interaction responses — what Brigid says when she uses a hotspot
const INTERACT_RESPONSES: Dictionary = {
	"old_well": "The well is dry. The rope frays where the bucket used to hang.",
	"standing_stone": "The ogham markings tingle under my fingers. Old magic lingers here.",
	"cairn_door": "Sealed tight. The symbols seem to pulse when I touch them... maybe music would help.",
}

# Look responses — what Brigid says when she examines a hotspot
const LOOK_RESPONSES: Dictionary = {
	"old_well": "A moss-covered well. The bucket is missing.",
	"standing_stone": "Ancient ogham markings spiral up the stone.",
	"cairn_door": "A heavy stone door, sealed shut. Strange symbols glow faintly.",
}


func _ready() -> void:
	GameManager.change_state(Constants.GAME_STATE.GAMEPLAY)
	$UILayer/DebugText.add_theme_color_override("font_color", Palette.UI_TEXT_LIGHT)
	$UILayer/MessageText.add_theme_color_override("font_color", Palette.UI_TEXT_GOLD)

	_side_view = SideViewScene.instantiate()
	$GameWorld.add_child(_side_view)

	EventBus.hotspot_hovered.connect(_on_hotspot_hovered)
	EventBus.hotspot_unhovered.connect(_on_hotspot_unhovered)
	EventBus.hotspot_clicked.connect(_on_hotspot_clicked)
	EventBus.ui_notification.connect(_on_ui_notification)

	print("[Gameplay] Ready — adventure room loaded")


func _process(delta: float) -> void:
	# Message fade timer
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0:
			$UILayer/MessageText.text = ""

	if _side_view:
		var brigid := _side_view.get_brigid()
		if brigid:
			var pos := brigid.global_position
			var state_name := brigid.get_state_name()
			var fps := Engine.get_frames_per_second()
			var cursor_display := _cursor_type
			if _cursor_target != "":
				cursor_display = "%s: %s" % [_cursor_type, _cursor_target]
			$UILayer/DebugText.text = "pos: (%d, %d) | %s | cursor: %s | %d fps" % [
				pos.x, pos.y, state_name, cursor_display, fps
			]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = true
		var pause_scene = load("res://src/states/pause_menu/pause_menu.tscn")
		var pause = pause_scene.instantiate()
		$UILayer.add_child(pause)
	elif event.is_action_pressed("debug_scene_switcher"):
		_toggle_debug_switcher()
	elif event.is_action_pressed("play_note_test"):
		_play_test_note()


func _toggle_debug_switcher() -> void:
	if not GameManager.debug_mode:
		return
	# If already open, the switcher handles closing itself via F2
	var existing := $UILayer.get_node_or_null("DebugSceneSwitcher")
	if existing:
		return
	var switcher := DebugSwitcherScene.instantiate()
	$UILayer.add_child(switcher)


func _play_test_note() -> void:
	var notes = Constants.PENTATONIC_C
	var note = notes[_note_index % notes.size()]
	_note_index += 1
	EventBus.music_note_input.emit(note, "test")
	EventBus.audio_play_note.emit(note, "test")
	print("[Gameplay] Test note: ", note)


func _show_message(text: String, duration: float = 4.0) -> void:
	$UILayer/MessageText.text = text
	_message_timer = duration


func _on_hotspot_hovered(hotspot_id: String, display_name: String, cursor_type: String) -> void:
	_cursor_type = cursor_type
	_cursor_target = display_name
	EventBus.cursor_changed.emit(cursor_type)


func _on_hotspot_unhovered() -> void:
	_cursor_type = "walk"
	_cursor_target = ""
	EventBus.cursor_changed.emit("walk")


func _on_hotspot_clicked(hotspot_id: String, action: String) -> void:
	print("[Gameplay] Hotspot %s: %s" % [hotspot_id, action])

	if action == "use":
		if INTERACT_RESPONSES.has(hotspot_id):
			_show_message(INTERACT_RESPONSES[hotspot_id])
		else:
			_show_message("I can't do anything with that.")
	elif action == "look":
		if LOOK_RESPONSES.has(hotspot_id):
			_show_message(LOOK_RESPONSES[hotspot_id])
		else:
			_show_message("Nothing special about it.")


func _on_ui_notification(message: String, duration: float) -> void:
	_show_message(message, duration)
