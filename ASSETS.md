# ASSETS.md — Art & Sound Asset Manifest

This document tracks all art and sound assets needed for Sli an Drui. Each entry notes the current status (placeholder, procedural, or missing) and the target specification.

## Specifications

| Category | Format | Details |
|----------|--------|---------|
| Tiles | PNG | 32x32 pixels, nearest-neighbor filtering |
| Characters | PNG | 32x48 or 32x64 pixels, nearest-neighbor |
| Backgrounds | PNG | 320x180 native (or wider for parallax) |
| Audio — Ambient | OGG Vorbis | 44.1kHz, stereo |
| Audio — Instruments | OGG Vorbis | 44.1kHz, mono |
| Audio — SFX | OGG Vorbis | 44.1kHz, mono |
| Audio — Score | OGG Vorbis | 44.1kHz, stereo |
| Shaders | .gdshader | Godot canvas item shaders |

---

## 1. Character Sprites

Characters use multi-layered ColorRect compositions in a LucasArts-inspired pixel art style. These could be replaced with sprite sheets for animation.

| Asset | Expected Path | Size | Status | Notes |
|-------|---------------|------|--------|-------|
| Brigid — idle | `assets/sprites/brigid/brigid_idle.png` | 32x48 | **ColorRect composite** | 19-node composition: auburn hair, skin-tone face, green cloak/tunic, belt with bronze buckle, dark boots, wooden staff with gold Celtic knot ornament and gem. ~15x30px. Flips via `Visual.scale.x` for facing. |
| Brigid — walk cycle | `assets/sprites/brigid/brigid_walk.png` | spritesheet | **Missing** | 4-6 frame walk cycle. Currently uses static idle pose while moving. |
| Forest Spirit NPC | `assets/sprites/npc/forest_spirit.png` | 32x48 | **ColorRect composite** | ~14-node ethereal figure: layered semi-transparent glows (SUANTRAI_LAVENDER/PRIMARY), moonlight body core, glowing purple eyes, trailing wisps, gold/white sparkle dots. Ghostly — no solid feet. |
| NPC template | `assets/sprites/npc/` | 32x48 | **Missing** | Generic NPC sprite for future characters |
| Creature template | `assets/sprites/creature/` | 32x48 | **Missing** | Empty Sprite2D in `creature.tscn`, no texture assigned |
| Glowing Mushroom item | `assets/sprites/item/glowing_mushroom.png` | 16x16 | **ColorRect composite** | ~10-node mushroom: glow halo (FOREST_LICHEN, alpha 0.2), pale stem (EARTH_SAND) with highlight, green cap (FOREST_MOSS) with highlight spots, lichen dots, gold gleam on top. |
| Item template | `assets/sprites/item/` | 16x16 | **Missing** | Generic item sprite for future items |

---

## 2. Environment Art

The side view level uses multi-layered ColorRect compositions to create a LucasArts-style adventure game aesthetic. The room is 960x180 (3 screens wide) with parallax-like depth from back-to-front layering.

### Background Layers (built procedurally in side_view.gd)

| Layer | Status | Notes |
|-------|--------|-------|
| Sky | **ColorRect composite** | Two-tone gradient (SKY_MORNING upper, SKY_NOON lower) with ~9 semi-transparent white cloud wisps |
| Distant hills | **ColorRect composite** | 5 overlapping hill shapes in muted blue-gray (GOLTRAI_ICE/MIST, darkened) at y≈80-120 |
| Tree line silhouette | **ColorRect composite** | Solid FOREST_DEEP fill with 19 canopy bumps above for organic forest backdrop, plus FOG strip (alpha 0.25) |
| Ground | **ColorRect composite** | 4 layers: deep earth (EARTH_DARK), surface soil (EARTH_SOIL), grass strip (FOREST_CANOPY), 60 deterministic grass tufts (FOREST_MOSS/FERN). Path sections (EARTH_CLAY) and 20 pebbles (STONE_GREY). |

### Screen 1 — Forest Clearing (x: 0-320)

