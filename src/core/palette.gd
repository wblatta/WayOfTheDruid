class_name Palette
## Static 64-color Celtic/Irish themed palette for Sli an Drui.
##
## Usage:
##   var gold := Palette.COLORS["geantrai_primary"]
##   var c := Palette.get_strain_color(Constants.STRAIN.GOLTRAI, "ice")

# ── Strain Families ───────────────────────────────────────────────────────────

# Geantrai (Joy) – warm gold, green
const GEANTRAI_PRIMARY:     Color = Color("#D4A017")
const GEANTRAI_GREEN:       Color = Color("#2E8B57")
const GEANTRAI_BRIGHT_GOLD: Color = Color("#FFD700")
const GEANTRAI_LEAF:        Color = Color("#6B8E23")

# Goltrai (Sorrow) – silver-blue, slate
const GOLTRAI_PRIMARY:      Color = Color("#7B9EB0")
const GOLTRAI_SLATE:        Color = Color("#708090")
const GOLTRAI_ICE:          Color = Color("#B0C4DE")
const GOLTRAI_MIST:         Color = Color("#778899")

# Suantrai (Sleep) – violet, indigo
const SUANTRAI_PRIMARY:     Color = Color("#7B68EE")
const SUANTRAI_INDIGO:      Color = Color("#4B0082")
const SUANTRAI_LAVENDER:    Color = Color("#9370DB")
const SUANTRAI_TWILIGHT:    Color = Color("#483D8B")

# Blight (Silence) – monochromatic gray
const BLIGHT_PRIMARY:       Color = Color("#808080")
const BLIGHT_ASH:           Color = Color("#A9A9A9")
const BLIGHT_CHARCOAL:      Color = Color("#36454F")
const BLIGHT_BONE:          Color = Color("#E0D8C8")

# ── UI Base Colors ────────────────────────────────────────────────────────────

const UI_BG_DARK:    Color = Color("#1A1A2E")
const UI_BG_MID:     Color = Color("#16213E")
const UI_TEXT_LIGHT: Color = Color("#E0D8C8")
const UI_TEXT_GOLD:  Color = Color("#D4A017")
const UI_TEXT_DIM:   Color = Color("#708090")

# ── Nature / Celtic Accent Colors ────────────────────────────────────────────

# Forest tones
const FOREST_DEEP:    Color = Color("#1B4332")
const FOREST_CANOPY:  Color = Color("#2D6A4F")
const FOREST_MOSS:    Color = Color("#52B788")
const FOREST_FERN:    Color = Color("#74C69D")
const FOREST_LICHEN:  Color = Color("#95D5B2")

# Stone / standing-stone tones
const STONE_DARK:     Color = Color("#3B3B3B")
const STONE_GREY:     Color = Color("#6C757D")
const STONE_LIGHT:    Color = Color("#ADB5BD")
const STONE_CHALK:    Color = Color("#DEE2E6")
const STONE_DOLMEN:   Color = Color("#4A4E69")

# Water tones
const WATER_DEEP:     Color = Color("#023E8A")
const WATER_RIVER:    Color = Color("#0077B6")
const WATER_STREAM:   Color = Color("#0096C7")
const WATER_SHALLOW:  Color = Color("#48CAE4")
const WATER_FOAM:     Color = Color("#CAF0F8")

# Earth tones
const EARTH_DARK:     Color = Color("#3E2723")
const EARTH_SOIL:     Color = Color("#5D4037")
const EARTH_CLAY:     Color = Color("#8D6E63")
const EARTH_SAND:     Color = Color("#D7CCC8")
const EARTH_PEAT:     Color = Color("#4E342E")

# Sky tones
const SKY_DAWN:       Color = Color("#FFCDB2")
const SKY_MORNING:    Color = Color("#B5D6F5")
const SKY_NOON:       Color = Color("#87CEEB")
const SKY_DUSK:       Color = Color("#E6735A")
const SKY_NIGHT:      Color = Color("#0D1B2A")

# Celtic metalwork / accent
const CELTIC_BRONZE:    Color = Color("#CD7F32")
const CELTIC_COPPER:    Color = Color("#B87333")
const CELTIC_SILVER:    Color = Color("#C0C0C0")
const CELTIC_IRON:      Color = Color("#48494B")
const CELTIC_GOLD_KNOT: Color = Color("#CFB53B")

# Misc nature
const HEATHER:   Color = Color("#9B59B6")
const CLOVER:    Color = Color("#27AE60")
const BERRY:     Color = Color("#8E44AD")
const BARK:      Color = Color("#6D4C41")

# Flora & fauna highlights
const ROWAN:     Color = Color("#CC3333")
const HOLLY:     Color = Color("#1A7A3E")
const BRAMBLE:   Color = Color("#5C3A6E")
const MEADOW:    Color = Color("#A8C256")
const THISTLE:   Color = Color("#B07BAC")

# Atmospheric
const FOG:       Color = Color("#C8CDD0")
const EMBER:     Color = Color("#E25822")
const MOONLIGHT: Color = Color("#D6E5F3")
const SHADOW:    Color = Color("#1C1C2E")

# ── Master Dictionary (64 entries) ────────────────────────────────────────────

