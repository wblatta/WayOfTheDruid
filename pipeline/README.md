# AI Art Generation Pipeline

Automated pipeline for generating LucasArts-style pixel art for Sli an Drui using Stable Diffusion + ComfyUI.

## Features

- ✅ **YAML-driven asset manifest** - Define all art in `game_assets.yaml`
- ✅ **64-color palette enforcement** - Automatic color quantization to `Palette.gd` colors
- ✅ **Consistent character sprites** - IPAdapter ensures visual consistency across poses
- ✅ **Post-processing pipeline** - ImageMagick pixelation + rembg background removal
- ✅ **Godot integration** - Auto-generates AssetManager registry
- ✅ **Quality validation** - Automated checks for dimensions, palette compliance, format

## Quick Start

### Prerequisites

1. **Python dependencies:**
   ```bash
   pip install -r pipeline/requirements.txt
   ```

2. **ImageMagick:**
   ```bash
   brew install imagemagick
   ```

3. **ComfyUI** (optional - pipeline works in placeholder mode without it):
   ```bash
   # See ARTPIPELINE.md for full ComfyUI setup instructions
   cd ~/Software
   git clone https://github.com/comfyanonymous/ComfyUI.git
   # ... download models, start server
   ```

### Basic Usage

```bash
# Generate a single asset
python pipeline/scripts/generate.py --asset glowing_mushroom

# Generate all backgrounds
python pipeline/scripts/generate.py --type backgrounds --all

# Generate all character sprites
python pipeline/scripts/generate.py --type characters --all

# Validate all generated assets
python pipeline/scripts/asset_validator.py

# Update Godot asset registry
python pipeline/scripts/godot_integrator.py
```

## Pipeline Architecture

```
game_assets.yaml → Prompt Templates → ComfyUI → Post-Processing → Palette Matching → Godot Assets
```

### Step-by-Step Flow

1. **Asset Definition** (`game_assets.yaml`)
   - Defines all characters, backgrounds, items with descriptions
   - Specifies dimensions, palette emphasis, reference seeds

2. **Prompt Generation** (`prompts/*.txt`)
   - Combines locked style fragments with asset descriptions
   - Ensures consistent LucasArts/Celtic aesthetic

3. **Image Generation** (`comfyui_client.py`)
   - Submits workflow to ComfyUI REST API
   - Uses IPAdapter for character consistency
   - Gracefully degrades to placeholders if offline

4. **Post-Processing** (`postprocess.py`)
   - **Backgrounds:** 8px pixelation grid
   - **Sprites/Items:** Background removal + 4px pixelation

5. **Palette Matching** (`palette_matcher.py`)
   - KDTree nearest-neighbor in RGB space
   - Enforces exactly 64 colors from `Palette.gd`

6. **Asset Export**
   - Saves to `assets/` directories
   - Updates Godot asset registry

7. **Validation** (`asset_validator.py`)
   - Checks dimensions, format, palette compliance
   - Generates HTML report

## Directory Structure

```
pipeline/
├── game_assets.yaml              # Master asset manifest
├── master_palette.png            # 64-color palette (8×8 grid)
├── master_palette.gpl            # GIMP palette format
├── requirements.txt              # Python dependencies
│
├── scripts/                      # Pipeline tools
│   ├── export_palette.py         # Palette.gd → PNG converter
│   ├── comfyui_client.py         # ComfyUI REST API wrapper
│   ├── postprocess.py            # ImageMagick + rembg pipeline
│   ├── palette_matcher.py        # Color quantization
│   ├── generate.py               # Master orchestrator
│   ├── asset_validator.py        # Quality checks
│   └── godot_integrator.py       # AssetManager registration
│
├── prompts/                      # Prompt templates
│   ├── base_style.txt            # Locked style fragments
│   ├── background_template.txt
│   ├── character_template.txt
│   ├── item_template.txt
│   └── ui_template.txt
│
├── workflows/                    # ComfyUI workflow JSON (TODO)
│   ├── background_workflow.json
│   └── character_workflow.json
│
├── reference_images/             # Seed-locked character bases
│
└── output/                       # Generation artifacts
    ├── raw/                      # Unprocessed SD output
    ├── processed/                # Post-ImageMagick
    ├── palette_matched/          # Final palette-enforced
    └── validation/               # HTML reports
```

## Configuration

### Adding New Assets

Edit `pipeline/game_assets.yaml`:

```yaml
characters:
  - id: new_character
    name: "Character Name"
    description: "Detailed visual description..."
    reference_seed: 99
    palette_emphasis:
      - geantrai_primary
      - forest_canopy
    states:
      - id: idle
        description: "Standing still..."
        facing: front
```

### Customizing Style

Edit prompt templates in `pipeline/prompts/`:
- `base_style.txt` - Core style fragments (affects all assets)
- `*_template.txt` - Type-specific prompt structure

