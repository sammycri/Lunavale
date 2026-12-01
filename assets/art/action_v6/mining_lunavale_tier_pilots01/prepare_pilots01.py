"""Prepare native vector/pixel commands only. Pillow inspects sources; it never paints."""
from copy import deepcopy
from hashlib import sha256
import json
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = next(parent for parent in HERE.parents if (parent / "project.godot").exists())
C = "docs/evidence/e1_closure_20261023/"
INVENTORY = C + "Starter_family_tiers_inventory02.json"
MASTER = C + "starter_family_review01/GPU_QA02/review01.json"
EXPECTED = {
    INVENTORY: "220d0fc1089f61acce51647fb6194f382044ebcb70dc61d2605cecbbfb353649",
    MASTER: "caa70897bcfac9c7dba6c3dfbf6e26fdd1f08a9de96a2da0ff0a5073fa644325",
}
SOURCE_RECIPES = {
    "E": "assets/art/action_v6/mining_east_projection01/tool01/recipe_native01.json",
    "S": "assets/art/action_v6/mining_south_projection01/tool01/recipe_native01.json",
    "N": "assets/art/action_v6/mining_north_human_pilot02/tool_lunavale01/recipe_native01.json",
}
JOB_NAMES = {"E": "east01", "S": "south01", "N": "north01"}
PALETTES = {
    "copper": {"steel_dark": "#674434", "steel_mid": "#ac7249", "steel_light": "#dfa96e", "hardware": "#efc68c"},
    "iron": {"steel_dark": "#43545f", "steel_mid": "#819ba5", "steel_light": "#d1dcd5", "hardware": "#a8bdc0"},
    "lunar": {"steel_dark": "#374853", "steel_mid": "#71899a", "steel_light": "#c6d8d1", "hardware": "#59b5ac"},
}

# Manually located exposed collar faces. These are not bbox fits, inferred masks,
# copied/transformed hardware rasters, or common-coordinate stamps across angles.
# top = five exposed plane samples; mid = three underside/side samples; lower = bevel.
SURFACES = {
    "E": {
        "raised": {"top": [[12,12],[13,12],[14,12],[15,12],[16,12]], "mid": [[12,13],[13,13],[15,13]], "lower": [14,14]},
        "advance": {"top": [[12,13],[13,13],[14,13],[15,13],[16,13]], "mid": [[12,14],[13,14],[15,14]], "lower": [14,15]},
        "contact": {"top": [[12,14],[13,14],[14,14],[15,14],[16,14]], "mid": [[12,15],[13,15],[15,15]], "lower": [14,16]},
        "recover": {"top": [[12,18],[13,18],[14,18],[15,18],[16,18]], "mid": [[12,19],[13,19],[15,19]], "lower": [14,20]},
    },
    "S": {
        "raised": {"top": [[12,11],[13,11],[14,11],[15,11],[16,11]], "mid": [[12,12],[13,12],[15,12]], "lower": [14,13]},
        "advance": {"top": [[12,11],[13,11],[14,11],[15,11],[16,11]], "mid": [[12,12],[13,12],[15,12]], "lower": [14,13]},
        "contact": {"top": [[12,12],[13,12],[14,12],[15,12],[16,12]], "mid": [[12,13],[13,13],[15,13]], "lower": [14,14]},
        "recover": {"top": [[12,11],[13,11],[14,11],[15,11],[16,11]], "mid": [[12,12],[13,12],[15,12]], "lower": [14,13]},
    },
    "N": {
        "raised": {"top": [[23,32],[24,32],[25,32],[26,32],[27,32]], "mid": [[23,33],[24,33],[25,33]], "lower": None},
        "advance": {"top": [[24,38],[25,38],[26,38],[27,38],[28,38]], "mid": [[24,39],[25,39],[26,39]], "lower": None},
        "contact": {"top": [[23,50],[24,50],[25,50],[26,50],[27,50]], "mid": [[23,51]], "lower": None},
        "withdraw": {"top": [[23,43],[24,43],[25,43],[26,43],[27,43]], "mid": [[23,44],[24,44],[25,44]], "lower": None},
    },
}

def local(path):
    return ROOT / str(path).removeprefix("res://")

def digest(path):
    return sha256(local(path).read_bytes()).hexdigest()

def load(path):
    return json.loads(local(path).read_text(encoding="utf-8-sig"))

def write_new(path, value):
    with Path(path).open("x", encoding="utf-8", newline="\n") as handle:
        handle.write(json.dumps(value, ensure_ascii=False, indent=2) + "\n")

