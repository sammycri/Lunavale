"""Pure rig proposal; no bitmap, runtime, catalog or profile modifications."""
from pathlib import Path
import hashlib
import json
import math

HERE = Path(__file__).resolve().parent
PICKAXE = HERE.parents[1]
geometry_path = PICKAXE / "grip_revision_02/geometry_analysis.json"
geometry = json.loads(geometry_path.read_text(encoding="utf-8"))
scale = 47/56


def rig(phase):
    u = phase/.2
    x, y, a = 12+4*u, -33+6*u, math.radians(90*u)
    tip = (32+x/scale, 60+y/scale)
    p = (tip[0]-10*math.cos(a)-23*math.sin(a),
         tip[1]-10*math.sin(a)+23*math.cos(a))
    s = (p[0]+8*math.sin(a), p[1]-8*math.cos(a))
    return {"phase": phase, "tip_logical": [x, y], "angle_degrees": 90*u,
            "primary": p, "secondary_grip": s}


def chain(hand, side):
    shoulder = (34, 31) if side == "LEFT" else (35, 32)
    a = geometry["arm_chain_lengths_native"][side]["upper"]
    b = geometry["arm_chain_lengths_native"][side]["forearm"]
    d = math.dist(shoulder, hand)
    reachable = abs(a-b) <= d <= a+b
    return {"reachable": reachable, "shoulder": shoulder, "distance": d,
            "upper": a, "forearm": b, "extension_margin": a+b-d,
            "elbow_internal_degrees": math.degrees(math.acos(max(-1, min(1,
                (a*a+b*b-d*d)/(2*a*b))))) if reachable else None}


waypoints = [(0., (43, 38)), (.08, (41, 28))]
for phase, offset in ((.16, (2, 2)), (.18, (1, 0)), (.2, (0, 0))):
    s = rig(phase)["secondary_grip"]
    waypoints.append((phase, (s[0]+offset[0], s[1]+offset[1])))


def free_hand(phase):
    for (ta, a), (tb, b) in zip(waypoints, waypoints[1:]):
        if ta <= phase <= tb:
            u = (phase-ta)/(tb-ta)
            return tuple(a[i]+(b[i]-a[i])*u for i in (0, 1))
    raise ValueError(phase)


samples = []
for i in range(129):
    p = rig(.2*i/128)
    p["free_hand"] = free_hand(p["phase"])
    p["primary_chain"] = chain(p["primary"], "LEFT")
    p["forced_secondary_chain"] = chain(p["secondary_grip"], "RIGHT")
    p["free_secondary_chain"] = chain(p["free_hand"], "RIGHT")
    p["secondary_active"] = p["phase"] >= .2
    samples.append(p)

result = {"status": "hypothesis_only_no_authored_pose_or_profile_acceptance",
    "same_tip_path": "phase0(12,-33)/0deg to phase.20(16,-27)/90deg",
    "same_tool_grips": [[14,32], [14,24]], "scale": scale,
    "free_hand_waypoints_native": [{"phase": t, "hand": h, "secondary_active": t >= .2}
                                    for t, h in waypoints],
    "minimum_primary_elbow_degrees": min(p["primary_chain"]["elbow_internal_degrees"] for p in samples),
    "minimum_forced_secondary_elbow_degrees": min(p["forced_secondary_chain"]["elbow_internal_degrees"] for p in samples),
    "minimum_free_secondary_elbow_degrees": min(p["free_secondary_chain"]["elbow_internal_degrees"] for p in samples),
    "all_primary_and_free_secondary_samples_reachable": all(p[k]["reachable"] for p in samples
        for k in ("primary_chain", "free_secondary_chain")),
    "maximum_ground_radius_in_preparation": max(math.hypot(p["tip_logical"][0], p["tip_logical"][1]+12) for p in samples),
    "samples": samples, "source_geometry_sha256": hashlib.sha256(geometry_path.read_bytes()).hexdigest(),
    "limits": "Illustrative guide joints only. Continuous authored arms/palms, tool/body occlusion, depth partition and actual animation cadence remain unproved. secondary_active does not hide a free hand."}
(HERE/"calculations.json").write_text(json.dumps(result, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")
print(json.dumps({k: result[k] for k in ("minimum_primary_elbow_degrees",
    "minimum_forced_secondary_elbow_degrees", "minimum_free_secondary_elbow_degrees",
    "all_primary_and_free_secondary_samples_reachable", "maximum_ground_radius_in_preparation")}, ensure_ascii=False))
