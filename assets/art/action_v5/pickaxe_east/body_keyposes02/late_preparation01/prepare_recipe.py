"""Explicit one-pose Workbench authorship. No game raster is painted locally."""
from pathlib import Path
from copy import deepcopy
import base64
import hashlib
import json
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
BASE = HERE.parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").is_file())
proposal = json.loads((BASE / "late_preparation_proposal01/proposal.json").read_text())
CORE = BASE / "C1/body_base.png"
assert hashlib.sha256(CORE.read_bytes()).hexdigest() == proposal["core_sha256"]
palette = {"ink":"#060303", "ink_cloth":"#0c1418", "cloth_dark":"#143337",
           "cloth":"#1c4949", "cloth_light":"#255650", "skin_dark":"#df8950",
           "skin":"#fac891", "skin_light":"#fdb77d", "skin_shadow":"#e37a40",
           "cuff_dark":"#9a773f", "cuff":"#c59567", "cuff_light":"#edcfa4"}
literal_colors = set(Image.open(BASE / "C1/composite.png").convert("RGBA").getdata())
assert all(tuple(bytes.fromhex(c[1:]))+(255,) in literal_colors for c in palette.values())

def polygon(points,color): return {"op":"polygon","points":points,"color":color}
def path(points,color): return {"op":"path","points":points,"color":color,"stroke_width":1}
def pixels(points,color): return {"op":"pixels","pixels":[[x,y,color] for x,y in points]}

# One full nearer chain, from original shoulder through low elbow and back to P.
near_sleeve = [
 polygon([[27,31],[30,31],[32,33],[32,36],[32,38],[34,37],[35,35],[37,34],[39,34],[39,36],[35,39],[32,41],[29,41],[27,38],[27,34]],"ink_cloth"),
 polygon([[28,32],[30,32],[31,34],[31,37],[31,39],[33,38],[35,36],[37,35],[38,35],[35,38],[31,40],[29,39],[28,37]],"cloth_dark"),
 polygon([[28,33],[30,33],[30,36],[30,38],[31,39],[33,38],[34,37],[35,37],[33,39],[31,40],[29,39],[28,37]],"cloth"),
 path([[28,34],[29,37],[30,38]],"cloth_light"),
 path([[31,34],[31,37],[32,38]],"cloth_dark"),
]
near_palm = [
 polygon([[33,36],[35,34],[37,34],[38,36],[36,38],[34,39],[32,38]],"cuff_dark"),
 polygon([[34,36],[35,35],[36,35],[37,36],[35,38],[33,38],[33,37]],"cuff"),
 path([[34,36],[35,36],[36,36]],"cuff_light"),
 polygon([[35,34],[36,32],[38,32],[39,33],[39,35],[37,37],[35,37],[34,36]],"ink"),
 polygon([[36,34],[36,33],[38,33],[38,35],[37,36],[35,36]],"skin_dark"),
 polygon([[36,34],[37,33],[38,34],[38,35],[37,35],[36,36],[35,35]],"skin"),
 pixels([[37,34],[37,35]],"skin_light"),
 pixels([[35,36],[38,35]],"skin_shadow"),
]
near = near_sleeve + near_palm

# One full farther chain. Its palm stays free and below the shaft, not at S.
far_sleeve = [
 polygon([[35,31],[38,31],[41,33],[43,35],[44,37],[44,39],[42,40],[39,39],[37,37],[35,34]],"ink_cloth"),
 polygon([[36,32],[38,32],[40,34],[42,36],[43,38],[42,39],[40,38],[38,36],[36,34]],"cloth_dark"),
 polygon([[36,32],[37,32],[39,34],[40,36],[42,37],[42,38],[40,37],[38,35],[36,34]],"cloth"),
 path([[37,32],[39,34],[41,36]],"cloth_light"),
 path([[40,38],[42,39]],"cloth_dark"),
]
free_palm = [
 polygon([[41,36],[43,34],[45,35],[46,37],[44,39],[42,39],[41,38]],"cuff_dark"),
 polygon([[42,36],[43,35],[44,36],[45,37],[43,38],[42,38]],"cuff"),
 pixels([[43,36],[44,37]],"cuff_light"),
 polygon([[44,33],[46,33],[47,34],[47,36],[46,37],[44,36],[44,35],[43,36],[43,35]],"ink"),
 polygon([[45,34],[46,34],[46,36],[45,36],[44,35]],"skin_dark"),
 polygon([[45,34],[46,35],[45,36],[44,35]],"skin"),
 pixels([[45,35],[46,35]],"skin_light"),
 pixels([[45,36]],"skin_shadow"),
]
far = far_sleeve + free_palm

