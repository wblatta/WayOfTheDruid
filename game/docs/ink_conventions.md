# Ink Authoring Conventions

Reference for writing `story/main.ink`.

---

## Tags

Tags appear at the top of a knot and are read by the React renderer.

```ink
=== my_knot ===
# image: clearing_morning
# music: ambient_forest
# strain: geantrai
```

| Tag | Values | Effect |
|-----|--------|--------|
| `image` | `{location}_{state}` | Loads `public/scenes/{id}.webp` |
| `music` | any string | Displayed in MusicInterface placeholder (Phase 4: triggers audio cue) |
| `strain` | `geantrai` / `goltrai` / `suantrai` / `blight` / `none` | Tints StatusBar; drives ambient audio colour |

**Image naming convention:** `{location}_{state}.webp`
- `clearing_morning`, `clearing_night`, `clearing_blight`
- `forest_path_mist`, `forest_crossroads`
- `creature_aonbheannach`, `creature_aonbheannach_close`

Add every image ID to `scripts/scene_prompts.json` before running `generate_scenes.py`.

---

## Variables

Declare at the top of `main.ink`. These are the canonical game state variables.

```ink
VAR strain = "none"        // current tonal family (string)
VAR blight_level = 0       // corruption 0–100 (int)
VAR has_instrument = false // player carries the branch harp (bool)
```

### Creature encounter flags
One per creature: `VAR met_{creature_id} = false`

```ink
VAR met_aonbheannach = false
VAR met_each_uisce   = false
VAR met_sionnach     = false
// … (17 creatures total)
```

### Inventory flags
`VAR has_{item_id} = false`

```ink
VAR has_instrument = false
VAR has_scroll     = false
VAR has_bone_pick  = false
```

---

## Strain variable

The `strain` variable should be set whenever entering a new passage:

```ink
=== forest_path ===
# strain: goltrai
~ strain = "goltrai"
```

Both the tag (immediate visual/audio update) and the variable assignment (persists in save state) are needed.

---

## Blight

`blight_level` (0–100) represents landscape corruption.

```ink
~ blight_level = min(100, blight_level + 10)   // worsen blight
~ blight_level = max(0,   blight_level - 20)   // heal blight
```

When `blight_level > 50`, the renderer will try to load `{image_id}_blight.webp` variants if they exist.

---

## Conditional choices

Use Ink's standard conditional syntax:

```ink
+ {has_instrument} [Play the Geantrai phrase] -> music_success
+ {met_aonbheannach} [Speak of the unicorn] -> unicorn_lore
+ {blight_level > 60} [The blight is everywhere] -> blight_climax
```

---

## Knot naming convention

`{location}_{context}` — use snake_case.

```
clearing_morning
forest_path_deep
creature_aonbheannach
healer_interior
quest_accepted
```

---

## Scene flow pattern

```ink
=== my_scene ===
# image: location_state
# music: ambient_cue
# strain: geantrai
~ strain = "geantrai"

Narrative text here. Can span multiple paragraphs.

A second paragraph — each blank-line-separated block becomes its own `<p>`.

+ [Choice one] -> next_knot
+ {has_instrument} [Conditional choice] -> another_knot
+ [Back] -> previous_knot
```

---

## Hot-reload

With `npm run dev` running, edit and save `story/main.ink` — the Vite dev server recompiles it automatically and the browser reloads. No manual compile step needed during authoring.
