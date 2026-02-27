#!/usr/bin/env python3
"""
ComfyUI REST API client for Stable Diffusion generation.

Communicates with ComfyUI server at localhost:8188 via HTTP and WebSocket.
"""

import io
import json
import time
import urllib.request
import urllib.error
from pathlib import Path
from typing import Dict, Any, Optional
from urllib.parse import urlencode

try:
    import websocket
except ImportError:
    print("WARNING: websocket-client not installed. Install with: pip install websocket-client")
    websocket = None


class ComfyUIClient:
    """Client for ComfyUI REST API."""

    def __init__(self, host: str = "127.0.0.1", port: int = 8188):
        self.host = host
        self.port = port
        self.base_url = f"http://{host}:{port}"
        self.ws_url = f"ws://{host}:{port}/ws"
        self.client_id = "artpipeline"

    def is_available(self) -> bool:
        """Check if ComfyUI server is running and responsive."""
        try:
            with urllib.request.urlopen(f"{self.base_url}/system_stats", timeout=2) as response:
                return response.status == 200
        except (urllib.error.URLError, TimeoutError, ConnectionError):
            return False

    def queue_prompt(self, workflow: Dict[str, Any], client_id: Optional[str] = None) -> str:
        """
        Submit a workflow to the ComfyUI queue.

        Args:
            workflow: ComfyUI workflow JSON
            client_id: Optional client ID for tracking

        Returns:
            prompt_id: Unique ID for this generation job

        Raises:
            RuntimeError: If queueing fails
        """
        if client_id is None:
            client_id = self.client_id

        payload = {
            "prompt": workflow,
            "client_id": client_id
        }

        data = json.dumps(payload).encode('utf-8')
        req = urllib.request.Request(
            f"{self.base_url}/prompt",
            data=data,
            headers={'Content-Type': 'application/json'}
        )

        try:
            with urllib.request.urlopen(req) as response:
                result = json.loads(response.read().decode('utf-8'))
                return result["prompt_id"]
        except urllib.error.HTTPError as e:
            error_body = e.read().decode('utf-8')
            raise RuntimeError(f"Failed to queue prompt: {e.code} {e.reason}\n{error_body}")

    def wait_for_completion(
        self,
        prompt_id: str,
        timeout: float = 300.0,
        poll_interval: float = 1.0
    ) -> Dict[str, Any]:
        """
        Wait for a generation job to complete.

        Args:
            prompt_id: Job ID from queue_prompt()
            timeout: Maximum wait time in seconds
            poll_interval: How often to check status

        Returns:
            Job result data

        Raises:
            TimeoutError: If job doesn't complete in time
            RuntimeError: If job fails
        """
        if websocket is None:
            # Fallback to polling if websocket not available
            return self._wait_via_polling(prompt_id, timeout, poll_interval)

        return self._wait_via_websocket(prompt_id, timeout)

    def _wait_via_websocket(self, prompt_id: str, timeout: float) -> Dict[str, Any]:
        """Wait for completion using WebSocket (real-time updates)."""
        ws = websocket.create_connection(f"{self.ws_url}?clientId={self.client_id}")
        start_time = time.time()

        try:
            while time.time() - start_time < timeout:
                message = ws.recv()
                if not message:
                    time.sleep(0.1)
                    continue

                data = json.loads(message)
                msg_type = data.get("type")

                if msg_type == "executing":
                    executing_data = data.get("data", {})
                    if executing_data.get("prompt_id") == prompt_id:
                        if executing_data.get("node") is None:
                            # Execution complete
                            return self._get_history(prompt_id)

                elif msg_type == "execution_error":
                    error_data = data.get("data", {})
                    if error_data.get("prompt_id") == prompt_id:
                        raise RuntimeError(f"Generation failed: {error_data}")

            raise TimeoutError(f"Generation timed out after {timeout}s")

        finally:
            ws.close()

    def _wait_via_polling(self, prompt_id: str, timeout: float, poll_interval: float) -> Dict[str, Any]:
        """Wait for completion using HTTP polling (fallback)."""
        start_time = time.time()

        while time.time() - start_time < timeout:
            try:
                history = self._get_history(prompt_id)
                if history:
                    return history
            except Exception:
                pass

            time.sleep(poll_interval)

        raise TimeoutError(f"Generation timed out after {timeout}s")

    def _get_history(self, prompt_id: str) -> Optional[Dict[str, Any]]:
        """Get history entry for a prompt_id."""
        with urllib.request.urlopen(f"{self.base_url}/history/{prompt_id}") as response:
            history = json.loads(response.read().decode('utf-8'))
            return history.get(prompt_id)

    def get_image(self, filename: str, subfolder: str = "", folder_type: str = "output") -> bytes:
        """
        Download a generated image from ComfyUI.

        Args:
            filename: Image filename (from history outputs)
            subfolder: Optional subfolder
            folder_type: "output", "input", or "temp"

        Returns:
            Image data as bytes
        """
        params = {
            "filename": filename,
            "subfolder": subfolder,
            "type": folder_type
        }
        url = f"{self.base_url}/view?{urlencode(params)}"

        with urllib.request.urlopen(url) as response:
            return response.read()

    def get_output_images(self, history: Dict[str, Any]) -> Dict[str, bytes]:
        """
        Extract all output images from a job history.

        Args:
            history: History dict from wait_for_completion()

        Returns:
            Dict mapping node_id to image bytes
        """
        images = {}
        outputs = history.get("outputs", {})

        for node_id, node_output in outputs.items():
            if "images" in node_output:
                for image_info in node_output["images"]:
                    filename = image_info["filename"]
                    subfolder = image_info.get("subfolder", "")
                    image_data = self.get_image(filename, subfolder)
                    images[node_id] = image_data

        return images

    def inject_params(
        self,
        workflow: Dict[str, Any],
        positive_prompt: Optional[str] = None,
        negative_prompt: Optional[str] = None,
        seed: Optional[int] = None,
        width: Optional[int] = None,
        height: Optional[int] = None,
        steps: Optional[int] = None,
        cfg_scale: Optional[float] = None,
        sampler_name: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Inject parameters into a ComfyUI workflow JSON.

        Modifies node inputs based on common node types:
        - CLIPTextEncode: positive/negative prompts
        - EmptyLatentImage: width/height
        - KSampler: seed, steps, cfg, sampler_name

        Args:
            workflow: Base workflow JSON
            **params: Parameters to inject

        Returns:
            Modified workflow (does not modify original)
        """
        import copy
        workflow = copy.deepcopy(workflow)

        for node_id, node in workflow.items():
            node_type = node.get("class_type", "")

            # Text prompts
            if node_type == "CLIPTextEncode":
                if positive_prompt is not None and "positive" in node.get("inputs", {}).get("text", "").lower():
                    node["inputs"]["text"] = positive_prompt
                if negative_prompt is not None and "negative" in node.get("inputs", {}).get("text", "").lower():
                    node["inputs"]["text"] = negative_prompt

            # Dimensions
            elif node_type == "EmptyLatentImage":
                if width is not None:
                    node["inputs"]["width"] = width
                if height is not None:
                    node["inputs"]["height"] = height

            # Sampling
            elif node_type == "KSampler":
                if seed is not None:
                    node["inputs"]["seed"] = seed
                if steps is not None:
                    node["inputs"]["steps"] = steps
                if cfg_scale is not None:
                    node["inputs"]["cfg"] = cfg_scale
                if sampler_name is not None:
                    node["inputs"]["sampler_name"] = sampler_name

        return workflow

    def generate(
        self,
        workflow: Dict[str, Any],
        timeout: float = 300.0,
        **params
    ) -> bytes:
        """
        High-level generation: inject params, queue, wait, download.

        Args:
            workflow: Base workflow JSON
            timeout: Max wait time
            **params: Parameters to inject (see inject_params)

        Returns:
            Generated image as bytes (PNG)

        Raises:
            RuntimeError: If generation fails
        """
        # Inject parameters
        workflow = self.inject_params(workflow, **params)

        # Queue and wait
        prompt_id = self.queue_prompt(workflow)
        print(f"Queued prompt {prompt_id}, waiting for completion...")

        history = self.wait_for_completion(prompt_id, timeout)

        # Download image
        images = self.get_output_images(history)
        if not images:
            raise RuntimeError("No output images generated")

        # Return first image (workflows typically have one output)
        return next(iter(images.values()))


def test_connection():
    """Test ComfyUI connection and print status."""
    client = ComfyUIClient()

    print("Testing ComfyUI connection...")
    if client.is_available():
        print("✓ ComfyUI server is running")
        return True
    else:
        print("✗ ComfyUI server not available at http://127.0.0.1:8188")
        print("  Start ComfyUI with: python main.py --listen 127.0.0.1 --port 8188")
        return False


if __name__ == "__main__":
    test_connection()
