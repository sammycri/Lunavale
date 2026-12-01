"""Download approved PixelLab rotations without changing their pixels."""
from pathlib import Path
import json
import sys
import urllib.request

ROOT = Path(__file__).resolve().parent
actor, character_id = sys.argv[1:3]
DIRECTIONS = {"south": "down", "south-east": "down_right", "east": "right", "north-east": "up_right", "north": "up", "north-west": "up_left", "west": "left", "south-west": "down_left"}
prefix = f"https://backblaze.pixellab.ai/file/pixellab-characters/1537979d-dc71-4af4-9fae-7c1c8740020b/{character_id}/rotations/"
destination = ROOT / actor / "idle"
destination.mkdir(parents=True, exist_ok=True)
manifest_path = ROOT / "catalog.json"
manifest = json.loads(manifest_path.read_text(encoding="utf-8")) if manifest_path.exists() else {"version": 3, "actors": {}}
entry = manifest["actors"].setdefault(actor, {"scale_height": 56, "pivot": [32, 60], "states": {}})
entry["character_id"] = character_id
idle = {}
hands = {"down":[46,43], "down_right":[44,43], "right":[41,42], "up_right":[39,41], "up":[19,42], "up_left":[24,41], "left":[24,42], "down_left":[24,43]}
for source, direction in DIRECTIONS.items():
    local = destination / f"{direction}.png"
    if not local.exists():
        request = urllib.request.Request(prefix + source + ".png?t=1790513257", headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(request, timeout=30) as response: local.write_bytes(response.read())
    idle[direction] = {"fps": 1, "frames": [{"path": "res://assets/art/motion_v3/" + local.relative_to(ROOT).as_posix(), "rect": [0,0,64,64], "pivot": [32,60], "hand": hands[direction], "hand_angle": 0, "equipment_behind": direction.startswith("up")}]}
entry["states"]["idle"] = idle
manifest_path.write_text(json.dumps(manifest, indent=2), encoding="utf-8")
print(f"Imported {actor}: {len(idle)} neutral directions")
