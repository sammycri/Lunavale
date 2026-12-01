"""Author a fixed 18-joint east rig and rigid tool guide; no sprite editing.

The PNG reference is native64x64, feet anchor32,60. Output canvases and the
common import transform must be observed after generation, never inferred per
frame from bounding boxes. Tool grips are authored before seeing the result.
"""
import base64
import json
import math
from pathlib import Path

OUT = Path(__file__).parent / "skeleton_01"
OUT.mkdir(parents=True, exist_ok=True)
REFERENCE = Path("assets/art/motion_v3/hero/idle/right/00.png")
LABELS = ["NOSE", "NECK", "RIGHT SHOULDER", "RIGHT ELBOW", "RIGHT ARM",
          "LEFT SHOULDER", "LEFT ELBOW", "LEFT ARM", "RIGHT HIP",
          "RIGHT KNEE", "RIGHT LEG", "LEFT HIP", "LEFT KNEE", "LEFT LEG",
          "RIGHT EYE", "LEFT EYE", "RIGHT EAR", "LEFT EAR"]
BASE = dict(zip(LABELS, [(40,22),(33,28),(29,30),(28,37),(28,45),
    (34,30),(35,34),(36,40),(30,44),(30,51),(31,58),
    (34,43),(36,47),(37,51),(38,20.5),(39,20.5),(30,23),(32,23)]))
NEAR = {"RIGHT SHOULDER", "RIGHT ELBOW", "RIGHT ARM", "RIGHT HIP", "RIGHT KNEE", "RIGHT LEG"}
FACE = {"NOSE", "RIGHT EYE", "LEFT EYE", "RIGHT EAR", "LEFT EAR"}

def posed(head=(0,0), **overrides):
    result = dict(BASE)
    for label in FACE:
        result[label] = (BASE[label][0]+head[0], BASE[label][1]+head[1])
    result.update({key.replace("_", " "): value for key, value in overrides.items()})
    return result

# Frame, primary (far/rear hand), tool angle, and body joint changes. A15frame
# sequence allows anticipation, planted downstroke, pull and recovery separately.
ANCHORS = {
  0: {"joints":posed(), "hand":None, "angle":90},
  1: {"joints":posed(RIGHT_ELBOW=(35,27),LEFT_ELBOW=(39,27)), "hand":(36,34), "angle":30},
  3: {"joints":posed(head=(-1,-1),NECK=(32,27),RIGHT_SHOULDER=(29,28),LEFT_SHOULDER=(34,29),RIGHT_ELBOW=(27,20),LEFT_ELBOW=(39,23)), "hand":(33,24), "angle":-10},
  5: {"joints":posed(head=(2,1),NECK=(35,29),RIGHT_SHOULDER=(33,32),LEFT_SHOULDER=(36,31),RIGHT_ELBOW=(40,25),LEFT_ELBOW=(35,24),RIGHT_HIP=(31,45),RIGHT_KNEE=(32,52)), "hand":(36,27), "angle":70},
  7: {"joints":posed(head=(5,3),NECK=(38,31),RIGHT_SHOULDER=(37,35),LEFT_SHOULDER=(38,33),RIGHT_ELBOW=(44,31),LEFT_ELBOW=(35,25),RIGHT_HIP=(32,47),LEFT_HIP=(35,45),RIGHT_KNEE=(34,53),LEFT_KNEE=(38,48)), "hand":(41.96613464564211,29.03027254401856), "angle":125},
  9: {"joints":posed(head=(3,3),NECK=(36,31),RIGHT_SHOULDER=(35,36),LEFT_SHOULDER=(37,33),RIGHT_ELBOW=(42,37),LEFT_ELBOW=(34,28),RIGHT_HIP=(32,46),LEFT_HIP=(35,44),RIGHT_KNEE=(33,53),LEFT_KNEE=(37,48)), "hand":(38,35), "angle":145},
  11: {"joints":posed(head=(1,1),NECK=(34,29),RIGHT_SHOULDER=(32,32),LEFT_SHOULDER=(35,31),RIGHT_ELBOW=(39,35),LEFT_ELBOW=(31,32),RIGHT_HIP=(31,45),RIGHT_KNEE=(31,52)), "hand":(35,36), "angle":110},
  13: {"joints":posed(RIGHT_ELBOW=(35,34),LEFT_ELBOW=(33,34)), "hand":(30,39), "angle":90},
  14: {"joints":posed(), "hand":None, "angle":90},
}

