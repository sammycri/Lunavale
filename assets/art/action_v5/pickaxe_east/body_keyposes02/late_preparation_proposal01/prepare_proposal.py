"""Read-only source measurements and labelled anatomical diagrams; no game raster authorship."""
from pathlib import Path
import hashlib
import json
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
BASE = HERE.parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").is_file())
TOOL = BASE.parent / "static_01/pickaxe_starter_east.png"
READ = [
    BASE / "rhythm_study01/PROPOSAL.md", BASE / "source_frames/00.png",
    BASE / "C1/body_base.png", BASE / "C1/arms.png", BASE / "C1/hands_front.png", BASE / "C1/composite.png",
    BASE / "C2/composite.png", BASE / "D2/composite.png", BASE / "D2/body_base.png",
    BASE / "main_holds01/fixture.json", BASE / "static_evidence01/ANATOMY.md",
    BASE / "main_holds01/evidence/gpu02/ABCD_clean_Main47_4x.png", TOOL,
    BASE / "C2/main_hold01/coordination_review.md", BASE / "C2/coordination_review.md",
    BASE / "C2/main_hold01/evidence/gpu01/C2_Main_contexts_4x.png",
    ROOT / "project.godot",
]
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
before = {p.relative_to(ROOT).as_posix(): sha(p) for p in READ}
body = Image.open(BASE / "C1/body_base.png").convert("RGBA")
body_pixels = np.array(body)
tool = Image.open(TOOL).convert("RGBA")
tool_pixels = np.array(tool)
ty, tx = np.where(tool_pixels[:, :, 3] > 0)
offsets = np.stack([tx - 14, ty - 32], axis=1)

def rotation(degrees):
    a = math.radians(degrees)
    return np.array([[math.cos(a), -math.sin(a)], [math.sin(a), math.cos(a)]])

def measure(name, P, degrees, free):
    P, free = np.array(P, float), np.array(free, float)
    R = rotation(degrees)
    S, edge = P + R @ [0, -8], P + R @ [10, -23]
    footprint = offsets @ R.T + P
    overlaps = []
    for sx, sy, (x, y) in zip(tx, ty, np.rint(footprint).astype(int)):
        if 0 <= x < 64 and 0 <= y <= 29 and body_pixels[y, x, 3]:
            overlaps.append({"tool_source": [int(sx), int(sy)], "body_rounded_centre": [int(x), int(y)]})
    shaft_unit = R @ [0, -1]
    nearest = P + np.dot(free - P, shaft_unit) * shaft_unit
    return {"name": name, "primary_native": P.tolist(), "rotation_degrees": degrees,
            "tool_secondary_native_not_free_palm": S.tolist(), "free_palm_proposed_native": free.tolist(),
            "free_to_shaft_centre_native": float(np.linalg.norm(free - nearest)),
            "free_to_tool_secondary_native": float(np.linalg.norm(free - S)),
            "working_edge_native": edge.tolist(), "working_edge_world": ((edge - [32, 60]) * 47 / 56).tolist(),
            "source_pixel_centres_overlap_core_head_y0_29": overlaps,
            "source_pixel_centres_overlap_count": len(overlaps),
            "tool_source_centres_bounds_native": [footprint.min(0).tolist(), footprint.max(0).tolist()],
            "head_overlap_is_rounded_source_centre_diagnostic_not_raster_certificate": True}

initial = measure("Initial hypothesis, not adopted", [35, 29], 30, [39, 35])
chosen = measure("L proposed inert late approach", [37, 34], 60, [45, 35])
C1P, C1S = np.array([30, 37]), np.array([37.72740661031255, 34.929447639179834])
chains = {
    "near_primary": {"shoulder": [29, 33], "elbow": [30.5, 39], "palm": [37, 34]},
    "far_free": {"shoulder": [36, 33], "elbow": [42, 38], "palm": [45, 35]},
}
for chain in chains.values():
    a, b, c = (np.array(chain[k]) for k in ("shoulder", "elbow", "palm"))
    chain["upper_projected_length_native"] = float(np.linalg.norm(a - b))
    chain["forearm_projected_length_native"] = float(np.linalg.norm(b - c))
    chain["meaning"] = "Authored anatomical guide only, not measured bones/IK or finished raster"

