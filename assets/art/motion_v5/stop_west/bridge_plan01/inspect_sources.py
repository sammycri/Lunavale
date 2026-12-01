"""Read literal sources and registration; never paint, align or change sprites."""
from pathlib import Path
from PIL import Image
import hashlib
import json

ROOT = Path.cwd()
BASE = Path(__file__).resolve().parent
DIAGNOSTIC = BASE.parent / "diagnostic01"
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
data = json.loads((DIAGNOSTIC / "resolved.json").read_text(encoding="utf-8"))
maps = []
sources = []
for state, index in (("walk", 0), ("walk", 4), ("idle", 0)):
    frame = data["states"][state]["frames"][index]
    source = ROOT / frame["path"].removeprefix("res://")
    image = Image.open(source).convert("RGBA")
    reference = next(row for row in data["inventory"] if row["path"] == frame["path"])
    assert sha(source) == reference["sha256"]
    # Registration is applied as supplied, only to inspect world-relative
    # positions. These dictionaries are not images or metadata corrections.
    registered = {(x-32, y-60+int(frame["registration_offset"][1])): image.getpixel((x, y)) for y in range(64) for x in range(64) if image.getpixel((x, y))[3]}
    maps.append(registered)
    sources.append({"state": state, "index": index, "metadata": frame, "sha256": sha(source), "native_alpha_bbox": list(image.getchannel("A").getbbox())})
bands = []
for start, end in ((-6, 0), (-16, 0)):
    a = {p: v for p, v in maps[0].items() if start <= p[1] <= end}
    b = {p: v for p, v in maps[1].items() if start <= p[1] <= end}
    keys = a.keys() | b.keys()
    bands.append({"registered_y_range": [start, end], "opaque_pixel_counts": [len(a), len(b)], "alpha_positions_different": len(a.keys() ^ b.keys()), "RGBA_positions_different": sum(a.get(p) != b.get(p) for p in keys)})
out = BASE / "source_measurements.json"
assert not out.exists(), "Preserve earlier measurements."
out.write_text(json.dumps({"scope": "Literal registered-source comparison only. No physical foot labels, common-pose proof, new pixels, Godot or authoring authorization.", "diagnostic_index_sha256": sha(DIAGNOSTIC / "index.json"), "sources": sources, "W0_W4_low_region_comparison": bands}, indent=2) + "\n", encoding="utf-8")
print(json.dumps({"sources": len(sources), "bands": bands}))