def lerp(a,b,t): return (a[0]+(b[0]-a[0])*t, a[1]+(b[1]-a[1])*t)
def rotate(p, angle):
    r=math.radians(angle)
    return (p[0]*math.cos(r)-p[1]*math.sin(r),p[0]*math.sin(r)+p[1]*math.cos(r))
def packed(joints):
    return [{"label":label,"x":joints[label][0]/64,"y":joints[label][1]/64,
             "z_index":20 if label in FACE else 14 if label in NEAR else 6}
            for label in LABELS]

keypoints=[]
guides=[]
for frame in range(15):
    low=max(index for index in ANCHORS if index<=frame)
    high=min(index for index in ANCHORS if index>=frame)
    a,b=ANCHORS[low],ANCHORS[high]
    t=0 if low==high else (frame-low)/(high-low)
    joints={label:lerp(a["joints"][label],b["joints"][label],t) for label in LABELS}
    hand=None
    angle=a["angle"]+(b["angle"]-a["angle"])*t
    if a["hand"] is not None and b["hand"] is not None:
        hand=lerp(a["hand"],b["hand"],t)
        secondary_offset=rotate((0,-12),angle)
        joints["LEFT ARM"]=hand
        joints["RIGHT ARM"]=(hand[0]+secondary_offset[0],hand[1]+secondary_offset[1])
    elif frame in ANCHORS and a["hand"] is not None:
        hand=a["hand"]
        secondary_offset=rotate((0,-12),angle)
        joints["LEFT ARM"]=hand
        joints["RIGHT ARM"]=(hand[0]+secondary_offset[0],hand[1]+secondary_offset[1])
    assert set(joints)==set(LABELS)
    assert joints["RIGHT LEG"]==BASE["RIGHT LEG"] and joints["LEFT LEG"]==BASE["LEFT LEG"]
    for point in joints.values(): assert all(0<=v<64 for v in point), (frame,point)
    edge=None
    if hand:
        delta=rotate((14,-34),angle)
        edge=(hand[0]+delta[0],hand[1]+delta[1])
    guides.append({"frame":frame,"phase":frame/14,"tool_visible":hand is not None,
        "primary_hand":hand,"secondary_hand":joints["RIGHT ARM"] if hand else None,
        "angle_degrees":angle,"working_edge":edge,"joints_pixels":joints})
    keypoints.append(packed(joints))

contact=guides[7]["working_edge"]
expected=(32+25*56/47,60)
assert math.dist(contact,expected)<1e-8
guide={"status":"authored_before_generation_not_artwork_approval","reference_canvas":[64,64],
    "reference_pivot":[32,60],"reference_path":str(REFERENCE),"reference_native_height":56,
    "facing":"east","view":"low top-down","frames":guides,"contact_frame":7,
    "contact_native":expected,"contact_error_before_raster":math.dist(contact,expected),
    "feet_policy":"Both ankle joints fixed to source pixels in every pose; no world motion or per-frame recentering",
    "camera_policy":"Same64x64 reference and low top-down view; inspect returned canvases before a single common import transform"}
(OUT/"guide.json").write_text(json.dumps(guide,indent=2),encoding="utf-8")
request={"action":"two-handed hoe dig-pull mime","description":"The exact unarmed brown-haired young hero with teal jacket, brown trousers and boots, tan satchel, individually readable empty closed hands. No held object, pole, tool, weapon, particle or ground.",
    "direction":"east","view":"low top-down","template_id":"mannequin","seed":20261020,
    "no_background":True,"first_frame_base64":base64.b64encode(REFERENCE.read_bytes()).decode(),
    "first_frame_keypoints":packed(BASE),"keypoints":keypoints}
(OUT/"request.json").write_text(json.dumps(request,indent=2),encoding="utf-8")
print(json.dumps({"frames":len(keypoints),"joints_per_frame":len(LABELS),"contact_native":contact,
    "working_point":expected,"source_bytes":REFERENCE.stat().st_size,"request":str(OUT/"request.json")}))
