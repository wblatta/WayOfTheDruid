#!/usr/bin/env python3
"""Enhanced placeholder art generator using the game's 64-color palette."""

from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
from typing import Tuple
import random


class PlaceholderGenerator:
    """Generate visually distinct placeholder art for different asset types."""

    def __init__(self, palette_path: Path):
        """Load the 64-color palette."""
        self.palette_colors = self._load_palette(palette_path)

        # Ensure we have at least 64 colors by repeating if necessary
        while len(self.palette_colors) < 64:
            self.palette_colors.extend(self.palette_colors)
        self.palette_colors = self.palette_colors[:64]

        # Categorize palette colors by type
        self.bg_colors = self.palette_colors[0:16]  # Sky, forest, earth tones
        self.character_colors = self.palette_colors[16:32]  # Warm, skin, cloth
        self.creature_colors = self.palette_colors[32:48]  # Natural, fur, scale
        self.item_colors = self.palette_colors[48:64]  # Bright accents, magic

    def _load_palette(self, palette_path: Path) -> list:
        """Load colors from palette PNG (8×8 grid)."""
        if not palette_path.exists():
            # Fallback palette
            return [(128, 128, 128)] * 64

        img = Image.open(palette_path).convert('RGB')
        pixels = list(img.getdata())
        return pixels[:64]  # Ensure exactly 64 colors

    def create_background(self, size: Tuple[int, int], name: str) -> Image.Image:
        """Create a placeholder background with landscape elements."""
        img = Image.new('RGBA', size, self.bg_colors[0])  # Sky color
        draw = ImageDraw.Draw(img)

        # Horizon line
        horizon = size[1] * 2 // 3
        draw.rectangle([(0, horizon), size], fill=self.bg_colors[8])  # Ground

        # Simple tree silhouettes
        for i in range(3):
            x = size[0] * (i + 1) // 4
            trunk_width = 8
            tree_height = 60
            draw.rectangle(
                [(x - trunk_width//2, horizon - tree_height),
                 (x + trunk_width//2, horizon)],
                fill=self.bg_colors[12]  # Tree trunk
            )
            # Tree canopy
            draw.ellipse(
                [(x - 30, horizon - tree_height - 40),
                 (x + 30, horizon - tree_height + 10)],
                fill=self.bg_colors[10]  # Foliage
            )

        # Label
        self._add_label(draw, size, name, self.bg_colors[15])

        return img

    def create_character(self, size: Tuple[int, int], name: str, state: str) -> Image.Image:
        """Create a placeholder character sprite with simple humanoid form."""
        img = Image.new('RGBA', size, (0, 0, 0, 0))  # Transparent
        draw = ImageDraw.Draw(img)

        cx = size[0] // 2

        # Head
        head_y = 30
        head_radius = 20
        draw.ellipse(
            [(cx - head_radius, head_y - head_radius),
             (cx + head_radius, head_y + head_radius)],
            fill=self.character_colors[4]  # Skin tone
        )

        # Hair
        draw.arc(
            [(cx - head_radius, head_y - head_radius - 5),
             (cx + head_radius, head_y + head_radius - 5)],
            0, 180,
            fill=self.character_colors[12],  # Hair color
            width=8
        )

        # Body
        body_top = head_y + head_radius
        body_height = 60
        body_width = 30
        draw.rectangle(
            [(cx - body_width//2, body_top),
             (cx + body_width//2, body_top + body_height)],
            fill=self.character_colors[8]  # Tunic
        )

        # Arms
        arm_y = body_top + 10
        if 'walk' in state:
            # Swinging arms
            draw.line([(cx - body_width//2, arm_y), (cx - 45, arm_y + 30)],
                     fill=self.character_colors[8], width=6)
            draw.line([(cx + body_width//2, arm_y), (cx + 35, arm_y + 20)],
                     fill=self.character_colors[8], width=6)
        else:
            # Resting arms
            draw.line([(cx - body_width//2, arm_y), (cx - 40, arm_y + 40)],
                     fill=self.character_colors[8], width=6)
            draw.line([(cx + body_width//2, arm_y), (cx + 40, arm_y + 40)],
                     fill=self.character_colors[8], width=6)

        # Legs
        leg_top = body_top + body_height
        if 'walk' in state:
            # Walking stride
            draw.rectangle([(cx - 12, leg_top), (cx - 4, leg_top + 50)],
                          fill=self.character_colors[6])
            draw.rectangle([(cx + 4, leg_top), (cx + 12, leg_top + 60)],
                          fill=self.character_colors[6])
        else:
            # Standing
            draw.rectangle([(cx - 12, leg_top), (cx - 4, leg_top + 55)],
                          fill=self.character_colors[6])
            draw.rectangle([(cx + 4, leg_top), (cx + 12, leg_top + 55)],
                          fill=self.character_colors[6])

        # Staff for special states
        if 'play' in state or 'interact' in state:
            draw.line([(cx + 25, 50), (cx + 25, 150)],
                     fill=self.character_colors[14], width=4)

        # Label
        self._add_label(draw, size, f"{name}\n{state}", self.character_colors[15])

        return img

    def create_creature(self, size: Tuple[int, int], name: str) -> Image.Image:
        """Create a placeholder creature with animal silhouette."""
        img = Image.new('RGBA', size, (0, 0, 0, 0))  # Transparent
        draw = ImageDraw.Draw(img)

        cx = size[0] // 2
        cy = size[1] // 2

        # Simple animal body shapes based on name
        if any(x in name for x in ['bee', 'crow', 'eagle', 'owl', 'crane']):
            # Bird/flying creature
            # Body
            draw.ellipse([(cx - 20, cy - 15), (cx + 20, cy + 15)],
                        fill=self.creature_colors[random.randint(0, min(7, len(self.creature_colors)-1))])
            # Wings
            draw.ellipse([(cx - 40, cy - 10), (cx - 10, cy + 10)],
                        fill=self.creature_colors[random.randint(0, 15)])
            draw.ellipse([(cx + 10, cy - 10), (cx + 40, cy + 10)],
                        fill=self.creature_colors[random.randint(0, 15)])

        elif any(x in name for x in ['wolf', 'fox', 'hare', 'wolfhound']):
            # Four-legged mammal
            # Body
            draw.ellipse([(cx - 25, cy - 15), (cx + 25, cy + 15)],
                        fill=self.creature_colors[random.randint(0, 15)])
            # Head
            draw.ellipse([(cx + 20, cy - 20), (cx + 35, cy - 5)],
                        fill=self.creature_colors[random.randint(0, 15)])
            # Legs
            for offset in [-15, -5, 5, 15]:
                draw.rectangle([(cx + offset, cy + 10), (cx + offset + 4, cy + 25)],
                              fill=self.creature_colors[random.randint(0, 15)])

        elif any(x in name for x in ['bear', 'boar', 'stag', 'bull']):
            # Large four-legged
            # Body (larger)
            draw.ellipse([(cx - 30, cy - 20), (cx + 30, cy + 20)],
                        fill=self.creature_colors[random.randint(0, 15)])
            # Head
            draw.ellipse([(cx + 25, cy - 25), (cx + 45, cy)],
                        fill=self.creature_colors[random.randint(0, 15)])
            # Legs (thicker)
            for offset in [-20, -7, 7, 20]:
                draw.rectangle([(cx + offset, cy + 15), (cx + offset + 6, cy + 35)],
                              fill=self.creature_colors[random.randint(0, 15)])

        elif 'dragon' in name:
            # Serpentine dragon
            # Body coils
            for i in range(3):
                y_offset = i * 15
                draw.ellipse([(cx - 25, cy - 20 + y_offset), (cx + 25, cy + y_offset)],
                           fill=self.creature_colors[8])
            # Head
            draw.ellipse([(cx - 20, cy - 40), (cx + 20, cy - 20)],
                        fill=self.creature_colors[10])
            # Wings
            draw.polygon([(cx - 30, cy - 10), (cx - 50, cy - 30), (cx - 35, cy + 10)],
                        fill=self.creature_colors[12])
            draw.polygon([(cx + 30, cy - 10), (cx + 50, cy - 30), (cx + 35, cy + 10)],
                        fill=self.creature_colors[12])

        elif 'snake' in name:
            # Serpentine
            points = []
            for i in range(0, size[1] - 10, 10):
                x_offset = 15 * (i % 2)
                points.append((cx - 15 + x_offset, i))
                points.append((cx + 15 + x_offset, i + 5))
            for i in range(len(points) - 1):
                draw.line([points[i], points[i + 1]],
                         fill=self.creature_colors[3], width=8)

        elif 'salmon' in name:
            # Fish
            draw.ellipse([(cx - 30, cy - 10), (cx + 30, cy + 10)],
                        fill=self.creature_colors[6])
            # Tail
            draw.polygon([(cx - 30, cy - 5), (cx - 45, cy - 15), (cx - 45, cy + 15), (cx - 30, cy + 5)],
                        fill=self.creature_colors[7])

        elif 'mare' in name or 'white_mare' in name:
            # Horse
            # Body
            draw.ellipse([(cx - 25, cy - 15), (cx + 25, cy + 15)],
                        fill=self.creature_colors[14])
            # Head/neck
            draw.ellipse([(cx + 20, cy - 25), (cx + 35, cy - 5)],
                        fill=self.creature_colors[14])
            # Legs
            for offset in [-15, -5, 5, 15]:
                draw.rectangle([(cx + offset, cy + 10), (cx + offset + 4, cy + 30)],
                              fill=self.creature_colors[14])
            # Mane
            draw.arc([(cx + 15, cy - 30), (cx + 35, cy - 10)],
                    0, 180, fill=self.creature_colors[15], width=3)
        else:
            # Generic creature
            draw.ellipse([(cx - 20, cy - 20), (cx + 20, cy + 20)],
                        fill=self.creature_colors[0])

        # Label
        self._add_label(draw, size, name, self.creature_colors[15])

        return img

    def create_item(self, size: Tuple[int, int], name: str) -> Image.Image:
        """Create a placeholder item with icon-like appearance."""
        img = Image.new('RGBA', size, (0, 0, 0, 0))  # Transparent
        draw = ImageDraw.Draw(img)

        cx = size[0] // 2
        cy = size[1] // 2

        # Simple icon based on item name
        if 'mushroom' in name:
            # Mushroom cap
            draw.ellipse([(cx - 20, cy - 25), (cx + 20, cy - 5)],
                        fill=self.item_colors[4])
            # Stem
            draw.rectangle([(cx - 8, cy - 5), (cx + 8, cy + 15)],
                          fill=self.item_colors[8])
            # Glow spots
            for offset in [-10, 0, 10]:
                draw.ellipse([(cx + offset - 3, cy - 20),
                             (cx + offset + 3, cy - 14)],
                            fill=self.item_colors[12])

        elif 'stone' in name or 'cairn' in name:
            # Standing stone
            draw.polygon([(cx - 15, cy + 20), (cx - 12, cy - 20),
                         (cx + 12, cy - 20), (cx + 15, cy + 20)],
                        fill=self.item_colors[4])
            # Spiral carving
            for i in range(5):
                r = 5 + i * 2
                draw.arc([(cx - r, cy - 10 - r), (cx + r, cy - 10 + r)],
                        0, 270, fill=self.item_colors[12], width=2)

        elif 'bone' in name or 'horn' in name:
            # Bone/horn
            draw.arc([(cx - 20, cy - 10), (cx + 20, cy + 30)],
                    180, 360, fill=self.item_colors[0], width=8)

        elif 'herb' in name or 'flower' in name:
            # Flower/herb
            # Petals
            for angle in range(0, 360, 60):
                import math
                x = cx + int(15 * math.cos(math.radians(angle)))
                y = cy + int(15 * math.sin(math.radians(angle)))
                draw.ellipse([(x - 5, y - 5), (x + 5, y + 5)],
                            fill=self.item_colors[8])
            # Center
            draw.ellipse([(cx - 5, cy - 5), (cx + 5, cy + 5)],
                        fill=self.item_colors[12])
            # Stem
            draw.line([(cx, cy + 5), (cx, cy + 25)],
                     fill=self.item_colors[0], width=3)
        else:
            # Generic item - glowing object
            draw.ellipse([(cx - 15, cy - 15), (cx + 15, cy + 15)],
                        fill=self.item_colors[0])
            # Glow effect
            draw.ellipse([(cx - 20, cy - 20), (cx + 20, cy + 20)],
                        outline=self.item_colors[8], width=2)

        # Label
        self._add_label(draw, size, name, self.item_colors[15])

        return img

    def _add_label(self, draw: ImageDraw.Draw, size: Tuple[int, int],
                   text: str, color: Tuple[int, int, int]):
        """Add text label to the bottom of the image."""
        # Use default font (Pillow's built-in bitmap font)
        label_y = size[1] - 15

        # Draw text with simple outline for readability
        for offset in [(-1, -1), (-1, 1), (1, -1), (1, 1)]:
            draw.text((5 + offset[0], label_y + offset[1]), text,
                     fill=(0, 0, 0), font=None)
        draw.text((5, label_y), text, fill=color, font=None)


def create_enhanced_placeholder(asset_type: str, name: str, size: Tuple[int, int],
                               palette_path: Path, state: str = "") -> Image.Image:
    """Create an enhanced placeholder image for any asset type."""
    generator = PlaceholderGenerator(palette_path)

    if asset_type == 'background':
        return generator.create_background(size, name)
    elif asset_type == 'character':
        return generator.create_character(size, name, state)
    elif asset_type == 'creature':
        return generator.create_creature(size, name)
    elif asset_type == 'item':
        return generator.create_item(size, name)
    else:
        # Fallback
        img = Image.new('RGBA', size, (128, 128, 128, 255))
        return img
