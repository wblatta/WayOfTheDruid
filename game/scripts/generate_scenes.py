#!/usr/bin/env python3
"""
generate_scenes.py — parse # image: tags from story/main.ink,
call FAL.ai FLUX LoRA API (Book of Kells LoRA), save WebP to public/scenes/.

Usage:
    pip install fal-client pillow requests
    export FAL_KEY="your-fal-api-key"   # from fal.ai/dashboard
    python scripts/generate_scenes.py

Options:
    --dry-run           List images that would be generated, don't call API
    --only SCENE_ID     Generate a single named scene
    --blight SCENE_ID   Generate the blight (desaturated) variant of a scene
    --force             Re-generate scenes even if the WebP already exists
"""

import argparse
import json
import os
import re
import sys
from pathlib import Path

# ── Config ────────────────────────────────────────────────────────────────────

REPO_ROOT = Path(__file__).parent.parent
STORY_FILE = REPO_ROOT / "story" / "main.ink"
PROMPTS_FILE = Path(__file__).parent / "scene_prompts.json"
OUTPUT_DIR = REPO_ROOT / "public" / "scenes"

# FAL.ai FLUX LoRA endpoint
FAL_MODEL = "fal-ai/flux-lora"

# Book of Kells LoRA — loaded directly from Civitai
BOOK_OF_KELLS_LORA = {
    # Civitai URL is blocked by FAL.ai servers — download locally and re-upload
    # to fal.ai storage if you need the LoRA. Base FLUX produces good results
    # with the prompt alone; leave path empty to skip.
    "path": "",
    "scale": 1.0,
}

# Fixed seed for cross-scene visual consistency
SEED = 42

# Prompt template applied to every scene
# NOTE: no border language — the knotwork border is applied separately via apply_border.py
PROMPT_PREFIX = (
    "{scene_description}, illuminated manuscript style, Book of Kells, "
    "egg tempera painting, lapis blue gold vermillion jewel tones, "
    "vellum parchment background texture, early medieval Insular art, "
    "9th-century Irish manuscript illustration, hand-painted, "
    "not photorealistic, flat stylised figures, rich color, gold leaf accents, "
    "no border no frame no decorative border"
)

BLIGHT_SUFFIX = (
    ", monochromatic grey, desaturated, withered, lifeless, silent corruption, "
    "ash and shadow, no colour"
)

NEGATIVE_PROMPT = (
    "photorealistic, 3d render, modern, photograph, digital art, "
    "cartoon, anime, watermark, text, blurry, low quality, "
    "border, frame, decorative border, knotwork border, ornamental frame"
)

IMAGE_SIZE = {"width": 1024, "height": 576}   # ~16:9 at reasonable cost


# ── Parse image tags ──────────────────────────────────────────────────────────

def parse_image_tags(ink_path: Path) -> list[str]:
    """Return all unique image IDs referenced in # image: tags."""
    pattern = re.compile(r"#\s*image:\s*(\S+)")
    ids = []
    seen = set()
    for line in ink_path.read_text(encoding="utf-8").splitlines():
        m = pattern.search(line)
        if m:
            img_id = m.group(1).strip()
            if img_id not in seen:
                ids.append(img_id)
                seen.add(img_id)
    return ids


# ── Load prompt map ───────────────────────────────────────────────────────────

def load_prompts(prompts_path: Path) -> dict[str, str]:
    if not prompts_path.exists():
        return {}
    return json.loads(prompts_path.read_text(encoding="utf-8"))


# ── Generate via FAL.ai ───────────────────────────────────────────────────────

