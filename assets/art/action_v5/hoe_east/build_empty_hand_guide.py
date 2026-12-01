"""Second skeleton hypothesis: empty hands and a grounded pull after contact.

This writes pose/request data, not raster artwork. Existing source PNGs and the
rejected first skeleton remain immutable. A returned body must still be reviewed.
"""
import json
import math
from pathlib import Path

ROOT = Path(__file__).parent
OUT = ROOT / "skeleton_02"
OUT.mkdir(exist_ok=True)
request = json.loads((ROOT / "skeleton_01/request.json").read_text("utf-8"))
guide = json.loads((ROOT / "skeleton_01/guide.json").read_text("utf-8"))

def rotate(point, degrees):
    angle = math.radians(degrees)
    return (point[0]*math.cos(angle)-point[1]*math.sin(angle),
            point[0]*math.sin(angle)+point[1]*math.cos(angle))

# Keep the impact intact. Pull along the ground from61.787 to55.821 native x;
# then lift during recovery. The old145degree pose sank the head below the feet.
anchors = {
    7: ((41.96613464564211,29.03027254401856),125),
    9: ((36.0,29.03027254401856),125),
    11: ((33.0,30.0),100),
    13: ((30.0,39.0),90),
}
for frame in range(7,14):
    low = max(index for index in anchors if index<=frame)
    high = min(index for index in anchors if index>=frame)
    t = 0.0 if low==high else (frame-low)/(high-low)
    a,b = anchors[low],anchors[high]
    hand = tuple(a[0][axis]+(b[0][axis]-a[0][axis])*t for axis in range(2))
    angle = a[1]+(b[1]-a[1])*t
    offset = rotate((0,-12),angle)
    secondary = (hand[0]+offset[0],hand[1]+offset[1])
    edge_offset = rotate((14,-34),angle)
    edge = (hand[0]+edge_offset[0],hand[1]+edge_offset[1])
    pose = guide["frames"][frame]
    pose.update(primary_hand=hand,secondary_hand=secondary,
                angle_degrees=angle,working_edge=edge)
    pose["joints_pixels"]["LEFT ARM"] = hand
    pose["joints_pixels"]["RIGHT ARM"] = secondary
    # Elbows lead the hand during pull and settle into the reference afterward.
    if frame in (8,9):
        pose["joints_pixels"]["LEFT ELBOW"] = (34,28)
        pose["joints_pixels"]["RIGHT ELBOW"] = (40,35)
    for joint in request["keypoints"][frame]:
        x,y = pose["joints_pixels"][joint["label"]]
        joint.update(x=x/64,y=y/64)

request.update(action="empty handed reach and retract",
    description="Brown-haired young man with teal jacket, brown trousers and boots, tan satchel; both bare empty closed hands individually visible, consistent small pixel art body.",
    seed=20261021)
guide["hypothesis"] = "Positive empty-hand appearance and neutral motion label; same planted impact, ground-level pull, then lift. No body or tool bitmap has been edited."
guide["prior_rejected_job"] = "44de3a4c-74d2-45fa-a5e4-798ce7a0cbe8"
for frame in guide["frames"]:
    assert frame["joints_pixels"]["RIGHT LEG"] == [31,58]
    assert frame["joints_pixels"]["LEFT LEG"] == [37,51]
    assert all(0 <= value < 64 for pair in frame["joints_pixels"].values() for value in pair)
    if 7 <= frame["frame"] <= 9:
        assert abs(frame["working_edge"][1]-60) < 1e-6
assert math.dist(guide["frames"][7]["working_edge"],guide["contact_native"]) < 1e-6
(OUT / "request.json").write_text(json.dumps(request,indent=2),"utf-8")
(OUT / "guide.json").write_text(json.dumps(guide,indent=2),"utf-8")
print(json.dumps({"request":str(OUT/"request.json"),"frames":15,
                  "contact":guide["frames"][7]["working_edge"],
                  "grounded_pull_frames":[7,8,9],"cost_expected":4}))