| Asset | Status | Notes |
|-------|--------|-------|
| Large oak tree | **ColorRect composite** | Visible roots, thick trunk (BARK) with bark highlight/shadow, branching limbs, 3-layer canopy (FOREST_DEEP → CANOPY → MOSS/FERN highlights), top edge bumps for organic shape |
| Medium tree | **ColorRect composite** | Same layered construction, smaller scale |
| Old Well | **ColorRect composite** | Stone base with mortar lines (horizontal + vertical), dark interior, stone rim (STONE_LIGHT), two support posts (BARK), peaked roof, hanging rope (EARTH_CLAY), moss patches |

### Screen 2 — Forest Path (x: 320-640)

| Asset | Status | Notes |
|-------|--------|-------|
| Standing stone | **ColorRect composite** | Tapered monolith (STONE_LIGHT) with shadow side (STONE_GREY), ogham inscription — vertical stem line with 5 tick marks (STONE_CHALK), lichen patches (FOREST_LICHEN) |
| Two medium trees | **ColorRect composite** | Same layered tree construction as Screen 1 |
| Undergrowth | **ColorRect composite** | Fern clusters (FOREST_FERN), heather flowers (HEATHER/THISTLE), thistle on stem (FOREST_CANOPY + THISTLE), clover patches (CLOVER) |

### Screen 3 — Ruined Cairn (x: 640-960)

| Asset | Status | Notes |
|-------|--------|-------|
| Cairn mound | **ColorRect composite** | 3-row stone mound with individually visible blocks in varied tones (STONE_DARK/GREY/DOLMEN), moss patches |
| Cairn door frame | **ColorRect composite** | Two thick jambs (STONE_DOLMEN) with inner shadows, dark interior (SHADOW) with faint purple glow (SUANTRAI_TWILIGHT/LAVENDER, low alpha), lintel with gold knotwork carving (CELTIC_GOLD_KNOT + BRIGHT_GOLD detail dots), Celtic spiral carvings on jambs (STONE_CHALK) |
| Scattered rubble | **ColorRect composite** | Loose stone blocks around cairn, moss-covered, glowing moss near entrance (FOREST_LICHEN) |

### Tiles (future — for replacing ColorRect composites)

| Asset | Expected Path | Status | Notes |
|-------|---------------|--------|-------|
| Ground / earth tiles | `assets/sprites/tiles/ground.png` | **Replaced by composite** | Multi-layer ground now built from code. Tileable version would be an upgrade. |
| Stone platform tiles | `assets/sprites/tiles/platform.png` | **Replaced by composite** | Well and cairn now use detailed block compositions. |
| Standing stone | `assets/sprites/tiles/standing_stone.png` | **Replaced by composite** | Now a tapered monolith with ogham inscription. |

### Backgrounds (future — for replacing procedural layers)

| Asset | Expected Path | Status | Notes |
|-------|---------------|--------|-------|
| Sky / parallax back | `assets/backgrounds/sky.png` | **Replaced by composite** | Two-tone sky with clouds now built from code. Painted version would add quality. |
| Far hills parallax | `assets/backgrounds/hills_far.png` | **Replaced by composite** | 5 overlapping hill shapes now built from code. For `ParallaxManager` (stubbed). |
| Near trees parallax | `assets/backgrounds/trees_near.png` | **Replaced by composite** | 19-bump tree line now built from code. For `ParallaxManager`. |
| Start menu background | (inline in scene) | **Placeholder** | Solid dark navy ColorRect. Could use a title illustration. |
| Map view overworld | `assets/maps/` | **Missing** | For top-down `MapRenderer` (stubbed). Empty directory. |

---

## 3. UI Art

