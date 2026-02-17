# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Sli an Drui** — a 2D Love2D adventure game with music-puzzle mechanics, Irish/Celtic themed. Written in Lua.

## Running the Game

```bash
love .              # Run the game
love . --test       # Run the test suite
```

## Architecture

### Resolution & Rendering
- **320x180 native** resolution, integer-scaled via `push` library (2x=640x360, 4x=1280x720, 6x=1920x1080)
- Sprites: 32x32 tiles, 32x48 or 32x64 characters
- Render pipeline draws in order: background → parallax → map → entities → foreground → particles → UI

### Library Stack
- **HUMP**: Gamestate management, Timer/Tweens, Camera, Signal (event bus)
- **anim8**: Sprite animation
- **STI**: Tiled map loading
- **bump**: AABB collision
- **flux**: Tweening
- **middleclass**: OOP class system
- **narrator**: Ink narrative scripting
- **push**: Resolution scaling
- **json.lua**: Save serialization

Libraries are vendored in `lib/`.

### Core Patterns
- **OOP via middleclass** for all game objects
- **Event-driven communication** via HUMP Signal — systems communicate through events, never direct coupling
- **Data-driven content**: rooms, puzzles, dialogues, instruments defined in Lua tables under `src/data/`, not hardcoded
- **Named-key asset loading**: all assets go through `AssetManager` — no raw `love.graphics.newImage()` elsewhere

### Naming Conventions
- `snake_case.lua` for files
- `PascalCase` for classes
- `camelCase` for methods

### Three-Layer Music Pipeline (Core Mechanic)

The music system is the game's central mechanic, split across three layers:

| Layer | Location | Responsibility |
|-------|----------|----------------|
| **Gameplay** | `src/systems/` | Phrase composition, strain classification, puzzle validation |
| **Audio** | `src/audio/` | Note playback, procedural tone generation, phrase sequencing |
| **UI** | `src/ui/music_interface/` | Visual note input, phrase display, instrument selection |

Communication is strictly event-driven. Key events:
- `music:note_input` — UI → Audio (play note) + Gameplay (track phrase)
- `music:phrase_updated` — Gameplay → UI (update display)
- `music:play_requested` — UI → Gameplay (validate) + Audio (play sequence)
- `music:correct_solution` / `music:wrong_solution` — Gameplay → Environment Response → Audio + Graphics
- `blight:state_changed` — Blight System → Audio (crossfade layers) + Graphics (shader)

### Key Directories
- `src/core/` — Engine core: game loop, asset manager, event bus, save system, constants, palette
- `src/states/` — HUMP Gamestates: boot → start_menu → gameplay → pause
- `src/views/` — Three game views: Map (top-down), Side (2D exploration), POV (close-up)
- `src/systems/` — Pure game logic (no rendering or audio): music, puzzle, blight, inventory, dialogue
- `src/entities/` — Game objects: Brigid, NPCs, creatures, hotspots, items
- `src/ui/` — UI components and widget framework
- `src/audio/` — Audio engine: layer manager, instrument audio, phrase player, ambient
- `src/graphics/` — Render pipeline, shaders, parallax, particles, blight visualizer
- `src/data/` — Data-driven content definitions (rooms, puzzles, instruments, phrases)
- `assets/` — Sprites, backgrounds, maps, audio files, shaders

### Color Palette / Strains
Four tonal families map to gameplay states:
- **Geantrai** (Joy): warm gold, green — healthy/restored
- **Goltrai** (Sorrow): silver-blue, slate — grief/loss
- **Suantrai** (Sleep): violet, indigo — rest/threshold
- **Blight** (Silence): monochromatic gray — corruption

Colors referenced by semantic name via `src/core/palette.lua`.

### Audio Standards
- Format: OGG Vorbis, 44.1kHz
- Stereo for ambient loops, mono for instruments/SFX
- Instrument samples: `assets/audio/instruments/{instrument_id}/{note}.ogg`
- `note_generator.lua` provides procedural fallback when samples are missing
