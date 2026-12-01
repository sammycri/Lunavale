"""Repair the retained manual01 fold: shorten the front trunk and join pelvis.

Only emits a PixelLab drawing recipe. Boots, palm pixels, rigid gear and
their anchors keep the exact previous coordinates; no target is consulted.
"""
from pathlib import Path
import json

ROOT = Path("C:/Users/Sammy/Documents/ChatGPT/Lunavale Game")
OUT = Path(__file__).resolve().parent
OLD = OUT.parent / "manual01/workbench_input07_equipment_origin.json"
recipe = json.loads(OLD.read_text(encoding="utf-8"))

def poly(points, color):
    return {"op":"polygon","points":points,"color":color}

pelvis = [
    poly([[26,53],[33,53],[37,55],[38,58],[36,61],[32,63],[27,62],[25,58]], "strapshade"),
    poly([[27,54],[32,54],[35,56],[36,58],[34,60],[31,61],[28,60],[26,57]], "pants"),
    poly([[27,55],[29,55],[30,57],[29,60],[27,59],[26,57]], "pantlight"),
    poly([[32,56],[35,57],[35,59],[33,61],[31,61],[31,59]], "pantshade"),
]
torso = [
    poly([[23,49],[28,48],[34,49],[39,51],[39,55],[37,58],[33,60],[28,58],[23,56],[21,53]], "ink"),
    poly([[23,50],[27,49],[30,51],[29,55],[27,57],[23,55],[22,53]], "cloth"),
    poly([[23,51],[25,50],[27,51],[26,54],[24,55],[23,53]], "light"),
    poly([[27,52],[29,52],[29,55],[28,57],[26,56]], "shade"),
    poly([[31,52],[34,51],[36,53],[35,56],[32,58],[29,56]], "shirtshade"),
    poly([[31,53],[33,53],[34,55],[32,56],[30,55]], "shirt"),
    poly([[36,51],[38,52],[38,55],[36,57],[34,58],[34,55]], "cloth"),
    poly([[36,52],[37,53],[37,55],[35,56]], "light"),
    poly([[35,56],[37,55],[36,57],[34,58]], "shade"),
    poly([[25,49],[28,49],[31,53],[34,57],[33,59],[31,57],[28,53],[25,51]], "strapshade"),
    poly([[26,50],[28,50],[30,53],[32,56],[32,57],[30,55],[28,52]], "strap"),
]
near = [
    poly([[22,51],[26,52],[25,56],[22,59],[24,62],[24,65],[20,65],[18,62],[17,58],[19,54]], "ink"),
    poly([[22,53],[24,53],[23,56],[20,59],[22,62],[22,64],[20,63],[19,60],[18,58],[20,55]], "cloth"),
    poly([[21,54],[22,54],[20,57],[19,59],[18,58],[20,55]], "light"),
    poly([[22,57],[23,56],[21,59],[23,62],[23,64],[22,64],[20,60]], "shade"),
]
far = [
    poly([[35,51],[38,52],[40,55],[42,58],[42,61],[39,65],[37,68],[34,68],[33,65],[36,61],[37,58],[36,55]], "ink"),
    poly([[37,53],[38,54],[39,56],[41,59],[40,62],[37,66],[36,67],[35,66],[37,62],[38,59],[38,56]], "cloth"),
    poly([[37,53],[38,54],[39,57],[39,59],[38,57]], "light"),
    poly([[39,61],[40,60],[39,63],[37,66],[36,67],[35,66],[37,62]], "shade"),
]
for view in recipe["scene"]["views"].values():
    nodes = view["nodes"]
    if "torso" not in nodes:
        continue
    # The original boot grid stays after the new trouser mass on its underlay.
    nodes["legs"]["draw"][-1:-1] = pelvis
    nodes["bag"]["at"] = [0,-4]
    nodes["torso"]["draw"] = torso
    nodes["near_arm"]["draw"] = near
    nodes["far_arm"]["draw"] = far
    nodes["head"]["draw"][0]["at"][1] += 6
    # Head occludes the shoulder connection, as it does in a forward fold.
    head = nodes.pop("head")
    nodes["head"] = head

target=OUT/"workbench_input01.json"
assert not target.exists()
target.write_text(json.dumps(recipe,indent=2)+"\n",encoding="utf-8")
contract={
    "status":"repaired_still_pending_independent_review", "from_retained":"manual01",
    "canvas":[64,96],"pivot":[32,60],"registration":[0,0],
    "primary":[28,64],"secondary":[33,70],"grip_vector":[5,6],
    "head_translation_from_current_source":[0,18],"palms_translation_from_current_source":[0,14],
    "repairs":["Compressed chest plane and shallow collar instead of long frontal shirt", "Authored pelvis/trouser mass joins the gap between forearms and supported legs", "Shoulders and elbows lower with the fold, shortening the apparent arm loop", "Bag lifted behind torso to reveal more of the fixed rear boot", "Head draws after shoulder planes; source face/hair pixels remain literal"],
    "boot_policy":"Same78 original own-source boot pixels at same coordinates on the underlay; final visible count is measured separately.",
    "equipment":"Unchanged starter south_contact source/rotation/origin, separate context-only layer; never embedded into hero body.",
    "included_generations":0,"usd":0,"normal_publication":False,
}
(OUT/"source_contract01.json").write_text(json.dumps(contract,indent=2)+"\n",encoding="utf-8")
print("Authored manual02 recipe ready")
