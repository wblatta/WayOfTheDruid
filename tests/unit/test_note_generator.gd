extends GutTest

func test_generate_note():
	var stream = NoteGenerator.generate_note("A4")
	assert_not_null(stream, "Generated A4 note is not null")

func test_generate_note_invalid():
	var stream = NoteGenerator.generate_note("Z9")
	assert_null(stream, "Invalid note returns null")

func test_note_frequencies():
	assert_true(NoteGenerator.NOTE_FREQUENCIES.has("C4"), "Has C4")
	assert_true(NoteGenerator.NOTE_FREQUENCIES.has("A4"), "Has A4")
	assert_eq(NoteGenerator.NOTE_FREQUENCIES["A4"], 440.0, "A4 is 440Hz")

func test_generate_pentatonic_set():
	var set = NoteGenerator.generate_pentatonic_set()
	assert_eq(set.size(), 5, "Pentatonic set has 5 notes")
	assert_true(set.has("C4"), "Set has C4")
	assert_true(set.has("A4"), "Set has A4")

func test_waveform_types():
	var sine = NoteGenerator.generate_note("C4", 0.1, NoteGenerator.Waveform.SINE)
	var triangle = NoteGenerator.generate_note("C4", 0.1, NoteGenerator.Waveform.TRIANGLE)
	assert_not_null(sine, "Sine wave generates")
	assert_not_null(triangle, "Triangle wave generates")