masks = {
    "core": {"source": "../C1/body_base.png", "edits": [], "rule": "Literal RGBA source; no translation or restoration proposed"},
    "near_arm": {"polygon_native": [[26,31],[31,30],[35,31],[39,31],[41,33],[40,36],[36,38],[32,42],[28,42],[26,38]],
                 "scope": "Complete sleeve/elbow/cuff/forearm/primary palm; opaque arm may naturally cover shirt, never head y<=29"},
    "far_arm": {"polygon_native": [[34,31],[39,31],[43,33],[47,32],[49,34],[48,38],[44,41],[39,42],[35,38]],
                "scope": "Complete free-hand chain, behind near arm; not a grip socket and not S=P"},
    "primary_front": {"rectangle_native": [35,32,40,37],
                      "rule": "Only exact subset of authored primary palm/cuff permitted above shaft later; no face/core copy"},
    "protected": {"head_hair_face": "all y0..29 literal", "lower_body": "all y43..63 literal", "core_RGBA": "entire core source unchanged"},
    "mask_status": "Proposed permissions, not segmentation of nonexistent art; actual masks must be recorded after any later authorization",
}
proposal = {
    "status": "One documentary keypose proposal; no authorship authorized/executed here",
    "new_pose_count": 1, "name": "L_late_inert_approach", "initial_hypothesis": initial, "chosen_hypothesis": chosen,
    "core_source": "../C1/body_base.png", "core_sha256": sha(BASE / "C1/body_base.png"),
    "tool_source": TOOL.relative_to(ROOT).as_posix(), "tool_sha256": sha(TOOL),
    "tool_canvas": [40,56], "tool_primary": [14,32], "tool_secondary": [14,24], "tool_working_edge": [24,9],
    "body_canvas": [64,64], "pivot": [32,60], "registration_offset": [0,0], "scale": "47/56",
    "secondary_active": False, "free_hand_not_runtime_socket": True, "primary_placeholder_warning": "No secondary_hand=P inference",
    "anatomical_chains": chains, "masks": masks,
    "unproved_next_gap_to_C1": {"primary_delta_native": (C1P - [37,34]).tolist(),
                                  "free_to_C1_secondary_delta_native": (C1S - [45,35]).tolist(),
                                  "canonical_tool_secondary_delta_native": (C1S - chosen["tool_secondary_native_not_free_palm"]).tolist(),
                                  "rotation_delta_degrees": 15,
                                  "not_a_curve_or_continuity_certificate": True},
    "phase": None, "final_cadence": "Awaiting coordination; this pose is ordered after B and before C1 only",
    "PixelLab_calls": 0, "generation_jobs": 0, "included": 0, "usd": 0, "Godot": False, "GPU": False,
    "runtime_API_changes": False, "new_game_pixels": False,
}
(HERE / "proposal.json").write_text(json.dumps(proposal, indent=2) + "\n", encoding="utf-8")

def font(size):
    for p in ("C:/Windows/Fonts/segoeui.ttf", "C:/Windows/Fonts/arial.ttf"):
        if Path(p).exists(): return ImageFont.truetype(p, size)
    return ImageFont.load_default()

