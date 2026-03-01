# Slí an Draoí — Way of the Druid

A browser-based interactive fiction game set in mythical Ireland. Celtic/Irish theme, illuminated manuscript art style (Book of Kells), branching narrative with a music-puzzle mechanic.

## Prerequisites

- [Node.js 18+](https://nodejs.org)
- Python 3.9+ with `pillow` and `requests` (for image pipeline only)

## Running

```bash
cd game
npm install
npm run dev       # → http://localhost:5173
```

Vite compiles `story/main.ink` automatically on start. Edit the `.ink` file and the browser hot-reloads.

## Project Structure

```
game/
├── src/              # React app (App.jsx, components/, engine/, audio/)
├── story/
│   └── main.ink      # hand-authored Ink story
├── public/
│   └── scenes/       # scene images (JPG, generated via FAL.ai)
├── scripts/          # image generation + ink compilation tools
└── docs/
    └── ink_conventions.md
```

## Image Generation

Scene images are pre-generated via FAL.ai FLUX (Book of Kells LoRA style):

```bash
export FAL_KEY=your-key-here
cd game
python scripts/generate_scenes.py   # generate all scenes defined in scene_prompts.json
python scripts/apply_border.py      # apply knotwork border overlay to all images
```

For development without an API key:
```bash
python scripts/make_placeholders.py   # creates solid-colour placeholder JPGs
```

## Story Authoring

The story is written in [Ink](https://www.inklestudios.com/ink/) and compiled to JSON by `inkjs`. See `game/docs/ink_conventions.md` for tag conventions, variable names, and Ink gotchas specific to this project.

## Strains

Four tonal families drive the game's narrative and UI colour:

| Strain | Meaning | Colour |
|--------|---------|--------|
| Geantrai | Joy | warm gold |
| Goltrai | Sorrow | silver-blue |
| Suantrai | Sleep/Peace | violet |
| Blight | Silence/Corruption | grey |