## Scripts Reference

### export_palette.py

Extracts 64 colors from `Palette.gd` to PNG/GPL formats.

```bash
python pipeline/scripts/export_palette.py
```

**Outputs:**
- `pipeline/master_palette.png` (8×8 pixels)
- `pipeline/master_palette.gpl` (GIMP format)

### generate.py

Master orchestration script.

```bash
# Single asset
python pipeline/scripts/generate.py --asset brigid_idle_front

# All of one type
python pipeline/scripts/generate.py --type backgrounds --all

# Everything
python pipeline/scripts/generate.py --all
```

**Options:**
- `--asset <id>` - Generate specific asset
- `--type <type>` - Filter by type (characters/backgrounds/items)
- `--all` - Generate all assets
- `--config <path>` - Custom config file

### postprocess.py

Post-processing for individual images.

```bash
# Background (8px grid, no transparency)
python pipeline/scripts/postprocess.py input.png output.png --type background

# Sprite (4px grid, remove background)
python pipeline/scripts/postprocess.py input.png output.png --type sprite

# Item (same as sprite)
python pipeline/scripts/postprocess.py input.png output.png --type item
```

### palette_matcher.py

Enforce 64-color palette.

```bash
# Match to palette
python pipeline/scripts/palette_matcher.py input.png output.png --palette pipeline/master_palette.png

# Validate only
python pipeline/scripts/palette_matcher.py input.png output.png --palette pipeline/master_palette.png --validate-only
```

### asset_validator.py

Quality assurance checks.

```bash
python pipeline/scripts/asset_validator.py
```

**Checks:**
- Dimensions match YAML spec
- PNG format
- Alpha channel (sprites) vs opaque (backgrounds)
- Palette compliance (no rogue colors)
- Pixel grid alignment

**Output:** HTML report at `pipeline/output/validation/report.html`

### godot_integrator.py

Generate Godot asset registry.

```bash
python pipeline/scripts/godot_integrator.py
```

**Output:** `autoloads/asset_registry_generated.gd`

**Manual step:** Source this in `asset_manager.gd`:

```gdscript
func _ready():
    var registry = load("res://autoloads/asset_registry_generated.gd").new()
    registry._ready()  # Register all generated assets
```

## Workflow: Adding a New Character

1. **Define in YAML:**
   ```yaml
   characters:
     - id: druid_elder
       description: "Elderly druid with long white beard..."
       reference_seed: 73
       states:
         - id: idle
           description: "Standing with staff..."
   ```

2. **Generate first state (establishes visual identity):**
   ```bash
   python pipeline/scripts/generate.py --asset druid_elder_idle
   ```

3. **Review output** in `assets/sprites/druid_elder/idle.png`
   - If unsatisfactory, regenerate with different seed
   - Save approved version to `pipeline/reference_images/druid_elder_base.png`

4. **Generate remaining states** (will use reference for consistency)

5. **Update Godot registry:**
   ```bash
   python pipeline/scripts/godot_integrator.py
   ```

6. **Use in game:**
   ```gdscript
   var texture = AssetManager.get_asset("druid_elder_idle")
   sprite.texture = texture
   ```

## Troubleshooting

### ComfyUI Not Available

Pipeline works in **placeholder mode** - generates gray placeholder images. Useful for:
- Testing pipeline without ComfyUI setup
- Rapid prototyping layouts
- Offline development

### Background Removal Fails

If `rembg` not installed:
- Sprites will have backgrounds (requires manual cleanup)
- Or install: `pip install rembg`

### ImageMagick Not Found

Falls back to PIL pixelation:
- Lower quality (no Floyd-Steinberg dithering)
- Install ImageMagick for best results: `brew install imagemagick`

### Palette Compliance Errors

If generated images have colors outside the 64-color palette:
1. Check `pipeline/master_palette.png` is current
2. Re-run `export_palette.py` if `Palette.gd` changed
3. Adjust generation settings (lower detail, stronger style prompts)

## Next Steps

See `ARTPIPELINE.md` for:
- ComfyUI setup and model installation
- Workflow JSON creation
- IPAdapter configuration
- Character consistency techniques
- Scene migration from ColorRect to Sprite2D

## Status

**Phase 1: Infrastructure** ✅ Complete
- Directory structure
- Palette export
- Asset manifest
- Prompt templates
- Scripts implemented

**Phase 2: ComfyUI Integration** 🚧 Pending
- Workflow JSON files needed
- IPAdapter setup
- Model downloads

**Phase 3: Content Generation** ⏳ Ready
- Pipeline ready to use once ComfyUI configured
- Can generate placeholders now for layout testing

**Phase 4: Godot Integration** ✅ Ready
- Registry generation working
- Manual sourcing step documented