| Asset | Expected Path | Status | Notes |
|-------|---------------|--------|-------|
| Pixel font | `assets/ui/fonts/` | **Missing** | Directory exists but empty. All text uses Godot default font at 8px. Need a Celtic/medieval pixel font. |
| Message text display | (inline in gameplay.tscn) | **Implemented** | Gold text (UI_TEXT_GOLD) at bottom of screen, LucasArts style. 8px font, centered, 4-second fade. |
| Debug text overlay | (inline in gameplay.tscn) | **Implemented** | Light text (UI_TEXT_LIGHT) at top-left. Shows position, state, cursor, FPS. 8px font. |
| Instrument icons | set via `InstrumentData.icon` | **Missing** | `Texture2D` export on instrument `.tres` files, currently null. Need icons for fipple flute, canntaireachd. |
| HUD frame / strain indicator | (in `src/ui/hud/`) | **Missing** | HUD is stubbed. Needs strain color indicator, blight meter, inventory quick-slots. |
| Dialogue box frame | (in `src/ui/dialogue_box/`) | **Missing** | DialogueBox is stubbed. Needs 9-patch or styled panel (see reference art for style). |
| Music interface — note wheel | (in `src/ui/music_interface/`) | **Missing** | NoteWheel, PhraseBar, InstrumentSelector, PlayButton, JournalPanel all stubbed. |
| Context menu frame | (in `src/ui/context_menu/`) | **Missing** | ContextMenu is stubbed. |
| Screen backgrounds (5) | (in `src/ui/screens/`) | **Missing** | Satchel, SkillTree, StoryScroll, SoundJournal, Options screens all stubbed. |

---

## 4. Audio — Instrument Samples

The `NoteGenerator` provides procedural fallback audio (sine, triangle, square, sawtooth waveforms with ADSR envelope) when OGG samples are missing. These samples would replace the procedural tones with richer, recorded sounds.

| Instrument | Expected Path | Notes | Waveform Fallback | Status |
|------------|---------------|-------|--------------------|--------|
| Fipple Flute | `assets/audio/instruments/fipple_flute/{note}.ogg` | Notes: C4, D4, E4, F4, G4, A4, B4, C5 | SINE | **Missing** (procedural works) |
| Canntaireachd | `assets/audio/instruments/canntaireachd/{note}.ogg` | Notes: C3, D3, E3, G3, A3, C4, D4, E4 | TRIANGLE | **Missing** (procedural works) |

Future instruments (not yet defined in data):
- Clarsach (Irish harp)
- Bodhran (frame drum)
- Bones (rhythm percussion)

---

## 5. Audio — Ambient Loops

For the `AmbientSystem` (stubbed) and `StrainAudio` (stubbed). All should be seamlessly loopable.

| Asset | Expected Path | Format | Status | Notes |
|-------|---------------|--------|--------|-------|
| Forest ambient | `assets/audio/ambient/forest.ogg` | Stereo | **Missing** | Birds, rustling leaves, distant water. Base ambient for forest areas. |
| Water / stream | `assets/audio/ambient/stream.ogg` | Stereo | **Missing** | Running water, gentle stream. |
| Wind | `assets/audio/ambient/wind.ogg` | Stereo | **Missing** | Hilltop / exposed area wind. |
| Cave / underground | `assets/audio/ambient/cave.ogg` | Stereo | **Missing** | Dripping water, echoes, low hum. |
| Night ambient | `assets/audio/ambient/night.ogg` | Stereo | **Missing** | Crickets, owls, wind. |

### Strain-Specific Ambient Layers

These crossfade based on blight state via `blight_state_changed` signal.

| Strain | Expected Path | Status | Notes |
|--------|---------------|--------|-------|
| Geantrai (Joy) | `assets/audio/strains/geantrai.ogg` | **Missing** | Warm, lively undertone. Gold/green mood. |
| Goltrai (Sorrow) | `assets/audio/strains/goltrai.ogg` | **Missing** | Melancholic, cool undertone. Silver-blue mood. |
| Suantrai (Sleep) | `assets/audio/strains/suantrai.ogg` | **Missing** | Dreamy, slow undertone. Violet/indigo mood. |
| Blight (Silence) | `assets/audio/strains/blight.ogg` | **Missing** | Dissonant, hollow, desaturated. Gray mood. |

---

## 6. Audio — Sound Effects

For the `AudioManager.play_sfx()` system. All mono, short one-shots.

