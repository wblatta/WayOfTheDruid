#!/usr/bin/env python3
"""
apply_border.py — composite _border_frame.png onto every scene image.

The border's black center becomes transparent (screen blend), so the scene
shows through while the knotwork edges sit on top.

Usage:
    pip install pillow
    python scripts/apply_border.py           # process all scenes
    python scripts/apply_border.py --preview # show first result, don't save
"""

import argparse
import sys
from pathlib import Path

try:
    from PIL import Image, ImageChops
except ImportError:
    sys.exit("ERROR: Pillow not installed. Run: pip install pillow")

SCENES_DIR = Path(__file__).parent.parent / "public" / "scenes"
BORDER_FILE = SCENES_DIR / "_border_frame.png"


def screen_blend(base: Image.Image, top: Image.Image) -> Image.Image:
    """
    Screen blend: black in `top` = fully transparent (scene shows through).
    White/colour in `top` = fully opaque (border sits on top).
    Formula: 1 - (1-a)(1-b)
    """
    base_rgb = base.convert("RGB")
    top_rgb = top.convert("RGB").resize(base_rgb.size, Image.LANCZOS)

    result = ImageChops.screen(base_rgb, top_rgb)
    return result


def apply_border(scene_path: Path, border: Image.Image, save: bool = True) -> Image.Image:
    scene = Image.open(scene_path).convert("RGB")
    border_resized = border.resize(scene.size, Image.LANCZOS)
    result = screen_blend(scene, border_resized)
    if save:
        result.save(scene_path, quality=92)
    return result


def main():
    parser = argparse.ArgumentParser(description="Apply consistent knotwork border to all scenes")
    parser.add_argument("--preview", action="store_true", help="Show first result only, don't save")
    args = parser.parse_args()

    if not BORDER_FILE.exists():
        sys.exit(f"ERROR: Border frame not found at {BORDER_FILE}\nRun generate_scenes.py first.")

    border = Image.open(BORDER_FILE).convert("RGB")

    scene_files = sorted(
        p for p in SCENES_DIR.glob("*.jpg")
        if not p.name.startswith("_")
    )

    if not scene_files:
        sys.exit("No .jpg scene files found in public/scenes/")

    print(f"Applying border to {len(scene_files)} scene(s)…\n")

    for i, scene_path in enumerate(scene_files, 1):
        save = not args.preview
        result = apply_border(scene_path, border, save=save)
        status = "saved" if save else "preview only"
        print(f"  [{i:2d}/{len(scene_files)}]  {scene_path.name}  ({status})")

        if args.preview:
            result.show()
            print("\n[preview] Showing first result. Run without --preview to apply to all.")
            return

    print(f"\nDone. All {len(scene_files)} scenes updated in place.")


if __name__ == "__main__":
    main()
