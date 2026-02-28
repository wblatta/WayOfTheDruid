#!/usr/bin/env python3
"""Fooocus API client for AI art generation."""

import requests
import base64
import io
from PIL import Image
from pathlib import Path
from typing import Optional, List
import time


class FooocusClient:
    """Client for Fooocus API."""

    def __init__(self, host: str = "127.0.0.1", port: int = 8888):
        """Initialize client.

        Args:
            host: Fooocus API server host
            port: Fooocus API server port
        """
        self.base_url = f"http://{host}:{port}"

    def is_available(self) -> bool:
        """Check if Fooocus API server is running."""
        try:
            response = requests.get(f"{self.base_url}/", timeout=5)
            return response.status_code == 200
        except requests.exceptions.RequestException:
            return False

    def txt2img(
        self,
        prompt: str,
        negative_prompt: str = "",
        width: int = 512,
        height: int = 512,
        steps: int = 30,
        cfg_scale: float = 7.0,
        seed: int = -1,
        **kwargs
    ) -> Optional[List[Image.Image]]:
        """Generate images from text prompt.

        Args:
            prompt: Text prompt
            negative_prompt: Negative prompt
            width: Image width
            height: Image height
            steps: Sampling steps (ignored - Fooocus uses performance_selection)
            cfg_scale: CFG scale (guidance scale)
            seed: Random seed (-1 for random)
            **kwargs: Additional API parameters

        Returns:
            List of generated PIL Images, or None if failed
        """
        payload = {
            "prompt": prompt,
            "negative_prompt": negative_prompt,
            "image_number": 1,
            "image_seed": seed if seed >= 0 else -1,
            "sharpness": 2.0,
            "guidance_scale": cfg_scale,
            "base_model_name": "Pixel_Art_SDXL.safetensors",  # Use pixel art model
            "aspect_ratios_selection": f"{width}*{height}",  # Note: use * not ×
            "style_selections": ["Fooocus V2", "Fooocus Enhance", "Fooocus Sharp"],
            "performance_selection": "Speed",
            "require_base64": True,
            "async_process": False
        }

        # Merge any additional kwargs
        payload.update(kwargs)

        try:
            response = requests.post(
                f"{self.base_url}/v1/generation/text-to-image",
                json=payload,
                timeout=300  # 5 minutes
            )
            response.raise_for_status()
            result = response.json()

            # Decode base64 images
            images = []
            for img_dict in result:
                # Remove data URI prefix if present
                img_b64 = img_dict['base64']
                if img_b64.startswith('data:image'):
                    # Strip "data:image/png;base64," prefix
                    img_b64 = img_b64.split(',', 1)[1]

                img_data = base64.b64decode(img_b64)
                img = Image.open(io.BytesIO(img_data))
                images.append(img)

            return images if images else None

        except requests.exceptions.RequestException as e:
            print(f"txt2img failed: {e}")
            return None
        except Exception as e:
            print(f"Unexpected error: {e}")
            import traceback
            traceback.print_exc()
            return None

    def img2img(
        self,
        prompt: str,
        init_image: Image.Image,
        negative_prompt: str = "",
        width: int = 512,
        height: int = 512,
        steps: int = 30,
        cfg_scale: float = 7.0,
        seed: int = -1,
        denoise: float = 0.75,
        **kwargs
    ) -> Optional[List[Image.Image]]:
        """Generate images from image + text prompt (for character consistency).

        Args:
            prompt: Text prompt
            init_image: Input image
            negative_prompt: Negative prompt
            width: Image width
            height: Image height
            steps: Sampling steps
            cfg_scale: CFG scale
            seed: Random seed (-1 for random)
            denoise: Denoising strength (0-1)
            **kwargs: Additional API parameters

        Returns:
            List of generated PIL Images, or None if failed
        """
        # Encode image to base64
        buffer = io.BytesIO()
        init_image.save(buffer, format='PNG')
        img_b64 = base64.b64encode(buffer.getvalue()).decode()

        payload = {
            "prompt": prompt,
            "negative_prompt": negative_prompt,
            "image_number": 1,
            "image_seed": seed if seed != -1 else None,
            "sharpness": 2.0,
            "guidance_scale": cfg_scale,
            "base_model_name": "juggernautXL_v8Rundiffusion.safetensors",
            "refiner_model_name": "None",
            "style_selections": ["Fooocus V2", "Fooocus Enhance", "Fooocus Sharp"],
            "performance_selection": "Speed",
            "steps": steps,
            "overwrite_width": width,
            "overwrite_height": height,
            "uov_input_image": img_b64,
            "uov_method": "Vary (Subtle)",
            "uov_upscale_value": 1.0,
            "mixing_image_prompt_and_vary_upscale": True,
            "require_base64": True,
            "async_process": False
        }

        payload.update(kwargs)

        try:
            response = requests.post(
                f"{self.base_url}/v1/generation/image-upscale-vary",
                json=payload,
                timeout=300
            )
            response.raise_for_status()
            result = response.json()

            # Decode base64 images
            images = []
            for img_dict in result:
                # Remove data URI prefix if present
                img_b64 = img_dict['base64']
                if img_b64.startswith('data:image'):
                    img_b64 = img_b64.split(',', 1)[1]

                img_data = base64.b64decode(img_b64)
                img = Image.open(io.BytesIO(img_data))
                images.append(img)

            return images if images else None

        except requests.exceptions.RequestException as e:
            print(f"img2img failed: {e}")
            return None
        except Exception as e:
            print(f"Unexpected error: {e}")
            import traceback
            traceback.print_exc()
            return None

    def get_models(self) -> List[str]:
        """Get list of available models."""
        try:
            response = requests.get(f"{self.base_url}/v1/engines/all-models")
            response.raise_for_status()
            data = response.json()
            return data.get('model_filenames', [])
        except requests.exceptions.RequestException as e:
            print(f"Failed to get models: {e}")
            return []

    def get_styles(self) -> List[str]:
        """Get list of available styles."""
        try:
            response = requests.get(f"{self.base_url}/v1/engines/styles")
            response.raise_for_status()
            return response.json()
        except requests.exceptions.RequestException as e:
            print(f"Failed to get styles: {e}")
            return []
