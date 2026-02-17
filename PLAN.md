# Sli an Drui — Phase 1 Implementation Plan

## Context

Greenfield Love2D project — the repo currently contains only `Sli_an_Drui_GDD.docx`. This plan covers implementing the **complete Phase 1 foundation** and establishes the architecture for the music/instrument pipeline that spans gameplay, audio, and UI.

The full GDD plan lives at the same path; this file focuses on **what to build now**.

---

## 0. Architectural Decisions

### Resolution
**320x180 native**, integer-scaled via the `push` library:
- 2x = 640x360, 4x = 1280x720, 6x = 1920x1080, 12x = 3840x2160

Sprites: 32x32 base tiles, 32x48 or 32x64 characters (~10 tiles across, ~5.6 tiles tall per screen).

### Color Palette
A **64-color master palette** in four tonal families:

| Family | Role | Hues |
|--------|------|------|
| **Geantrai** (Joy) | Healthy, restored | Warm gold, forest green, amber, earth ochre |
| **Goltrai** (Sorrow) | Grief, loss | Cool silver-blue, slate gray, muted teal |
| **Suantrai** (Sleep) | Rest, threshold | Soft violet, deep indigo, twilight purple |
| **Blight** (Silence) | Corruption | Monochromatic gray, ash |

Palette defined as a `.pal` file AND a Lua lookup table (`src/core/palette.lua`) so every system references colors by semantic name.

### Library Stack

| Library | Purpose |
|---------|---------|
| **HUMP** | Gamestate management, Timer/Tweens, Camera, Signal (event bus) |
| **anim8** | Sprite sheet animation |
| **STI** | Tiled map loading for Side View rooms |
| **bump** | AABB collision for hotspot detection |
| **flux** | Smooth tweening for transitions and FX |
| **middleclass** | OOP class system |
| **narrator** | Ink narrative scripting for dialogue |
| **push** | Resolution-independent rendering |
| **json.lua** | Save file serialization |

### Key Patterns
- **OOP via middleclass** for all game objects
- **Event-driven communication** via HUMP Signal — systems communicate through events, not direct coupling
- **Data-driven content**: rooms, puzzles, dialogues, sound phrases defined in Lua data files, not hardcoded
- **Named-key asset loading**: all assets go through `AssetManager` — replacing art = swapping files, not changing code
- **File naming**: `snake_case.lua` for files, `PascalCase` for classes, `camelCase` for methods

### Music/Instrument Pipeline Architecture

The music system is the game's core mechanic and spans all three layers. Clean separation is critical.

**Three-layer split:**

| Layer | Files | Responsibility |
|-------|-------|----------------|
| **Gameplay** (`src/systems/`) | `music_system.lua`, `instrument_system.lua`, `sound_journal.lua` | Phrase composition state, strain classification, puzzle validation, instrument capabilities |
| **Audio** (`src/audio/`) | `instrument_audio.lua`, `note_generator.lua`, `phrase_player.lua`, `strain_audio.lua` | Note sample loading/playback, procedural tone generation, phrase sequencing, strain audio characteristics |
| **UI** (`src/ui/music_interface/`) | `instrument_selector.lua`, `note_wheel.lua`, `phrase_bar.lua`, `journal_panel.lua`, `play_button.lua` | Visual note input, phrase display, instrument selection, journal browsing |

**Data flow (event-driven):**

```
Player clicks note in UI
    │
    ├─► UI emits `music:note_input {instrument_id, note_id}`
    │
    ├─► Audio (instrument_audio) plays note sound immediately (tactile feedback)
    │
    └─► Gameplay (music_system) appends note to current phrase composition
            │
            └─► emits `music:phrase_updated {phrase, partial_strain_hint}`
                    │
                    └─► UI (phrase_bar) updates visual display, color-codes by strain hint

Player clicks "Play" button
    │
    ├─► UI emits `music:play_requested {phrase, instrument_id}`
    │
    └─► Gameplay (music_system) validates phrase:
            │
            ├─► Classifies strain (Geantrai/Goltrai/Suantrai/None)
            ├─► Checks against active puzzle solution
            │
            ├─ If correct ──► emits `music:correct_solution {puzzle_id, strain}`
            │   │
            │   ├─► Audio (phrase_player) plays full phrase with resonance
            │   ├─► Audio (environment_response) plays healing bloom sound
            │   ├─► Graphics (blight_visualizer) triggers color restoration
            │   ├─► Graphics (particle_system) emits strain-colored particles
            │   └─► Gameplay (blight_system) updates room blight level
            │           └─► emits `blight:state_changed {room, old_level, new_level}`
            │                   ├─► Audio (layer_manager) crossfades soundscape layers
            │                   └─► Graphics (blight_visualizer) adjusts desaturation
            │
            └─ If wrong ──► emits `music:wrong_solution {result_type}`
                │
                ├─► Audio plays failure feedback (discordant shimmer / muted thud)
                └─► UI shows hint text based on result_type
```

