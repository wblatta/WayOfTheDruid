# Sli an Drui — Way of the Druid

A 2D adventure game with music-puzzle mechanics, set in a mythical Irish/Celtic world. Built with Godot 4.x and GDScript.

## Prerequisites

- [Godot 4.3+](https://godotengine.org/download/) (standard or .NET edition)

## Running

1. Open the project in Godot Editor: `godot --editor`
2. Press F5 to run, or use the command line:
   ```bash
   godot --path .
   ```

## Running Tests

Tests use the GUT (Godot Unit Testing) framework:

```bash
godot --headless -s addons/gut/gut_cmdln.gd
```

Or run via the GUT panel in the Godot editor.

## Controls

| Key | Action |
|-----|--------|
| WASD / Arrows | Move |
| E / Enter | Interact |
| Escape | Pause |
| F11 | Toggle fullscreen |
| Space | Jump |
| T | Play test note (debug) |
| I | Inventory |
| J | Journal |

## Architecture

- **320x180 native resolution**, integer-scaled (4x → 1280x720)
- **Autoload singletons**: Constants, EventBus, AssetManager, SceneManager, SaveManager, InputManager, AudioManager, GameManager
- **Event-driven**: Systems communicate via typed signals on the global EventBus
- **Data-driven**: Content defined as Godot Resource (.tres) files
- **Three Views**: Map (top-down), Side (2D platformer), POV (close-up interaction)
- **Music Pipeline**: UI → Gameplay (phrase/strain) → Audio (playback) — all via EventBus signals

## Project Structure

```
autoloads/          # 8 global singletons
src/core/           # Palette, shared utilities
src/states/         # Scene flow: Boot → Menu → Gameplay → Pause
src/systems/        # 10 pure game logic systems
src/entities/       # 6 entity types (Brigid, NPC, Creature, etc.)
src/views/          # 3 game views + ViewManager
src/ui/             # Widgets, HUD, music interface, screens
src/audio/          # Audio subsystems (NoteGenerator fully implemented)
src/graphics/       # Graphics subsystems (camera, shaders, particles)
data/               # Resource definitions (instruments, phrases, rooms)
assets/             # Sprites, audio, maps, shaders
tests/              # GUT unit + integration tests
```

## Assets

See [ASSETS.md](ASSETS.md) for a full manifest of all art and sound assets needed, their current status (placeholder, procedural, or missing), and target specifications.

## Current Status: Phase 1 (Foundation)

**Fully implemented:** All autoloads, palette, scene flow, NoteGenerator (procedural tones), audio bus layout, test infrastructure.

**Stubbed:** Game systems, audio/graphics subsystems, entities, UI, views, data resources.