| Asset | Expected Path | Status | Notes |
|-------|---------------|--------|-------|
| Footstep — earth | `assets/audio/sfx/footstep_earth.ogg` | **Missing** | Soft thud on soil/grass |
| Footstep — stone | `assets/audio/sfx/footstep_stone.ogg` | **Missing** | Hard tap on stone platform |
| Interact | `assets/audio/sfx/interact.ogg` | **Missing** | Chime or click for interaction |
| Menu select | `assets/audio/sfx/menu_select.ogg` | **Missing** | UI button click/confirm |
| Menu back | `assets/audio/sfx/menu_back.ogg` | **Missing** | UI cancel/back sound |
| Puzzle correct | `assets/audio/sfx/puzzle_correct.ogg` | **Missing** | Triumphant chime for correct music phrase |
| Puzzle wrong | `assets/audio/sfx/puzzle_wrong.ogg` | **Missing** | Dissonant buzz for wrong phrase |
| Blight heal | `assets/audio/sfx/blight_heal.ogg` | **Missing** | Shimmering restoration sound |
| Item pickup | `assets/audio/sfx/item_pickup.ogg` | **Missing** | Collection chime |

---

## 7. Audio — Score / Music

For the `MusicScore` system (stubbed) and `LayerManager` (stubbed). Background music tracks.

| Asset | Expected Path | Format | Status | Notes |
|-------|---------------|--------|--------|-------|
| Main theme | `assets/audio/music/main_theme.ogg` | Stereo | **Missing** | Celtic harp + flute. For start menu. |
| Exploration — forest | `assets/audio/music/exploration_forest.ogg` | Stereo | **Missing** | Gentle, explorative. For side view gameplay. |
| Tension / blight | `assets/audio/music/tension_blight.ogg` | Stereo | **Missing** | Dark, dissonant. For blighted areas. |
| Victory / healing | `assets/audio/music/victory_healing.ogg` | Stereo | **Missing** | Uplifting resolution. After clearing blight. |

---

## 8. Shaders

| Shader | Path | Status | Notes |
|--------|------|--------|-------|
| Blight desaturation | `assets/shaders/blight_desaturate.gdshader` | **Implemented** | Drives desaturation + gray tint via `blight_amount` uniform (0-1). |
| Healing bloom | `assets/shaders/healing_bloom.gdshader` | **Implemented** | Pulsing gold bloom overlay. Configurable intensity, color, speed. |
| Transition dissolve | `assets/shaders/transition_dissolve.gdshader` | **Implemented** | Radial dissolve from center with gold edge. |

---

## 9. Reference Art

These are concept images (not game assets) that establish the art direction.

| File | Description |
|------|-------------|
| `docs/Gemini1_sampleImage.png` | Brigid before a stone cairn at night with owl and crescent moon. Pixel art style. |
| `docs/Gemini2_sampleImage.png` | Brigid before a massive ancient tree with stag and wolf. Forest scene with fipple flute. |

**Art direction from reference:** Pixel art, rich Celtic forest environments, red-haired protagonist in green dress, warm color palette, atmospheric lighting.

---

## Summary

| Category | Total Needed | Implemented | ColorRect Composite | Missing |
|----------|-------------|-------------|---------------------|---------|
| Character sprites | 6+ | 0 | 3 (Brigid, Spirit, Mushroom) | 3+ |
| Environment layers | 4 | 0 | 4 (sky, hills, tree line, ground) | 0 |
| Screen details | 3 screens | 0 | 3 (clearing, path, cairn) | 0 |
| Backgrounds | 5+ | 0 | 3 | 2+ |
| UI art | 7+ | 2 (message + debug text) | 0 | 5+ |
| Instrument samples | 16 | 0 | 0 | 16 (procedural fallback works) |
| Ambient loops | 5 | 0 | 0 | 5 |
| Strain layers | 4 | 0 | 0 | 4 |
| SFX | 9+ | 0 | 0 | 9+ |
| Score / music | 4+ | 0 | 0 | 4+ |
| Shaders | 3 | 3 | 0 | 0 |