**Instrument data definitions** (`src/data/instruments/`):
```lua
-- src/data/instruments/fipple_flute.lua
return {
    id = "fipple_flute",
    name = "Fipple Flute",
    type = "wind",
    notes = {"C4", "D4", "E4", "G4", "A4"},  -- pentatonic
    input_mode = "wheel",  -- UI: note_wheel for this instrument
    strains = {"geantrai", "suantrai"},
    audio = {
        sample_prefix = "instruments/fipple_flute/",  -- assets/audio/instruments/fipple_flute/C4.ogg etc.
        fallback_wave = "triangle",  -- procedural generation fallback
        sustain = 0.8,
        release = 0.3,
    },
    sprites = {
        icon = "ui_instrument_fipple_flute",
        playing = "char_brigid_play_flute",
    },
    condition_max = 100,
}
```

**Asset pipeline for instruments:**
- `assets/audio/instruments/{instrument_id}/{note}.ogg` — real samples (ideal)
- `note_generator.lua` generates procedural fallback at runtime if samples missing
- `AssetManager` loads instrument definitions from `src/data/instruments/`, resolves audio paths, registers with both `instrument_audio.lua` and `instrument_system.lua`

---

## 1. Project Structure

```
sli-an-drui/
├── main.lua                          -- Love2D entry point
├── conf.lua                          -- Love2D configuration
│
├── lib/                              -- Third-party libraries (vendored)
│   ├── hump/
│   ├── anim8/
│   ├── sti/
│   ├── bump/
│   ├── flux/
│   ├── middleclass/
│   ├── narrator/
│   ├── push/
│   └── json.lua
│
├── src/
│   ├── core/                         -- Engine core
│   │   ├── game.lua                  -- Top-level game object
│   │   ├── asset_manager.lua         -- Named-key asset loading, hot-swap
│   │   ├── scene_manager.lua         -- Room graph, transitions
│   │   ├── save_manager.lua          -- JSON serialization, auto-save
│   │   ├── input_manager.lua         -- Mouse/keyboard/gamepad abstraction
│   │   ├── event_bus.lua             -- HUMP Signal wrapper
│   │   ├── constants.lua             -- Enums (STRAINS, VIEWS, BLIGHT_LEVELS, etc.)
│   │   └── palette.lua               -- Master color palette
│   │
│   ├── states/                       -- HUMP Gamestates
│   │   ├── boot.lua
│   │   ├── start_menu.lua
│   │   ├── gameplay.lua              -- Main state (hosts the three views)
│   │   ├── pause_menu.lua
│   │   └── options.lua
│   │
│   ├── views/                        -- The Three Views
│   │   ├── view_manager.lua          -- Orchestrates view transitions
│   │   ├── map_view.lua              -- Top-down Celtic manuscript map
│   │   ├── side_view.lua             -- Primary 2D exploration
│   │   └── pov_view.lua              -- Close-up examination/crafting
│   │
│   ├── systems/                      -- Game systems (logic only, no rendering or audio)
│   │   ├── music_system.lua          -- Three Strains core: phrase composition, strain classification, validation
│   │   ├── instrument_system.lua     -- Instrument registry, condition tracking, capabilities
│   │   ├── sound_journal.lua         -- Collected phrases storage, discovery tracking
│   │   ├── puzzle_system.lua         -- Data-driven puzzle engine
│   │   ├── blight_system.lua         -- Per-room blight state, healing
│   │   ├── environment_response.lua  -- Orchestrates visual+audio response to music (coordinator, not renderer)
│   │   ├── skill_tree.lua            -- Skill tree data, unlock logic
│   │   ├── dialogue_system.lua       -- Ink narrative wrapper
│   │   ├── inventory_system.lua      -- Satchel contents
│   │   └── creature_encounter.lua    -- Encounter state machine
│   │
│   ├── entities/                     -- Game entities
│   │   ├── brigid.lua
│   │   ├── npc.lua
│   │   ├── creature.lua
│   │   ├── hotspot.lua
│   │   ├── sound_source.lua
│   │   └── item.lua
│   │
│   ├── ui/                           -- UI components
│   │   ├── hud.lua
│   │   ├── dialogue_box.lua
│   │   ├── context_menu.lua
│   │   ├── music_interface/
│   │   │   ├── instrument_selector.lua
│   │   │   ├── note_wheel.lua        -- 5-tone circular picker
│   │   │   ├── phrase_bar.lua
│   │   │   ├── journal_panel.lua
│   │   │   └── play_button.lua
│   │   ├── satchel_screen.lua
│   │   ├── skill_tree_screen.lua
│   │   ├── story_scroll_screen.lua
│   │   ├── sound_journal_screen.lua
│   │   ├── options_screen.lua
│   │   └── widgets/
│   │       ├── button.lua
│   │       ├── slider.lua
│   │       ├── toggle.lua
│   │       ├── tooltip.lua
│   │       ├── panel.lua
│   │       └── scrollable_list.lua
│   │
│   ├── audio/                        -- Audio engine
│   │   ├── audio_manager.lua         -- Master audio controller, volume categories, source pooling
│   │   ├── layer_manager.lua         -- Dynamic layered soundscape (Three Strains)
│   │   ├── strain_audio.lua          -- Per-strain audio characteristics + target mix calculation
│   │   ├── instrument_audio.lua      -- Per-instrument note sample loading + single-note playback
│   │   ├── note_generator.lua        -- Procedural fallback: pentatonic sine/triangle tone generation
│   │   ├── phrase_player.lua         -- Sequences notes into timed phrases, handles playback state
│   │   ├── ambient_system.lua        -- Environmental ambient loops
│   │   └── music_score.lua           -- Background score management
│   │
│   ├── graphics/                     -- Graphics engine
│   │   ├── render_pipeline.lua       -- Canvas management, draw ordering
│   │   ├── sprite_renderer.lua       -- anim8 wrapper
│   │   ├── parallax_manager.lua      -- Multi-layer parallax backgrounds
│   │   ├── particle_system.lua       -- Strain-colored particle effects
│   │   ├── shader_manager.lua        -- GLSL shader loading
│   │   ├── transition_effects.lua    -- View transition dissolves/fades
│   │   ├── map_renderer.lua          -- Celtic manuscript map rendering
│   │   ├── blight_visualizer.lua     -- Desaturation + healing bloom FX
│   │   └── camera_controller.lua     -- HUMP Camera wrapper
│   │
│   └── data/                         -- Data-driven content (Lua tables, no code logic)
│       ├── rooms/act1/               -- Room definitions (exits, hotspots, blight, soundscape)
│       ├── puzzles/act1/             -- Puzzle definitions (solution, strain, hints)
│       ├── dialogues/act1/           -- Ink narrative files
│       ├── instruments/              -- Instrument definitions (notes, input_mode, audio paths, sprites)
│       │   ├── fipple_flute.lua      -- Wind instrument, 5 pentatonic notes, wheel input
│       │   └── canntaireachd.lua     -- Voice instrument, 4 syllables, grid input
│       ├── phrases/                  -- Sound phrase definitions
│       │   └── strain_rules.lua      -- Rules for classifying note sequences into strains
│       ├── skill_trees/              -- Skill tree node definitions
│       └── map/                      -- Map View data
│
├── assets/
│   ├── sprites/                      -- Character, creature, item, effect spritesheets
│   ├── backgrounds/                  -- Parallax layer PNGs per room
│   ├── maps/                         -- Tiled .lua exports for Side View
│   ├── ui/                           -- UI art, fonts
│   ├── map_art/                      -- Celtic manuscript map assets
│   ├── audio/                        -- All audio assets
│   │   ├── instruments/              -- Per-instrument note samples
│   │   │   ├── fipple_flute/         -- C4.ogg, D4.ogg, E4.ogg, G4.ogg, A4.ogg
│   │   │   └── canntaireachd/        -- hi.ogg, ro.ogg, ba.ogg, he.ogg
│   │   ├── sfx/                      -- UI sounds, footsteps, environment
│   │   ├── ambient/                  -- Per-room ambient loops
│   │   ├── strains/                  -- Strain-specific soundscape layers
│   │   └── music/                    -- Background score tracks
│   └── shaders/                      -- GLSL files
│
├── tests/
│   ├── framework/                    -- Test runner, assertions, mocks, helpers
│   ├── unit/                         -- Per-system unit tests
│   ├── integration/                  -- Cross-system integration tests
│   └── playthrough/                  -- Full Act I automated walkthrough
│
├── tools/                            -- Asset validator, room debugger, palette checker
└── docs/                             -- Architecture, coding standards, asset pipeline
```