def generate_image(image_id: str, scene_desc: str, blight: bool = False) -> bytes:
    try:
        import fal_client
    except ImportError:
        sys.exit("ERROR: fal-client not installed. Run: pip install fal-client")

    prompt = PROMPT_PREFIX.format(scene_description=scene_desc)
    if blight:
        prompt += BLIGHT_SUFFIX

    print(f"  Prompt: {prompt[:120]}…")

    args = {
        "prompt": prompt,
        "negative_prompt": NEGATIVE_PROMPT,
        "image_size": IMAGE_SIZE,
        "num_inference_steps": 35,
        "guidance_scale": 4.0,
        "seed": SEED,
        "output_format": "jpeg",
        "num_images": 1,
    }
    if BOOK_OF_KELLS_LORA.get("path"):
        args["loras"] = [BOOK_OF_KELLS_LORA]

    result = fal_client.run(FAL_MODEL, arguments=args)

    images = result.get("images", [])
    if not images:
        raise ValueError(f"No images returned for {image_id}")

    import requests
    url = images[0]["url"]
    resp = requests.get(url, timeout=60)
    resp.raise_for_status()
    return resp.content


# ── Main ──────────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(description="Generate scene images via FAL.ai FLUX LoRA")
    parser.add_argument("--dry-run", action="store_true", help="List scenes without generating")
    parser.add_argument("--only", metavar="SCENE_ID", help="Generate one scene only")
    parser.add_argument("--blight", metavar="SCENE_ID", help="Generate blight variant of a scene")
    parser.add_argument("--force", action="store_true", help="Re-generate existing images")
    args = parser.parse_args()

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    all_ids = parse_image_tags(STORY_FILE)
    prompts = load_prompts(PROMPTS_FILE)

    if not all_ids:
        print("No # image: tags found in story/main.ink")
        return

    # Filter to a single scene if requested
    if args.only:
        all_ids = [args.only] if args.only in all_ids else []
        if not all_ids:
            sys.exit(f"ERROR: '{args.only}' not found in story/main.ink")

    # Blight variant mode
    if args.blight:
        blight_id = args.blight
        if blight_id not in prompts:
            sys.exit(f"ERROR: no prompt for '{blight_id}' in scene_prompts.json")
        scene_desc = prompts[blight_id]
        out_path = OUTPUT_DIR / f"{blight_id}_blight.jpg"
        if args.dry_run:
            print(f"[dry-run] Would generate blight variant: {out_path}")
            return
        print(f"Generating blight variant: {blight_id}…")
        data = generate_image(blight_id, scene_desc, blight=True)
        out_path.write_bytes(data)
        print(f"  Saved: {out_path}")
        return

    print(f"Found {len(all_ids)} scene(s) in story/main.ink\n")

    missing_prompts = [i for i in all_ids if i not in prompts]
    if missing_prompts:
        print("WARNING: no prompt defined for:")
        for m in missing_prompts:
            print(f"  {m}")
        print(f"\nAdd entries to {PROMPTS_FILE} and re-run.\n")

    to_generate = []
    for img_id in all_ids:
        out_path = OUTPUT_DIR / f"{img_id}.jpg"
        if out_path.exists() and not args.force:
            status = "exists"
        elif img_id not in prompts:
            status = "no prompt"
        else:
            status = "WILL GENERATE"
            to_generate.append(img_id)
        print(f"  [{status:14s}]  {img_id}")

    if args.dry_run:
        print(f"\n[dry-run] Would generate {len(to_generate)} image(s)")
        return

    if not to_generate:
        print("\nNothing to generate.")
        return

    fal_key = os.environ.get("FAL_KEY")
    if not fal_key:
        sys.exit("\nERROR: Set FAL_KEY environment variable.\n  export FAL_KEY=your-key-here")

    print(f"\nGenerating {len(to_generate)} image(s)…\n")

    errors = []
    for i, img_id in enumerate(to_generate, 1):
        scene_desc = prompts[img_id]
        out_path = OUTPUT_DIR / f"{img_id}.jpg"
        print(f"[{i}/{len(to_generate)}] {img_id}")
        try:
            data = generate_image(img_id, scene_desc)
            out_path.write_bytes(data)
            print(f"  Saved: {out_path}\n")
        except Exception as e:
            print(f"  ERROR: {e}\n")
            errors.append(img_id)

    print(f"Done. {len(to_generate) - len(errors)}/{len(to_generate)} succeeded.")
    if errors:
        print(f"Failed: {', '.join(errors)}")


if __name__ == "__main__":
    main()
