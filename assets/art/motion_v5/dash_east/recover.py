"""Recover original PixelLab PNGs; no resampling, cropping or pixel edits."""
import hashlib
import json
from pathlib import Path
import requests
from PIL import Image

directory = Path(__file__).resolve().parent
url = "https://backblaze.pixellab.ai/file/pixellab-characters/1537979d-dc71-4af4-9fae-7c1c8740020b/51ec39a9-5a3a-4f37-b30e-6d8c43e55e34/animations/c14b3204-49d3-4443-ae6c-fbdd76762d42/east/{i}.png?t=1792535264100"
sources = directory / "source_frames"
sources.mkdir(exist_ok=True)
frames = []
for i in range(6):
    path = sources / f"{i:02}.png"
    response = requests.get(url.format(i=i), timeout=60)
    response.raise_for_status()
    path.write_bytes(response.content)
    with Image.open(path) as image:
        image.load()
        frames.append({"path": path.name, "url": url.format(i=i), "sha256": hashlib.sha256(response.content).hexdigest(), "canvas": list(image.size), "alpha_bbox": image.getchannel("A").getbbox()})
(directory / "downloads.json").write_text(json.dumps({"job_id":"707daff9-c682-4916-a603-9b3e26b0de46", "pixel_operations": "none; original response bytes", "frames":frames}, indent=2), encoding="utf-8")
print(json.dumps(frames, indent=2))
