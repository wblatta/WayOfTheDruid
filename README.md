# Sli an Drui

A 2D adventure game built with [Love2D](https://love2d.org/) featuring music-puzzle mechanics rooted in Irish/Celtic mythology.

## Overview

You play as Brigid, navigating a world afflicted by the Blight — a creeping silence that drains color and sound from the land. Using musical instruments and the Three Strains of ancient Irish music, you compose phrases to heal corrupted areas, solve puzzles, and restore life to the world.

### The Three Strains

| Strain | Meaning | Effect |
|--------|---------|--------|
| **Geantrai** | Joy | Restores vitality — warm gold and green tones return |
| **Goltrai** | Sorrow | Processes grief — cool silver-blue hues emerge |
| **Suantrai** | Sleep | Brings rest — soft violet and indigo wash over the scene |

### Three Views

- **Map View** — Top-down Celtic manuscript map for world navigation
- **Side View** — Primary 2D exploration, dialogue, and interaction
- **POV View** — Close-up examination of objects and crafting

## Getting Started

### Prerequisites

- [Love2D](https://love2d.org/) 11.x+

### Running

```bash
love .
```

### Running Tests

```bash
love . --test
```

## Architecture

### Resolution

320x180 native resolution, integer-scaled via the `push` library:
- 2x = 640x360
- 4x = 1280x720
- 6x = 1920x1080
- 12x = 3840x2160

Sprite base: 32x32 tiles, 32x48 or 32x64 characters.

### Library Stack

| Library | Purpose |
|---------|---------|
| [HUMP](https://github.com/vrld/hump) | Gamestate management, Timer/Tweens, Camera, Signal (event bus) |
| [anim8](https://github.com/kikito/anim8) | Sprite sheet animation |
| [STI](https://github.com/karai17/Simple-Tiled-Implementation) | Tiled map loading |
| [bump](https://github.com/kikito/bump.lua) | AABB collision detection |
| [flux](https://github.com/rxi/flux) | Smooth tweening |
| [middleclass](https://github.com/kikito/middleclass) | OOP class system |
| [narrator](https://github.com/astrochili/narrator) | Ink narrative scripting |
| [push](https://github.com/Ulydev/push) | Resolution-independent rendering |
| [json.lua](https://github.com/rxi/json.lua) | Save file serialization |

All libraries are vendored in `lib/`.

### Project Structure

```
sli-an-drui/
├── main.lua                 -- Love2D entry point
├── conf.lua                 -- Love2D configuration
├── lib/                     -- Third-party libraries (vendored)
├── src/
│   ├── core/                -- Engine core (game loop, assets, events, saves, palette)
│   ├── states/              -- HUMP Gamestates (boot, menu, gameplay, pause)
│   ├── views/               -- Map View, Side View, POV View
│   ├── systems/             -- Game logic (music, puzzles, blight, inventory, dialogue)
│   ├── entities/            -- Game objects (Brigid, NPCs, creatures, items)
│   ├── ui/                  -- UI components and widget framework
│   │   ├── music_interface/ -- Note wheel, phrase bar, instrument selector
│   │   └── widgets/         -- Reusable UI widgets (button, slider, panel, etc.)
│   ├── audio/               -- Audio engine (layered soundscapes, instrument playback)
│   ├── graphics/            -- Render pipeline, shaders, parallax, particles
│   └── data/                -- Data-driven content definitions
│       ├── rooms/           -- Room definitions (exits, hotspots, blight state)
│       ├── puzzles/         -- Puzzle definitions (solutions, strains, hints)
│       ├── dialogues/       -- Ink narrative files
│       ├── instruments/     -- Instrument definitions (notes, audio paths, sprites)
│       └── phrases/         -- Phrase definitions and strain classification rules
├── assets/
│   ├── sprites/             -- Character and object spritesheets
│   ├── backgrounds/         -- Parallax layer PNGs
│   ├── maps/                -- Tiled .lua map exports
│   ├── ui/                  -- UI art and fonts
│   ├── audio/               -- Instruments, SFX, ambient loops, music
│   └── shaders/             -- GLSL shader files
├── tests/                   -- Unit, integration, and playthrough tests
├── tools/                   -- Asset validators and debug utilities
└── docs/                    -- Architecture and standards documentation
```

### Music Pipeline

The music system is the core mechanic, split across three layers communicating via events:

```
Player input (UI) ──► note_input event
   ├─► Audio: plays note immediately (tactile feedback)
   └─► Gameplay: tracks phrase composition
          └─► phrase_updated event ──► UI: updates display

Player plays phrase (UI) ──► play_requested event
   └─► Gameplay: validates against puzzle
          ├─ Correct ──► healing bloom (audio + visual restoration)
          └─ Wrong ──► failure feedback + hints
```

- **Gameplay layer** (`src/systems/`) — phrase composition, strain classification, puzzle validation
- **Audio layer** (`src/audio/`) — note playback, procedural tone generation, phrase sequencing
- **UI layer** (`src/ui/music_interface/`) — visual input, phrase display, journal browsing

### Design Principles

- **Event-driven** — systems communicate through HUMP Signal events, not direct coupling
- **Data-driven** — rooms, puzzles, instruments, and dialogues are defined as Lua data tables
- **Named-key assets** — all assets loaded through `AssetManager`; swap art by changing files, not code
- **OOP via middleclass** — all game objects use middleclass for inheritance

### Color Palette

A 64-color master palette organized into four tonal families matching the Three Strains plus the Blight. All colors referenced by semantic name via `src/core/palette.lua`.

### Audio Standards

- Format: OGG Vorbis, 44.1kHz
- Stereo for ambient loops, mono for instruments and SFX
- Instrument samples stored at `assets/audio/instruments/{instrument_id}/{note}.ogg`
- Procedural fallback tone generation when samples are unavailable

## Development Phases

1. **Phase 1** — Foundation: project setup, core engine, event bus, asset manager, UI framework, audio manager, test infrastructure
2. **Phase 2** — Core Systems: music, puzzle, blight, instrument, inventory, encounters, dialogue; full music pipeline wired end-to-end
3. **Phase 3** — Act I Content: 7 rooms, 2 puzzles, Ink dialogue, instrument data, soundscapes
4. **Phase 4** — Integration & Polish: full flow wiring, accessibility, audio mixing, shader tuning, performance
5. **Phase 5** — Art & Audio Production: sprite art, instrument samples, ambient loops
