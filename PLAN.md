# Sli an Drui — Implementation Plan

## Context

**Godot 4.6 project** implementing "Sli an Drui" (The Way of the Druid) — a 2D adventure game with music-puzzle mechanics based on the Three Strains of Irish tradition (Geantrai/Joy, Goltrai/Sorrow, Suantrai/Sleep).

The game uses **Godot 4.6 with GDScript** for all systems, scenes, and resources. Core architecture features 8 autoload singletons, an event-driven EventBus with 45+ typed signals, and procedural audio synthesis for dynamic music generation.

This document describes the technical architecture and tracks implementation progress.

---

## 0. Architectural Decisions

### Resolution
**320x180 native resolution**, integer-scaled via Godot's viewport settings:
- 2x = 640x360, 4x = 1280x720, 6x = 1920x1080, 12x = 3840x2160
- Configured in `project.godot` with `stretch_mode="viewport"` and `stretch_aspect="keep"`

Sprites: 32x32 base tiles, 32x48 or 32x64 characters (~10 tiles across, ~5.6 tiles tall per screen).

### Color Palette
A **64-color master palette** in four tonal families, defined as a Godot Resource (`src/core/palette.gd`):

| Family | Role | Hues |
|--------|------|------|
| **Geantrai** (Joy) | Healthy, restored | Warm gold, forest green, amber, earth ochre |
| **Goltrai** (Sorrow) | Grief, loss | Cool silver-blue, slate gray, muted teal |
| **Suantrai** (Sleep) | Rest, threshold | Soft violet, deep indigo, twilight purple |
| **Blight** (Silence) | Corruption | Monochromatic gray, ash |

All 64 colors are defined as semantic named constants (e.g., `GEANTRAI_GOLD_BRIGHT`, `BLIGHT_ASH_DARK`) accessible via `Palette.get_color(name)`.

### Godot Built-ins & Addons

