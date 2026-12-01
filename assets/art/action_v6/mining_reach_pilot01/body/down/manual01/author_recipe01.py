"""Author a single S forward-fold still through PixelLab's exact draw recipe.

Reads source pixels and emits a recipe, not a locally painted game image.
The Workbench renders all three deliverable layers/views from that recipe.
"""
from pathlib import Path
import hashlib
import json
from PIL import Image

ROOT = Path("C:/Users/Sammy/Documents/ChatGPT/Lunavale Game")
OUT = Path(__file__).resolve().parent
SOURCE_DIR = ROOT / "assets/art/action_v6/mining_tile_contact01/body/down/contact02"
raw = json.loads((SOURCE_DIR / "plan.json").read_text(encoding="utf-8"))
source = Image.open(SOURCE_DIR / "candidate.png").convert("RGBA")
hands = Image.open(SOURCE_DIR / "hands_front.png").convert("RGBA")
original_path = ROOT / raw["source"].removeprefix("res://")
original = Image.open(original_path).convert("RGBA")
assert hashlib.sha256(original_path.read_bytes()).hexdigest() == raw["source_sha256"]

def color(rgba):
    return "#" + "".join(f"{value:02x}" for value in rgba)

def polygon(points, shade):
    return {"op": "polygon", "points": points, "color": shade}

head_pixels = []
for x, y in raw["head_source_pixels"]:
    at = (x, y + 5)  # literal current-contact registration from the old plan
    rgba = source.getpixel(at)
    assert rgba == original.getpixel((x, y)) and rgba[3]
    head_pixels.append([x, at[1] + 12, color(rgba)])

hand_pixels = []
for y in range(hands.height):
    for x in range(hands.width):
        rgba = hands.getpixel((x, y))
        if rgba[3]:
            hand_pixels.append([x, y + 14, color(rgba)])
assert hands.getpixel((28, 50))[3] and hands.getpixel((33, 56))[3]

boot_pixels = []
for x, y in raw["protected_boot_pixels"]:
    rgba = original.getpixel((x, y))
    assert rgba[3]
    boot_pixels.append([x, y, color(rgba)])

