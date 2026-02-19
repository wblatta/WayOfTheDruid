extends Node
## Global constants and enumerations for Sli an Drui.
## Registered as an autoload so every script can reference Constants.STRAIN, etc.

# ── Enumerations ──────────────────────────────────────────────────────────────

## The three traditional strains of Irish harp music, plus the Blight corruption.
enum STRAIN {
	GEANTRAI,   ## Joy – warm gold / green
	GOLTRAI,    ## Sorrow – silver-blue / slate
	SUANTRAI,   ## Sleep – violet / indigo
	BLIGHT,     ## Silence – monochromatic gray
}

## The three camera/gameplay views.
enum VIEW {
	MAP,   ## Top-down overworld
	SIDE,  ## Side-scrolling exploration
	POV,   ## Close-up / first-person interaction
}

## Progressive corruption levels for the Blight system.
enum BLIGHT_LEVEL {
	NONE,
	MILD,
	MODERATE,
	SEVERE,
	TOTAL,
}

## High-level game states driven by the state machine.
enum GAME_STATE {
	BOOT,
	MENU,
	GAMEPLAY,
	PAUSED,
	DIALOGUE,
	CUTSCENE,
}

# ── Display ───────────────────────────────────────────────────────────────────

const NATIVE_WIDTH:  int = 320
const NATIVE_HEIGHT: int = 180
const TILE_SIZE:     int = 32
const CHAR_WIDTH:    int = 32
const CHAR_HEIGHT:   int = 48

# ── Audio Bus Names ──────────────────────────────────────────────────────────

const BUS_MASTER:      StringName = &"Master"
const BUS_AMBIENT:     StringName = &"Ambient"
const BUS_INSTRUMENTS: StringName = &"Instruments"
const BUS_SFX:         StringName = &"SFX"
const BUS_SCORE:       StringName = &"Score"
const BUS_UI:          StringName = &"UI"

# ── Music ─────────────────────────────────────────────────────────────────────

## C-major pentatonic scale used as the default note set.
const PENTATONIC_C: PackedStringArray = [
	"C4", "D4", "E4", "G4", "A4",
]
