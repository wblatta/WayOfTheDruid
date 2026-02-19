# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Sli an Drui** — a 2D Godot 4.x adventure game with music-puzzle mechanics, Irish/Celtic themed. Written in GDScript.

## Running the Game

```bash
godot --path .          # Run the game
godot --editor          # Open in editor
godot --headless -s addons/gut/gut_cmdln.gd  # Run tests
```

## Architecture

### Resolution & Rendering
- **320x180 native** resolution, integer-scaled via project.godot viewport settings (4x=1280x720)
- Stretch mode: `viewport`, aspect: `keep`, scale: `integer`, filter: `nearest`
- Sprites: 32x32 tiles, 32x48 or 32x64 characters
- Render order via scene tree + CanvasLayer nodes (Background layer=-2, GameWorld layer=0, Particles layer=1, UILayer layer=10)

### Engine & Addons
- **Godot 4.3+** with GL Compatibility renderer
- **GUT**: Godot Unit Testing framework (`addons/gut/`)
- **inkgd**: Ink narrative runtime, pure GDScript (`addons/inkgd/`)

### Core Patterns
- **OOP via GDScript** `class_name` + `extends` for all game objects
- **Event-driven communication** via global `EventBus` autoload with typed Godot signals — systems communicate through signals, never direct coupling
- **Data-driven content**: rooms, puzzles, dialogues, instruments defined as Godot Resource (`.tres`) files under `data/`, not hardcoded
- **Named-key asset loading**: all assets go through `AssetManager` autoload — no raw `load()` elsewhere
- **8 Autoload singletons**: Constants, EventBus, AssetManager, SceneManager, SaveManager, InputManager, AudioManager, GameManager

### Naming Conventions
- `snake_case.gd` and `snake_case.tscn` for files
- `PascalCase` for classes (via `class_name`)
- `snake_case` for methods and variables
- `snake_case` for signals with domain prefix (`music_note_input`, not `music:note_input`)
- `UPPER_SNAKE_CASE` for constants and enums

### Three-Layer Music Pipeline (Core Mechanic)

The music system is the game's central mechanic, split across three layers:

| Layer | Location | Responsibility |
|-------|----------|----------------|
| **Gameplay** | `src/systems/` | Phrase composition, strain classification, puzzle validation |
| **Audio** | `src/audio/` | Note playback, procedural tone generation, phrase sequencing |
| **UI** | `src/ui/music_interface/` | Visual note input, phrase display, instrument selection |

Communication is strictly event-driven via EventBus signals:
- `music_note_input` — UI → Audio (play note) + Gameplay (track phrase)
- `music_phrase_updated` — Gameplay → UI (update display)
- `music_play_requested` — UI → Gameplay (validate) + Audio (play sequence)
- `music_correct_solution` / `music_wrong_solution` — Gameplay → Environment Response → Audio + Graphics
- `blight_state_changed` — Blight System → Audio (crossfade layers) + Graphics (shader)

### Key Directories
- `autoloads/` — 8 global singletons (Constants, EventBus, AssetManager, SceneManager, SaveManager, InputManager, AudioManager, GameManager)
- `src/core/` — Palette, shared utilities
- `src/states/` — Scene flow: boot → start_menu → gameplay → pause_menu (each has .tscn + .gd)
- `src/views/` — Three game views + ViewManager: Map (top-down), Side (2D exploration), POV (close-up)
- `src/systems/` — 10 pure game logic systems (no rendering or audio): music, puzzle, blight, inventory, dialogue, etc.
- `src/entities/` — 6 entity types (each has .tscn + .gd): Brigid, NPC, Creature, Hotspot, SoundSource, Item
- `src/ui/` — UI components: widgets (BaseWidget + 6 types), HUD, DialogueBox, ContextMenu, MusicInterface (5 sub-components), 5 screens
- `src/audio/` — 7 audio subsystems: LayerManager, StrainAudio, InstrumentAudio, NoteGenerator (fully implemented), PhrasePlayer, AmbientSystem, MusicScore
- `src/graphics/` — 7 graphics subsystems: ParallaxManager, CameraController, TransitionEffects, ShaderManager, MapRenderer, BlightVisualizer, ParticleManager
- `data/` — Resource definitions (.gd resource classes + .tres instances): instruments, phrases/strain rules, rooms, puzzles, dialogues
- `assets/` — Sprites, backgrounds, maps, audio files, shaders (.gdshader)
- `tests/` — GUT unit + integration tests

### Audio Bus Layout
```
Master → Ambient, Instruments, SFX, Score, UI
```
Defined in `default_bus_layout.tres`. Bus names accessible via `Constants.BUS_*`.

### Color Palette / Strains
Four tonal families map to gameplay states:
- **Geantrai** (Joy): warm gold, green — healthy/restored
- **Goltrai** (Sorrow): silver-blue, slate — grief/loss
- **Suantrai** (Sleep): violet, indigo — rest/threshold
- **Blight** (Silence): monochromatic gray — corruption

Colors referenced by semantic name via `src/core/palette.gd` (`Palette.get_strain_color(strain, variant)`).

### Asset Manifest
See [ASSETS.md](ASSETS.md) for a complete list of all art and sound assets, their status, and specifications.

### Audio Standards
- Format: OGG Vorbis, 44.1kHz
- Stereo for ambient loops, mono for instruments/SFX
- Instrument samples: `assets/audio/instruments/{instrument_id}/{note}.ogg`
- `NoteGenerator` (`src/audio/note_generator.gd`) provides procedural fallback when samples are missing
