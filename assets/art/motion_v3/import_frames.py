"""Incremental native-frame import while other service jobs are running.

Pixels are copied unchanged. Registration is metadata, with one fixed canvas
pivot and scale. For idle/walk only, the planted sole is registered to the
reference ground plane; dash preserves its authored airborne motion.
"""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image
import json
import statistics
import sys
import urllib.request

ROOT = Path(__file__).resolve().parent
actor = sys.argv[1]
receipt = json.loads((ROOT / f"{actor}_service_receipt.json").read_text(encoding="utf-8"))
DIRECTIONS = {"south":"down", "south-east":"down_right", "east":"right", "north-east":"up_right", "north":"up", "north-west":"up_left", "west":"left", "south-west":"down_left"}
manifest_path = ROOT / "catalog.json"
manifest = json.loads(manifest_path.read_text(encoding="utf-8")) if manifest_path.exists() else {"version":3,"actors":{}}
entry = manifest["actors"].setdefault(actor, {"scale_height":56,"pivot":[32,60],"states":{}})
entry["character_id"] = receipt["character_id"]
source_selection_path=ROOT/"clip_sources.json"
source_selection=json.loads(source_selection_path.read_text(encoding="utf-8")).get(actor,{}) if source_selection_path.exists() else {}
def resolved_state(record):
    source=record["state"]
    if source in ("idle","dash"): return source
    if source in ("walk","walk_volume","walk_volume_nw"):
        direction=DIRECTIONS[record["direction"]]
        return "walk" if source==source_selection.get(direction,"walk") else None
    return None
hands = {"down":[46,43], "down_right":[44,43], "right":[41,42], "up_right":[39,41], "up":[19,42], "up_left":[24,41], "left":[24,42], "down_left":[24,43]}
def download(job):
    url, destination = job
    if destination.exists(): return
    destination.parent.mkdir(parents=True, exist_ok=True)
    request = urllib.request.Request(url, headers={"User-Agent":"Mozilla/5.0"})
    with urllib.request.urlopen(request, timeout=60) as response: payload = response.read()
    if not payload.startswith(b"\x89PNG"): raise ValueError("Expected PNG")
    temporary = destination.with_suffix(".download")
    temporary.write_bytes(payload)
    temporary.replace(destination)
jobs=[]
for record in receipt["records"]:
    if resolved_state(record) is None: continue
    direction = DIRECTIONS[record["direction"]]
    for index, url in enumerate(record["urls"]): jobs.append((url,ROOT/actor/record["state"]/direction/f"{index:02}.png"))
with ThreadPoolExecutor(max_workers=6) as executor: list(executor.map(download,jobs))
registration={}
for record in receipt["records"]:
    state=resolved_state(record)
    source_state=record["state"]
    if state is None: continue
    direction=DIRECTIONS[record["direction"]]
    frames=[]
    dash_registration=0
    if state=="dash":
        last=Image.open(ROOT/actor/source_state/direction/f"{len(record['urls'])-1:02}.png")
        last_box=last.getchannel("A").point(lambda alpha:255 if alpha>100 else 0).getbbox()
        # One offset for the entire sprint clip: land at the neutral sole line,
        # retaining every authored airborne difference inside the clip.
        dash_registration=last.height/2+28-last_box[3]
    for index in range(len(record["urls"])):
        local=ROOT/actor/source_state/direction/f"{index:02}.png"
        image=Image.open(local)
        width,height=image.size
        pivot=[width/2,height/2+28]
        bbox=image.getchannel("A").point(lambda alpha:255 if alpha>100 else 0).getbbox()
        offset_y=pivot[1]-bbox[3] if state in ("idle","walk") else dash_registration
        hand=hands[direction]
        frames.append({"path":"res://assets/art/motion_v3/"+local.relative_to(ROOT).as_posix(),"rect":[0,0,width,height],"pivot":pivot,"registration_offset":[0,offset_y],"hand":[hand[0]+width/2-32,hand[1]+height/2-32],"hand_angle":0,"hand_authored":False,"equipment_behind":direction.startswith("up")})
    if source_state.startswith("walk_volume") and len(frames)>6:
        # Custom loops use the same source for start and end. The target idle
        # closes the loop; playing it again would hold the seam for two ticks.
        # Keep that source PNG for provenance, omit only its playback entry.
        frames.pop()
    entry["states"].setdefault(state,{})[direction]={"fps":8 if state=="walk" else 14 if state=="dash" else 1,"source_animation":source_state,"frames":frames}
    registration.setdefault(state,{})[direction]=[f["registration_offset"][1] for f in frames]
temporary_manifest=manifest_path.with_suffix(".json.pending")
temporary_manifest.write_text(json.dumps(manifest,indent=2),encoding="utf-8")
temporary_manifest.replace(manifest_path)
(ROOT/f"{actor}_registration.json").write_text(json.dumps(registration,indent=2),encoding="utf-8")
print(f"Imported {actor}: "+repr({state:len(directions) for state,directions in entry["states"].items()}))
