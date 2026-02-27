# 🎨 Game Art Pipeline: LucasArts-Style 2D Point & Click Graphics

## What "LucasArts Style" Actually Means (Technically)

Classic LucasArts (*Monkey Island*, *Day of the Tentacle*, *Full Throttle*) had specific characteristics:
- **320×200 or 640×400 resolution** with VGA 256-color palette
- **Oblique/theatrical perspective** — rooms viewed slightly from above and to the side
- **Dithered shading** using checkerboard patterns to simulate gradients
- **Flat, saturated color fills** with bold outlines on characters
- **Separate layers**: painted backgrounds + character sprites that don't interact with lighting
- **Walk-behind masks** defining depth layers for characters

The sample reference images are closer to a *modern pixel art* approach (like *Thimbleweed Park* or *Stardew Valley*) — full 24-bit color, smooth gradients, soft lighting. This is probably the target aesthetic, and it's much better supported by AI tools.

---

## 🛠️ The Recommended Tech Stack

### Image Generation: Stable Diffusion via ComfyUI API

This is the gold standard for a scripted pipeline. Run ComfyUI locally (or on a cloud GPU) with its REST API, and Claude Code sends JSON payloads to trigger generation.

**Key models/LoRAs:**
- **Checkpoint**: `Pixel Art Diffusion XL` (Civitai) or `RPG v5` — best for adventure game aesthetics
- **LoRA**: `Pixel Art XL LoRA` stacked with a `LucasArts style` fine-tune
- **ControlNet**: Use scribble/depth maps to control composition of backgrounds
- **Pixelate Node** in ComfyUI: post-process to force consistent pixel grid sizes

### Post-Processing: ImageMagick + Pillow

```bash
# Downsample to pixel resolution, then scale back up to crisp pixels
magick input.png -adaptive-resize 25% -scale 400% output.png
# Reduce palette to 256 colors with dithering
magick output.png -dither FloydSteinberg -colors 256 final.png
```

### Character Sprites: Separate pipeline with transparent backgrounds

Use `rembg` (Python) to auto-remove backgrounds, then apply consistent palette matching across all sprites.

---

## 🤖 How Claude Code Orchestrates This

Claude Code acts as the **director and automator**:

```
Claude Code
  ├── Reads a game_assets.yaml manifest (scene descriptions, characters needed)
  ├── Crafts detailed SD prompts for each asset type
  ├── Calls ComfyUI API to generate images
  ├── Runs ImageMagick post-processing (pixelation, palette reduction)
  ├── Uses rembg to strip sprite backgrounds
  ├── Palette-matches all assets to a master color palette
  ├── Exports to Godot-ready folder structure with metadata
  └── Generates a Godot .tres resource file for each scene
```

### Asset Manifest (game_assets.yaml)

```yaml
scenes:
  - id: forest_sacred_tree
    type: background
    size: [1280, 720]
    description: "Ancient oak tree with spiral wooden staircase, misty Celtic forest, glowing runes, deer and wolf spirit animals, stream in background"
    time_of_day: day
    style_tags: [pixel_art, adventure_game, point_and_click]

  - id: hero_idle
    type: character_sprite
    frames: [idle_front, idle_side, idle_back]
    description: "Young woman, red wavy hair, green tunic, brown boots, Celtic fantasy"
    transparent_bg: true
```

---

## 📁 Godot Integration

Godot's structure maps perfectly to this pipeline:

```
res://
├── scenes/
│   └── forest.tscn
├── assets/
│   ├── backgrounds/      ← 1280×720 PNGs
│   ├── sprites/          ← transparent PNGs, consistent pixel scale
│   ├── items/            ← inventory/hotspot art
│   └── ui/               ← dialog boxes, cursors
└── pipeline/             ← your Claude Code scripts live here
    ├── generate.py
    ├── game_assets.yaml
    └── comfyui_workflows/
```

**Key Godot settings for pixel art:**
- Project → Display → Window: set `stretch_mode` to `canvas_items` or `viewport`
- Import all PNGs with `Filter: Nearest` (no interpolation)
- Use `CanvasLayer` for UI over `Node2D` game world

For point-and-click specifically, consider the **Escoria framework** (a Godot plugin purpose-built for adventure games, ScummVM-inspired).

---

## 🔑 Prompt Engineering for Consistent Style

The hardest part of AI-generated game art is **consistency across assets**. Claude Code should enforce this with locked prompt fragments.

**Background prompt template:**
```
[SCENE DESCRIPTION], point and click adventure game background,
pixel art, 16-bit style, painterly, isometric perspective,
warm color palette, detailed environment, no characters,
adventure game scene, Monkey Island aesthetic,
--ar 16:9 --style [locked seed]
```

**Character sprite template:**
```
[CHARACTER DESCRIPTION], full body, game sprite,
pixel art character, transparent background,
standing pose, facing forward, clean outline,
consistent with [reference_image],
adventure game character, LucasArts style
```

**Critical for consistency:** Use a **fixed seed** per character across all their states/frames, and use `img2img` with the first generated frame as input for subsequent angles/expressions.

---

## 🏗️ Pipeline Architecture for Claude Code

Place this as `CLAUDE.md` in your project root to guide Claude Code:

```markdown
# Game Asset Pipeline

## Workflow
1. Read game_assets.yaml for asset specs
2. For each asset, construct SD prompt using templates in prompts/
3. Call ComfyUI API at localhost:8188 with the appropriate workflow JSON
4. Post-process with ImageMagick (pixelate, palette reduce)
5. For sprites: run rembg for background removal
6. Palette-match to master_palette.png using Pillow
7. Save to assets/ with Godot-compatible naming (snake_case)
8. Update asset_manifest.json with paths and metadata

## Style Rules
- All backgrounds: 1280×720, 256 colors, 8px pixel grid
- All character sprites: 128×192 base, transparent PNG
- Master palette: palette/master_16bit.png (load this first)
- Never use bilinear interpolation — nearest-neighbor only
```

---

## ⚡ Quick Start Path

1. **Install ComfyUI** + ComfyUI-Manager locally
2. **Download models**: Pixel Art Diffusion XL checkpoint + LoRAs from CivitAI
3. **Create a base workflow** in ComfyUI GUI, export as JSON
4. **Write `generate.py`** that POSTs to ComfyUI's `/prompt` endpoint
5. **Let Claude Code** write the full orchestration layer from your CLAUDE.md

---

## 📝 Notes on Character Consistency

The main challenge with AI-generated game art is keeping characters looking the same across multiple scenes. Two strategies:

- **IPAdapter** (ComfyUI extension): Feed a reference image of the character into every generation to maintain visual consistency
- **Fine-tune a LoRA**: Once you have a character design you're happy with, train a small LoRA (~15–30 images) on that character so all future generations are locked to that look

The Celtic fantasy adventure style with dialogue box UI shown in the reference images is a well-understood aesthetic and very achievable with this stack.