def hardware(tier, direction, pose):
    face = SURFACES[direction][pose]
    top, mid, lower = face["top"], face["mid"], face["lower"]
    # Authored stepped outlines of interior pieces, without any new opaque pixel.
    if tier == "copper":
        points = [(top[0], "steel_dark"), (top[1], "steel_mid"), (top[2], "hardware"),
                  (top[3], "steel_dark"), (mid[0], "steel_light")]
        if len(mid) > 1:
            points.append((mid[1], "steel_dark"))
        feature = "Asymmetric forged facet + one warm rivet and seating shadow"
    elif tier == "iron":
        points = [(top[0], "steel_light"), (top[1], "hardware"), (top[2], "steel_light"),
                  (top[3], "steel_mid"), (top[4], "steel_dark"), (mid[0], "steel_dark")]
        if len(mid) > 2:
            points += [(mid[1], "steel_mid"), (mid[2], "steel_dark")]
        feature = "Reinforced collar top flange + darker side return, two-plane bevel"
    else:
        points = [(top[1], "steel_mid"), (top[2], "hardware"), (mid[0], "hardware")]
        if lower is not None:
            points += [(mid[1], "steel_dark"), (lower, "hardware")]
        else:
            # North exposes a thin oblique face: do not force a full crescent.
            points.append((top[3], "steel_dark"))
        feature = "Contained angular moon channel; north only exposes its short edge"
    assert len({tuple(point) for point, _ in points}) == len(points)
    return [{"op": "pixels", "pixels": [[x,y,f"{tier}_{color}"] for (x,y),color in points]}], feature

def rekey_metal(ops, tier):
    result = deepcopy(ops)
    for op in result:
        for key in ("color", "outline"):
            if op.get(key) in ("steel_dark", "steel_mid", "steel_light"):
                op[key] = tier + "_" + op[key]
        if op["op"] == "pixels":
            for pixel in op["pixels"]:
                if pixel[2] in ("steel_dark", "steel_mid", "steel_light"):
                    pixel[2] = tier + "_" + pixel[2]
    return result

for path, pin in EXPECTED.items():
    assert digest(path) == pin
