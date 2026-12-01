"""Continuous rigid-guide/arm-length preflight. Does not paint or fit to targets."""
from pathlib import Path
import hashlib
import json
import math

HERE = Path(__file__).resolve().parent
STATIC = HERE.parent / "static_01"
path = json.loads((HERE / "trajectory.json").read_text(encoding="utf-8"))
proposal = json.loads((STATIC / "view_proposal.json").read_text(encoding="utf-8"))
tool = json.loads((STATIC / "tool_contract.json").read_text(encoding="utf-8"))
scale = 47 / 56
body = proposal["body_hypothesis_only"]
keys = path["keys"]

def sample(phase):
    for a, b in zip(keys, keys[1:]):
        if phase <= b["phase"]:
            u = max(0, min(1, (phase - a["phase"]) / (b["phase"] - a["phase"])))
            return {
                "tip": [a["tip"][k] * (1-u) + b["tip"][k] * u for k in (0, 1)],
                "rotation_degrees": a["rotation_degrees"] * (1-u) + b["rotation_degrees"] * u,
            }
    return {k: keys[-1][k] for k in ("tip", "rotation_degrees")}

def rotate(p, angle):
    c, s = math.cos(angle), math.sin(angle)
    return [p[0]*c-p[1]*s, p[0]*s+p[1]*c]

def row(phase):
    pose = sample(phase)
    angle = math.radians(pose["rotation_degrees"])
    arms = {}
    for grip_name, side in (("grip_primary", "left"), ("grip_secondary", "right")):
        grip = tool[grip_name]
        delta = rotate([grip[k] - tool["working_edge"][k] for k in (0, 1)], angle)
        wrist_world = [pose["tip"][k] + delta[k]*scale for k in (0, 1)]
        wrist = [body["pivot"][k] - body["registration_offset"][k] + wrist_world[k]/scale for k in (0, 1)]
        shoulder = [body["shoulders_native_nominal_before_articulation"][side][k] + body["proposed_upper_body_shift_world"][k]/scale for k in (0, 1)]
        chain = body["chain_lengths_reference_native"][side]
        d = math.dist(wrist, shoulder)
        lower, upper = abs(chain["upper"]-chain["forearm"]), chain["upper"]+chain["forearm"]
        # Branch is fixed by side for the future guide; never chosen by a target.
        branch = 1 if side == "left" else -1
        elbow = None
        if lower <= d <= upper and d > 1e-9:
            along = (chain["upper"]**2-chain["forearm"]**2+d*d)/(2*d)
            height = math.sqrt(max(0, chain["upper"]**2-along*along))
            axis = [(wrist[k]-shoulder[k])/d for k in (0, 1)]
            elbow = [shoulder[0]+axis[0]*along-branch*axis[1]*height,
                     shoulder[1]+axis[1]*along+branch*axis[0]*height]
        arms[side] = {"grip": grip_name, "wrist_world": wrist_world, "wrist_native": wrist,
                      "shoulder_native_hypothesis": shoulder, "elbow_native_fixed_branch": elbow,
                      "branch": branch, "distance_native": d, "chain_min_native": lower,
                      "chain_max_native": upper, "upper_margin_native": upper-d,
                      "lower_margin_native": d-lower, "length_feasible": elbow is not None}
    active = path["active_from_phase"]-1e-9 <= phase <= path["active_to_phase"]+1e-9
    ground = [pose["tip"][0], pose["tip"][1]+12]
    return {"phase": phase, "seconds": phase*path["duration_seconds"], **pose,
            "active": active, "ground_relative_feet": ground, "ground_distance": math.hypot(*ground), "arms": arms}

dense = [row(i/10000) for i in range(10001)]
failures = [{"phase": r["phase"], "side": side, "distance_native": a["distance_native"],
             "chain_range": [a["chain_min_native"], a["chain_max_native"]]}
            for r in dense for side, a in r["arms"].items() if not a["length_feasible"]]
minimum = {side: min((r for r in dense), key=lambda r: r["arms"][side]["upper_margin_native"])
           for side in ("left", "right")}
active_max = max(r["ground_distance"] for r in dense if r["active"])
timed = [row(i/(30*path["duration_seconds"])) for i in range(round(30*path["duration_seconds"])+1)]
out = {
    "scope": "Pure rigid N path plus nominal two-link arms. No target data, solver, contact, painting, body, anatomy or occlusion certification.",
    "trajectory_sha256": hashlib.sha256((HERE/"trajectory.json").read_bytes()).hexdigest(),
    "source_sha256": tool["source_sha256"],
    "dense_samples": len(dense), "length_failures": failures,
    "active_ground_distance_max": active_max,
    "max25_active_only_pass": active_max <= 25+1e-9,
    "minimum_upper_margins": {side: {"phase": r["phase"], **r["arms"][side]} for side, r in minimum.items()},
    "key_samples": [row(k["phase"]) for k in keys],
    "note": "Chosen fixed elbow branches are a line-guide hypothesis. Even length-feasible chains may be anatomically poor or occluded. No optimization of path/shoulders against resources is permitted."
}
(HERE/"trajectory_audit.json").write_text(json.dumps(out,indent=2)+"\n",encoding="utf-8")
print(json.dumps({"dense_samples":len(dense), "length_failures":len(failures), "active_max":active_max,
                  "minimum_upper_margins":{s:{"phase":r["phase"],"margin":r["arms"][s]["upper_margin_native"]} for s,r in minimum.items()}}))
raise SystemExit(1 if failures or active_max>25+1e-9 else 0)