# Preflight footprints are monochrome diagnostic masks, never a game raster.
footprints = {}
for name, commands, maskname in (("near_arm",near,"near_arm"),("far_arm",far,"far_arm")):
    allow = Image.new("1",(64,64)); ImageDraw.Draw(allow).polygon(proposal["masks"][maskname]["polygon_native"],fill=1)
    footprint=Image.new("1",(64,64)); d=ImageDraw.Draw(footprint)
    for command in commands:
        if command["op"]=="polygon": d.polygon(command["points"],fill=1)
        elif command["op"]=="path": d.line(command["points"],fill=1,width=1)
        else:
            for x,y,_ in command["pixels"]: d.point((x,y),fill=1)
    bad=[(x,y) for y in range(64) for x in range(64) if footprint.getpixel((x,y)) and not allow.getpixel((x,y))]
    footprints[name]={"outside_permission_pixels":bad,"opaque_footprint_pixels":sum(footprint.getdata())}
    if bad: raise ValueError((name,bad))

layers=[{"id":"core","name":"C1 complete literal core"},{"id":"far_arm","name":"Whole far chain and free palm"},
        {"id":"near_arm","name":"Whole near chain and primary palm"},{"id":"primary_front","name":"Exact primary cuff and palm subset"},
        {"id":"free_palm","name":"Exact free cuff and palm subset"}]
parts={"literal_core":{"include":[[[0,0],[64,0],[64,64],[0,64]]]}}
views={};jviews=[];sources={}
source_url="data:image/png;base64,"+base64.b64encode(CORE.read_bytes()).decode()
for output in ("core","near-arm","far-arm","arms","body","primary-front","free-palm"):
    view="l-late-inert-"+output; nodes={}
    if output in ("core","body"): nodes["literal_c1_core"]={"layer":"core","draw":[{"op":"copy","part":"literal_core"}]}
    if output in ("far-arm","arms","body"): nodes["far_complete"]={"layer":"far_arm","draw":deepcopy(far)}
    if output in ("near-arm","arms","body"): nodes["near_complete"]={"layer":"near_arm","draw":deepcopy(near)}
    if output=="primary-front": nodes["exact_primary_subset"]={"layer":"primary_front","draw":deepcopy(near_palm)}
    if output=="free-palm": nodes["exact_free_subset"]={"layer":"free_palm","draw":deepcopy(free_palm)}
    views[view]={"parts":deepcopy(parts),"nodes":nodes};sources[view]=source_url
    jv={"id":view,"offset":[0,0]}
    if output=="core": jv["protected_regions"]=[{"name":"literal_c1_core_entire","region":[0,0,63,63],"mode":"exact"}]
    if output=="body": jv["protected_regions"]=[{"name":"head_literal","region":[0,0,63,29],"mode":"exact"},{"name":"lower_body_literal","region":[0,43,63,63],"mode":"exact"}]
    jviews.append(jv)
recipe={"job":{"canvas":[64,64],"frame_count":1,"durations_ms":[100],"views":jviews,"columns":1,
               "source_bookends_exact":False,"body_palette_exact":False,"require_clear_border":True,"overview_scale":4},
        "scene":{"palette":palette,"layers":layers,"views":views}}
HERE.mkdir(exist_ok=True)
(HERE/"source_C1_core_literal.png").write_bytes(CORE.read_bytes())
(HERE/"recipe.json").write_text(json.dumps(recipe,indent=2)+"\n",encoding="utf-8")
(HERE/"sources.json").write_text(json.dumps(sources)+"\n",encoding="utf-8")
(HERE/"preflight_footprints.json").write_text(json.dumps(footprints,indent=2)+"\n",encoding="utf-8")
(HERE/"authoring_contract.json").write_text(json.dumps({"core_sha256":proposal["core_sha256"],"masks":proposal["masks"],
 "primary_native":[37,34],"free_palm_native":[45,35],"tool_geometric_secondary_native":[43.92820323027551,30],
 "secondary_active":False,"body_pose_count":1,"tool_separate":True,"body_RGBA64":True,
 "visible_finger_to_shaft_gap_required_at47":True,"no_mask_expansion":True,
 "source_renderer":"PixelLab Workbench explicit artist commands only; no local game-raster painting",
 "included":0,"usd":0,"generation_jobs":0,"scope":"Static inert approach only, not L to C1 or timing/cycle/Main"},indent=2)+"\n",encoding="utf-8")
(HERE/"ledger.json").write_text(json.dumps({"status":"prepared_before_submission","body_pose_count":1,"workbench_calls":0,"drawing_id":None,
 "generation_jobs":0,"included":0,"usd":0,"balance_before":841,"permission":"One free L pose, frozen C1 core and masks; no Main/curve/closing frame"},indent=2)+"\n",encoding="utf-8")
print(json.dumps({"ready":True,"views":7,"body_pose_count":1,"core_sha256":proposal["core_sha256"],"footprints":footprints}))
