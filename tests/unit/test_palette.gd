extends GutTest

func test_strain_colors_exist():
	var color = Palette.get_strain_color(Constants.STRAIN.GEANTRAI)
	assert_not_null(color, "Geantrai primary color exists")

	color = Palette.get_strain_color(Constants.STRAIN.GOLTRAI)
	assert_not_null(color, "Goltrai primary color exists")

	color = Palette.get_strain_color(Constants.STRAIN.SUANTRAI)
	assert_not_null(color, "Suantrai primary color exists")

	color = Palette.get_strain_color(Constants.STRAIN.BLIGHT)
	assert_not_null(color, "Blight primary color exists")

func test_strain_color_variants():
	var primary = Palette.get_strain_color(Constants.STRAIN.GEANTRAI, "primary")
	var secondary = Palette.get_strain_color(Constants.STRAIN.GEANTRAI, "secondary")
	assert_ne(primary, secondary, "Primary and secondary are different")

func test_invalid_strain_returns_magenta():
	var color = Palette.get_strain_color(99)
	assert_eq(color, Color.MAGENTA, "Invalid strain returns magenta sentinel")

func test_colors_dictionary_has_entries():
	assert_gt(Palette.COLORS.size(), 30, "Palette has at least 30 colors")
