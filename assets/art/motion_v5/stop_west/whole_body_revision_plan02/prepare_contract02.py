"""Prepare drawing-only contract; no raster writes, service calls or engine."""
from pathlib import Path
import hashlib
import json
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").exists())
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE / "drawing_contract02.json").exists(), "Preserve prior proposal."
old_path = ROOT / "assets/art/motion_v5/stop_west/whole_body_bridge_plan01/proposal.json"
old = json.loads(old_path.read_text(encoding="utf-8-sig"))
allowed = {(x, row["y"]) for row in old["mask"]["allowed_scanlines"] for a,b in row["x_ranges_inclusive"] for x in range(a,b+1)}
assert len(allowed)==1130
pins = old["literal_nearsole_patch"]
assert all((p["x"],p["y"]) not in allowed for p in pins)
source = ROOT / old["source"]["path"]
with Image.open(source) as image:
    assert image.size==(64,64)
    assert all(list(image.convert("RGBA").getpixel((p["x"],p["y"])))==p["RGBA"] for p in pins)
guides = {
    "A_open_turn": {"near_elbow_approximate":[35,35],"near_cuff_approximate":[34,42]},
    "B_receive_turn": {"near_elbow_approximate":[36,35],"near_cuff_approximate":[35,42]}}
assert all(tuple(point) in allowed for pose in guides.values() for point in pose.values())
regions = [
    {"feature":"head_face_identity","rect_inclusive":[18,4,43,22]},
    {"feature":"neck_collar_shoulders","rect_inclusive":[23,23,40,31]},
    {"feature":"chest_strap_planes","rect_inclusive":[23,29,42,40]},
    {"feature":"complete_near_arm","rect_inclusive":[31,28,41,45]},
    {"feature":"cuff_palm_connection","rect_inclusive":[31,39,39,46]},
    {"feature":"occluded_far_arm_if_visible","rect_inclusive":[23,29,29,42]},
    {"feature":"waist_pelvis","rect_inclusive":[23,40,41,47]},
    {"feature":"knees_legs","rect_inclusive":[21,45,39,53]},
    {"feature":"boots","rect_inclusive":[21,47,39,58]}]
for region in regions:
    x0,y0,x1,y1 = region["rect_inclusive"]
    region["editing_scope"]="Intersection with inherited exact allowed scanlines only; rectangle is not a filled silhouette or expanded permission."
    region["observed_joint_measurement"]=False
inputs = [old_path,source,
    ROOT/"assets/art/motion_v3/hero/idle/left/00.png",
    ROOT/"assets/art/motion_v5/stop_west/bridge_w0_revision01/revision_original.png",
    ROOT/"assets/art/motion_v5/stop_west/whole_body_bridge_pilot01/candidate_original.png",
    ROOT/"assets/art/motion_v5/stop_west/whole_body_bridge_pilot01/source_handoff01.json",
    ROOT/"docs/evidence/e1_tile_alignment_20261022/qa_W0_bridge_native01_review.md"]
refs=[{"path":p.relative_to(ROOT).as_posix(),"sha256":sha(p)} for p in inputs]
data={"schema_version":1,"status":"drawing proposal only; no pixels, timing, integration or acceptance",
    "scope":"Two own W0 body-turn bridge drawings, A opens body rotation and B receives it before the current idle. Not a mathematical proof that one bridge is impossible.",
    "source":old["source"],"endpoint_idle":old["references"][1],
    "metadata_each_pose":{"canvas":[64,64],"pivot":[32,60],"registration_offset":[0,1],"scale_height":56,"duration_seconds":None},
    "inherited_mask":{"reference":old_path.relative_to(ROOT).as_posix(),"sha256":sha(old_path),
        "allowed_count":1130,"protected_RGBA_count":2966,"allowed_scanlines":old["mask"]["allowed_scanlines"],
        "no_silent_expansion":True,"no_new_opacity_y_inclusive":[59,63]},
    "literal_nearsole_patch":pins,"guide_points_not_measured_joints_or_sockets":guides,
    "feature_regions":regions,"poses":[
        {"id":"A_open_turn","design_events":["Head identity conserved while face/neck start turning.","Collar wedge and two chest planes visibly begin opening, not a flat vertical strip.","Shoulder cap and bent sleeve carry continuous elbow/cuff/palm chain.","Pelvis and both legs turn with the torso while five sole pixels stay literal."],
         "reject_if":"Only the head rotates; shoulder/chest/pelvis remain profile or sleeve stays a vertical panel."},
        {"id":"B_receive_turn","design_events":["Shoulder/chest/collar and strap approach current idle orientation before endpoint.","Near sleeve/cuff/palm settle as a complete limb; far arm may stay legitimately occluded.","Hip/leg overlap and boot planes approach idle without a new step or sole translation.","Idle should retain only short settling and its existing registration, not dominant body opening."],
         "reject_if":"Most shoulder/pelvis opening, material change or leg swap still occurs at idle."}],
    "future_complementary_layers":["body_core","near_arm"],
    "layer_contract":"Both64x64, exact composite, no duplicated near-arm pixels in core; protected RGBA and pins verified in composite.",
    "authoring_order":"Coordination reviews plan, then draw/review A before drawing B; both require own independent artistic gates before timing/controller.",
    "stop_if":"Natural anatomy needs protected pixels, new alpha below58, changed pins/registration, or a broader envelope. Report exact conflict instead of moving ground or concealing cut with duration.",
    "input_refs":refs,"new_game_pixels":0,"new_jobs":0,"engine_calls":0,"USD":0,
    "artistic_approval":False,"timing_approved":False,"W4_approved":False,"coverage_added":0,"publication":False}
(HERE/"drawing_contract02.json").write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
assert all(sha(ROOT/r["path"])==r["sha256"] for r in refs)
(HERE/"readback02.json").write_text(json.dumps({"scope":"Drawing proposal contract only, no pixel generation or execution.",
    "inputs_before_after":refs,"inputs_stable":True,"mask_preserved":True,"allowed_count":len(allowed),
    "pins_count":len(pins),"guide_points_inherited_mask":True,
    "contract_sha256":sha(HERE/"drawing_contract02.json"),"plan_sha256":sha(HERE/"PLAN.md"),
    "new_game_pixels":0,"new_jobs":0,"engine_calls":0,"coverage_added":0},ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
print(json.dumps({"inputs":len(refs),"mask_unchanged":True,"pins":5,"guide_points":4,"new_game_pixels":0,"engine_calls":0}))