**Core Framework:**
- Godot 4.6 with GL Compatibility renderer (for pixel art + shaders)
- GDScript for all logic (no C#, no GDNative)

**Testing & Narrative:**
- **GUT** (Godot Unit Testing framework) — `addons/gut/`
- **inkgd** (Ink narrative runtime, pure GDScript) — `addons/inkgd/`

**Godot Features Used:**
- **Signals** — Typed Godot signals for all event-driven communication (EventBus autoload with 45+ signals)
- **Autoloads** — 8 global singleton managers (Constants, EventBus, AssetManager, SceneManager, SaveManager, InputManager, AudioManager, GameManager)
- **Resources** — Data-driven content via `.tres` files (instruments, phrases, rooms, puzzles)
- **Scenes** — All major components are `.tscn` + `.gd` pairs (states, views, entities, UI widgets)
- **Shaders** — `.gdshader` files for blight desaturation, healing bloom, transitions
- **AudioBusLayout** — `default_bus_layout.tres` defines Master, Ambient, Instruments, SFX, Score, UI buses

### Key Patterns
- **OOP via GDScript** — All game objects use `class_name` + `extends` (no external OOP library needed)
- **Event-driven communication** — EventBus autoload emits typed Godot signals, systems connect via `EventBus.signal_name.connect(callback)`
- **Data-driven content** — Rooms, puzzles, dialogues, sound phrases defined as Godot Resources (`.tres`), not hardcoded
- **Named-key asset loading** — All assets go through AssetManager autoload — replacing art = swapping files, not changing code
- **File naming** — `snake_case.gd` for scripts, `snake_case.tscn` for scenes, `PascalCase` for class names, `snake_case` for methods/signals

### Music/Instrument Pipeline Architecture

The music system is the game's core mechanic and spans all three layers. Clean separation is critical.

**Three-layer split:**

| Layer | Files | Responsibility |
|-------|-------|----------------|
| **Gameplay** (`src/systems/`) | `music_system.gd`, `instrument_system.gd`, `sound_journal.gd` | Phrase composition state, strain classification, puzzle validation, instrument capabilities |
| **Audio** (`src/audio/`) | `instrument_audio.gd`, `note_generator.gd`, `phrase_player.gd`, `strain_audio.gd` | Note sample loading/playback, procedural tone generation, phrase sequencing, strain audio characteristics |
| **UI** (`src/ui/music_interface/`) | `instrument_selector.gd`, `note_wheel.gd`, `phrase_bar.gd`, `journal_panel.gd`, `play_button.gd` | Visual note input, phrase display, instrument selection, journal browsing |

**Data flow (event-driven via EventBus):**

```
Player clicks note in UI
    │
    ├─► UI emits EventBus.music_note_input.emit(instrument_id, note_id)
    │
    ├─► Audio (instrument_audio) plays note sound immediately (tactile feedback)
    │
    └─► Gameplay (music_system) appends note to current phrase composition
            │
            └─► emits EventBus.music_phrase_updated.emit(phrase, partial_strain_hint)
                    │
                    └─► UI (phrase_bar) updates visual display, color-codes by strain hint

Player clicks "Play" button
    │
    ├─► UI emits EventBus.music_play_requested.emit(phrase, instrument_id)
    │
    └─► Gameplay (music_system) validates phrase:
            │
            ├─► Classifies strain (Geantrai/Goltrai/Suantrai/None)
            ├─► Checks against active puzzle solution
            │
            ├─ If correct ──► emits EventBus.music_correct_solution.emit(puzzle_id, strain)
            │   │
            │   ├─► Audio (phrase_player) plays full phrase with resonance
            │   ├─► Audio (environment_response) plays healing bloom sound
            │   ├─► Graphics (blight_visualizer) triggers color restoration
            │   ├─► Graphics (particle_system) emits strain-colored particles
            │   └─► Gameplay (blight_system) updates room blight level
            │           └─► emits EventBus.blight_state_changed.emit(room, old_level, new_level)
            │                   ├─► Audio (layer_manager) crossfades soundscape layers
            │                   └─► Graphics (blight_visualizer) adjusts desaturation
            │
            └─ If wrong ──► emits EventBus.music_wrong_solution.emit(result_type)
                │
                ├─► Audio plays failure feedback (discordant shimmer / muted thud)
                └─► UI shows hint text based on result_type
```

**Instrument data definitions** (Godot Resources):

Example resource class (`src/data/instruments/instrument_data.gd`):
```gdscript
class_name InstrumentData
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var type: String = "wind"  # wind, voice, string
@export var notes: Array[String] = []  # ["C4", "D4", "E4", "G4", "A4"]
@export var input_mode: String = "wheel"  # wheel, grid
@export var strains: Array[String] = []  # ["geantrai", "suantrai"]
@export var sustain: float = 0.8
@export var release: float = 0.3
@export var sample_prefix: String = ""  # res://assets/audio/instruments/fipple_flute/
@export var fallback_wave: String = "triangle"  # sine, triangle, square, sawtooth
@export var icon_texture: Texture2D
@export var playing_sprite: SpriteFrames
@export var condition_max: int = 100
```

Example resource instance (`data/instruments/fipple_flute.tres`):
```
[gd_resource type="Resource" script_class="InstrumentData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/instruments/instrument_data.gd" id="1_abc123"]

[resource]
script = ExtResource("1_abc123")
id = "fipple_flute"
display_name = "Fipple Flute"
type = "wind"
notes = ["C4", "D4", "E4", "G4", "A4"]
input_mode = "wheel"
strains = ["geantrai", "suantrai"]
sustain = 0.8
release = 0.3
sample_prefix = "res://assets/audio/instruments/fipple_flute/"
fallback_wave = "triangle"
condition_max = 100
```

**Asset pipeline for instruments:**
- `assets/audio/instruments/{instrument_id}/{note}.ogg` — real samples (ideal)
- `NoteGenerator.gd` (autoload) generates procedural fallback at runtime if samples missing
- `AssetManager` (autoload) loads instrument definitions from `data/instruments/*.tres`, resolves audio paths, registers with both `instrument_audio.gd` and `instrument_system.gd`

---

## 1. Project Structure

```
WayOfTheDruid/
├── project.godot                     # Godot project configuration
├── default_bus_layout.tres           # Audio bus layout (Master, Ambient, Instruments, SFX, Score, UI)
│
├── autoloads/                        # Global singleton managers (registered in project.godot)
│   ├── constants.gd                  # Enums (Strains, Views, BlightLevels, AudioBuses, InputActions)
│   ├── event_bus.gd                  # 45+ typed Godot signals for event-driven communication
│   ├── asset_manager.gd              # Named-key asset loading, hot-swap
│   ├── scene_manager.gd              # Scene transitions, fade effects
│   ├── save_manager.gd               # JSON/ConfigFile save/load
│   ├── input_manager.gd              # Mouse/keyboard/gamepad abstraction
│   ├── audio_manager.gd              # Master audio controller, volume categories
│   ├── game_manager.gd               # Top-level game state coordinator
│   └── note_generator.gd             # Procedural audio synthesis (ADSR envelope, waveforms)
│
├── src/
│   ├── core/                         # Core utilities
│   │   └── palette.gd                # 64-color semantic palette resource
│   │
│   ├── states/                       # Scene-based states (.tscn + .gd pairs)
│   │   ├── boot.tscn / boot.gd
│   │   ├── start_menu.tscn / start_menu.gd
│   │   ├── gameplay.tscn / gameplay.gd  # Main state (hosts the three views)
│   │   └── pause_menu.tscn / pause_menu.gd
│   │
│   ├── views/                        # The Three Views (.tscn + .gd pairs)
│   │   ├── view_manager.gd           # Orchestrates view transitions
│   │   ├── map_view.tscn / map_view.gd      # Top-down Celtic manuscript map
│   │   ├── side_view.tscn / side_view.gd    # Primary 2D exploration
│   │   └── pov_view.tscn / pov_view.gd      # Close-up examination/crafting
│   │
│   ├── systems/                      # Game systems (logic only, no rendering or audio)
│   │   ├── music_system.gd           # Phrase composition, strain classification, validation
│   │   ├── instrument_system.gd      # Instrument registry, condition tracking
│   │   ├── sound_journal.gd          # Collected phrases storage, discovery tracking
│   │   ├── puzzle_system.gd          # Data-driven puzzle engine
│   │   ├── blight_system.gd          # Per-room blight state, healing
│   │   ├── environment_response.gd   # Orchestrates visual+audio response to music
│   │   ├── skill_tree.gd             # Skill tree data, unlock logic
│   │   ├── dialogue_system.gd        # Ink narrative wrapper
│   │   ├── inventory_system.gd       # Satchel contents
│   │   └── creature_encounter.gd     # Encounter state machine
│   │
│   ├── entities/                     # Game entities (.tscn + .gd pairs)
│   │   ├── brigid.tscn / brigid.gd
│   │   ├── npc.tscn / npc.gd
│   │   ├── creature.tscn / creature.gd
│   │   ├── hotspot.tscn / hotspot.gd
│   │   ├── sound_source.tscn / sound_source.gd
│   │   └── item.tscn / item.gd
│   │
│   ├── ui/                           # UI components (.tscn + .gd pairs)
│   │   ├── hud.tscn / hud.gd
│   │   ├── dialogue_box.tscn / dialogue_box.gd
│   │   ├── context_menu.tscn / context_menu.gd
│   │   ├── music_interface/
│   │   │   ├── instrument_selector.tscn / instrument_selector.gd
│   │   │   ├── note_wheel.tscn / note_wheel.gd           # 5-tone circular picker
│   │   │   ├── phrase_bar.tscn / phrase_bar.gd
│   │   │   ├── journal_panel.tscn / journal_panel.gd
│   │   │   └── play_button.tscn / play_button.gd
│   │   ├── satchel_screen.tscn / satchel_screen.gd
│   │   ├── skill_tree_screen.tscn / skill_tree_screen.gd
│   │   ├── story_scroll_screen.tscn / story_scroll_screen.gd
│   │   ├── sound_journal_screen.tscn / sound_journal_screen.gd
│   │   ├── options_screen.tscn / options_screen.gd
│   │   └── widgets/                  # Reusable UI components
│   │       ├── base_widget.gd        # Base class for all custom widgets
│   │       ├── custom_button.tscn / custom_button.gd
│   │       ├── custom_slider.tscn / custom_slider.gd
│   │       ├── custom_toggle.tscn / custom_toggle.gd
│   │       ├── tooltip.tscn / tooltip.gd
│   │       ├── panel.tscn / panel.gd
│   │       └── scrollable_list.tscn / scrollable_list.gd
│   │
│   ├── audio/                        # Audio engine
│   │   ├── layer_manager.gd          # Dynamic layered soundscape (Three Strains)
│   │   ├── strain_audio.gd           # Per-strain audio characteristics + target mix calculation
│   │   ├── instrument_audio.gd       # Per-instrument note sample loading + single-note playback
│   │   ├── phrase_player.gd          # Sequences notes into timed phrases, handles playback state
│   │   ├── ambient_system.gd         # Environmental ambient loops
│   │   └── music_score.gd            # Background score management
│   │
│   ├── graphics/                     # Graphics engine
│   │   ├── render_pipeline.gd        # Canvas management, draw ordering
│   │   ├── sprite_renderer.gd        # AnimatedSprite2D wrapper
│   │   ├── parallax_manager.gd       # Multi-layer parallax backgrounds
│   │   ├── particle_manager.gd       # Strain-colored particle effects (GPUParticles2D)
│   │   ├── shader_manager.gd         # Shader loading and management
│   │   ├── transition_effects.gd     # View transition dissolves/fades
│   │   ├── map_renderer.gd           # Celtic manuscript map rendering
│   │   ├── blight_visualizer.gd      # Desaturation + healing bloom FX
│   │   └── camera_controller.gd      # Camera2D wrapper with smooth follow
│   │
│   └── data/                         # Data-driven content (Godot Resources)
│       ├── rooms/                    # Room definitions (.tres files)
│       │   └── act1/                 # Act I room data
│       ├── puzzles/                  # Puzzle definitions (.tres files)
│       │   └── act1/                 # Act I puzzle data
│       ├── dialogues/                # Ink narrative files (.ink)
│       │   └── act1/                 # Act I dialogue scripts
│       ├── instruments/              # Instrument definitions
│       │   ├── instrument_data.gd    # InstrumentData resource class
│       │   ├── fipple_flute.tres     # Wind instrument, 5 pentatonic notes
│       │   └── canntaireachd.tres    # Voice instrument, 4 syllables
│       ├── phrases/                  # Sound phrase definitions
│       │   ├── phrase_data.gd        # PhraseData resource class
│       │   └── strain_rules.tres     # Rules for classifying note sequences into strains
│       ├── skill_trees/              # Skill tree node definitions (.tres)
│       └── map/                      # Map View data (.tres)
│
├── assets/
│   ├── sprites/                      # Character, creature, item, effect spritesheets
│   ├── backgrounds/                  # Parallax layer PNGs per room
│   ├── maps/                         # Tiled exports or custom map data
│   ├── ui/                           # UI art, fonts
│   ├── map_art/                      # Celtic manuscript map assets
│   ├── audio/                        # All audio assets
│   │   ├── instruments/              # Per-instrument note samples
│   │   │   ├── fipple_flute/         # C4.ogg, D4.ogg, E4.ogg, G4.ogg, A4.ogg
│   │   │   └── canntaireachd/        # hi.ogg, ro.ogg, ba.ogg, he.ogg
│   │   ├── sfx/                      # UI sounds, footsteps, environment
│   │   ├── ambient/                  # Per-room ambient loops
│   │   ├── strains/                  # Strain-specific soundscape layers
│   │   └── music/                    # Background score tracks
│   └── shaders/                      # Godot shader files (.gdshader)
│       ├── blight_desaturate.gdshader
│       ├── healing_bloom.gdshader
│       └── transition_dissolve.gdshader
│
├── tests/                            # GUT test framework
│   ├── unit/                         # Per-system unit tests
│   │   ├── test_constants.gd
│   │   ├── test_event_bus.gd
│   │   ├── test_palette.gd
│   │   ├── test_note_generator.gd
│   │   ├── test_asset_manager.gd
│   │   ├── test_save_manager.gd
│   │   └── test_input_manager.gd
│   └── integration/                  # Cross-system integration tests
│       └── test_boot_to_start_menu.gd
│
├── addons/                           # Third-party Godot addons
│   ├── gut/                          # Godot Unit Testing framework
│   └── inkgd/                        # Ink narrative runtime (pure GDScript)
│
├── tools/                            # Asset validator, room debugger, palette checker
└── docs/                             # Architecture, coding standards, asset pipeline
```

---

## 2. AI Sub-Agent Workflow

For complex implementation tasks, specialized AI agents can be spawned to work autonomously on specific features.

### Available Agent Types

**Explore** — Fast agent for searching code, finding patterns, answering codebase questions
- Thoroughness levels: `quick`, `medium`, `very thorough`
- Use for: Finding existing patterns, locating signal definitions, checking system implementations

**Plan** — Software architect agent for designing implementation plans
- Identifies critical files and dependencies
- Considers architectural trade-offs
- Returns detailed step-by-step implementation strategy

**general-purpose** — Handles multi-step coding tasks autonomously with full tool access
- Full read/write capabilities
- Can implement features end-to-end with tests
- Suitable for complex, multi-file implementations

### Recommended Workflow

1. **Explore agent** searches for existing patterns and related code
2. **Plan agent** designs the implementation approach with critical files and dependencies
3. **general-purpose agent** implements the feature with tests
4. **Human review** and approval of changes

### Example: Implementing MusicSystem

```
# Step 1: Explore existing systems
Task(Explore, thoroughness="medium"):
  "Find all EventBus signals related to music, check how other systems
   register/emit events, locate strain classification logic"

# Step 2: Design approach
Task(Plan):
  "Design MusicSystem implementation: phrase composition state, strain
   classification from note sequences, puzzle validation, event emission patterns"

# Step 3: Implement
Task(general-purpose):
  "Implement MusicSystem following the plan: phrase tracking, strain rules
   from data/phrases/strain_rules.tres, emit music_phrase_updated and
   music_play_requested events, write unit tests"
```

### Benefits

- **Parallel exploration** of multiple systems simultaneously
- **Thorough consideration** of architectural trade-offs before coding
- **Consistent patterns** across implementations (agents read existing code before writing)
- **Built-in quality checks** (agents verify against existing patterns)

### When to Use

- Systems with 3+ interconnected files
- Features requiring research into existing patterns
- Complex event-driven workflows spanning multiple layers
- Tasks needing architectural planning before coding

---

## 3. Implementation Status

### 3.1 Completed Systems ✓

**Constants (autoloads/constants.gd)**
- All enums defined: Strains (GEANTRAI, GOLTRAI, SUANTRAI, BLIGHT), BlightLevels (HEALTHY, FADING, BLIGHTED, SILENT), AudioBuses, InputActions
- Resolution constants (320x180 native)
- Music constants (note frequencies, scale definitions)

**EventBus (autoloads/event_bus.gd)**
- 45+ typed Godot signals across all domains:
  - Music events: `music_note_input`, `music_phrase_updated`, `music_play_requested`, `music_correct_solution`, `music_wrong_solution`
  - Audio events: `audio_note_played`, `audio_phrase_started`, `audio_phrase_finished`
  - Blight events: `blight_state_changed`, `blight_room_healed`
  - Dialogue events: `dialogue_started`, `dialogue_line_displayed`, `dialogue_choice_selected`, `dialogue_ended`
  - Inventory events: `inventory_item_added`, `inventory_item_removed`, `inventory_updated`
  - Creature events: `creature_encountered`, `creature_calmed`, `creature_fled`
  - All other system events

**Palette (src/core/palette.gd)**
- 64 semantic colors across 4 strain families + nature/water/earth/sky tones
- Named color access via `Palette.get_color(name)`
- Color families: Geantrai (warm gold/green), Goltrai (cool blue/gray), Suantrai (violet/indigo), Blight (ash/gray)

**NoteGenerator (autoloads/note_generator.gd)**
- Full procedural audio synthesis system
- Waveform generation: sine, triangle, square, sawtooth
- ADSR envelope implementation (attack, decay, sustain, release)
- 44.1kHz sample rate, mono output
- Pentatonic scale support (C4, D4, E4, G4, A4)
- Used as fallback when instrument samples missing

**8 Autoload Singletons**
- All registered in `project.godot` autoload section
- Constants, EventBus, AssetManager, SceneManager, SaveManager, InputManager, AudioManager, GameManager
- Basic structure and stub methods implemented

**Scene Flow**
- Boot → StartMenu → Gameplay → PauseMenu
- Fade transitions between scenes via SceneManager
- 320x180 viewport with integer scaling working

**GUT Testing**
- 7 unit tests: Constants, EventBus, Palette, NoteGenerator, AssetManager, SaveManager, InputManager
- 1 integration test: Boot to StartMenu flow
- Test runner configured: `godot --headless -s addons/gut/gut_cmdln.gd`

### 3.2 Stubbed Systems (Structure Exists, Logic Needed)

**Game Systems (src/systems/)** — All 10 systems have `.gd` files with class structure, no implementation
- MusicSystem, InstrumentSystem, SoundJournal, PuzzleSystem, BlightSystem
- EnvironmentResponse, SkillTree, DialogueSystem, InventorySystem, CreatureEncounter

**Audio Systems (src/audio/)** — All 7 audio playback systems stubbed
- InstrumentAudio, PhrasePlayer, StrainAudio, LayerManager, AmbientSystem, MusicScore
- (NoteGenerator is complete, not stubbed)

**Graphics Systems (src/graphics/)** — All 9 graphics systems stubbed
- RenderPipeline, SpriteRenderer, ParallaxManager, ParticleManager, ShaderManager
- TransitionEffects, MapRenderer, BlightVisualizer, CameraController

**UI Components (src/ui/)** — All screens and widgets stubbed
- Music Interface (5 components): InstrumentSelector, NoteWheel, PhraseBar, JournalPanel, PlayButton
- Screens: HUD, DialogueBox, ContextMenu, SatchelScreen, SkillTreeScreen, StoryScrollScreen, SoundJournalScreen, OptionsScreen
- Widgets (6 + base): BaseWidget, CustomButton, CustomSlider, CustomToggle, Tooltip, Panel, ScrollableList

**Entity Types (src/entities/)** — All 6 entity types stubbed
- Brigid, NPC, Creature, Hotspot, Item, SoundSource
- All have `.tscn` + `.gd` pairs with basic structure

**Data Resources** — Resource class definitions exist, no `.tres` instances created yet
- No instrument definitions in `data/instruments/` (fipple_flute.tres, canntaireachd.tres needed)
- No phrase rules in `data/phrases/strain_rules.tres`
- No room definitions in `data/rooms/act1/`
- No puzzle definitions in `data/puzzles/act1/`

### 3.3 Dependency Graph (Tier 1-4 Critical Path)

**Tier 1 (Foundational — No Dependencies)**
1. **MusicSystem** — Pure logic, only depends on Constants/EventBus (already done)
2. **InstrumentSystem** — Loads instrument data, tracks ownership/condition
3. **SoundJournal** — Collection storage, phrase discovery tracking
4. **InventorySystem** — Satchel contents management

**Tier 2 (Core — Depend on Tier 1)**
5. **PuzzleSystem** — Depends on MusicSystem for validation
6. **BlightSystem** — Depends on PuzzleSystem for healing triggers
7. **InstrumentAudio** — Depends on InstrumentSystem for instrument data, uses NoteGenerator
8. **PhrasePlayer** — Depends on InstrumentAudio for note playback

**Tier 3 (Integration — Depend on Tier 2)**
9. **EnvironmentResponse** — Coordinates responses, depends on PuzzleSystem/BlightSystem
10. **DialogueSystem** — Ink wrapper, depends on InventorySystem for condition checks
11. **UI/MusicInterface** — All 5 components depend on MusicSystem, InstrumentSystem, SoundJournal
12. **StrainAudio** — Depends on BlightSystem for state changes
13. **LayerManager** — Depends on StrainAudio for ambient layer mixing

**Tier 4 (Polish — Depend on Tier 3)**
14. **BlightVisualizer** — Graphics, depends on BlightSystem
15. **ParticleManager** — Graphics, depends on EnvironmentResponse
16. **CreatureEncounter** — Depends on DialogueSystem, MusicSystem
17. **SkillTree** — Depends on InventorySystem
18. **CameraController** — Graphics, minimal dependencies
19. **ParallaxManager** — Graphics, minimal dependencies
20. **All Entity Types** — Brigid, NPC, Creature, Hotspot, Item, SoundSource (depend on various systems)

### 3.4 Critical Path (Minimum for Playable Game)

To achieve a minimal playable prototype with one music puzzle:

1. **MusicSystem** (Tier 1) → enables phrase composition and strain classification
2. **InstrumentSystem** (Tier 1) → enables instrument selection and note availability
3. **PuzzleSystem** (Tier 2) → enables puzzle validation
4. **BlightSystem** (Tier 2) → enables visual feedback on success
5. **InstrumentAudio** (Tier 2) → enables note playback (uses existing NoteGenerator)
6. **PhrasePlayer** (Tier 2) → enables full phrase playback
7. **UI/MusicInterface** (Tier 3) → enables player interaction (all 5 components)
8. **EnvironmentResponse** (Tier 3) → coordinates audio/visual feedback

**Remaining for polish:**
- LayerManager, StrainAudio (ambient soundscape layers)
- BlightVisualizer (desaturation shader)
- ParticleManager (strain-colored particles)
- All entity types, views, and content data

---

## 4. Per-System Implementation Guides

### 4.1 MusicSystem (Tier 1)

**Purpose:** Core music gameplay logic — phrase composition, strain classification, puzzle validation

**Dependencies:**
- Constants (for Strains enum)
- EventBus (for emitting/listening to signals)

**Events Emitted:**
- `EventBus.music_phrase_updated.emit(phrase: Array[Dictionary], strain_hint: String)`
- `EventBus.music_correct_solution.emit(puzzle_id: String, strain: String)`
- `EventBus.music_wrong_solution.emit(result_type: String)`

**Events Listened:**
- `EventBus.music_note_input` — adds note to current phrase
- `EventBus.music_play_requested` — validates phrase against active puzzle

**Data:**
- `data/phrases/strain_rules.tres` — StrainRules resource defining note sequence patterns that classify into Geantrai/Goltrai/Suantrai

**Files:**
- `src/systems/music_system.gd`

**Implementation Tasks:**
1. Track current phrase as `Array[Dictionary]` where each note is `{instrument_id: String, note_id: String, timestamp: float}`
2. Implement `add_note(instrument_id, note_id)` — appends to current phrase, emits `music_phrase_updated`
3. Implement `classify_strain(phrase)` — reads `strain_rules.tres`, matches note patterns, returns Strain enum or NONE
4. Implement `validate_phrase(phrase, puzzle_id)` — checks against active puzzle solution, emits `music_correct_solution` or `music_wrong_solution`
5. Connect to EventBus signals: `music_note_input`, `music_play_requested`

**Tests:**
- Unit test: `test_music_system.gd`
  - Test note addition and phrase tracking
  - Test strain classification with known patterns (geantrai sequence → GEANTRAI)
  - Test puzzle validation (correct/wrong strain, wrong sequence)
  - Mock EventBus signals

**Verification:**
- Run `godot --headless -s addons/gut/gut_cmdln.gd -gtest=test_music_system`
- All 5+ assertions pass

---

### 4.2 InstrumentSystem (Tier 1)

**Purpose:** Manages instrument registry, ownership, condition tracking

**Dependencies:**
- AssetManager (for loading instrument data)
- EventBus (for inventory changes)

**Events Emitted:**
- `EventBus.instrument_acquired.emit(instrument_id: String)`
- `EventBus.instrument_condition_changed.emit(instrument_id: String, old_condition: int, new_condition: int)`

**Events Listened:**
- `EventBus.inventory_item_added` — checks if item is instrument, adds to registry

**Data:**
- `data/instruments/*.tres` — InstrumentData resources (fipple_flute.tres, canntaireachd.tres)

**Files:**
- `src/systems/instrument_system.gd`
- `src/data/instruments/instrument_data.gd` (resource class)

**Implementation Tasks:**
1. Define `InstrumentData` resource class with fields: id, display_name, type, notes, input_mode, strains, sustain, release, sample_prefix, fallback_wave, condition_max
2. Create `data/instruments/fipple_flute.tres` with pentatonic notes ["C4", "D4", "E4", "G4", "A4"]
3. Create `data/instruments/canntaireachd.tres` with syllables ["HI", "RO", "BA", "HE"]
4. Implement `load_instrument(path)` — loads InstrumentData via AssetManager
5. Implement `get_instrument(id)` — returns InstrumentData or null
6. Implement `get_owned_instruments()` — returns Array[InstrumentData]
7. Implement `get_notes(instrument_id)` — returns Array[String] of note IDs
8. Track instrument condition (100→0) with `damage_instrument(id, amount)` and `repair_instrument(id, amount)`

**Tests:**
- Unit test: `test_instrument_system.gd`
  - Test loading instrument data
  - Test ownership tracking
  - Test condition changes
  - Mock AssetManager and EventBus

**Verification:**
- Run GUT test, verify instrument data loads correctly
- Check `get_owned_instruments()` returns correct array

---

### 4.3 PuzzleSystem (Tier 2)

**Purpose:** Data-driven puzzle engine, validates music phrases against puzzle solutions

**Dependencies:**
- MusicSystem (for strain classification)
- EventBus (for puzzle events)

**Events Emitted:**
- `EventBus.puzzle_activated.emit(puzzle_id: String)`
- `EventBus.puzzle_solved.emit(puzzle_id: String, strain: String)`
- `EventBus.puzzle_failed.emit(puzzle_id: String, result_type: String)`

**Events Listened:**
- `EventBus.music_play_requested` — validates phrase against active puzzle

**Data:**
- `data/puzzles/act1/*.tres` — PuzzleData resources with solution patterns

**Files:**
- `src/systems/puzzle_system.gd`
- `src/data/puzzles/puzzle_data.gd` (resource class)

**Implementation Tasks:**
1. Define `PuzzleData` resource class with fields: id, solution_strain, solution_notes, required_instrument, hint_texts
2. Implement `activate_puzzle(puzzle_id)` — sets active puzzle
3. Implement `validate_solution(phrase)` — checks strain, instrument, note sequence
4. Return validation result: CORRECT, WRONG_STRAIN, WRONG_INSTRUMENT, WRONG_SEQUENCE, PARTIAL
5. Emit appropriate signals based on result

**Tests:**
- Unit test: `test_puzzle_system.gd`
  - Test puzzle activation
  - Test correct solution validation
  - Test wrong strain/instrument/sequence detection

**Verification:**
- Create test puzzle data, validate known solutions pass/fail correctly

---

### 4.4 BlightSystem (Tier 2)

**Purpose:** Tracks per-room blight state, handles healing on puzzle success

**Dependencies:**
- PuzzleSystem (listens for puzzle_solved)
- EventBus (for state changes)

**Events Emitted:**
- `EventBus.blight_state_changed.emit(room_id: String, old_level: int, new_level: int)`
- `EventBus.blight_room_healed.emit(room_id: String)`

**Events Listened:**
- `EventBus.puzzle_solved` — reduces blight level in current room

**Data:**
- `data/rooms/act1/*.tres` — RoomData resources with initial blight levels

**Files:**
- `src/systems/blight_system.gd`
- `src/data/rooms/room_data.gd` (resource class)

**Implementation Tasks:**
1. Define `RoomData` resource class with fields: id, display_name, initial_blight_level, max_blight_level
2. Track blight state per room: `Dictionary[String, int]` (room_id → blight_level)
3. Implement `get_blight_level(room_id)` — returns current level (0-3: HEALTHY, FADING, BLIGHTED, SILENT)
4. Implement `heal_blight(room_id, amount)` — reduces blight, emits `blight_state_changed`
5. Connect to `EventBus.puzzle_solved` — triggers healing

**Tests:**
- Unit test: `test_blight_system.gd`
  - Test initial blight levels from room data
  - Test healing reduces blight level
  - Test state changed signal emitted

**Verification:**
- Load test room, verify blight level, heal, check signal emission

---

### 4.5 InstrumentAudio (Tier 2)

**Purpose:** Loads instrument samples, plays single notes on demand

**Dependencies:**
- InstrumentSystem (for instrument data)
- NoteGenerator (for procedural fallback)
- AudioManager (for volume control)

**Events Emitted:**
- `EventBus.audio_note_played.emit(instrument_id: String, note_id: String)`

**Events Listened:**
- `EventBus.music_note_input` — plays note immediately (tactile feedback)

**Data:**
- `assets/audio/instruments/{instrument_id}/{note}.ogg` — note samples
- Instrument sustain/release values from InstrumentData

**Files:**
- `src/audio/instrument_audio.gd`

**Implementation Tasks:**
1. Load note samples from `instrument.sample_prefix + note_id + ".ogg"`
2. If sample missing, use `NoteGenerator.generate_note(note_id, instrument.fallback_wave, duration)`
3. Implement `play_note(instrument_id, note_id)` — creates AudioStreamPlayer, plays sample, applies ADSR envelope
4. Use `instrument.sustain` and `instrument.release` for envelope timing
5. Route to AudioManager's Instruments bus
6. Connect to `EventBus.music_note_input`

**Tests:**
- Unit test: `test_instrument_audio.gd`
  - Test note playback (mock AudioStreamPlayer)
  - Test fallback to NoteGenerator when sample missing
  - Mock EventBus signals

**Verification:**
- Play note via EventBus, verify AudioStreamPlayer created and plays

---

### 4.6 PhrasePlayer (Tier 2)

**Purpose:** Sequences notes into timed phrases, handles full phrase playback

**Dependencies:**
- InstrumentAudio (for individual note playback)
- EventBus (for phrase events)

**Events Emitted:**
- `EventBus.audio_phrase_started.emit(phrase: Array[Dictionary])`
- `EventBus.audio_phrase_finished.emit(phrase: Array[Dictionary])`

**Events Listened:**
- `EventBus.music_play_requested` — plays full phrase with timing

**Files:**
- `src/audio/phrase_player.gd`

**Implementation Tasks:**
1. Accept phrase as `Array[Dictionary]` with `{instrument_id, note_id, timestamp}`
2. Implement `play_phrase(phrase)` — schedules notes with timing offsets
3. Track playback state: IDLE, PLAYING, FINISHED
4. Handle note overlap (sustain from previous note while next plays)
5. Emit `audio_phrase_started` on start, `audio_phrase_finished` on completion

**Tests:**
- Unit test: `test_phrase_player.gd`
  - Test phrase sequencing with 3 notes
  - Test playback state transitions
  - Mock InstrumentAudio and EventBus

**Verification:**
- Play test phrase, verify all notes play in sequence with correct timing

---

### 4.7 UI/MusicInterface (Tier 3)

**Purpose:** Visual interface for music input and phrase composition

**Dependencies:**
- MusicSystem (for phrase state)
- InstrumentSystem (for available instruments/notes)
- SoundJournal (for collected phrases)

**Components:**
1. **InstrumentSelector** (`src/ui/music_interface/instrument_selector.tscn`)
   - Displays row of instrument icons
   - Emits signal on selection
   - Reads from InstrumentSystem.get_owned_instruments()

2. **NoteWheel** (`src/ui/music_interface/note_wheel.tscn`)
   - 5-tone circular picker for wind instruments
   - Emits `EventBus.music_note_input` on click
   - Reads available notes from InstrumentSystem.get_notes(instrument_id)

3. **PhraseBar** (`src/ui/music_interface/phrase_bar.tscn`)
   - Displays current phrase as Ogham-style symbols
   - Listens to `EventBus.music_phrase_updated`
   - Color-codes notes by strain hint

4. **JournalPanel** (`src/ui/music_interface/journal_panel.tscn`)
   - Lists collected phrases from SoundJournal
   - Allows dragging phrases into composition
   - Reads from SoundJournal.get_discovered_phrases()

5. **PlayButton** (`src/ui/music_interface/play_button.tscn`)
   - Flame icon button
   - Emits `EventBus.music_play_requested` on press
   - Disabled if phrase empty

**Implementation Tasks:**
1. Create all 5 `.tscn` + `.gd` pairs
2. Layout as semi-transparent overlay on Side View
3. Wire all EventBus connections
4. Implement note wheel drawing (5 circular buttons in pentagonal pattern)
5. Implement phrase bar symbol rendering
6. Implement journal panel scrollable list

**Tests:**
- Integration test: `test_music_interface.gd`
  - Test instrument selection updates note wheel
  - Test note click emits music_note_input
  - Test phrase bar updates on music_phrase_updated
  - Mock all systems

**Verification:**
- Open music interface in gameplay, click notes, verify phrase bar updates

---

### 4.8 EnvironmentResponse (Tier 3)

**Purpose:** Coordinates audio/visual feedback to music puzzle results

**Dependencies:**
- PuzzleSystem (listens for puzzle results)
- BlightSystem (checks room state)
- EventBus (emits coordinated events)

**Events Emitted:**
- `EventBus.env_healing_bloom.emit(room_id: String, strain: String)`
- `EventBus.env_wrong_feedback.emit(result_type: String)`

**Events Listened:**
- `EventBus.music_correct_solution` — triggers healing bloom
- `EventBus.music_wrong_solution` — triggers failure feedback

**Files:**
- `src/systems/environment_response.gd`

**Implementation Tasks:**
1. Connect to puzzle result signals
2. On correct solution: emit `env_healing_bloom` (triggers audio healing sound, blight visualizer bloom effect, particle emission)
3. On wrong solution: emit `env_wrong_feedback` with result_type (triggers audio failure sound, UI hint text)
4. No rendering or audio playback here — pure coordination

**Tests:**
- Unit test: `test_environment_response.gd`
  - Test correct solution triggers env_healing_bloom
  - Test wrong solution triggers env_wrong_feedback
  - Mock EventBus

**Verification:**
- Trigger puzzle success, verify healing bloom event emitted

---

## 5. Event Contracts (Cross-System Communication)

All events are typed Godot signals defined in `autoloads/event_bus.gd`. Systems connect via `EventBus.signal_name.connect(callback)`.

### Music Events

| Signal | Parameters | Emitter | Listeners |
|--------|-----------|---------|-----------|
| `music_note_input` | `instrument_id: String, note_id: String` | UI (NoteWheel, SyllableGrid) | InstrumentAudio (play note), MusicSystem (track phrase) |
| `music_phrase_updated` | `phrase: Array[Dictionary], strain_hint: String` | MusicSystem | UI (PhraseBar updates display) |
| `music_play_requested` | `phrase: Array[Dictionary], instrument_id: String` | UI (PlayButton) | PuzzleSystem (validate), PhrasePlayer (play sequence) |
| `music_correct_solution` | `puzzle_id: String, strain: String` | PuzzleSystem | EnvironmentResponse (coordinate), BlightSystem (heal) |
| `music_wrong_solution` | `result_type: String` | PuzzleSystem | EnvironmentResponse (coordinate) |

### Audio Events

| Signal | Parameters | Emitter | Listeners |
|--------|-----------|---------|-----------|
| `audio_note_played` | `instrument_id: String, note_id: String` | InstrumentAudio | (Debug logging) |
| `audio_phrase_started` | `phrase: Array[Dictionary]` | PhrasePlayer | (Animation sync) |
| `audio_phrase_finished` | `phrase: Array[Dictionary]` | PhrasePlayer | (UI feedback) |

### Environment Events

| Signal | Parameters | Emitter | Listeners |
|--------|-----------|---------|-----------|
| `env_healing_bloom` | `room_id: String, strain: String` | EnvironmentResponse | Audio (healing sound), Graphics (bloom + particles) |
| `env_wrong_feedback` | `result_type: String` | EnvironmentResponse | Audio (failure sound), UI (hint text) |

### Blight Events

| Signal | Parameters | Emitter | Listeners |
|--------|-----------|---------|-----------|
| `blight_state_changed` | `room_id: String, old_level: int, new_level: int` | BlightSystem | LayerManager (crossfade), BlightVisualizer (shader) |
| `blight_room_healed` | `room_id: String` | BlightSystem | Audio (soundscape change), Graphics (color restoration) |

### Dialogue Events

| Signal | Parameters | Emitter | Listeners |
|--------|-----------|---------|-----------|
| `dialogue_started` | `dialogue_id: String` | DialogueSystem | UI (show dialogue box) |
| `dialogue_line_displayed` | `speaker: String, text: String` | DialogueSystem | UI (update text) |
| `dialogue_choice_selected` | `choice_index: int` | UI (DialogueBox) | DialogueSystem (advance) |
| `dialogue_ended` | `dialogue_id: String` | DialogueSystem | UI (hide dialogue box) |

### Inventory Events

| Signal | Parameters | Emitter | Listeners |
|--------|-----------|---------|-----------|
| `inventory_item_added` | `item_id: String, quantity: int` | InventorySystem | InstrumentSystem (check if instrument), UI (update satchel) |
| `inventory_item_removed` | `item_id: String, quantity: int` | InventorySystem | UI (update satchel) |
| `inventory_updated` | | InventorySystem | UI (refresh display) |

### Creature Events

| Signal | Parameters | Emitter | Listeners |
|--------|-----------|---------|-----------|
| `creature_encountered` | `creature_id: String` | CreatureEncounter | UI (show encounter UI), Audio (creature sound) |
| `creature_calmed` | `creature_id: String, phrase: Array[Dictionary]` | CreatureEncounter | Audio (calming music), Graphics (particle effect) |
| `creature_fled` | `creature_id: String` | CreatureEncounter | Graphics (fade out) |

---

## 6. Verification & Testing

### Running the Game

```bash
# Run game normally
godot --path /Users/lattawb/workspace/WayOfTheDruid

# Run in headless mode (no window)
godot --headless --path /Users/lattawb/workspace/WayOfTheDruid
```

### Running Tests

```bash
# Run all GUT tests
godot --headless -s addons/gut/gut_cmdln.gd

# Run specific test file
godot --headless -s addons/gut/gut_cmdln.gd -gtest=test_music_system

# Run tests with verbose output
godot --headless -s addons/gut/gut_cmdln.gd -glog=2
```

### Verification Checklist (Current State)

**Foundation (✓ Complete):**
- [ ] Boot → StartMenu transition works with fade
- [ ] 320x180 viewport scales correctly at 2x/4x/6x
- [ ] All 8 autoloads registered and accessible
- [ ] EventBus signals defined and typed
- [ ] Constants enums accessible (Constants.Strains.GEANTRAI)
- [ ] Palette colors accessible (Palette.get_color("GEANTRAI_GOLD_BRIGHT"))
- [ ] NoteGenerator generates pentatonic tones (C4-A4)
- [ ] All 8 unit tests pass

**Tier 1 Systems (Next Priority):**
- [ ] MusicSystem tracks phrase composition
- [ ] MusicSystem classifies strain from note sequence
- [ ] InstrumentSystem loads fipple_flute.tres and canntaireachd.tres
- [ ] InstrumentSystem returns owned instruments
- [ ] SoundJournal stores discovered phrases
- [ ] InventorySystem tracks satchel contents

**Tier 2 Systems:**
- [ ] PuzzleSystem validates correct/wrong solutions
- [ ] BlightSystem tracks per-room blight levels
- [ ] InstrumentAudio plays notes on music_note_input
- [ ] PhrasePlayer sequences notes with timing

**Tier 3 Systems:**
- [ ] EnvironmentResponse coordinates audio/visual feedback
- [ ] UI/MusicInterface opens on Side View
- [ ] Note wheel displays 5 notes for fipple flute
- [ ] Phrase bar updates on music_phrase_updated
- [ ] Play button emits music_play_requested

**Integration Test (Minimum Playable):**
- [ ] Player opens music interface
- [ ] Player selects fipple flute
- [ ] Player clicks 5 notes (C4-D4-E4-G4-A4)
- [ ] Phrase bar displays 5 Ogham symbols
- [ ] Player clicks Play button
- [ ] MusicSystem classifies strain (e.g., Geantrai)
- [ ] PuzzleSystem validates against test puzzle
- [ ] On correct: BlightSystem heals room, EventBus emits blight_state_changed
- [ ] Audio plays healing bloom sound
- [ ] Graphics show bloom particle effect

---

## 7. Future Content & Polish

### Act I Content (7 Rooms, 2 Puzzles)

**Rooms:**
1. Brigid's Home (HEALTHY) — tutorial space
2. Garden Path (FADING) — first blight encounter
3. Sacred Oak (BLIGHTED) — first puzzle location
4. Stream Crossing (FADING)
5. Standing Stones (BLIGHTED) — second puzzle location
6. Forest Glade (FADING)
7. Departure Point (HEALTHY) — Act I conclusion

**Puzzles:**
1. Sacred Oak Healing — Geantrai strain, fipple flute, 5-note sequence
2. Standing Stones Awakening — Suantrai strain, canntaireachd (voice), 4-syllable chant

**Dialogue:**
- Ink narrative files for all NPC interactions
- Brigid inner monologue (tutorial hints)
- Creature encounters (calm/flee outcomes)

### Art & Audio Production

**Sprite Production:**
- AI art pipeline: PixelLab → palette quantization → validation
- Brigid sprite sheet (walk, stand, play instruments)
- 2 NPC sprites (Elder, Wanderer)
- 2 Creature sprites (Forest Spirit, Shadow Beast)
- Hotspot sprites (Sacred Oak, Standing Stones)

**Audio Production:**
- Record/source instrument samples:
  - Fipple flute (C4, D4, E4, G4, A4) — 5 clean samples
  - Canntaireachd (HI, RO, BA, HE) — 4 voice samples
- Ambient loops:
  - Forest day (birds, wind)
  - Stream (water flow)
  - Sacred site (low hum, harmonics)
- Strain soundscape layers:
  - Geantrai (warm drone, bird calls)
  - Goltrai (cool wind, sparse chimes)
  - Suantrai (soft pad, distant vocals)
  - Blight (silence, occasional ash sound)

### Integration & Polish

**Camera & Views:**
- Camera2D smooth follow in Side View
- Map View waypoint navigation
- POV View hotspot examination
- Transitions: dissolve (side→map), zoom (side→POV)

**Shaders:**
- Blight desaturation (per-layer intensity)
- Healing bloom (radial gradient overlay)
- Transition dissolve (noise-based fade)

**Particles:**
- Geantrai (gold-green rising sparks)
- Goltrai (cool blue slow drift)
- Suantrai (violet swirling motes)
- Blight (gray ash falling)

**UI/UX Polish:**
- Cursor changes on hotspot hover
- Tooltip system (instrument names, item descriptions)
- Accessibility: text size option, colorblind mode, keyboard navigation
- Audio mixing: volume sliders per bus

**Performance:**
- Profile frame time (target: 60 FPS on 2015+ hardware)
- Optimize particle counts
- Texture atlas for UI elements

---

## Summary

This plan tracks the **Godot 4.6 + GDScript implementation** of "Sli an Drui". The foundation (Constants, EventBus, Palette, NoteGenerator, Autoloads, Scene Flow, Tests) is **complete**. All game systems, audio, graphics, UI, and entities are **stubbed** (structure exists, logic needed).

**Critical path to minimal playable:**
1. Implement Tier 1 systems (MusicSystem, InstrumentSystem, SoundJournal, InventorySystem)
2. Implement Tier 2 systems (PuzzleSystem, BlightSystem, InstrumentAudio, PhrasePlayer)
3. Implement Tier 3 systems (EnvironmentResponse, UI/MusicInterface)
4. Create test data (1 instrument, 1 puzzle, 1 room)
5. Integration test: play music → validate puzzle → heal blight

**AI sub-agents** can accelerate implementation by exploring patterns, planning approaches, and implementing systems autonomously with human review.

**Event-driven architecture** via EventBus ensures clean separation: gameplay logic, audio playback, and UI presentation remain decoupled and testable.

**Next steps:** Implement MusicSystem (Tier 1) with strain classification logic and unit tests.