---

## 2. Implementation: Phase 1 (Foundation)

### Step 0: Project Setup
1. Create full directory structure per Section 1
2. Create `README.md` with project overview, setup instructions, and architecture summary
3. Initialize git repository
4. Vendor third-party libraries (HUMP, anim8, STI, bump, flux, middleclass, narrator, push, json.lua)

### Gameplay Engineer
1. Initialize project: `main.lua`, `conf.lua` with push-based 320x180 scaling
2. Integrate HUMP Gamestate: boot → start_menu → gameplay states
3. Build Event Bus (`event_bus.lua`): typed events like `music:phrase_played`, `blight:state_changed`, `view:transition_requested`
4. Build Asset Manager (`asset_manager.lua`): named-key registry for images, audio, fonts, shaders, maps. No raw `love.graphics.newImage()` anywhere else
5. Build Save Manager (`save_manager.lua`): JSON serialization, auto-save, manual save
6. Define Constants (`constants.lua`): STRAINS, VIEWS, BLIGHT_LEVELS, INSTRUMENTS enums

### UI Engineer
1. Build widget framework (`src/ui/widgets/`): Button, Panel, Tooltip, Slider, Toggle, ScrollableList — all inheriting from base Widget class
2. Build UIManager: overlay system with translucent background, push/pop screens
3. Build HUD: bottom-right icon cluster (music, satchel, skill tree, story scroll)
4. Build Start Menu: New Game / Continue / Load with manuscript-style layout
5. Build Dialogue Box: typewriter text reveal, speaker name, portrait slot, choice buttons

