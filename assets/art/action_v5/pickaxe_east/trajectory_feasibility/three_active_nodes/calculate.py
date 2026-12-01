"""Rig feasibility only: no image authoring, generation, or runtime mutation."""
from pathlib import Path
import hashlib
import json
import math

HERE = Path(__file__).resolve().parent
PICKAXE = HERE.parents[1]
ROOT = PICKAXE.parents[3]
geometry_path = PICKAXE / "grip_revision_02/geometry_analysis.json"
geometry = json.loads(geometry_path.read_text(encoding="utf-8"))
scale = 47 / 56
lengths = {s: (geometry["arm_chain_lengths_native"][s]["upper"],
               geometry["arm_chain_lengths_native"][s]["forearm"])
           for s in ("LEFT", "RIGHT")}


def pose(x, y, angle):
    a = math.radians(angle)
    tip = (32 + x / scale, 60 + y / scale)
    primary = (tip[0] - 10 * math.cos(a) - 23 * math.sin(a),
               tip[1] - 10 * math.sin(a) + 23 * math.cos(a))
    secondary = (primary[0] + 8 * math.sin(a),
                 primary[1] - 8 * math.cos(a))
    return {"tip_logical": [x, y], "angle_degrees": angle,
            "primary_native": primary, "secondary_native": secondary}


def chain(shoulder, hand, side):
    a, b = lengths[side]
    dx, dy = hand[0] - shoulder[0], hand[1] - shoulder[1]
    d = math.hypot(dx, dy)
    result = {"shoulder_native": shoulder, "distance": d,
              "upper": a, "forearm": b, "remaining_extension": a + b - d,
              "reachable": abs(a - b) <= d <= a + b}
    if not result["reachable"]:
        return result
    along = (a*a - b*b + d*d) / (2*d)
    height = math.sqrt(max(0, a*a - along*along))
    ux, uy = dx/d, dy/d
    result["elbow_solutions"] = [
        [shoulder[0] + along*ux - sign*height*uy,
         shoulder[1] + along*uy + sign*height*ux]
        for sign in (-1, 1)]
    result["elbow_internal_degrees"] = math.degrees(
        math.acos(max(-1, min(1, (a*a+b*b-d*d)/(2*a*b)))))
    return result


nodes = [(0.20, 16, -27, 90), (0.35, 16, -13, 150),
         (0.50, 25, -12, 100)]
samples = []
for segment in range(2):
    for i in range(9):
        if segment and i == 0:
            continue
        u = i/8
        first, last = nodes[segment], nodes[segment+1]
        p = pose(*(first[j] + (last[j]-first[j])*u for j in (1, 2, 3)))
        p["phase"] = first[0] + (last[0]-first[0])*u
        advance = u if segment == 0 else 1-u
        shoulders = {"LEFT": (34+3.5*advance, 31-.5*advance),
                     "RIGHT": (35+3.5*advance, 32-.5*advance)}
        p["chains"] = {s: chain(shoulders[s], p["primary_native" if s == "LEFT" else "secondary_native"], s)
                       for s in shoulders}
        samples.append(p)

middle = pose(16, -13, 150)
fixed_shoulders = {s: chain(sh, middle["primary_native" if s == "LEFT" else "secondary_native"], s)
                   for s, sh in (("LEFT", (34, 31)), ("RIGHT", (35, 32)))}
inputs = [geometry_path,
          PICKAXE / "static_01/pickaxe_starter_east.png",
          PICKAXE / "grip_revision_02/contact_body/contact_body.png"]
result = {
    "status": "guide_hypothesis_only_not_authored_pose_acceptance",
    "scale": scale, "pivot": [32, 60], "tip_pixel": [24, 9],
    "fixed_grips": [[14, 32], [14, 24]],
    "nodes": [{"phase": n[0], **pose(*n[1:])} for n in nodes],
    "ground_first_node": {"point": [16, -15], "radius": math.hypot(16, -15)},
    "fixed_shoulders_fail_at_middle": fixed_shoulders,
    "samples": samples,
    "all_17_chain_samples_reachable_with_authored_shoulders":
        all(c["reachable"] for p in samples for c in p["chains"].values()),
    "minimum_extension_margin_native":
        min(c["remaining_extension"] for p in samples for c in p["chains"].values()),
    "first_steel_pixel_center_bbox_native":
        [49.06382978723404, 7.829787234042556, 57.06382978723404, 27.829787234042556],
    "caveat": "No head/body art or depth transition is approved by IK. Initial hands lie behind the existing head silhouette. Active-prefix zero remains possible if the first active point already intersects a face.",
    "inputs": {str(p.relative_to(ROOT)).replace("\\", "/"): hashlib.sha256(p.read_bytes()).hexdigest()
               for p in inputs}}
(HERE / "calculations.json").write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(json.dumps({k: result[k] for k in ("all_17_chain_samples_reachable_with_authored_shoulders", "minimum_extension_margin_native", "ground_first_node")}, ensure_ascii=False))
