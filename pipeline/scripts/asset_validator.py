#!/usr/bin/env python3
"""
Asset validation - quality checks for generated art.

Validates:
- Dimensions match specification
- File format (PNG)
- Palette compliance (all colors in master palette)
- Pixel grid alignment
"""

import sys
from pathlib import Path
from typing import Dict, List, Tuple
from datetime import datetime

try:
    import yaml
    from PIL import Image
    import numpy as np
except ImportError as e:
    print(f"ERROR: Required package not installed: {e}")
    print("Run: pip install pyyaml pillow numpy")
    sys.exit(1)

from palette_matcher import load_palette, validate_palette_compliance


class AssetValidator:
    """Validate generated assets against specifications."""

    def __init__(self, project_root: Path, config_path: Path):
        self.project_root = project_root
        self.config = self._load_config(config_path)
        self.palette_path = project_root / self.config['palette_path']
        self.palette_colors = load_palette(self.palette_path)
        self.results = []

    def _load_config(self, config_path: Path) -> Dict:
        """Load game_assets.yaml configuration."""
        with open(config_path, 'r') as f:
            return yaml.safe_load(f)

    def validate_file(
        self,
        file_path: Path,
        expected_size: Tuple[int, int],
        asset_type: str,
        asset_id: str
    ) -> Dict:
        """
        Validate a single asset file.

        Returns dict with validation results.
        """
        result = {
            'asset_id': asset_id,
            'path': str(file_path),
            'type': asset_type,
            'exists': file_path.exists(),
            'errors': [],
            'warnings': [],
            'info': {}
        }

        if not file_path.exists():
            result['errors'].append("File not found")
            return result

        try:
            # Check format
            img = Image.open(file_path)
            result['info']['format'] = img.format
            result['info']['mode'] = img.mode
            result['info']['size'] = img.size

            if img.format != 'PNG':
                result['errors'].append(f"Wrong format: {img.format} (expected PNG)")

            # Check dimensions
            if img.size != expected_size:
                result['errors'].append(
                    f"Wrong dimensions: {img.size[0]}×{img.size[1]} (expected {expected_size[0]}×{expected_size[1]})"
                )

            # Check alpha channel requirement
            has_alpha = img.mode in ('RGBA', 'LA')
            if asset_type in ['character', 'item'] and not has_alpha:
                result['warnings'].append("No alpha channel (sprites should have transparency)")
            elif asset_type == 'background' and has_alpha:
                result['warnings'].append("Has alpha channel (backgrounds should be opaque)")

            # Check palette compliance
            compliant, info = validate_palette_compliance(file_path, self.palette_path)
            result['info']['unique_colors'] = info.get('unique_colors', 0)

            if not compliant:
                rogue_count = len(info.get('rogue_colors', []))
                result['errors'].append(f"Palette compliance failed: {rogue_count} rogue colors")
                result['info']['rogue_colors'] = info.get('rogue_colors', [])[:5]  # Sample

            # Check pixel grid alignment
            pixel_size = 8 if asset_type == 'background' else 4
            if img.size[0] % pixel_size != 0 or img.size[1] % pixel_size != 0:
                result['warnings'].append(
                    f"Dimensions not aligned to {pixel_size}px grid"
                )

            result['valid'] = len(result['errors']) == 0

        except Exception as e:
            result['errors'].append(f"Validation error: {e}")
            result['valid'] = False

        return result

    def validate_all(self):
        """Validate all assets defined in config."""
        self.results = []

        print("Validating assets...")

        # Validate backgrounds
        for bg in self.config.get('backgrounds', []):
            bg_id = bg['id']
            bg_path = self.project_root / self.config['output_paths']['backgrounds'] / f"{bg_id}.png"
            expected_size = tuple(bg.get('size', self.config['target_resolution']['background']))

            result = self.validate_file(bg_path, expected_size, 'background', bg_id)
            self.results.append(result)

        # Validate characters
        for char in self.config.get('characters', []):
            char_id = char['id']
            for state in char.get('states', []):
                state_id = state['id']
                full_id = f"{char_id}_{state_id}"
                char_path = self.project_root / self.config['output_paths']['characters'].format(
                    character_id=char_id
                ) / f"{state_id}.png"
                expected_size = tuple(self.config['target_resolution']['character'])

                result = self.validate_file(char_path, expected_size, 'character', full_id)
                self.results.append(result)

        # Validate items
        for item in self.config.get('items', []):
            item_id = item['id']
            item_path = self.project_root / self.config['output_paths']['items'] / f"{item_id}.png"
            expected_size = tuple(item.get('size', self.config['target_resolution']['item']))

            result = self.validate_file(item_path, expected_size, 'item', item_id)
            self.results.append(result)

        return self.results

    def generate_report(self, output_path: Path):
        """Generate HTML validation report."""
        valid_count = sum(1 for r in self.results if r.get('valid', False))
        total_count = len(self.results)
        error_count = sum(1 for r in self.results if r.get('errors'))
        warning_count = sum(1 for r in self.results if r.get('warnings'))

        html = [
            "<!DOCTYPE html>",
            "<html>",
            "<head>",
            "    <meta charset='utf-8'>",
            "    <title>Asset Validation Report</title>",
            "    <style>",
            "        body { font-family: monospace; margin: 20px; background: #1a1a2e; color: #e0d8c8; }",
            "        h1 { color: #d4a017; }",
            "        .summary { background: #16213e; padding: 15px; margin: 20px 0; border-radius: 5px; }",
            "        .asset { background: #16213e; padding: 10px; margin: 10px 0; border-radius: 5px; }",
            "        .valid { border-left: 4px solid #2e8b57; }",
            "        .invalid { border-left: 4px solid #cc3333; }",
            "        .missing { border-left: 4px solid #708090; }",
            "        .error { color: #cc3333; }",
            "        .warning { color: #ffd700; }",
            "        .info { color: #7b9eb0; }",
            "        .asset-id { font-size: 1.2em; font-weight: bold; color: #d4a017; }",
            "        table { border-collapse: collapse; margin: 10px 0; }",
            "        td { padding: 5px 10px; }",
            "    </style>",
            "</head>",
            "<body>",
            "    <h1>Asset Validation Report</h1>",
            f"    <p>Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}</p>",
            "    <div class='summary'>",
            f"        <h2>Summary</h2>",
            f"        <p>Total Assets: {total_count}</p>",
            f"        <p style='color: #2e8b57'>✓ Valid: {valid_count}</p>",
            f"        <p style='color: #cc3333'>✗ Errors: {error_count}</p>",
            f"        <p style='color: #ffd700'>⚠ Warnings: {warning_count}</p>",
            "    </div>",
        ]

        # Asset details
        for result in sorted(self.results, key=lambda r: (r['type'], r['asset_id'])):
            if not result['exists']:
                css_class = 'asset missing'
                status = '⊘ Missing'
            elif result.get('valid', False):
                css_class = 'asset valid'
                status = '✓ Valid'
            else:
                css_class = 'asset invalid'
                status = '✗ Invalid'

            html.append(f"    <div class='{css_class}'>")
            html.append(f"        <div class='asset-id'>{status} {result['asset_id']}</div>")
            html.append(f"        <p class='info'>Type: {result['type']} | Path: {result['path']}</p>")

            # Info
            if result.get('info'):
                info = result['info']
                html.append("        <table>")
                html.append(f"            <tr><td>Format:</td><td>{info.get('format', 'N/A')}</td></tr>")
                html.append(f"            <tr><td>Size:</td><td>{info.get('size', 'N/A')}</td></tr>")
                html.append(f"            <tr><td>Mode:</td><td>{info.get('mode', 'N/A')}</td></tr>")
                html.append(f"            <tr><td>Colors:</td><td>{info.get('unique_colors', 'N/A')}</td></tr>")
                html.append("        </table>")

            # Errors
            for error in result.get('errors', []):
                html.append(f"        <p class='error'>✗ {error}</p>")

            # Warnings
            for warning in result.get('warnings', []):
                html.append(f"        <p class='warning'>⚠ {warning}</p>")

            html.append("    </div>")

        html.extend([
            "</body>",
            "</html>"
        ])

        output_path.parent.mkdir(parents=True, exist_ok=True)
        with open(output_path, 'w') as f:
            f.write('\n'.join(html))

        print(f"✓ Report: {output_path}")

    def print_summary(self):
        """Print validation summary to console."""
        valid_count = sum(1 for r in self.results if r.get('valid', False))
        total_count = len(self.results)

        print(f"\n{'='*60}")
        print("Validation Summary")
        print(f"{'='*60}")
        print(f"Total: {total_count} assets")
        print(f"Valid: {valid_count} ({100*valid_count//total_count if total_count else 0}%)")
        print(f"Invalid: {total_count - valid_count}")

        # Show failures
        failures = [r for r in self.results if not r.get('valid', False) and r['exists']]
        if failures:
            print(f"\nFailed Assets:")
            for result in failures[:5]:  # Show first 5
                print(f"  ✗ {result['asset_id']}")
                for error in result.get('errors', [])[:2]:
                    print(f"      {error}")


def main():
    import argparse

    parser = argparse.ArgumentParser(description="Validate generated assets")
    parser.add_argument('--config', type=Path,
                        default=Path(__file__).parent.parent / "game_assets.yaml",
                        help="Path to game_assets.yaml")
    parser.add_argument('--report', type=Path,
                        help="Output HTML report path")

    args = parser.parse_args()

    if not args.config.exists():
        print(f"ERROR: Config not found: {args.config}")
        sys.exit(1)

    project_root = args.config.parent.parent
    report_path = args.report or project_root / "pipeline/output/validation/report.html"

    # Run validation
    validator = AssetValidator(project_root, args.config)
    validator.validate_all()
    validator.print_summary()
    validator.generate_report(report_path)

    # Exit with error if any assets failed
    valid_count = sum(1 for r in validator.results if r.get('valid', False))
    sys.exit(0 if valid_count == len(validator.results) else 1)


if __name__ == "__main__":
    main()
