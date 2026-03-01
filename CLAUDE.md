# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Slí an Draoí** — a browser-based interactive fiction game with Celtic/Irish theme.
Built with React + Vite, powered by an Ink story runtime (inkjs), with scene images generated via FAL.ai FLUX.

The active branch is **`web-story`**. The Godot prototype lives on `main` and is not being developed.

## Running the App

```bash
cd game
npm install          # first time only
npm run dev          # compile ink + start Vite dev server → localhost:5173
```

## Architecture

```
game/
├── src/
│   ├── App.jsx                  # root component; inkjs Story is single source of truth
│   ├── engine/story.js          # inkjs wrapper: load, advance, save/load to localStorage
│   ├── components/
│   │   ├── SceneViewer.jsx      # full-screen scene image + vignette
│   │   ├── NarrativeText.jsx    # Ink passage text renderer (*italic*, **bold**)
│   │   ├── ChoicePanel.jsx      # Ink choices → buttons
│   │   ├── StatusBar.jsx        # strain indicator + blight meter (reads Ink vars)
│   │   └── MusicInterface.jsx   # Phase 4 placeholder
│   └── audio/
│       └── note_generator.js    # Web Audio API procedural music (NoteGenerator port)
├── story/
│   └── main.ink                 # hand-authored story (user writes this)
├── public/
│   └── scenes/                  # FAL.ai-generated JPG scene images
├── scripts/
│   ├── compile_ink.js           # compiles main.ink → main.ink.json (runs on npm run dev)
│   ├── generate_scenes.py       # parses # image: tags, calls FAL.ai, saves JPGs
│   ├── scene_prompts.json       # one prompt per image_id
│   ├── apply_border.py          # screen-blends knotwork border onto all scene JPGs
│   └── make_placeholders.py     # solid-colour placeholder JPGs (no API needed)
└── docs/
    └── ink_conventions.md       # Ink authoring guide (tags, variables, conventions)
```

## Story Format (Ink)

The story is authored in **Ink** (by inkle). `inkjs` is the JavaScript runtime.

### Tags used by the renderer
```ink
# image: clearing_morning      → loads public/scenes/clearing_morning.jpg
# music: ambient_forest        → shown in MusicInterface label (Phase 4)
# strain: geantrai             → tints StatusBar + SceneViewer fallback colour
```

### Core Ink variables
| Variable | Type | Purpose |
|----------|------|---------|
| `strain` | string | `"geantrai"`, `"goltrai"`, `"suantrai"`, `"blight"`, `"none"` |
| `blight_level` | int | 0–100, drives blight meter |
| `has_flute` | bool | carries instrument |
| `knows_geantrai` / `knows_goltrai` / `knows_suantrai` | bool | learned strains |
| `met_forest_spirit` | bool | encounter flag |
| `node_1_healed` / `node_2_healed` / `node_3_healed` | bool | Act II progress |

See `game/docs/ink_conventions.md` for full reference.

## Image Pipeline

```bash
export FAL_KEY=your-key-here
cd game
python scripts/generate_scenes.py          # generate all missing scenes
python scripts/generate_scenes.py --only clearing_morning  # single scene
python scripts/generate_scenes.py --force  # regenerate even if file exists
python scripts/apply_border.py             # apply knotwork border overlay
```

Images are saved to `public/scenes/{image_id}.jpg`. The `apply_border.py` script screen-blends `_border_frame.png` onto every JPG in the folder.

## Save / Load

Game state is persisted to `localStorage` key `sli_an_drui_save` as a versioned JSON envelope `{ v: 2, state: "..." }`. Bump the `SAVE_VERSION` constant in `src/engine/story.js` whenever the story structure changes significantly, to auto-discard incompatible saves.

## Colour Palette / Strains

Four tonal families drive UI colour and music:
- **Geantrai** (Joy): warm gold, green — healthy/restored
- **Goltrai** (Sorrow): silver-blue, slate — grief/loss
- **Suantrai** (Sleep): violet, indigo — rest/threshold
- **Blight** (Silence): monochromatic grey — corruption

## Known Gotchas

- **Ink `*` at start of line** = once-only choice (not markdown italic). Use `<em>text</em>` for standalone italic lines, or embed `*italic*` inline within other sentence text.
- **inkjs mutates its input JSON** — always pass `JSON.stringify(inkJson)` to `new Story()`.
- **React StrictMode** calls `useEffect` twice in development. The `useRef` guard in `App.jsx` prevents double-initialisation of the story singleton.
