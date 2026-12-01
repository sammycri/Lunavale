"""Versioned motion selection; preserves native raster sources unchanged.

Run uses authored running-8-frames source poses, with one registration per clip
so flight is retained. Walk south is a separate, reviewed temporal generation.
This script copies native PNG payloads and writes only animation metadata.
"""
from pathlib import Path
from PIL import Image
import copy
import json
import urllib.request

ROOT = Path(__file__).resolve().parent
PROJECT = ROOT.parents[2]
BASE = ROOT.parent / "motion_v3"
base = json.loads((BASE / "catalog.json").read_text(encoding="utf-8"))
hero = base["actors"]["hero"]
states = {"run": {}}
report = {}

for direction, source in hero["states"]["dash"].items():
    clip = copy.deepcopy(source)
    bottoms = []
    for frame in clip["frames"]:
        image = Image.open(PROJECT / frame["path"].removeprefix("res://"))
        box = image.getchannel("A").point(lambda a: 255 if a > 100 else 0).getbbox()
        bottoms.append(box[3])
    ground = max(bottoms)
    for frame in clip["frames"]:
        frame["registration_offset"] = [0, frame["pivot"][1] - ground]
    clip["source_animation"] = "running-8-frames"
    clip["loop"] = True
    clip["fps"] = 20
    states["run"][direction] = clip
    report[direction] = {"sole_offsets": [y-ground for y in bottoms], "registration": clip["frames"][0]["registration_offset"]}

receipt_path = ROOT / "walk_south_receipt.json"
if receipt_path.exists():
    receipt = json.loads(receipt_path.read_text(encoding="utf-8"))
    frames = []
    for index, url in enumerate(receipt["urls"]):
        path = ROOT / "hero" / "walk_south" / f"{index:02}.png"
        if not path.exists():
            path.parent.mkdir(parents=True, exist_ok=True)
            request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
            with urllib.request.urlopen(request, timeout=60) as response: payload = response.read()
            assert payload.startswith(b"\x89PNG"), "Expected native PNG"
            path.write_bytes(payload)
        image = Image.open(path)
        width,height = image.size
        box = image.getchannel("A").point(lambda a: 255 if a > 100 else 0).getbbox()
        assert box and 0 < box[0] < box[2] < width and 0 < box[1] < box[3] < height, "Clipped source"
        pivot = [width/2, height/2+28]
        frames.append({"path": "res://"+path.relative_to(PROJECT).as_posix(), "rect": [0,0,width,height], "pivot": pivot, "registration_offset": [0,pivot[1]-box[3]], "hand": [width/2+14,height/2+11], "hand_angle": 0, "hand_authored": False, "equipment_behind": False})
    # The explicit end target duplicates the source neutral, already at frame0.
    frames.pop()
    assert len(frames) == 8
    assert len({tuple(f["rect"]) for f in frames}) == 1
    states["walk"] = {"down": {"source_animation": "walk_south_v4", "loop": True, "fps": 16, "frames": frames}}

manifest = {"version": 4, "actors": {"hero": {"states": states}}}
temporary = ROOT / "catalog.json.pending"
temporary.write_text(json.dumps(manifest,indent=2),encoding="utf-8")
temporary.replace(ROOT / "catalog.json")
(ROOT / "registration.json").write_text(json.dumps(report,indent=2),encoding="utf-8")
print(json.dumps({"states": {state: len(clips) for state, clips in states.items()}, "run_registration": report}))