master = load(MASTER)
assert master["approved_starter_master_visual"] and master["approved_for_tier_derivation"]
inventory = load(INVENTORY)
refs = dict(EXPECTED)
jobs, contracts = [], []
for direction in ("E", "S", "N"):
    record = next(value for value in inventory["fixtures"] if value["name"] == direction)
    assert digest(record["fixture"]) == record["fixture_sha256"]
    refs[record["fixture"]] = record["fixture_sha256"]
    fixture = load(record["fixture"])
    recipe_path = SOURCE_RECIPES[direction]
    source_recipe = load(recipe_path)
    refs[recipe_path] = digest(recipe_path)
    base_view = next(iter(source_recipe["scene"]["views"].values()))
    source_path, source_info = next(iter(record["tool_sources"].items()))
    assert digest(source_path) == source_info["sha256"]
    refs[source_path] = source_info["sha256"]
    image = Image.open(local(source_path)).convert("RGBA")
    old_palette = source_recipe["scene"]["palette"]
    rgba = lambda value: tuple(bytes.fromhex(value.removeprefix("#"))) + (255,)
    steel = {rgba(old_palette[key]) for key in ("steel_dark", "steel_mid", "steel_light")}
    slot = [48,64] if direction == "N" else [40,56]
    assert source_info["native_canvas"] == [slot[0]*5, slot[1]]
    palette = {key: old_palette[key] for key in ("ink", "wood_dark", "wood_mid", "wood_light")}
    for tier, colors in PALETTES.items():
        palette.update({tier+"_"+key: value for key,value in colors.items()})
    views, key_contracts = {}, []
    feature_metadata = []
    for tier in PALETTES:
        view_id = direction.lower() + "-" + tier
        poses = {}
        for pose, source_pose in base_view["poses"].items():
            core = rekey_metal(source_pose["tool"]["draw"], tier)
            extras, feature = hardware(tier, direction, pose)
            poses[pose] = {"tool": {"draw": core}, "hardware": {"draw": extras}}
            # No source command's geometry, wood or ink label may change.
            reverse = deepcopy(core)
            for op in reverse:
                for key in ("color", "outline"):
                    if isinstance(op.get(key),str) and op[key].startswith(tier+"_steel_"):
                        op[key] = op[key].removeprefix(tier+"_")
                if op["op"] == "pixels":
                    for pixel in op["pixels"]:
                        if pixel[2].startswith(tier+"_steel_"):
                            pixel[2] = pixel[2].removeprefix(tier+"_")
            assert reverse == source_pose["tool"]["draw"]
            feature_metadata.append({"tier": tier, "pose": pose, "feature": feature,
                                     "exposed_surface_literal": SURFACES[direction][pose], "native_ops": extras})
        first_pose = base_view["frames"][0]
        views[view_id] = {"parts": {}, "nodes": {
            "tool": {"layer": "tool", "at": [0,0], "draw": poses[first_pose]["tool"]["draw"]},
            "hardware": {"layer": "hardware", "at": [0,0], "draw": poses[first_pose]["hardware"]["draw"]}},
            "poses": poses, "frames": deepcopy(base_view["frames"])}
        for key, pose in enumerate(base_view["frames"]):
            equipment = record["keys"][key]
            x,y,w,h = equipment["rect"]
            crop = image.crop((x,y,x+w,y+h))
            marks = poses[pose]["hardware"]["draw"][0]["pixels"]
            for px,py,color in marks:
                assert 0 < px < w-1 and 0 < py < h-1
                assert crop.getpixel((px,py)) in steel, (direction,pose,tier,px,py,crop.getpixel((px,py)))
                for anchor in (equipment["grip_primary"], equipment["grip_secondary"], equipment["working_edge"]):
                    assert max(abs(px-anchor[0]),abs(py-anchor[1])) > 1, (direction,pose,tier,"protected anchor",px,py)
                assert color in palette
            key_contracts.append({"tier": tier, "native_view_id": view_id, "key": key, "pose": pose,
                                  "starter_equipment_literal": equipment,
                                  "body_frame_literal": fixture["clip"]["frames"][key],
                                  "hardware_coordinates_verified_on_original_metal": [[px,py] for px,py,_ in marks],
                                  "crop_RGBA_sha256": sha256(crop.tobytes()).hexdigest()})
    # Three spatial patterns per pose, not three copies with palette-only changes.
    for pose in base_view["poses"]:
        spatial = [json.dumps([pixel[:2] for pixel in views[direction.lower()+"-"+tier]["poses"][pose]["hardware"]["draw"][0]["pixels"]])
                   for tier in PALETTES]
        assert len(set(spatial)) == 3
    recipe = {"job": {"canvas": slot, "frame_count": 5, "columns": 5,
        "durations_ms": [100,40,40,220,80], "views": [{"id": view, "offset": [0,0]} for view in views],
        "source_bookends_exact": False, "body_palette_exact": False, "body_prefix": "Tool",
        "require_clear_border": True, "overview_scale": 6 if direction != "N" else 5},
        "scene": {"version": 1, "template": "layered-drawing-v1", "palette": palette,
        "layers": [{"id": "tool", "name": "Tool - core own tier material"},
                   {"id": "hardware", "name": "Tool - authored forge collar channel"}], "views": views}}
    out = HERE / JOB_NAMES[direction]
    out.mkdir(exist_ok=False)
    contract = {"direction_name": direction, "direction": record["direction"],
        "fixture": record["fixture"], "fixture_sha256": record["fixture_sha256"],
        "starter_PNG": source_path, "starter_PNG_sha256": source_info["sha256"],
        "starter_native_recipe": recipe_path, "starter_native_recipe_sha256": refs[recipe_path],
        "slot": slot, "atlas_each_view": [slot[0]*5,slot[1]], "views": list(views),
        "palette": palette, "features": feature_metadata, "keys": key_contracts,
        "gameplay_duration_contact_ms": [475,190 if direction=="S" else 140],
        "native_transport_ms": [100,40,40,220,80],
        "postraster_required": ["exact alpha/ink/wood", "exact grips/edges and preserved neighborhoods",
            "NPZ recomposition", "tier-specific palette", "no orphan hardware", "view-specific 1x47px material QA"],
        "body_rig_and_timing_changed": False, "artwork_accepted": False, "publication": False}
    call = {"argv": ["draw", "--recipe", json.dumps(recipe,separators=(",", ":"))], "mode": "low",
        "notes": "Root-reviewed native FREE material pilots only: "+direction+" three own copper/iron/lunar views, five slots each. Existing own vector geometry/wood/ink/alpha/grips/edges are immutable. New internal forge/rivet, reinforced collar/bevel, contained lunar channel patterns are authored separately by visible face/pose. No PNG copy/flip/scale/painting, no AI, no bodies/rig/timing/controller edits. Native transport480ms is not gameplay475ms. Inspect actual output per view and source alpha/wood/ink masks before any approval; do not approve by palette or command counts. Nine pilots only, not complete tiers/profile/publication."}
    write_new(out / "request01.json", recipe)
    write_new(out / "service_call01.json", call)
    write_new(out / "contract01.json", contract)
    jobs.append({"direction": direction, "folder": out.relative_to(ROOT).as_posix(),
                 "request_sha256": digest(out / "request01.json"), "call_sha256": digest(out / "service_call01.json"),
                 "contract_sha256": digest(out / "contract01.json"), "views": list(views)})
    contracts.append(contract)

for path,pin in refs.items():
    assert digest(path) == pin
write_new(HERE / "preflight01.json", {"scope": "Command/source preflight, not raster or artistic acceptance",
    "source_refs_before_after": refs, "all_sources_stable": True, "jobs": jobs,
    "native_jobs_prepared": 3, "tier_direction_pilots": 9, "equipment_slots": 45,
    "geometry_commands_exact_except_metal_color_names": True,
    "all_hardware_coordinates_original_metal_only_and_outside_anchor_neighborhoods": True,
    "three_distinct_hardware_spatial_designs_per_pose": True,
    "body_rig_timing_fixtures_unchanged": True, "postraster_masks_and_QA_pending": True,
    "native_calls": 0, "AI_calls": 0, "engine_calls": 0, "PNG_written": 0, "USD": 0, "publication": False})
print(json.dumps({"jobs":jobs,"preflight_sha256":digest(HERE/"preflight01.json")},indent=2))
