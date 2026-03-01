#!/usr/bin/env python3
"""
make_placeholders.py — create solid-colour WebP placeholder images for every
# image: tag in story/main.ink. No external API needed.

Usage:
    pip install pillow
    python scripts/make_placeholders.py

Replaces real scene images only if they don't already exist.
"""

import json
import re
from pathlib import Path

try:
    from PIL import Image
except ImportError:
    import sys
    sys.exit("ERROR: Pillow not installed. Run: pip install pillow")

REPO_ROOT = Path(__file__).parent.parent
STORY_FILE = REPO_ROOT / "story" / "main.ink"
OUTPUT_DIR = REPO_ROOT / "public" / "scenes"

# Strain → representative background colour
STRAIN_COLORS = {
    "geantrai": (42, 28, 0),       # warm gold-brown
    "goltrai":  (10, 15, 26),      # cold blue-slate
    "suantrai": (20, 10, 31),      # deep violet
    "blight":   (12, 12, 12),      # near-black
}
DEFAULT_COLOR = (10, 10, 15)

# Match image IDs to strains by keyword heuristic (for placeholder colour)
def guess_strain(image_id: str) -> tuple:
    if "blight" in image_id:
        return STRAIN_COLORS["blight"]
    if any(k in image_id for k in ["harp", "clearing", "creature", "settlement"]):
        return STRAIN_COLORS["geantrai"]
    if any(k in image_id for k in ["river", "healer", "vision"]):
        return STRAIN_COLORS["goltrai"]
    if any(k in image_id for k in ["stone", "ridge", "path", "forest"]):
        return STRAIN_COLORS["suantrai"]
    return DEFAULT_COLOR


def parse_image_tags(ink_path: Path) -> list[str]:
    pattern = re.compile(r"#\s*image:\s*(\S+)")
    ids, seen = [], set()
    for line in ink_path.read_text(encoding="utf-8").splitlines():
        m = pattern.search(line)
        if m:
            img_id = m.group(1).strip()
            if img_id not in seen:
                ids.append(img_id)
                seen.add(img_id)
    return ids


def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    ids = parse_image_tags(STORY_FILE)
    print(f"Creating {len(ids)} placeholder image(s) in {OUTPUT_DIR}/")

    for img_id in ids:
        out_path = OUTPUT_DIR / f"{img_id}.webp"
        if out_path.exists():
            print(f"  skip  {img_id}.webp (already exists)")
            continue
        color = guess_strain(img_id)
        img = Image.new("RGB", (1024, 576), color)
        img.save(out_path, "WEBP", quality=60)
        print(f"  made  {img_id}.webp  {color}")

    print("Done.")


if __name__ == "__main__":
    main()
