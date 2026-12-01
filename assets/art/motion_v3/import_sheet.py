"""Initial proof importer: PixelLab's native pivot-centred sheet, unchanged.

The production importer is import_frames.py, which adds the reviewed ground
registration offsets. This script is retained only to reproduce the first proof.

No raster editing or bounding-box normalization is performed. Clip frames all
retain their identical native canvas; the logical feet anchor adds a constant
28px offset from the service's centre anchor for these 64px reference sprites.
"""
from pathlib import Path
import io
import json
import sys
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parent
actor, character_id = sys.argv[1:3]
request = urllib.request.Request(f"https://api.pixellab.ai/mcp/characters/{character_id}/spritesheet", headers={"User-Agent": "Mozilla/5.0"})
with urllib.request.urlopen(request, timeout=60) as response: payload = response.read()
(ROOT / f"{actor}_download.zip").write_bytes(payload)
archive = zipfile.ZipFile(io.BytesIO(payload))
layouts = [name for name in archive.namelist() if name.endswith(".json")]
if len(layouts) != 1: raise ValueError("Expected one state layout")
layout = json.loads(archive.read(layouts[0]))
sheet = layout["spritesheet"]
png_path = ROOT / f"{actor}_motion.png"
png_path.write_bytes(archive.read(sheet["path"]))
(ROOT / f"{actor}_source_layout.json").write_text(json.dumps(layout, indent=2), encoding="utf-8")
manifest_path = ROOT / "catalog.json"
manifest = json.loads(manifest_path.read_text(encoding="utf-8")) if manifest_path.exists() else {"version":3, "actors":{}}
entry = manifest["actors"].setdefault(actor, {"scale_height":56, "states":{}})
entry["character_id"] = character_id
width, height = sheet["cell_size"]["width"], sheet["cell_size"]["height"]
pivot = [width/2, height/2+28]
entry["pivot"] = pivot
entry["source_canvas"] = [width,height]
path = "res://assets/art/motion_v3/" + png_path.name
directions = {"south":"down", "south-east":"down_right", "east":"right", "north-east":"up_right", "north":"up", "north-west":"up_left", "west":"left", "south-west":"down_left"}
# Provisional idle hand sockets, relative to the source centre. These are not
# authored action tracks: the renderer must use its rig until hand_authored is true.
hands = {"down":[46,43], "down_right":[44,43], "right":[41,42], "up_right":[39,41], "up":[19,42], "up_left":[24,41], "left":[24,42], "down_left":[24,43]}
def frame(column, row, direction):
    hand = hands[direction]
    return {"rect":[column*width,row*height,width,height], "pivot":pivot, "hand":[hand[0]+width/2-32,hand[1]+height/2-32], "hand_angle":0, "hand_authored":False, "equipment_behind":direction.startswith("up")}
for row in sheet["rows"]:
    if row["type"] == "rotations":
        idle = entry["states"].setdefault("idle", {})
        for col, source_direction in enumerate(row["directions"]):
            direction = directions[source_direction]
            idle[direction] = {"path":path,"fps":1,"frames":[frame(col,row["row"],direction)]}
    elif row["type"] == "animation":
        state = row["animation"].lower()
        if state not in ("walk", "dash"): continue
        direction = directions[row["direction"]]
        entry["states"].setdefault(state, {})[direction] = {"path":path,"fps":8 if state=="walk" else 14,"frames":[frame(col,row["row"],direction) for col in range(row["frame_count"])]}
manifest_path.write_text(json.dumps(manifest, indent=2), encoding="utf-8")
print(f"Imported {actor}: native {width}x{height} cells, states " + repr({k:len(v) for k,v in entry["states"].items()}))
