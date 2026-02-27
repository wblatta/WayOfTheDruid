#!/usr/bin/env python3
"""
Post-processing pipeline for AI-generated art.

Handles:
- Pixelation using ImageMagick
- Background removal using rembg
- Format conversions
"""

import io
import subprocess
import sys
from pathlib import Path
from typing import Optional

try:
    from PIL import Image
except ImportError:
    print("ERROR: Pillow not installed. Run: pip install pillow")
    sys.exit(1)

try:
    from rembg import remove
    REMBG_AVAILABLE = True
except ImportError:
    print("WARNING: rembg not installed. Background removal will be skipped.")
    print("Install with: pip install rembg")
    REMBG_AVAILABLE = False


# ImageMagick command (try common locations)
MAGICK_CMD = None
for cmd in ['/opt/homebrew/bin/magick', '/usr/local/bin/magick', 'magick']:
    try:
        subprocess.run([cmd, '--version'], capture_output=True, check=True)
        MAGICK_CMD = cmd
        break
    except (FileNotFoundError, subprocess.CalledProcessError):
        continue

if MAGICK_CMD is None:
    print("WARNING: ImageMagick not found. Pixelation will use PIL fallback.")


def pixelate_imagemagick(
    input_path: Path,
    output_path: Path,
    pixel_size: int = 8,
    dither: bool = True
) -> bool:
    """
    Pixelate image using ImageMagick for highest quality.

    Args:
        input_path: Source image
        output_path: Destination image
        pixel_size: Pixel grid size (8 for backgrounds, 4 for sprites)
        dither: Apply Floyd-Steinberg dithering

    Returns:
        True if successful
    """
    if MAGICK_CMD is None:
        return False

    try:
        # Read original dimensions
        img = Image.open(input_path)
        width, height = img.size
        img.close()

        # Calculate downscale/upscale factors
        small_width = width // pixel_size
        small_height = height // pixel_size

        # Build ImageMagick command
        cmd = [
            MAGICK_CMD,
            str(input_path),
            '-scale', f'{small_width}x{small_height}',  # Downscale
            '-scale', f'{width}x{height}',              # Upscale (crisp pixels)
        ]

        if dither:
            cmd.extend(['-dither', 'FloydSteinberg'])

        # Reduce colors slightly to enhance pixel art look
        cmd.extend(['-colors', '256'])
        cmd.append(str(output_path))

        subprocess.run(cmd, check=True, capture_output=True)
        return True

    except subprocess.CalledProcessError as e:
        print(f"ImageMagick error: {e.stderr.decode()}")
        return False