const COLORS: Dictionary = {
	# Geantrai (4)
	"geantrai_primary":     GEANTRAI_PRIMARY,
	"geantrai_green":       GEANTRAI_GREEN,
	"geantrai_bright_gold": GEANTRAI_BRIGHT_GOLD,
	"geantrai_leaf":        GEANTRAI_LEAF,
	# Goltrai (4)
	"goltrai_primary":      GOLTRAI_PRIMARY,
	"goltrai_slate":        GOLTRAI_SLATE,
	"goltrai_ice":          GOLTRAI_ICE,
	"goltrai_mist":         GOLTRAI_MIST,
	# Suantrai (4)
	"suantrai_primary":     SUANTRAI_PRIMARY,
	"suantrai_indigo":      SUANTRAI_INDIGO,
	"suantrai_lavender":    SUANTRAI_LAVENDER,
	"suantrai_twilight":    SUANTRAI_TWILIGHT,
	# Blight (4)
	"blight_primary":       BLIGHT_PRIMARY,
	"blight_ash":           BLIGHT_ASH,
	"blight_charcoal":      BLIGHT_CHARCOAL,
	"blight_bone":          BLIGHT_BONE,
	# UI (5)
	"ui_bg_dark":           UI_BG_DARK,
	"ui_bg_mid":            UI_BG_MID,
	"ui_text_light":        UI_TEXT_LIGHT,
	"ui_text_gold":         UI_TEXT_GOLD,
	"ui_text_dim":          UI_TEXT_DIM,
	# Forest (5)
	"forest_deep":          FOREST_DEEP,
	"forest_canopy":        FOREST_CANOPY,
	"forest_moss":          FOREST_MOSS,
	"forest_fern":          FOREST_FERN,
	"forest_lichen":        FOREST_LICHEN,
	# Stone (5)
	"stone_dark":           STONE_DARK,
	"stone_grey":           STONE_GREY,
	"stone_light":          STONE_LIGHT,
	"stone_chalk":          STONE_CHALK,
	"stone_dolmen":         STONE_DOLMEN,
	# Water (5)
	"water_deep":           WATER_DEEP,
	"water_river":          WATER_RIVER,
	"water_stream":         WATER_STREAM,
	"water_shallow":        WATER_SHALLOW,
	"water_foam":           WATER_FOAM,
	# Earth (5)
	"earth_dark":           EARTH_DARK,
	"earth_soil":           EARTH_SOIL,
	"earth_clay":           EARTH_CLAY,
	"earth_sand":           EARTH_SAND,
	"earth_peat":           EARTH_PEAT,
	# Sky (5)
	"sky_dawn":             SKY_DAWN,
	"sky_morning":          SKY_MORNING,
	"sky_noon":             SKY_NOON,
	"sky_dusk":             SKY_DUSK,
	"sky_night":            SKY_NIGHT,
	# Celtic metalwork (5)
	"celtic_bronze":        CELTIC_BRONZE,
	"celtic_copper":        CELTIC_COPPER,
	"celtic_silver":        CELTIC_SILVER,
	"celtic_iron":          CELTIC_IRON,
	"celtic_gold_knot":     CELTIC_GOLD_KNOT,
	# Misc nature (4)
	"heather":              HEATHER,
	"clover":               CLOVER,
	"berry":                BERRY,
	"bark":                 BARK,
	# Flora & fauna highlights (5)
	"rowan":                ROWAN,
	"holly":                HOLLY,
	"bramble":              BRAMBLE,
	"meadow":               MEADOW,
	"thistle":              THISTLE,
	# Atmospheric (4)
	"fog":                  FOG,
	"ember":                EMBER,
	"moonlight":            MOONLIGHT,
	"shadow":               SHADOW,
}

# ── Strain → variant maps (private) ──────────────────────────────────────────

static var _strain_maps: Dictionary = {
	Constants.STRAIN.GEANTRAI: {
		"primary":     GEANTRAI_PRIMARY,
		"green":       GEANTRAI_GREEN,
		"bright_gold": GEANTRAI_BRIGHT_GOLD,
		"leaf":        GEANTRAI_LEAF,
	},
	Constants.STRAIN.GOLTRAI: {
		"primary":     GOLTRAI_PRIMARY,
		"slate":       GOLTRAI_SLATE,
		"ice":         GOLTRAI_ICE,
		"mist":        GOLTRAI_MIST,
	},
	Constants.STRAIN.SUANTRAI: {
		"primary":     SUANTRAI_PRIMARY,
		"indigo":      SUANTRAI_INDIGO,
		"lavender":    SUANTRAI_LAVENDER,
		"twilight":    SUANTRAI_TWILIGHT,
	},
	Constants.STRAIN.BLIGHT: {
		"primary":     BLIGHT_PRIMARY,
		"ash":         BLIGHT_ASH,
		"charcoal":    BLIGHT_CHARCOAL,
		"bone":        BLIGHT_BONE,
	},
}

# ── Public API ────────────────────────────────────────────────────────────────

## Return the Color for a given strain and variant name.
## Falls back to "primary" when the requested variant does not exist.
## Returns Color.MAGENTA as an obvious error sentinel for invalid strains.
static func get_strain_color(strain: int, variant: String = "primary") -> Color:
	if not _strain_maps.has(strain):
		push_warning("Palette.get_strain_color: unknown strain %d" % strain)
		return Color.MAGENTA

	var family: Dictionary = _strain_maps[strain]
	if family.has(variant):
		return family[variant]

	push_warning(
		"Palette.get_strain_color: unknown variant '%s' for strain %d, falling back to primary"
		% [variant, strain]
	)
	return family.get("primary", Color.MAGENTA)
