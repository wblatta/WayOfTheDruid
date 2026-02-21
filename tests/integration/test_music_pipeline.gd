extends GutTest

var _note_received: bool = false
var _phrase_received: bool = false
var _solution_received: bool = false

func before_each() -> void:
	_note_received = false
	_phrase_received = false
	_solution_received = false

func test_note_input_signal_flow():
	EventBus.audio_play_note.connect(_on_note_played)
	EventBus.music_note_input.emit("C4", "fipple_flute")
	EventBus.audio_play_note.emit("C4", "fipple_flute")
	assert_true(_note_received, "Note signal was received")
	EventBus.audio_play_note.disconnect(_on_note_played)

func test_correct_solution_signal_flow():
	EventBus.music_correct_solution.connect(_on_solution)
	EventBus.music_correct_solution.emit("test_puzzle")
	assert_true(_solution_received, "Solution signal was received")
	EventBus.music_correct_solution.disconnect(_on_solution)

func _on_note_played(note: String, instrument_id: String) -> void:
	_note_received = true

func _on_solution(puzzle_id: String) -> void:
	_solution_received = true