### Audio Engineer
1. Build Audio Manager (`audio_manager.lua`): master volume, per-category volume (ambient, instruments, sfx, score, ui), source pooling
2. Build Layer Manager (`layer_manager.lua`): the heart of the Three Strains audio — dynamic soundscape layers that fade in/out based on room blight state
3. Build Note Generator (`note_generator.lua`): procedural pentatonic tone generation (C4, D4, E4, G4, A4) using triangle/sine waves — this is the **day-1 audio fallback** so instruments work before real samples exist
4. Build Instrument Audio (`instrument_audio.lua`): loads per-instrument note samples from `assets/audio/instruments/{id}/{note}.ogg`, falls back to `note_generator` if missing. Single-note playback with sustain/release from instrument definition
5. Build Phrase Player (`phrase_player.lua`): sequences notes into timed phrases — handles note spacing, sustain overlap, and playback state (idle/playing/done). Used by both the music UI (preview) and environment response (validated phrase)
6. Define audio format standards: OGG Vorbis, 44.1kHz, stereo for ambience, mono for instruments/SFX

### Graphics Engineer
1. Build Render Pipeline (`render_pipeline.lua`): 320x180 canvas with ordered draw layers (background → parallax → map → entities → foreground → particles → UI)
2. Build Parallax Manager: N background layers per room, each with scroll_factor relative to camera
3. Build Camera Controller: HUMP Camera wrapper, follows Brigid with smooth lerp, room-edge bounds
4. Build Transition Effects: dissolve (cross-fade), zoom dissolve (side→POV), pull back (POV→side), manuscript emerge (side→map)
5. Build Shader Manager + initial shaders: `blight_desaturate.glsl`, `healing_bloom.glsl`, `transition_dissolve.glsl`
6. Build Sprite Renderer: anim8 wrapper with standardized sprite sheet format (horizontal strip, fixed frame size)

