#!/usr/bin/env python3
"""
Palette matching - enforce 64-color palette on generated assets.

Uses KDTree for fast nearest-neighbor color matching in RGB space.
"""

import sys
from pathlib import Path
from typing import Tuple, Optional

try:
    from PIL import Image
    import numpy as np
    from scipy.spatial import KDTree
except ImportError as e:
    print(f"ERROR: Required package not installed: {e}")
    print("Run: pip install pillow numpy scipy")
    sys.exit(1)


def load_palette(palette_path: Path) -> np.ndarray:
    """
    Load palette colors from PNG file.

    Args:
        palette_path: Path to master_palette.png (8×8 grid)

    Returns:
        Array of shape (64, 3) with RGB values
    """
    try:
        img = Image.open(palette_path).convert('RGB')
        pixels = np.array(img)

        # Flatten to list of colors
        colors = pixels.reshape(-1, 3)

        if len(colors) != 64:
            print(f"WARNING: Expected 64 colors, got {len(colors)}")

        return colors

    except Exception as e:
        raise RuntimeError(f"Failed to load palette: {e}")


def match_to_palette(
    image_path: Path,
    palette_path: Path,
    output_path: Path,
    preserve_alpha: bool = True
) -> Tuple[bool, dict]:
    """
    Match image colors to palette using nearest-neighbor.

    Args:
        image_path: Input image to quantize
        palette_path: Path to master_palette.png
        output_path: Output image with palette-matched colors
        preserve_alpha: Keep alpha channel (for sprites)

    Returns:
        (success, stats) tuple where stats contains:
            - unique_colors_before: Original color count
            - unique_colors_after: Final color count
            - pixels_changed: Number of pixels modified
    """
    try:
        # Load palette
        palette_colors = load_palette(palette_path)

        # Build KDTree for fast nearest-neighbor lookup
        tree = KDTree(palette_colors)

        # Load input image
        img = Image.open(image_path)
        original_mode = img.mode
        has_alpha = original_mode in ('RGBA', 'LA') or (original_mode == 'P' and 'transparency' in img.info)

        # Convert to RGBA to handle all cases
        if has_alpha:
            img_rgba = img.convert('RGBA')
            alpha_channel = np.array(img_rgba)[:, :, 3]
        else:
            img_rgba = img.convert('RGB')
            alpha_channel = None

        # Get RGB data
        img_rgb = img_rgba.convert('RGB')
        rgb_array = np.array(img_rgb)
        original_shape = rgb_array.shape

        # Count unique colors before
        unique_before = len(np.unique(rgb_array.reshape(-1, 3), axis=0))

        # Flatten for processing
        pixels = rgb_array.reshape(-1, 3).astype(float)

        # Find nearest palette color for each pixel
        distances, indices = tree.query(pixels)
        matched_pixels = palette_colors[indices]

        # Count pixels changed
        pixels_changed = np.sum(np.any(pixels != matched_pixels, axis=1))

        # Reshape back to image
        result_rgb = matched_pixels.reshape(original_shape).astype(np.uint8)
        result_img = Image.fromarray(result_rgb, 'RGB')

        # Restore alpha channel if needed
        if has_alpha and preserve_alpha and alpha_channel is not None:
            result_rgba = Image.merge('RGBA', (
                result_img.split()[0],  # R
                result_img.split()[1],  # G
                result_img.split()[2],  # B
                Image.fromarray(alpha_channel, 'L')  # A
            ))
            result_img = result_rgba

        # Save result
        result_img.save(output_path, 'PNG')

        # Count unique colors after
        final_array = np.array(result_img.convert('RGB'))
        unique_after = len(np.unique(final_array.reshape(-1, 3), axis=0))

        stats = {
            'unique_colors_before': unique_before,
            'unique_colors_after': unique_after,
            'pixels_changed': int(pixels_changed),
            'total_pixels': rgb_array.shape[0] * rgb_array.shape[1]
        }

        return True, stats

    except Exception as e:
        print(f"Palette matching error: {e}")
        import traceback
        traceback.print_exc()
        return False, {}


def validate_palette_compliance(
    image_path: Path,
    palette_path: Path
) -> Tuple[bool, dict]:
    """
    Check if an image only uses colors from the palette.

    Args:
        image_path: Image to validate
        palette_path: Path to master_palette.png

    Returns:
        (compliant, info) tuple where info contains:
            - compliant: True if all colors in palette
            - unique_colors: Number of unique colors
            - rogue_colors: List of colors not in palette (if any)
    """
    try:
        # Load palette
        palette_colors = load_palette(palette_path)
        palette_set = set(map(tuple, palette_colors))

        # Load image
        img = Image.open(image_path).convert('RGB')
        pixels = np.array(img).reshape(-1, 3)

        # Find unique colors
        unique_colors = np.unique(pixels, axis=0)
        image_color_set = set(map(tuple, unique_colors))

        # Find colors not in palette
        rogue_colors = image_color_set - palette_set

        info = {
            'compliant': len(rogue_colors) == 0,
            'unique_colors': len(unique_colors),
            'rogue_colors': list(rogue_colors)[:10]  # Limit to 10 examples
        }

        return len(rogue_colors) == 0, info

    except Exception as e:
        print(f"Validation error: {e}")
        return False, {'error': str(e)}


def main():
    """CLI interface for testing."""
    import argparse

    parser = argparse.ArgumentParser(description="Match image colors to game palette")
    parser.add_argument('input', type=Path, help="Input image")
    parser.add_argument('output', type=Path, help="Output image")
    parser.add_argument('--palette', type=Path, required=True,
                        help="Path to master_palette.png")
    parser.add_argument('--validate-only', action='store_true',
                        help="Only validate, don't modify")
    parser.add_argument('--no-preserve-alpha', action='store_true',
                        help="Don't preserve alpha channel")

    args = parser.parse_args()

    if args.validate_only:
        compliant, info = validate_palette_compliance(args.input, args.palette)
        print(f"\nPalette Compliance: {'✓ PASS' if compliant else '✗ FAIL'}")
        print(f"  Unique colors: {info.get('unique_colors', 0)}")
        if not compliant:
            print(f"  Rogue colors: {info.get('rogue_colors', [])}")
        sys.exit(0 if compliant else 1)

    else:
        success, stats = match_to_palette(
            args.input,
            args.palette,
            args.output,
            preserve_alpha=not args.no_preserve_alpha
        )

        if success:
            print(f"\n✓ Palette matching complete")
            print(f"  Colors before: {stats['unique_colors_before']}")
            print(f"  Colors after: {stats['unique_colors_after']}")
            print(f"  Pixels changed: {stats['pixels_changed']} / {stats['total_pixels']}")
            print(f"  Output: {args.output}")
        else:
            print("\n✗ Palette matching failed")
            sys.exit(1)


if __name__ == "__main__":
    main()
