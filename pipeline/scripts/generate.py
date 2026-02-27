#!/usr/bin/env python3
"""
Master orchestration script for AI art generation pipeline.

Usage:
    python generate.py --asset brigid_idle_front
    python generate.py --type backgrounds --all
    python generate.py --validate-only
"""

import argparse
import sys
from pathlib import Path
from typing import Dict, Any, List, Optional

try:
    import yaml
    from PIL import Image
except ImportError as e:
    print(f"ERROR: Required package not installed: {e}")
    print("Run: pip install pyyaml pillow")
    sys.exit(1)

# Import our pipeline modules
try:
    from comfyui_client import ComfyUIClient
    from postprocess import postprocess_background, postprocess_sprite, postprocess_item
    from palette_matcher import match_to_palette
except ImportError:
    # Try adding scripts dir to path
    scripts_dir = Path(__file__).parent
    sys.path.insert(0, str(scripts_dir))
    from comfyui_client import ComfyUIClient
    from postprocess import postprocess_background, postprocess_sprite, postprocess_item
    from palette_matcher import match_to_palette


class ArtPipeline:
    """Main art generation pipeline orchestrator."""

    def __init__(self, config_path: Path):
        self.project_root = config_path.parent.parent
        self.config = self._load_config(config_path)
        self.palette_path = self.project_root / self.config['palette_path']
        self.comfyui = ComfyUIClient()
        self.comfyui_available = False

        # Check ComfyUI availability
        print("Checking ComfyUI server...")
        if self.comfyui.is_available():
            print("✓ ComfyUI server available")
            self.comfyui_available = True
        else:
            print("⚠ ComfyUI server not available - will use cached/placeholder mode")

    def _load_config(self, config_path: Path) -> Dict[str, Any]:
        """Load game_assets.yaml configuration."""
        try:
            with open(config_path, 'r') as f:
                return yaml.safe_load(f)
        except Exception as e:
            print(f"ERROR: Failed to load config: {e}")
            sys.exit(1)

    def _load_prompt_template(self, template_name: str) -> str:
        """Load prompt template from prompts directory."""
        template_path = self.project_root / "pipeline" / "prompts" / f"{template_name}.txt"
        if not template_path.exists():
            raise FileNotFoundError(f"Template not found: {template_path}")
        return template_path.read_text().strip()

    def _build_prompt(self, asset_type: str, asset_data: Dict[str, Any]) -> str:
        """Build complete prompt from template and asset data."""
        # Load base style
        base_style = self._load_prompt_template("base_style")

        # Load type-specific template
        template = self._load_prompt_template(f"{asset_type}_template")

        # Prepare substitution variables
        variables = {
            'description': asset_data.get('description', ''),
            'base_style': base_style,
            'time_of_day': asset_data.get('time_of_day', 'day'),
            'strain_mood': asset_data.get('strain_mood', 'geantrai'),
            'facing': asset_data.get('facing', 'front'),
        }

        # Substitute variables
        prompt = template
        for key, value in variables.items():
            prompt = prompt.replace(f'{{{key}}}', str(value))

        return prompt

    def generate_character_state(
        self,
        character: Dict[str, Any],
        state: Dict[str, Any]
    ) -> bool:
        """Generate a single character state (pose)."""
        char_id = character['id']
        state_id = state['id']
        full_id = f"{char_id}_{state_id}"

        print(f"\n{'='*60}")
        print(f"Generating: {full_id}")
        print(f"{'='*60}")

        # Build paths
        output_dir = self.project_root / self.config['output_paths']['characters'].format(character_id=char_id)
        output_dir.mkdir(parents=True, exist_ok=True)

        raw_path = self.project_root / "pipeline/output/raw" / f"{full_id}.png"
        processed_path = self.project_root / "pipeline/output/processed" / f"{full_id}.png"
        final_path = self.project_root / "pipeline/output/palette_matched" / f"{full_id}.png"
        asset_path = output_dir / f"{state_id}.png"

        # Create output directories
        for path in [raw_path, processed_path, final_path]:
            path.parent.mkdir(parents=True, exist_ok=True)

        # Check if we should skip (file exists)
        if asset_path.exists():
            print(f"⊘ Already exists: {asset_path}")
            return True

        # Build prompt
        prompt_data = {
            'description': f"{character['description']}, {state['description']}",
            'facing': state.get('facing', 'front'),
        }
        prompt = self._build_prompt('character', prompt_data)
        print(f"Prompt: {prompt[:100]}...")

        # Generate with ComfyUI (or use placeholder)
        if self.comfyui_available:
            print("⚠ ComfyUI generation not yet implemented (needs workflow JSON)")
            print("  Creating placeholder...")
            self._create_placeholder(raw_path, (128, 192), 'character', char_id, state_id)
        else:
            print("Creating placeholder (ComfyUI offline)...")
            self._create_placeholder(raw_path, (128, 192), 'character', char_id, state_id)

        # Post-process: remove background + pixelate
        print("Post-processing...")
        if not postprocess_sprite(raw_path, processed_path, pixel_size=4):
            print("✗ Post-processing failed")
            return False

        # Palette match
        print("Matching to palette...")
        success, stats = match_to_palette(processed_path, self.palette_path, final_path)
        if not success:
            print("✗ Palette matching failed")
            return False

        print(f"  Colors: {stats['unique_colors_before']} → {stats['unique_colors_after']}")

        # Copy to assets directory
        import shutil
        shutil.copy(final_path, asset_path)
        print(f"✓ Saved: {asset_path}")

        return True

    def generate_background(self, background: Dict[str, Any]) -> bool:
        """Generate a background scene."""
        bg_id = background['id']

        print(f"\n{'='*60}")
        print(f"Generating: {bg_id} (background)")
        print(f"{'='*60}")

        # Build paths
        output_dir = self.project_root / self.config['output_paths']['backgrounds']
        output_dir.mkdir(parents=True, exist_ok=True)

        raw_path = self.project_root / "pipeline/output/raw" / f"{bg_id}.png"
        processed_path = self.project_root / "pipeline/output/processed" / f"{bg_id}.png"
        final_path = self.project_root / "pipeline/output/palette_matched" / f"{bg_id}.png"
        asset_path = output_dir / f"{bg_id}.png"

        # Create output directories
        for path in [raw_path, processed_path, final_path]:
            path.parent.mkdir(parents=True, exist_ok=True)

        # Check if we should skip
        if asset_path.exists():
            print(f"⊘ Already exists: {asset_path}")
            return True

        # Build prompt
        prompt = self._build_prompt('background', background)
        print(f"Prompt: {prompt[:100]}...")

        # Generate
        if self.comfyui_available:
            print("⚠ ComfyUI generation not yet implemented (needs workflow JSON)")
            print("  Creating placeholder...")
            self._create_placeholder(raw_path, (1280, 720), 'background', bg_id)
        else:
            print("Creating placeholder (ComfyUI offline)...")
            self._create_placeholder(raw_path, (1280, 720), 'background', bg_id)

        # Post-process: pixelate only
        print("Post-processing...")
        if not postprocess_background(raw_path, processed_path, pixel_size=8):
            print("✗ Post-processing failed")
            return False

        # Palette match
        print("Matching to palette...")
        success, stats = match_to_palette(processed_path, self.palette_path, final_path, preserve_alpha=False)
        if not success:
            print("✗ Palette matching failed")
            return False

        print(f"  Colors: {stats['unique_colors_before']} → {stats['unique_colors_after']}")

        # Copy to assets directory
        import shutil
        shutil.copy(final_path, asset_path)
        print(f"✓ Saved: {asset_path}")

        return True

    def generate_item(self, item: Dict[str, Any]) -> bool:
        """Generate an item sprite."""
        item_id = item['id']

        print(f"\n{'='*60}")
        print(f"Generating: {item_id} (item)")
        print(f"{'='*60}")

        # Build paths
        output_dir = self.project_root / self.config['output_paths']['items']
        output_dir.mkdir(parents=True, exist_ok=True)

        raw_path = self.project_root / "pipeline/output/raw" / f"{item_id}.png"
        processed_path = self.project_root / "pipeline/output/processed" / f"{item_id}.png"
        final_path = self.project_root / "pipeline/output/palette_matched" / f"{item_id}.png"
        asset_path = output_dir / f"{item_id}.png"

        # Create output directories
        for path in [raw_path, processed_path, final_path]:
            path.parent.mkdir(parents=True, exist_ok=True)

        # Check if we should skip
        if asset_path.exists():
            print(f"⊘ Already exists: {asset_path}")
            return True

        # Build prompt
        prompt = self._build_prompt('item', item)
        print(f"Prompt: {prompt[:100]}...")

        # Generate
        size = item.get('size', [64, 64])
        if self.comfyui_available:
            print("⚠ ComfyUI generation not yet implemented (needs workflow JSON)")
            print("  Creating placeholder...")
            self._create_placeholder(raw_path, tuple(size), 'item', item_id)
        else:
            print("Creating placeholder (ComfyUI offline)...")
            self._create_placeholder(raw_path, tuple(size), 'item', item_id)

        # Post-process
        print("Post-processing...")
        if not postprocess_item(raw_path, processed_path, pixel_size=4):
            print("✗ Post-processing failed")
            return False

        # Palette match
        print("Matching to palette...")
        success, stats = match_to_palette(processed_path, self.palette_path, final_path)
        if not success:
            print("✗ Palette matching failed")
            return False

        print(f"  Colors: {stats['unique_colors_before']} → {stats['unique_colors_after']}")

        # Copy to assets directory
        import shutil
        shutil.copy(final_path, asset_path)
        print(f"✓ Saved: {asset_path}")

        return True

    def generate_creature(self, creature: Dict[str, Any]) -> bool:
        """Generate a creature sprite."""
        creature_id = creature['id']

        print(f"\n{'='*60}")
        print(f"Generating: {creature_id} (creature)")
        print(f"{'='*60}")

        # Build paths
        output_dir = self.project_root / "assets/sprites/creatures"
        output_dir.mkdir(parents=True, exist_ok=True)

        raw_path = self.project_root / "pipeline/output/raw" / f"{creature_id}.png"
        processed_path = self.project_root / "pipeline/output/processed" / f"{creature_id}.png"
        final_path = self.project_root / "pipeline/output/palette_matched" / f"{creature_id}.png"
        asset_path = output_dir / f"{creature_id}.png"

        # Create output directories
        for path in [raw_path, processed_path, final_path]:
            path.parent.mkdir(parents=True, exist_ok=True)

        # Check if we should skip
        if asset_path.exists():
            print(f"⊘ Already exists: {asset_path}")
            return True

        # Build prompt
        prompt = self._build_prompt('item', creature)  # Reuse item template for now
        print(f"Prompt: {prompt[:100]}...")

        # Generate
        size = creature.get('size', [96, 96])
        if self.comfyui_available:
            print("⚠ ComfyUI generation not yet implemented (needs workflow JSON)")
            print("  Creating placeholder...")
            self._create_placeholder(raw_path, tuple(size), 'creature', creature_id)
        else:
            print("Creating placeholder (ComfyUI offline)...")
            self._create_placeholder(raw_path, tuple(size), 'creature', creature_id)

        # Post-process
        print("Post-processing...")
        if not postprocess_item(raw_path, processed_path, pixel_size=4):
            print("✗ Post-processing failed")
            return False

        # Palette match
        print("Matching to palette...")
        success, stats = match_to_palette(processed_path, self.palette_path, final_path)
        if not success:
            print("✗ Palette matching failed")
            return False

        print(f"  Colors: {stats['unique_colors_before']} → {stats['unique_colors_after']}")

        # Copy to assets directory
        import shutil
        shutil.copy(final_path, asset_path)
        print(f"✓ Saved: {asset_path}")

        return True

    def _create_placeholder(self, path: Path, size: tuple, asset_type: str = 'generic',
                           name: str = '', state: str = ''):
        """Create an enhanced placeholder image."""
        from placeholder_art import create_enhanced_placeholder

        img = create_enhanced_placeholder(asset_type, name, size, self.palette_path, state)
        img.save(path, 'PNG')