def pixelate_pil(
    input_path: Path,
    output_path: Path,
    pixel_size: int = 8
) -> bool:
    """
    Pixelate image using PIL (fallback if ImageMagick unavailable).

    Args:
        input_path: Source image
        output_path: Destination image
        pixel_size: Pixel grid size

    Returns:
        True if successful
    """
    try:
        img = Image.open(input_path)
        width, height = img.size

        # Preserve alpha channel
        mode = img.mode
        has_alpha = mode in ('RGBA', 'LA') or (mode == 'P' and 'transparency' in img.info)

        # Downscale
        small_width = max(1, width // pixel_size)
        small_height = max(1, height // pixel_size)
        small = img.resize((small_width, small_height), Image.Resampling.NEAREST)

        # Upscale (crisp pixels)
        pixelated = small.resize((width, height), Image.Resampling.NEAREST)

        # Save
        if has_alpha:
            pixelated.save(output_path, 'PNG')
        else:
            pixelated.save(output_path, 'PNG')

        return True

    except Exception as e:
        print(f"PIL pixelation error: {e}")
        return False


def remove_background(input_path: Path, output_path: Path) -> bool:
    """
    Remove background from image using rembg.

    Args:
        input_path: Source image
        output_path: Output PNG with transparency

    Returns:
        True if successful
    """
    if not REMBG_AVAILABLE:
        print("Skipping background removal (rembg not installed)")
        # Just copy the file
        import shutil
        shutil.copy(input_path, output_path)
        return True

    try:
        with open(input_path, 'rb') as f:
            input_data = f.read()

        output_data = remove(input_data)

        with open(output_path, 'wb') as f:
            f.write(output_data)

        return True

    except Exception as e:
        print(f"Background removal error: {e}")
        return False


def postprocess_background(
    input_path: Path,
    output_path: Path,
    pixel_size: int = 8
) -> bool:
    """
    Post-process background image: pixelate only.

    Args:
        input_path: Raw SD output
        output_path: Final processed image
        pixel_size: Pixel grid size (default 8)

    Returns:
        True if successful
    """
    print(f"Processing background: {input_path.name}")

    # Pixelate
    if MAGICK_CMD:
        success = pixelate_imagemagick(input_path, output_path, pixel_size, dither=True)
    else:
        success = pixelate_pil(input_path, output_path, pixel_size)

    if success:
        print(f"  ✓ Pixelated to {pixel_size}px grid")
    else:
        print(f"  ✗ Pixelation failed")

    return success


def postprocess_sprite(
    input_path: Path,
    output_path: Path,
    pixel_size: int = 4,
    remove_bg: bool = True
) -> bool:
    """
    Post-process character sprite or item: remove background, then pixelate.

    Args:
        input_path: Raw SD output
        output_path: Final processed PNG with alpha
        pixel_size: Pixel grid size (default 4)
        remove_bg: Whether to remove background

    Returns:
        True if successful
    """
    print(f"Processing sprite: {input_path.name}")

    # Create temp file for intermediate step
    temp_path = output_path.parent / f"_temp_{output_path.name}"

    # Step 1: Remove background
    if remove_bg:
        if not remove_background(input_path, temp_path):
            return False
        print(f"  ✓ Background removed")
        next_input = temp_path
    else:
        next_input = input_path

    # Step 2: Pixelate
    if MAGICK_CMD:
        success = pixelate_imagemagick(next_input, output_path, pixel_size, dither=False)
    else:
        success = pixelate_pil(next_input, output_path, pixel_size)

    # Cleanup temp file
    if temp_path.exists():
        temp_path.unlink()

    if success:
        print(f"  ✓ Pixelated to {pixel_size}px grid")
    else:
        print(f"  ✗ Pixelation failed")

    return success


def postprocess_item(
    input_path: Path,
    output_path: Path,
    pixel_size: int = 4
) -> bool:
    """
    Post-process item: same as sprite processing.

    Args:
        input_path: Raw SD output
        output_path: Final processed PNG with alpha
        pixel_size: Pixel grid size (default 4)

    Returns:
        True if successful
    """
    return postprocess_sprite(input_path, output_path, pixel_size, remove_bg=True)


def main():
    """CLI interface for testing."""
    import argparse

    parser = argparse.ArgumentParser(description="Post-process AI-generated art")
    parser.add_argument('input', type=Path, help="Input image")
    parser.add_argument('output', type=Path, help="Output image")
    parser.add_argument('--type', choices=['background', 'sprite', 'item'],
                        default='sprite', help="Asset type")
    parser.add_argument('--pixel-size', type=int, default=None,
                        help="Pixel grid size (default: 8 for bg, 4 for sprites)")
    parser.add_argument('--no-remove-bg', action='store_true',
                        help="Skip background removal for sprites")

    args = parser.parse_args()

    # Set default pixel size
    if args.pixel_size is None:
        args.pixel_size = 8 if args.type == 'background' else 4

    # Process
    if args.type == 'background':
        success = postprocess_background(args.input, args.output, args.pixel_size)
    elif args.type == 'sprite':
        success = postprocess_sprite(args.input, args.output, args.pixel_size,
                                     remove_bg=not args.no_remove_bg)
    else:  # item
        success = postprocess_item(args.input, args.output, args.pixel_size)

    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()
