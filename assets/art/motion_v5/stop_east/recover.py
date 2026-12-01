"""Recover untouched response PNGs and inspect common reference registration."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import requests
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
URL = "https://backblaze.pixellab.ai/file/pixellab-characters/1537979d-dc71-4af4-9fae-7c1c8740020b/51ec39a9-5a3a-4f37-b30e-6d8c43e55e34/animations/92036038-f8ab-4aab-a0dd-a528f3266cac/east/{i}.png?t=1792538852280"
SOURCES = HERE / "source_frames"
SOURCES.mkdir(exist_ok=True)

def recover(i):
    path = SOURCES / f"{i:02}.png"
    if not path.exists():
        response = requests.get(URL.format(i=i), timeout=(10, 50))
        response.raise_for_status()
        path.write_bytes(response.content)
    image = Image.open(path).convert("RGBA")
    empty = image.size == (64, 80) and not image.getchannel("A").crop((0, 0, 64, 8)).getbbox() and not image.getchannel("A").crop((0, 72, 64, 80)).getbbox()
    return {"frame": i, "path": path.name, "url": URL.format(i=i), "sha256": hashlib.sha256(path.read_bytes()).hexdigest(), "canvas": list(image.size), "bbox": image.getchannel("A").getbbox(), "common_border_empty": bool(empty)}

with ThreadPoolExecutor(max_workers=4) as executor:
    frames = list(executor.map(recover, range(9)))

references = {}
for index, source in [(0, "assets/art/motion_v3/hero/dash/right/06.png"), (8, "assets/art/motion_v3/hero/idle/right/00.png")]:
    reference = Image.open(ROOT / source).convert("RGBA")
    actual = Image.open(SOURCES / f"{index:02}.png").convert("RGBA")
    alpha_differences = 0
    visible_color_differences = 0
    for y in range(64):
        for x in range(64):
            a, b = reference.getpixel((x, y)), actual.getpixel((x, y+8))
            alpha_differences += a[3] != b[3]
            visible_color_differences += bool(a[3] and b[3] and a != b)
    references[str(index)] = {"reference": source, "common_padding": [0, 8], "alpha_differences": alpha_differences, "visible_color_differences": visible_color_differences}

report = {"job_id": "0155e1cc-da5e-49b1-8197-36eda53e7649", "pixel_operations": "none; original response bytes only; Pillow used for read-only measurements", "frames": frames, "references": references}
(HERE / "downloads.json").write_text(json.dumps(report, indent=2)+"\n", encoding="utf-8")
if all(frame["common_border_empty"] for frame in frames):
    clip_frames = [{"path": "res://"+str((SOURCES / f"{i:02}.png").relative_to(ROOT)).replace("\\", "/"), "rect": [0, 8, 64, 64], "pivot": [32, 60], "registration_offset": [0, 0], "hand": [32, 42], "hand_authored": False} for i in range(9)]
    candidate = {"dataset_id": "hero_stop_east_phase6_pilot", "review_status": "pending_native_review", "clip": {"fps": 30, "frames": clip_frames}, "scope": "Stop art from run source6 only; not other release phases or directions, no controller publication", "registration": "One identical verified transparent border crop; fixed pivot32,60/reference56. Prior run source6 uses registration0,1, so inspect entry continuity explicitly; no framewise compensation."}
    (HERE / "candidate.json").write_text(json.dumps(candidate, indent=2)+"\n", encoding="utf-8")
ledger = json.loads((HERE / "ledger.json").read_text())
ledger["included_reserved"] = 0
ledger["included_charged"] = 1
ledger["jobs"][0].update(status="completed_pending_native_review", included_reserved=0, included_charged=1)
(HERE / "ledger.json").write_text(json.dumps(ledger, indent=2)+"\n", encoding="utf-8")
print(json.dumps({"frames": len(frames), "common_border_empty": all(frame["common_border_empty"] for frame in frames), "references": references}, indent=2))
