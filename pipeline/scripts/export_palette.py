#!/usr/bin/env python3
"""
Export the 64-color palette from Palette.gd to PNG and GPL formats.

Parses the GDScript Color() definitions and generates:
1. master_palette.png - 8×8 pixel grid (one pixel per color)
2. master_palette.gpl - GIMP palette format for external tools
"""

import re
import sys
from pathlib import Path
from typing import List, Tuple

try:
    from PIL import Image
except ImportError:
    print("ERROR: Pillow not installed. Run: pip install pillow")
    sys.exit(1)


def hex_to_rgb(hex_color: str) -> Tuple[int, int, int]:
    """Convert hex color string to RGB tuple."""
    hex_color = hex_color.lstrip('#')
    return tuple(int(hex_color[i:i+2], 16) for i in (0, 2, 4))


def parse_palette_gd(file_path: Path) -> List[Tuple[str, str]]:
    """
    Parse Palette.gd and extract all Color() definitions.

    Returns:
        List of (name, hex_code) tuples in order of appearance
    """
    content = file_path.read_text()

    # Match lines like: const GEANTRAI_PRIMARY: Color = Color("#D4A017")
    pattern = r'const\s+(\w+):\s*Color\s*=\s*Color\("(#[0-9A-Fa-f]{6})"\)'
    matches = re.findall(pattern, content)

    if not matches:
        raise ValueError(f"No Color() definitions found in {file_path}")

    return matches


def export_png(colors: List[Tuple[int, int, int]], output_path: Path):
    """Export colors as 8×8 pixel PNG grid."""
    if len(colors) != 64:
        raise ValueError(f"Expected exactly 64 colors, got {len(colors)}")

    # Create 8×8 image
    img = Image.new('RGB', (8, 8))
    pixels = img.load()

    for i, rgb in enumerate(colors):
        x = i % 8
        y = i // 8
        pixels[x, y] = rgb

    img.save(output_path, 'PNG')
    print(f"✓ Exported PNG: {output_path} ({len(colors)} colors)")


def export_gpl(colors: List[Tuple[int, int, int]], names: List[str], output_path: Path):
    """Export colors as GIMP palette (.gpl) format."""
    lines = [
        "GIMP Palette",
        "Name: Sli an Drui (64 colors)",
        "Columns: 8",
        "#",
    ]

    for rgb, name in zip(colors, names):
        r, g, b = rgb
        lines.append(f"{r:3d} {g:3d} {b:3d}  {name}")

    output_path.write_text('\n'.join(lines) + '\n')
    print(f"✓ Exported GPL: {output_path}")


def main():
    # Paths
    project_root = Path(__file__).parent.parent.parent
    palette_gd = project_root / "src/core/palette.gd"
    output_dir = project_root / "pipeline"

    if not palette_gd.exists():
        print(f"ERROR: Palette file not found: {palette_gd}")
        sys.exit(1)

    # Parse palette
    print(f"Parsing {palette_gd}...")
    color_defs = parse_palette_gd(palette_gd)

    print(f"Found {len(color_defs)} color definitions")

    if len(color_defs) != 64:
        print(f"WARNING: Expected 64 colors, found {len(color_defs)}")
        print("First few colors:", color_defs[:5])
        print("Last few colors:", color_defs[-5:])

        if len(color_defs) < 64:
            print("ERROR: Insufficient colors for 64-color palette")
            sys.exit(1)
        else:
            print(f"Using first 64 colors only")
            color_defs = color_defs[:64]

    # Convert to RGB
    names = [name for name, _ in color_defs]
    rgb_colors = [hex_to_rgb(hex_code) for _, hex_code in color_defs]

    # Check for duplicates
    unique_colors = set(rgb_colors)
    if len(unique_colors) != len(rgb_colors):
        print(f"WARNING: Found {len(rgb_colors) - len(unique_colors)} duplicate colors")

    # Export files
    output_dir.mkdir(parents=True, exist_ok=True)

    png_path = output_dir / "master_palette.png"
    gpl_path = output_dir / "master_palette.gpl"

    export_png(rgb_colors, png_path)
    export_gpl(rgb_colors, names, gpl_path)

    print(f"\n✓ Palette export complete!")
    print(f"  PNG: {png_path}")
    print(f"  GPL: {gpl_path}")
    print(f"  Colors: {len(rgb_colors)} total, {len(unique_colors)} unique")


if __name__ == "__main__":
    main()