### SDET/Test Engineer
1. Build Love2D-native test runner: runs via `love . --test`, discovers test files, green/red output with stack traces
2. Build assertion library: assertEquals, assertTrue, assertTableEquals, assertApproxEquals, assertThrows
3. Build mock/stub utilities: mock(), stub(), spy() for isolating systems from Love2D
4. Build test helpers: createTestGameState(), createTestRoom(), simulateClick(), advanceTime()
5. Write initial smoke tests for Event Bus, Asset Manager, Constants

---

## 4. Phase 2: Core Systems (Weeks 3-5) — Teams Build Their Domains

### Gameplay Engineer
1. **Music System** (`music_system.lua`): Pure logic — no audio, no rendering. Manages phrase composition state (current notes being assembled). Classifies strain from note sequence + instrument (using rules from `src/data/phrases/strain_rules.lua`). Validates against active puzzle. Emits `music:note_input`, `music:phrase_updated`, `music:play_requested`, `music:correct_solution`, `music:wrong_solution`
2. **Instrument System** (`instrument_system.lua`): Loads instrument definitions from `src/data/instruments/`. Tracks which instruments Brigid owns, their condition (100%→0%), capabilities. Provides `getInstrument(id)`, `getOwnedInstruments()`, `getNotes(instrument_id)`. Does NOT play sounds
3. **Sound Journal** (`sound_journal.lua`): Collection of discovered phrases. Each entry: `{id, name, strain, notes, instrument, source_room, lore_text}`. Emits `journal:phrase_discovered`
4. **Puzzle System** (`puzzle_system.lua`): Data-driven definitions. Listens for `music:play_requested`, checks against puzzle solution, emits result. Returns: correct, wrong_strain, wrong_instrument, wrong_sequence, partial
5. **Blight System** (`blight_system.lua`): Per-room blight level (HEALTHY/FADING/BLIGHTED/SILENT). Listens for `music:correct_solution`, emits `blight:state_changed`
6. **Environment Response** (`environment_response.lua`): Coordinator — listens for `music:correct_solution` and `music:wrong_solution`, emits targeted events to audio and graphics layers (`env:healing_bloom`, `env:wrong_feedback`)
7. **Inventory System**: Satchel contents (instruments, materials, quest items)
8. **Creature Encounter System**: State machine (IDLE → ALERTED → ENCOUNTER_ACTIVE → CALMED/FLED/BLOCKED)
9. **Dialogue System**: Wraps narrator library

### UI Engineer
1. **Music Play Interface** (the central UI challenge — pure presentation, delegates to gameplay + audio layers):
   - Instrument Selector: row of instrument icons, click to select → reads available instruments from `instrument_system`
   - Note Wheel: 5-tone circular picker for fipple flute → emits `music:note_input` (audio plays note, gameplay tracks phrase)
   - Voice Syllable Grid: 2x2 grid for canntaireachd (4 syllables) → same event flow
   - Phrase Bar: listens for `music:phrase_updated` → displays notes as Ogham symbols, color-coded by strain hint
   - Journal Panel: reads from `sound_journal` → allows dragging collected phrases into composition
   - Play Button: flame icon → emits `music:play_requested` (triggers gameplay validation → audio/graphics response)
   - Opens as semi-transparent overlay on Side View (world continues behind it)
2. **Satchel Screen**: translucent overlay — instrument row, Sound Journal entries, materials grid
3. **Skill Tree Screen**: Ogham Grove tree with three branches (Bard/Ovate/Druid). Tier 1 nodes visible. Path choice at end of Act I
4. **Story Scroll Screen**: vellum scroll with Act I section, vignettes fill in as events complete
5. **Context Menu**: appears on hotspot click — Examine, Speak, Play Music, Collect (context-dependent)