# A diagnostic uses untouched source bitmaps as reference, plus vector masks/bones.
# Tool shown whole deliberately: it is not a world-depth/occlusion render.
SCALE, BORDER = 6, 24
panelw, panelh = 480, 524
board = Image.new("RGBA", (panelw * 3, panelh), (239,241,244,255))
titles = ["Initial hypothesis: not adopted", "L proposal: inert / one hand", "C1 accepted static reference"]
for i, (P, deg, free) in enumerate((([35,29],30,[39,35]),([37,34],60,[45,35]),([30,37],75,None))):
    origin = np.array([i*panelw + BORDER, 54])
    d = ImageDraw.Draw(board)
    d.text((i*panelw+16,12), titles[i], fill=(24,31,43), font=font(18))
    source = body if i < 2 else Image.open(BASE / "C1/composite.png").convert("RGBA")
    bg = Image.new("RGBA", (72,68), (222,227,233,255))
    bg.alpha_composite(source, (0,0))
    # Inverse rigid map onto diagnostic canvas; original source remains unmodified.
    R = rotation(deg)
    P = np.array(P)
    inv = R.T
    c = np.array([14,32]) - inv @ P
    transformed = tool.transform((72,68), Image.Transform.AFFINE,
                                 (inv[0,0],inv[0,1],c[0],inv[1,0],inv[1,1],c[1]), Image.Resampling.NEAREST)
    bg.alpha_composite(transformed)
    board.alpha_composite(bg.resize((72*SCALE,68*SCALE), Image.Resampling.NEAREST), tuple(origin))
    d = ImageDraw.Draw(board, "RGBA")
    pt = lambda p: tuple(origin + np.array(p)*SCALE)
    d.rectangle([pt([0,0]), pt([64,64])], outline=(140,145,150,255), width=1)
    if i == 1:
        for key, color in (("near_arm",(0,134,168,48)),("far_arm",(220,129,20,48))):
            poly = [pt(v) for v in masks[key]["polygon_native"]]
            d.polygon(poly, fill=color, outline=tuple(color[:3])+(210,))
        for key, color in (("near_primary", (0,120,166,255)),("far_free", (204,105,0,255))):
            chain = chains[key]
            points = [pt(chain[v]) for v in ("shoulder","elbow","palm")]
            d.line(points, fill=color, width=3)
            for x,y in points: d.ellipse((x-4,y-4,x+4,y+4), fill=(255,255,255,230), outline=color, width=2)
    sp = P + R @ [0,-8]
    for label, p, col in (("P", P, (0,111,159,255)),("tool S",sp,(88,84,105,255))):
        x,y = pt(p)
        d.ellipse((x-4,y-4,x+4,y+4), outline=col, width=2)
        d.text((x+6,y-17),label,fill=col,font=font(13))
    if free:
        x,y=pt(free)
        d.line((x-5,y,x+5,y), fill=(202,100,0), width=2)
        d.line((x,y-5,x,y+5), fill=(202,100,0), width=2)
        d.text((x+8,y+3),"FREE",fill=(175,80,0),font=font(13))
    lines = (["P(35,29), 30 deg; free(39,35)","P lies in jaw/neck region of C1 core.","Theoretical S is (39,22.07), NOT free hand."] if i == 0 else
             ["P(37,34), 60 deg; free(45,35)","Mask/bones are proposals, not new pixels.","Tool whole shown: no depth/occlusion proof."] if i == 1 else
             ["P(30,37), 75 deg; S(37.73,34.93)","Existing real arms and two grips.","L -> C1 transition remains unproved."])
    for j,line in enumerate(lines): d.text((i*panelw+16,469+j*17),line,fill=(33,43,54),font=font(13))
board.convert("RGB").save(HERE / "anatomical_diagram.png")
after = {p.relative_to(ROOT).as_posix(): sha(p) for p in READ}
audit = {"source_count": len(before), "sources_before": before, "sources_after": after,
         "mismatches": [p for p in before if before[p] != after[p]], "game_source_edits": False,
         "diagram_only_source_copies_and_vector_overlays": True, "new_game_rasters": False,
         "no_engine_or_remote_calls": True}
(HERE / "preservation_audit.json").write_text(json.dumps(audit, indent=2)+"\n",encoding="utf-8")
print(json.dumps({"sources":len(before), "mismatches":audit["mismatches"], "chosen":chosen,
                  "chains":chains},indent=2))
