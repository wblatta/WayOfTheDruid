#!/usr/bin/env python3
"""Automatic1111 Stable Diffusion WebUI API client."""

import requests
import base64
import io
from PIL import Image
from pathlib import Path
from typing import Optional, Dict, Any, List
import time


class A1111Client:
    """Client for Automatic1111 SD WebUI API."""

    def __init__(self, host: str = "127.0.0.1", port: int = 7860):
        """Initialize client.

        Args:
            host: A1111 server host
            port: A1111 server port
        """
        self.base_url = f"http://{host}:{port}"
        self.api_url = f"{self.base_url}/sdapi/v1"

    def is_available(self) -> bool:
        """Check if A1111 server is running."""
        try:
            response = requests.get(f"{self.api_url}/sd-models", timeout=5)
            return response.status_code == 200
        except requests.exceptions.RequestException:
            return False

    def get_models(self) -> List[str]:
        """Get list of available models."""
        try:
            response = requests.get(f"{self.api_url}/sd-models")
            response.raise_for_status()
            return [model['model_name'] for model in response.json()]
        except requests.exceptions.RequestException as e:
            print(f"Failed to get models: {e}")
            return []

    def get_samplers(self) -> List[str]:
        """Get list of available samplers."""
        try:
            response = requests.get(f"{self.api_url}/samplers")
            response.raise_for_status()
            return [sampler['name'] for sampler in response.json()]
        except requests.exceptions.RequestException as e:
            print(f"Failed to get samplers: {e}")
            return []

    def txt2img(
        self,
        prompt: str,
        negative_prompt: str = "",
        width: int = 512,
        height: int = 512,
        steps: int = 30,
        cfg_scale: float = 7.0,
        sampler_name: str = "Euler a",
        seed: int = -1,
        batch_size: int = 1,
        n_iter: int = 1,
        **kwargs
    ) -> Optional[List[Image.Image]]:
        """Generate images from text prompt.

        Args:
            prompt: Text prompt
            negative_prompt: Negative prompt
            width: Image width
            height: Image height
            steps: Sampling steps
            cfg_scale: CFG scale
            sampler_name: Sampler to use
            seed: Random seed (-1 for random)
            batch_size: Number of images per batch
            n_iter: Number of iterations
            **kwargs: Additional API parameters

        Returns:
            List of generated PIL Images, or None if failed
        """
        payload = {
            "prompt": prompt,
            "negative_prompt": negative_prompt,
            "width": width,
            "height": height,
            "steps": steps,
            "cfg_scale": cfg_scale,
            "sampler_name": sampler_name,
            "seed": seed,
            "batch_size": batch_size,
            "n_iter": n_iter,
            **kwargs
        }

        try:
            response = requests.post(
                f"{self.api_url}/txt2img",
                json=payload,
                timeout=300  # 5 minutes
            )
            response.raise_for_status()
            result = response.json()

            # Decode base64 images
            images = []
            for img_b64 in result.get('images', []):
                img_data = base64.b64decode(img_b64)
                img = Image.open(io.BytesIO(img_data))
                images.append(img)

            return images if images else None

        except requests.exceptions.RequestException as e:
            print(f"txt2img failed: {e}")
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
        sampler_name: str = "Euler a",
        seed: int = -1,
        denoising_strength: float = 0.75,
        **kwargs
    ) -> Optional[List[Image.Image]]:
        """Generate images from image + text prompt.

        Args:
            prompt: Text prompt
            init_image: Input image
            negative_prompt: Negative prompt
            width: Image width
            height: Image height
            steps: Sampling steps
            cfg_scale: CFG scale
            sampler_name: Sampler to use
            seed: Random seed (-1 for random)
            denoising_strength: How much to transform the image (0-1)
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
            "init_images": [img_b64],
            "width": width,
            "height": height,
            "steps": steps,
            "cfg_scale": cfg_scale,
            "sampler_name": sampler_name,
            "seed": seed,
            "denoising_strength": denoising_strength,
            **kwargs
        }

        try:
            response = requests.post(
                f"{self.api_url}/img2img",
                json=payload,
                timeout=300
            )
            response.raise_for_status()
            result = response.json()

            # Decode base64 images
            images = []
            for img_b64 in result.get('images', []):
                img_data = base64.b64decode(img_b64)
                img = Image.open(io.BytesIO(img_data))
                images.append(img)

            return images if images else None

        except requests.exceptions.RequestException as e:
            print(f"img2img failed: {e}")
            return None

    def get_controlnet_models(self) -> List[str]:
        """Get list of available ControlNet models."""
        try:
            response = requests.get(f"{self.api_url}/controlnet/model_list")
            response.raise_for_status()
            return response.json().get('model_list', [])
        except requests.exceptions.RequestException as e:
            print(f"Failed to get ControlNet models: {e}")
            return []

    def controlnet_txt2img(
        self,
        prompt: str,
        reference_image: Image.Image,
        controlnet_model: str = "control_v11p_sd15_canny",
        negative_prompt: str = "",
        width: int = 512,
        height: int = 512,
        steps: int = 30,
        cfg_scale: float = 7.0,
        sampler_name: str = "Euler a",
        seed: int = -1,
        controlnet_weight: float = 1.0,
        **kwargs
    ) -> Optional[List[Image.Image]]:
        """Generate images with ControlNet for character consistency.

        Args:
            prompt: Text prompt
            reference_image: Reference image for ControlNet
            controlnet_model: ControlNet model to use
            negative_prompt: Negative prompt
            width: Image width
            height: Image height
            steps: Sampling steps
            cfg_scale: CFG scale
            sampler_name: Sampler to use
            seed: Random seed (-1 for random)
            controlnet_weight: ControlNet influence (0-2)
            **kwargs: Additional API parameters

        Returns:
            List of generated PIL Images, or None if failed
        """
        # Encode reference image
        buffer = io.BytesIO()
        reference_image.save(buffer, format='PNG')
        img_b64 = base64.b64encode(buffer.getvalue()).decode()

        controlnet_args = {
            "enabled": True,
            "model": controlnet_model,
            "weight": controlnet_weight,
            "input_image": img_b64,
            "module": "canny",  # Preprocessor
            "guidance_start": 0.0,
            "guidance_end": 1.0,
        }

        payload = {
            "prompt": prompt,
            "negative_prompt": negative_prompt,
            "width": width,
            "height": height,
            "steps": steps,
            "cfg_scale": cfg_scale,
            "sampler_name": sampler_name,
            "seed": seed,
            "alwayson_scripts": {
                "controlnet": {
                    "args": [controlnet_args]
                }
            },
            **kwargs
        }

        try:
            response = requests.post(
                f"{self.api_url}/txt2img",
                json=payload,
                timeout=300
            )
            response.raise_for_status()
            result = response.json()

            # Decode base64 images
            images = []
            for img_b64 in result.get('images', []):
                img_data = base64.b64decode(img_b64)
                img = Image.open(io.BytesIO(img_data))
                images.append(img)

            return images if images else None

        except requests.exceptions.RequestException as e:
            print(f"ControlNet txt2img failed: {e}")
            return None

    def set_model(self, model_name: str) -> bool:
        """Set the active checkpoint model.

        Args:
            model_name: Name of model to load

        Returns:
            True if successful
        """
        payload = {
            "sd_model_checkpoint": model_name
        }

        try:
            response = requests.post(
                f"{self.api_url}/options",
                json=payload,
                timeout=60
            )
            response.raise_for_status()
            return True
        except requests.exceptions.RequestException as e:
            print(f"Failed to set model: {e}")
            return False

    def get_progress(self) -> Dict[str, Any]:
        """Get current generation progress."""
        try:
            response = requests.get(f"{self.api_url}/progress")
            response.raise_for_status()
            return response.json()
        except requests.exceptions.RequestException as e:
            print(f"Failed to get progress: {e}")
            return {}

    def interrupt(self) -> bool:
        """Interrupt current generation."""
        try:
            response = requests.post(f"{self.api_url}/interrupt")
            response.raise_for_status()
            return True
        except requests.exceptions.RequestException as e:
            print(f"Failed to interrupt: {e}")
            return False