# Existing own-source ramps only. The new silhouette folds at the waist;
# elbows have their own outline and shaded plane, not a stretched cutout.
palette = {
    "ink": "#141e1fff", "black": "#090808ff",
    "cloth": "#1c4949ff", "shade": "#1b3e3eff", "light": "#2e4f40ff",
    "pants": "#624127ff", "pantshade": "#4f291eff", "pantlight": "#754f2aff",
    "strap": "#62321fff", "strapshade": "#2b1a13ff", "straplight": "#844424ff",
    "shirt": "#d9a876ff", "shirtshade": "#af9564ff", "shirtlight": "#f7d9aeff",
}
legs = [
    polygon([[26,42],[34,43],[35,49],[30,54],[28,57],[23,56],[22,51],[25,48]], "strapshade"),
    polygon([[27,44],[32,45],[32,49],[28,53],[26,55],[23,54],[24,50]], "pants"),
    polygon([[26,45],[28,46],[27,50],[25,52],[24,52],[24,49]], "pantlight"),
    polygon([[31,42],[36,43],[39,48],[41,51],[40,54],[36,54],[33,49],[29,49]], "strapshade"),
    polygon([[33,44],[36,45],[38,49],[39,51],[37,52],[35,49],[31,48]], "pantshade"),
    {"op":"pixels", "pixels":boot_pixels},
]
bag = [
    polygon([[39,43],[42,44],[44,47],[44,53],[41,56],[38,54],[38,47]], "strapshade"),
    polygon([[40,45],[42,46],[43,48],[43,52],[41,54],[39,52],[39,48]], "strap"),
    polygon([[40,46],[42,47],[42,49],[40,49]], "straplight"),
]
torso = [
    polygon([[24,45],[29,45],[32,47],[36,45],[39,47],[40,53],[38,57],[34,59],[28,58],[23,55],[22,49]], "ink"),
    polygon([[25,46],[29,46],[30,49],[29,55],[27,57],[24,54],[23,49]], "cloth"),
    polygon([[24,48],[26,47],[27,49],[26,53],[25,55],[24,53]], "light"),
    polygon([[27,48],[29,48],[29,54],[28,57],[26,56],[27,53]], "shade"),
    polygon([[31,47],[34,46],[36,48],[36,55],[33,58],[29,56],[30,51]], "shirtshade"),
    polygon([[31,48],[33,48],[34,50],[34,55],[32,56],[30,54]], "shirt"),
    polygon([[32,48],[33,48],[33,51],[31,51]], "shirtlight"),
    polygon([[36,46],[38,47],[39,50],[38,54],[37,57],[34,58],[35,53]], "cloth"),
    polygon([[36,49],[37,48],[38,50],[37,54],[36,55]], "light"),
    polygon([[37,55],[38,53],[38,56],[36,58],[34,58],[35,57]], "shade"),
    polygon([[26,46],[28,46],[31,50],[34,55],[34,58],[32,57],[29,52],[26,49]], "strapshade"),
    polygon([[27,47],[28,47],[31,51],[33,55],[33,56],[31,54],[29,51]], "strap"),
]
near_arm = [
    polygon([[22,47],[26,48],[26,51],[23,56],[22,59],[24,61],[24,65],[20,65],[18,61],[17,57],[18,52]], "ink"),
    polygon([[22,49],[24,49],[24,52],[21,57],[20,59],[22,62],[22,64],[20,63],[19,60],[18,57],[19,53]], "cloth"),
    polygon([[21,50],[22,50],[21,54],[19,57],[19,59],[18,57],[19,53]], "light"),
    polygon([[22,56],[23,54],[22,58],[21,59],[23,62],[23,64],[22,64],[20,60]], "shade"),
]
far_arm = [
    polygon([[36,47],[40,47],[42,51],[43,55],[43,59],[40,64],[37,68],[34,68],[33,65],[36,61],[38,57],[38,53]], "ink"),
    polygon([[38,49],[40,50],[41,53],[42,57],[41,60],[38,65],[36,67],[35,66],[37,62],[39,58],[39,54]], "cloth"),
    polygon([[38,49],[39,49],[40,52],[41,55],[41,57],[40,56],[39,53]], "light"),
    polygon([[40,59],[41,58],[40,61],[38,65],[36,67],[35,66],[37,62]], "shade"),
]
body_nodes = {
    "legs": {"layer":"body", "at":[0,0], "draw":legs},
    "bag": {"layer":"body", "at":[0,0], "draw":bag},
    "torso": {"layer":"body", "at":[0,0], "draw":torso},
    "head": {"layer":"body", "at":[0,0], "draw":[{"op":"pixels","pixels":head_pixels}]},
    "near_arm": {"layer":"body", "at":[0,0], "draw":near_arm},
    "far_arm": {"layer":"body", "at":[0,0], "draw":far_arm},
}
hand_node = {"layer":"hands", "at":[0,0], "draw":[{"op":"pixels","pixels":hand_pixels}]}
recipe = {
    "job": {"canvas":[64,96],"frame_count":1,"durations_ms":[100],
        "views":[{"id":view,"offset":[0,0]} for view in ["composite","body_base","hands_front"]],
        "source_bookends_exact":False,"body_palette_exact":True,"require_clear_border":True},
    "scene": {"palette":palette,"layers":[{"id":"body","name":"Body - authored fold"},{"id":"hands","name":"Body - literal palms"}],
        "views": {
            "composite":{"nodes":dict(body_nodes, palms=hand_node)},
            "body_base":{"nodes":body_nodes},
            "hands_front":{"nodes":{"palms":hand_node}},
        }},
}
source_palette = {tuple(rgba) for _,rgba in source.getcolors() if rgba[3]}
all_used = {tuple(int(v[i:i+2],16) for i in [1,3,5,7]) for v in palette.values()}
for pixels in [head_pixels,hand_pixels,boot_pixels]:
    all_used.update(tuple(int(v[2][i:i+2],16) for i in [1,3,5,7]) for v in pixels)
assert all_used <= source_palette, "All colours must already belong to the current source"

contract = {
    "status":"manual_still_input_not_art_approval", "canvas":[64,96],"pivot":[32,60],"registration":[0,0],
    "head_source_pixel_translation":[0,12], "palms_source_pixel_translation":[0,14],
    "primary":[28,64],"secondary":[33,70],"grip_vector":[5,6],
    "head_pixels":len(head_pixels),"palms_pixels":len(hand_pixels),"boot_underlay_pixels":len(boot_pixels),
    "boot_policy":"Literal original own-source pixels at original coordinates, below torso/arms; final visibility must be measured, not inferred from the underlay.",
    "anatomy":"New shaded hip hinge, coat panels, shoulder/elbow/forearm planes; no stretched bitmap, rescaling, tool or target input.",
    "source_hashes":{str(p.relative_to(ROOT)).replace("\\","/"):hashlib.sha256(p.read_bytes()).hexdigest() for p in [SOURCE_DIR/"candidate.png",SOURCE_DIR/"hands_front.png",SOURCE_DIR/"plan.json",original_path]},
    "included_generations":0,"usd":0,"normal_publication":False,
}
for name,data in [("workbench_input01.json",recipe),("source_contract01.json",contract)]:
    target=OUT/name
    assert not target.exists(), target
    target.write_text(json.dumps(data,indent=2)+"\n",encoding="utf-8")
print(json.dumps({"head_pixels":len(head_pixels),"hands_pixels":len(hand_pixels),"boots":len(boot_pixels),"colours":len(all_used),"recipe_bytes":(OUT/"workbench_input01.json").stat().st_size}))