def main():
    parser = argparse.ArgumentParser(description="AI Art Generation Pipeline")
    parser.add_argument('--asset', help="Generate specific asset (e.g., 'brigid_idle_front')")
    parser.add_argument('--type', choices=['characters', 'backgrounds', 'items', 'creatures'],
                        help="Asset type to generate")
    parser.add_argument('--all', action='store_true', help="Generate all assets of type")
    parser.add_argument('--config', type=Path,
                        default=Path(__file__).parent.parent / "game_assets.yaml",
                        help="Path to game_assets.yaml")
    parser.add_argument('--validate-only', action='store_true',
                        help="Validate existing assets only")

    args = parser.parse_args()

    if not args.config.exists():
        print(f"ERROR: Config file not found: {args.config}")
        sys.exit(1)

    # Initialize pipeline
    pipeline = ArtPipeline(args.config)

    # Generate assets
    if args.validate_only:
        print("⚠ Validation not yet implemented")
        return

    success_count = 0
    total_count = 0

    # Generate all backgrounds
    if args.type == 'backgrounds' or args.all:
        for bg in pipeline.config.get('backgrounds', []):
            total_count += 1
            if pipeline.generate_background(bg):
                success_count += 1

    # Generate all characters
    if args.type == 'characters' or args.all:
        for char in pipeline.config.get('characters', []):
            for state in char.get('states', []):
                total_count += 1
                if pipeline.generate_character_state(char, state):
                    success_count += 1

    # Generate all items
    if args.type == 'items' or args.all:
        for item in pipeline.config.get('items', []):
            total_count += 1
            if pipeline.generate_item(item):
                success_count += 1

    # Generate all creatures
    if args.type == 'creatures' or args.all:
        for creature in pipeline.config.get('creatures', []):
            total_count += 1
            if pipeline.generate_creature(creature):
                success_count += 1

    # Single asset generation
    if args.asset:
        # Try to find the asset
        asset_found = False

        # Check characters
        for char in pipeline.config.get('characters', []):
            for state in char.get('states', []):
                full_id = f"{char['id']}_{state['id']}"
                if full_id == args.asset or state['id'] == args.asset:
                    total_count += 1
                    if pipeline.generate_character_state(char, state):
                        success_count += 1
                    asset_found = True
                    break
            if asset_found:
                break

        # Check backgrounds
        if not asset_found:
            for bg in pipeline.config.get('backgrounds', []):
                if bg['id'] == args.asset:
                    total_count += 1
                    if pipeline.generate_background(bg):
                        success_count += 1
                    asset_found = True
                    break

        # Check items
        if not asset_found:
            for item in pipeline.config.get('items', []):
                if item['id'] == args.asset:
                    total_count += 1
                    if pipeline.generate_item(item):
                        success_count += 1
                    asset_found = True
                    break

        if not asset_found:
            print(f"ERROR: Asset '{args.asset}' not found in config")
            sys.exit(1)

    # Summary
    print(f"\n{'='*60}")
    print(f"Pipeline Complete: {success_count}/{total_count} assets generated")
    print(f"{'='*60}")


if __name__ == "__main__":
    main()
