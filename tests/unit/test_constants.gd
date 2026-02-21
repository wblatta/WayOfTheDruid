extends GutTest

func test_strain_enum_values():
	assert_eq(Constants.STRAIN.GEANTRAI, 0, "Geantrai is 0")
	assert_eq(Constants.STRAIN.GOLTRAI, 1, "Goltrai is 1")
	assert_eq(Constants.STRAIN.SUANTRAI, 2, "Suantrai is 2")
	assert_eq(Constants.STRAIN.BLIGHT, 3, "Blight is 3")

func test_view_enum_values():
	assert_eq(Constants.VIEW.MAP, 0, "Map is 0")
	assert_eq(Constants.VIEW.SIDE, 1, "Side is 1")
	assert_eq(Constants.VIEW.POV, 2, "POV is 2")

func test_blight_level_enum():
	assert_eq(Constants.BLIGHT_LEVEL.NONE, 0, "None is 0")
	assert_eq(Constants.BLIGHT_LEVEL.TOTAL, 4, "Total is 4")

func test_dimensions():
	assert_eq(Constants.NATIVE_WIDTH, 320, "Native width")
	assert_eq(Constants.NATIVE_HEIGHT, 180, "Native height")
	assert_eq(Constants.TILE_SIZE, 32, "Tile size")

func test_pentatonic_scale():
	assert_eq(Constants.PENTATONIC_C.size(), 5, "5 pentatonic notes")
	assert_eq(Constants.PENTATONIC_C[0], "C4", "First note is C4")

func test_audio_bus_names():
	assert_eq(Constants.BUS_MASTER, &"Master", "Master bus")
	assert_eq(Constants.BUS_INSTRUMENTS, &"Instruments", "Instruments bus")
