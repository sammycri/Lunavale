"""Original V3 response bytes and exact common-reference registration audit."""
import hashlib
import json
from pathlib import Path
import requests
from PIL import Image

directory = Path(__file__).resolve().parent
project = directory.parents[4]
url = "https://backblaze.pixellab.ai/file/pixellab-characters/1537979d-dc71-4af4-9fae-7c1c8740020b/51ec39a9-5a3a-4f37-b30e-6d8c43e55e34/animations/c4773396-bf89-403b-83bc-1079a900eb0f/east/{i}.png?t=1792536193186"
sources = directory / "source_frames"
sources.mkdir(exist_ok=True)
frames = []
for i in range(9):
    path = sources / f"{i:02}.png"
    response = requests.get(url.format(i=i), timeout=60)
    response.raise_for_status()
    path.write_bytes(response.content)
    with Image.open(path) as image:
        image.load()
        frames.append({"path": path.name, "url": url.format(i=i), "sha256": hashlib.sha256(response.content).hexdigest(), "canvas": list(image.size), "alpha_bbox": image.getchannel("A").getbbox()})
reference = Image.open(project / "assets/art/motion_v3/hero/idle/right/00.png").convert("RGBA")
matches = {}
for i in [0,8]:
    output = Image.open(sources / f"{i:02}.png").convert("RGBA")
    found = []
    for y in range(output.height-reference.height+1):
        for x in range(output.width-reference.width+1):
            padded = Image.new("RGBA", output.size)
            padded.paste(reference,(x,y))
            if padded.tobytes() == output.tobytes():
                found.append([x,y])
    matches[str(i)] = found
(directory / "downloads.json").write_text(json.dumps({"job_id":"c796a15b-eca9-4fa2-b8de-4e8a2487bba5", "pixel_operations":"none; original response bytes", "reference_common_padding_exact_rgba":matches,"reference_pivot":[32,60],"frames":frames},indent=2), encoding="utf-8")
print(json.dumps({"frames":frames,"reference_matches":matches},indent=2))