### Audio Engineer
1. **Strain Audio System** (`strain_audio.lua`): defines per-strain audio characteristics (Geantrai=warm/resonant, Goltrai=cool/sparse, Suantrai=soft/dreamy), calculates target layer mix from blight state, crossfade timing (~3s for blight transitions, ~1.5s for room transitions)
2. **Ambient System** (`ambient_system.lua`): loads room-specific ambient loops and hands them to Layer Manager
3. **Music Pipeline Integration**: `instrument_audio.lua` listens for `music:note_input` → plays note immediately (tactile feedback). `phrase_player.lua` listens for `music:play_requested` → plays full phrase sequence. Listens for `env:healing_bloom` → plays healing resonance. Listens for `env:wrong_feedback` → plays failure sound
4. **Score System** (`music_score.lua`): background music that adapts to room strain state

### Graphics Engineer
1. **Blight Visualizer**: applies desaturation shader per room based on blight level, healing bloom overlay during restoration, per-layer blight amounts
2. **Particle System**: Geantrai (gold-green rising sparks), Suantrai (violet swirling motes), blight (gray ash drifting down) using `love.graphics.newParticleSystem`
3. **Map Renderer**: Celtic manuscript map PNG, Brigid's sprite on waypoint paths, blight overlay mask, knotwork border, sacred site pulse glow
4. **Side View Room Renderer**: STI/Tiled integration, walkable areas, hotspot positions, entity layer (Y-sorted), hotspot glow on cursor approach
5. **POV View Renderer**: close-up sprite with clickable detail points (bump.lua AABB collision)
6. **View Manager**: orchestrates transitions between Map/Side/POV, routes input/update/draw

### SDET/Test Engineer
1. Unit tests for ALL Phase 2 systems (music classification, puzzle validation, blight state transitions, inventory add/remove, save/load round-trip, skill tree unlock, dialogue flow)
2. Integration test contracts: define event chains that cross system boundaries and test them end-to-end
3. Test data factory: functions producing valid test instances of rooms, phrases, puzzles, instruments, save files

---

## 5. Key Event Contracts (Cross-System Communication)

These events are defined in Phase 1 (`event_bus.lua`) and wired in Phase 2. Listed here so all layers build to the same contracts:

| Event | Emitter | Listeners |
|-------|---------|-----------|
| `music:note_input` | UI (note_wheel / syllable_grid) | audio/instrument_audio (play note), systems/music_system (track phrase) |
| `music:phrase_updated` | systems/music_system | UI (phrase_bar updates display) |
| `music:play_requested` | UI (play_button) | systems/puzzle_system (validate), audio/phrase_player (play sequence) |
| `music:correct_solution` | systems/puzzle_system | systems/environment_response (coordinate), systems/blight_system (heal) |
| `music:wrong_solution` | systems/puzzle_system | systems/environment_response (coordinate) |
| `env:healing_bloom` | systems/environment_response | audio (healing sound), graphics (bloom + particles) |
| `env:wrong_feedback` | systems/environment_response | audio (failure sound), UI (hint text) |
| `blight:state_changed` | systems/blight_system | audio/layer_manager (crossfade), graphics/blight_visualizer (shader) |
| `journal:phrase_discovered` | systems/sound_journal | UI (notification) |

---

## 6. Phase 1 Verification

After Phase 1 implementation, verify by running `love .` — should:
1. Boot → show start menu with "New Game" button
2. Click New Game → enter gameplay state with 320x180 scaled canvas
3. See placeholder colored rectangles for rooms (no art yet)
4. Event bus test: print debug messages when events fire
5. Audio: procedural note generation plays pentatonic tones
6. `love . --test` runs test suite with green output

---

## 7. Future Phases (Reference)

**Phase 2** (Core Systems): Music system, puzzle system, blight system, instrument system, inventory, encounters, dialogue. Music pipeline wired end-to-end through events.

**Phase 3** (Act I Content): 7 rooms (Brigid's Home → Departure Point), 2 puzzles, Ink dialogue, instrument data files, soundscapes.

**Phase 4** (Integration & Polish): Full flow wiring, cursor changes, accessibility, audio mixing, shader tuning, performance.

**Phase 5** (Art & Audio Production): AI art pipeline (PixelLab → palette quantize → validate), instrument sample recording/sourcing, ambient loops.
