"""INERT NE lower-stroke assembly; it writes nothing until explicitly run.

Base is repaired NW de239, not the earlier retained A. Only NE K2/K3 may
receive real first-job outputs1/2. Four middle descriptors reuse existing
literal PNG/geometry with pending new bindings; no loader or alias changes.

Only a root invocation with real source/rig handoff + QA hashes may create a
NEW pending profile/audit. No raster authoring, engine, runtime, catalog,
pointer or source-file mutation occurs here. The retained NE/NW A verdict is
not inherited as approval. Native source palms and rendered contact remain
separate evidence. Helpers are copied from frozen c270c63a, never imported.
"""
from __future__ import annotations
import argparse
import copy
import hashlib
import json
import math
import uuid
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
PROJECT = next(path for path in HERE.parents if (path / "project.godot").is_file())
BASE = "res://assets/art/action_v6/mining_northwest_lowered_pilot01/integration01/profile_pending01.json"
BASE_SHA = "de2391c0ca3c9fe1ae1103ddc8b07bb4f1da03c9ef01bc07a84dfd1040622ae7"
ART_ROOT = "res://assets/art/action_v6/mining_northeast_lowered_pilot01/"
OLD_ROOT = "res://assets/art/action_v6/mining_northeast_body_pilot01/"
OLD_OBSERVATIONS = OLD_ROOT + "observations01.json"
OLD_OBSERVATIONS_SHA = "7af32797389ad8d9300a79657fbcb12239c82afd207aa88466ff0ca7c0fd0d21"
FAMILY_ID = "BL01105_mining_northeast_lowered_pilot01"
DATASET_ID = "BL01105_northeast_lowered_pilot01"
DIRECTION = "up_right"
TIERS = ("starter", "copper", "iron", "lunar")
DIRECTIONS = ("right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right")
VIEWS = ("up_right_canonical_east", "up_right_north_middle", "up_right_north_short")
EXISTING_VIEWS = ("up_right_canonical_east", "up_right_north_short")
MIDDLE_TEMPLATE = "up_left_north_middle"
NEW_MIDDLE = "up_right_north_middle"
VISUAL_FIELDS = ("layers", "sockets", "tool", "palm_provenance")
CLIP_PROTECTED = ("rigid_trajectory", "contact_phase", "contact_frame", "canvas", "pivot",
                  "registration_offset", "scale_height", "contact_native")
LOCKED_KEYS = (0, 1, 4)
NEW_KEYS = (2, 3)

def require(condition, message):
    if not condition:
        raise ValueError(str(message))


def local(path):
    require(isinstance(path, str) and path.startswith("res://") and "\\" not in path,
            "Normalized res:// project path required")
    relative = path.removeprefix("res://")
    require(relative and ".." not in Path(relative).parts and not Path(relative).is_absolute(), path)
    result = (PROJECT / relative).resolve()
    require(result.is_relative_to(PROJECT), "Path escapes project")
    return result


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def valid_sha(value):
    return isinstance(value, str) and len(value) == 64 and all(c in "0123456789abcdef" for c in value)


def read_json(path, expected):
    require(valid_sha(expected), "Explicit lowercase SHA256 required")
    file = local(path)
    require(file.is_file() and sha(file) == expected, (path, "missing/hash mismatch"))
    value = json.loads(file.read_text(encoding="utf-8"))
    require(isinstance(value, dict), (path, "object required"))
    return value


def image(path):
    require(isinstance(path, str) and path.startswith("res://assets/art/") and path.endswith(".png")
            and "/.test-fixtures/" not in path and "/idle/" not in path and "synthetic" not in path.lower(),
            "Real authored render PNG required")
    with Image.open(local(path)) as opened:
        return opened.convert("RGBA")


def pixel_sha(decoded):
    rgba = bytearray(decoded.tobytes())
    for offset in range(0, len(rgba), 4):
        if rgba[offset + 3] == 0:
            rgba[offset:offset + 3] = b"\0\0\0"
    return hashlib.sha256(rgba).hexdigest()


def point(value, integer=False):
    return isinstance(value, list) and len(value) == 2 and all(
        isinstance(v, (int, float)) and not isinstance(v, bool) and math.isfinite(v)
        and 0 <= v < 64 and (not integer or v == int(v)) for v in value)


def crop_rect(value, decoded):
    require(isinstance(value, list) and len(value) == 4 and all(
        isinstance(v, (int, float)) and not isinstance(v, bool) and math.isfinite(v)
        and v == int(v) for v in value), "Integer finite native region required")
    x, y, width, height = map(int, value)
    require(width == height == 64 and x >= 0 and y >= 0
            and x + width <= decoded.width and y + height <= decoded.height, "Native region outside image")
    return x, y, x + width, y + height


def evidence_refs(qa):
    require(qa.get("approved_source_layers_and_experimental_rig") is True,
            "Body-only QA cannot authorize assembly; source layers AND experimental rig QA required")
    require(qa.get("approved_publication", False) is False, "This assembly must not claim publication QA")
    entries = qa.get("evidence_refs")
    require(isinstance(entries, list) and entries, "Current QA evidence_refs required")
    result = {}
    for entry in entries:
        require(isinstance(entry, dict) and isinstance(entry.get("path"), str), "Invalid QA reference")
        name = "res://" + entry["path"].removeprefix("res://")
        expected = entry.get("sha256")
        require(valid_sha(expected) and name not in result, (name, "invalid/duplicate QA reference"))
        require(local(name).is_file() and sha(local(name)) == expected, (name, "QA-bound input changed"))
        result[name] = expected
    return result


def bind(evidence, path, expected):
    require(valid_sha(expected) and evidence.get(path) == expected and sha(local(path)) == expected,
            (path, "input must be bound by current source/rig QA"))


def palm_audit(raw, frame, observed, allowed_views):
    witnesses = observed.get("observed_actual_palms")
    require(isinstance(witnesses, list) and len(witnesses) == 2, "Primary/secondary observations required")
    named = {}
    for witness in witnesses:
        require(isinstance(witness, dict) and witness.get("role") in ("primary", "secondary"), "Named palm role required")
        role = witness["role"]
        require(role not in named and type(witness.get("visible")) is bool
                and type(witness.get("active")) is bool, "Duplicate/untyped palm observation")
        named[role] = witness
        if witness["visible"]:
            native = witness.get("native")
            require(point(native, integer=True), "Visible palm must identify a real integer native pixel")
            rgba = raw.getpixel(tuple(map(int, native)))
            require(rgba[3] > 0 and "#" + bytes(rgba).hex() == witness.get("actual_rgba"),
                    "Observed palm RGBA differs from accepted raw body")
        else:
            require(witness.get("actual_rgba") is None and isinstance(witness.get("note"), str)
                    and bool(witness["note"].strip()), "Occlusion requires null RGBA and an explicit authored-guide note")
    require(set(named) == {"primary", "secondary"}, "Both palm roles must be declared honestly")
    primary, secondary = named["primary"], named["secondary"]
    sockets, tool, provenance = frame["sockets"], frame["tool"], frame["palm_provenance"]
    native = primary.get("native")
    require(primary["active"] and point(native), "Primary must be an observed palm or an explicit new authored guide")
    require(sockets["primary_hand"] == native == tool["origin"], "Primary socket/tool origin must match exact observed/authored guide")
    require(provenance.get("hidden_primary") is (not primary["visible"]), "Hidden-primary flag differs from observation")
    record = provenance.get("primary", {})
    require(record.get("pixel") == native and record.get("observed") is primary["visible"]
            and record.get("rgba") == primary.get("actual_rgba"), "Primary provenance must not convert a guide into observed skin")
    require(sockets.get("secondary_active") is secondary["active"], "Secondary activation differs from observation")
    record = provenance.get("secondary", {})
    require(record.get("active") is secondary["active"], "Secondary provenance activation differs")
    if secondary["active"]:
        require(secondary["visible"] and sockets["secondary_hand"] == secondary["native"]
                and record.get("pixel") == secondary["native"] and record.get("rgba") == secondary["actual_rgba"],
                "Active secondary requires an observed actual skin pixel/socket")
    else:
        require(sockets.get("secondary_hand") == [0, 0], "Inactive secondary uses the literal sentinel, not a fabricated hand")
    require(type(tool.get("visible")) is bool and tool.get("view_id") in allowed_views
            and isinstance(tool.get("rotation"), (int, float)) and not isinstance(tool["rotation"], bool)
            and math.isfinite(tool["rotation"]) and tool.get("depth") == -10,
            "Only original directional projections with the authored behind-body depth are in scope")
    if not tool["visible"]:
        require(tool.get("visibility_reason") == "authored_occluded", "Hidden tool needs an authored occlusion reason")
    return {"primary": primary, "secondary": secondary,
            "hidden_primary_is_not_certified_palm": not primary["visible"]}


def canonical(value):
    # Typed JSON comparison also distinguishes an unexpected int/float rewrite.
    return json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def literal(first, second):
    return canonical(first) == canonical(second)


def generation_sources(evidence):
    path = ART_ROOT + "raw01/manifest01.json"
    expected = evidence.get(path)
    bind(evidence, path, expected)
    manifest = read_json(path, expected)
    job = manifest.get("job_id")
    require(isinstance(job, str), "Actual generation job identity required")
    try:
        require(str(uuid.UUID(job)) == job, "Canonical actual job identity required")
    except ValueError as error:
        raise ValueError("Invalid actual generation job identity") from error
    originals = manifest.get("originals")
    require(isinstance(originals, list) and len(originals) == 3,
            "Original manifest must retain exactly the3 job outputs, including unintegrated control0")
    selected = {}
    for entry in originals:
        require(isinstance(entry, dict) and type(entry.get("source_output_index")) is int
                and entry["source_output_index"] in (0, 1, 2)
                and entry["source_output_index"] not in selected, "Exact distinct output indices0/1/2 required")
        raw = "res://" + str(entry.get("path", "")).removeprefix("res://")
        require(raw.startswith(ART_ROOT + "raw01/") and valid_sha(entry.get("sha256")), "Original raw path/hash required")
        bind(evidence, raw, entry["sha256"])
        selected[entry["source_output_index"]] = {"path": raw, "sha256": entry["sha256"]}
    require(len({entry["path"] for entry in selected.values()}) == 3, "Three original files required")
    return {"manifest": {"path": path, "sha256": expected}, "job_id": job, "outputs": selected,
            "output0_control_not_integrated": True}


def build(args):
    base = read_json(BASE, BASE_SHA)
    require(base.get("family_id") == "BL01105_mining_northwest_lowered_pilot01"
            and base.get("review_status") == "pending", "Exact repaired NW de239 basis required")
    require(set(base["directions"]) == set(DIRECTIONS) and set(base["equipment"]) == set(TIERS)
            and sum(len(tier) for tier in base["equipment"].values()) == 64
            and len(base["source_hashes"]) == len(base["source_pixel_hashes"]) == 45,
            "Complete8x4/64-equipment/45-source basis required")
    old_entry = base["directions"][DIRECTION]
    old_clip = old_entry["clip"]
    require(old_clip["dataset_id"] == "BL01105_northeast_body_pilot01"
            and old_entry["duration_seconds"] == .475 and old_entry["contact_seconds"] == .14,
            "NE dataset and475/140 contract differ")
    require(len(old_clip["frames"]) == 5, "Five original keys required")
    frozen = {BASE: BASE_SHA, OLD_OBSERVATIONS: OLD_OBSERVATIONS_SHA}
    for name, expected in base["source_hashes"].items():
        require(sha(local(name)) == expected, (name, "Base source changed"))
        frozen[name] = expected
    old_observations = read_json(OLD_OBSERVATIONS, OLD_OBSERVATIONS_SHA)
    require([pose.get("index") for pose in old_observations["poses"]] == list(range(5)),
            "Pinned old observations differ")
    old_atlas_paths = {layer["path"] for frame in old_clip["frames"] for layer in frame["layers"]}
    require(old_atlas_paths == {OLD_ROOT + "atlas01/body_full.png"}, "One old NE atlas expected")
    old_atlas = image(next(iter(old_atlas_paths)))
    require(old_atlas.size == (320, 64), "Old native320x64 contract changed")
    handoff_path = ART_ROOT + "source_handoff01.json"
    handoff = read_json(handoff_path, args.handoff_sha)
    qa = read_json(args.source_rig_qa, args.qa_sha)
    evidence = evidence_refs(qa)
    generation = generation_sources(evidence)
    bind(evidence, handoff_path, args.handoff_sha)
    patch_ref = handoff["clip_patch"]
    require(set(patch_ref) == {"path", "sha256"}, "Exact clip-fragment reference required")
    require(patch_ref["path"].startswith(ART_ROOT), "Clip fragment must belong to this sibling")
    bind(evidence, patch_ref["path"], patch_ref["sha256"])
    patch = read_json(patch_ref["path"], patch_ref["sha256"])
    basis = {"path": BASE, "sha256": BASE_SHA}
    require(literal(handoff.get("profile_source"), basis) and literal(patch.get("profile_source"), basis)
            and handoff.get("dataset_id") == patch.get("dataset_id") == DATASET_ID,
            "Handoff/patch must pin repairedNWde239 and the new NE dataset")
    require(set(patch["direction_patches"]) == {DIRECTION}, "Only NE is in scope")
    fragment = patch["direction_patches"][DIRECTION]
    require(set(fragment) == {"frames", "observations"}
            and set(fragment["frames"]) == set(map(str, range(5))), "Exactly five frames and observations required")
    observed_ref = fragment["observations"]
    require(set(observed_ref) == {"path", "sha256"} and observed_ref["path"].startswith(ART_ROOT),
            "Exact sibling observation reference required")
    bind(evidence, observed_ref["path"], observed_ref["sha256"])
    observed = read_json(observed_ref["path"], observed_ref["sha256"])
    require(observed.get("direction") == DIRECTION and observed.get("dataset_id") == DATASET_ID
            and all(literal(observed.get(key), old_clip[key]) for key in
                    ("canvas", "pivot", "registration_offset", "scale_height")), "Native observed contract changed")
    poses = observed.get("poses")
    require(isinstance(poses, list) and len(poses) == 5
            and [pose.get("index") for pose in poses] == list(range(5)), "Five ordered observations required")
    atlas_path = ART_ROOT + "atlas01/body_full.png"
    additions, added_pixels = patch["source_hashes_added"], patch["source_pixel_hashes_added"]
    require(isinstance(additions, dict) and isinstance(added_pixels, dict)
            and set(additions) == set(added_pixels) == {atlas_path}
            and atlas_path not in base["source_hashes"], "Exactly one new fullbody atlas; no partitions/fallback")
    bind(evidence, atlas_path, additions[atlas_path])
    atlas = image(atlas_path)
    require(atlas.size == (320, 64) and pixel_sha(atlas) == added_pixels[atlas_path],
            "Native320x64 atlas/pixel hash mismatch")
    clip = copy.deepcopy(old_clip)
    rasters, new_raws, audits = set(), set(), []
    for index, observation in enumerate(poses):
        old_frame = old_clip["frames"][index]
        frame = copy.deepcopy(fragment["frames"][str(index)])
        require(set(frame) == set(old_frame) and all(literal(frame[key], value)
                for key, value in old_frame.items() if key not in VISUAL_FIELDS),
                (index, "All nonvisual fields, start_phase and authored_key stay literal"))
        layers = [{"path": atlas_path, "rect": [index * 64, 0, 64, 64], "depth": 0}]
        require(literal(frame["layers"], layers) and literal(observation["layers"], layers)
                and literal(observation["layer_sha256"], additions)
                and literal(observation["frame_tool"], frame["tool"]), "Fullbody region/observed rig mismatch")
        raw_path, raw_sha = observation["whole_source"], observation["whole_source_sha256"]
        bind(evidence, raw_path, raw_sha)
        raw_image = image(raw_path)
        require(raw_image.size == (64, 64), "All native body sources must remain64x64")
        region = atlas.crop(crop_rect(layers[0]["rect"], atlas))
        require(region.tobytes() == raw_image.tobytes(), "Atlas region differs from accepted raw RGBA")
        if index in LOCKED_KEYS:
            expected_frame = copy.deepcopy(old_frame)
            require(len(expected_frame["layers"]) == 1, "Locked fullbody source structure changed")
            expected_frame["layers"][0]["path"] = atlas_path
            require(literal(frame, expected_frame), (index, "Only locked layer.path may change"))
            expected_observation = copy.deepcopy(old_observations["poses"][index])
            expected_observation["layers"] = layers
            expected_observation["layer_sha256"] = additions
            require(literal(observation, expected_observation), "Locked raw/palm observations must stay literal")
            old_region = old_atlas.crop(crop_rect(old_frame["layers"][0]["rect"], old_atlas))
            require(region.tobytes() == old_region.tobytes(), "K0/K1/K4 pixel crop must remain literal")
            audit = palm_audit(raw_image, frame, observation, VIEWS)
        else:
            require(type(observation.get("source_output_index")) is int
                    and observation["source_output_index"] == index - 1
                    and observation.get("source_job_id") == generation["job_id"]
                    and literal({"path": raw_path, "sha256": raw_sha}, generation["outputs"][index - 1]),
                    "K2/K3 require actual same-job outputs1/2, bound to original manifest; no remapping/control0")
            new_raws.add(raw_path)
            require(set(frame["tool"]) == set(old_frame["tool"])
                    and all(literal(frame["tool"][key], value) for key, value in old_frame["tool"].items()
                            if key not in ("origin", "rotation", "view_id"))
                    and frame["tool"]["view_id"] == "up_right_north_middle"
                    and frame["tool"]["visible"] is True,
                    "K2/K3 use existing visible middle only; no tool resize/alias/visibility workaround")
            require(set(frame["sockets"]) == set(old_frame["sockets"])
                    and all(literal(frame["sockets"][key], value) for key, value in old_frame["sockets"].items()
                            if key not in ("primary_hand", "secondary_hand"))
                    and frame["sockets"].get("secondary_active") is True,
                    "Secondary activity/other socket fields cannot be disabled to hide a missed grip")
            audit = palm_audit(raw_image, frame, observation, ("up_right_north_middle",))
            for role, side, relation in (("primary", "LEFT", "far"), ("secondary", "RIGHT", "near")):
                witness = audit[role]
                require(witness["visible"] is True and witness["active"] is True
                        and witness.get("character_side") == side and witness.get("camera_relation") == relation,
                        "K2/K3 need two visible real witnesses with unchanged LEFT-butt/RIGHT-upper identity")
        raster = pixel_sha(region)
        rasters.add(raster)
        audits.append({"key": index, "whole_source": raw_path, "whole_source_sha256": raw_sha,
                       "source_output_index": observation.get("source_output_index"),
                       "source_generation_job_id": observation.get("source_job_id"),
                       "render_path": atlas_path, "rect": layers[0]["rect"], "canonical_RGBA_sha256": raster,
                       "raw_union_equal": True, "locked_old_crop_literal": index in LOCKED_KEYS,
                       "palm_audit": audit})
        clip["frames"][index] = frame
    require(len(rasters) == 5 and len(new_raws) == 2, "Five distinct visible rasters/two distinct new sources required")
    clip["dataset_id"], clip["review_status"], clip["revision"] = DATASET_ID, "pending", int(old_clip["revision"]) + 1
    require(all(literal(clip[key], old_clip[key]) for key in CLIP_PROTECTED), "Clock/native contract changed")
    lineage = {"base": basis, "handoff": {"path": handoff_path, "sha256": args.handoff_sha},
               "clip_fragment": patch_ref, "observations": observed_ref,
               "source_layers_rig_QA": {"path": args.source_rig_qa, "sha256": args.qa_sha},
               "old_dataset_id": old_clip["dataset_id"], "new_dataset_id": DATASET_ID,
               "locked_keys": list(LOCKED_KEYS), "new_source_keys": list(NEW_KEYS),
               "source_generation_manifest": generation["manifest"], "source_generation_job_id": generation["job_id"],
               "job_output0_control_not_integrated": True, "K2_source_output_index": 1, "K3_source_output_index": 2,
               "no_source_output_remapping": True,
               "inherited_review_metadata_is_historical": True,
               "rendered_contact_cycle_approved": False, "normal_publication": False}
    clip.setdefault("provenance", {})["northeast_lowered01"] = copy.deepcopy(lineage)
    candidate = copy.deepcopy(base)
    candidate["family_id"], candidate["review_status"] = FAMILY_ID, "pending"
    candidate["directions"][DIRECTION]["clip"] = clip
    bindings, added_definitions = [], []
    for tier in TIERS:
        views = {view for view in candidate["equipment"][tier] if view.startswith(DIRECTION + "_")}
        require(views == set(EXISTING_VIEWS) and NEW_MIDDLE not in candidate["equipment"][tier],
                "Base must contain only the two existing NE projections")
        for view in EXISTING_VIEWS:
            entry = candidate["equipment"][tier][view]
            require(entry["dataset_id"] == old_clip["dataset_id"], "Inherited NE dataset differs")
            entry["dataset_id"] = DATASET_ID
            bindings.append(f"equipment.{tier}.{view}.dataset_id")
        template = base["equipment"][tier][MIDDLE_TEMPLATE]
        require(str(template["id"]).count(MIDDLE_TEMPLATE) == 1, "Literal source ID must identify its NW middle projection")
        added = copy.deepcopy(template)
        added["id"] = str(template["id"]).replace(MIDDLE_TEMPLATE, NEW_MIDDLE, 1)
        added["dataset_id"], added["review_status"] = DATASET_ID, "pending"
        candidate["equipment"][tier][NEW_MIDDLE] = added
        normalized = copy.deepcopy(added)
        for key in ("id", "dataset_id", "review_status"):
            normalized[key] = template[key]
        require(literal(normalized, template), "New NE middle must preserve every source PNG/anchor/segment/scale field")
        require(added["path"] in base["source_hashes"], "Middle PNG must already exist in the base source closure")
        added_definitions.append({"tier": tier, "view_id": NEW_MIDDLE, "copied_from_view": MIDDLE_TEMPLATE,
                                  "new_id": added["id"], "review_status": "pending",
                                  "only_changed_fields_from_template": ["id", "dataset_id", "review_status"]})
    require(len(bindings) == 8 and len(added_definitions) == 4
            and sum(len(tier) for tier in candidate["equipment"].values()) == 68,
            "Exactly8 existing dataset rebinds plus4 new pending definitions:64to68")
    for tier in TIERS:
        require(set(candidate["equipment"][tier]) == set(base["equipment"][tier]) | {NEW_MIDDLE}, "No other equipment descriptor may be added")
        for view, previous in base["equipment"][tier].items():
            normalized = copy.deepcopy(candidate["equipment"][tier][view])
            if view in EXISTING_VIEWS:
                normalized["dataset_id"] = previous["dataset_id"]
            require(literal(normalized, previous), "All64 existing definitions stay literal apart from8 NE dataset rebinds")
    for direction in set(DIRECTIONS) - {DIRECTION}:
        require(literal(candidate["directions"][direction], base["directions"][direction]),
                "All seven other directions, including repaired N/NW and five views, stay literal")
    require(literal({key: value for key, value in candidate["directions"][DIRECTION].items() if key != "clip"},
                    {key: value for key, value in old_entry.items() if key != "clip"}), "Directional clock fields changed")
    required = {layer["path"] for entry in candidate["directions"].values()
                for frame in entry["clip"]["frames"] for layer in frame["layers"]}
    required.update(entry["path"] for tier in candidate["equipment"].values() for entry in tier.values())
    require(not old_atlas_paths & required and required == (set(base["source_hashes"]) - old_atlas_paths) | {atlas_path}
            and len(required) == 45, "Exact45 closure:44retained+one new atlas; remove references only")
    candidate["source_hashes"], candidate["source_pixel_hashes"] = {}, {}
    for name in sorted(required):
        raw_digest, pixels = sha(local(name)), pixel_sha(image(name))
        require(raw_digest == base["source_hashes"].get(name, additions.get(name))
                and pixels == base["source_pixel_hashes"].get(name, added_pixels.get(name)),
                (name, "Source bytes/canonical RGBA changed"))
        candidate["source_hashes"][name], candidate["source_pixel_hashes"][name] = raw_digest, pixels
    candidate.setdefault("provenance", {})["northeast_lowered01"] = copy.deepcopy(lineage)
    for name, expected in (evidence | {handoff_path: args.handoff_sha, args.source_rig_qa: args.qa_sha}).items():
        require(frozen.get(name, expected) == expected, "Conflicting evidence/source SHA")
        frozen[name] = expected
    current = {name: sha(local(name)) for name in frozen}
    require(current == frozen, "A base/QA/handoff/raw/atlas changed during assembly")
    output = HERE / args.output
    audit_path = HERE / (output.stem + "_assembly_audit.json")
    require(output.parent == HERE and output.name == args.output and output.suffix == ".json",
            "Plain sibling JSON filename required")
    require(not output.exists() and not audit_path.exists(), "Never overwrite an earlier candidate/audit")
    encoded = (json.dumps(candidate, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
    report = {"scope": "Inert-until-invoked NE pending metadata assembly;68definitions reuse literal projections, no engine/raster/publication",
              "profile_path": "res://" + output.relative_to(PROJECT).as_posix(),
              "profile_sha256": hashlib.sha256(encoded).hexdigest(), "builder_sha256": sha(Path(__file__)),
              "base_sha256": BASE_SHA, "status": "pending", "source_count": 45, "generation_outputs_preserve_original_mapping": True,
              "retained_render_sources": 44, "removed_render_references_only": sorted(old_atlas_paths),
              "new_render_sources": additions, "old_source_files_deleted": False,
              "locked_frames_only_layer_path_changed": list(LOCKED_KEYS), "other_seven_views_literal": True,
              "direction_clocks_native_geometry_literal": True, "base_equipment_definition_count": 64, "equipment_definition_count": 68,
              "only_existing_equipment_changes": bindings, "added_equipment_definitions": added_definitions, "body_regions": audits,
              "source_hashes_before": frozen, "source_hashes_after": current,
              "palms_RGBA_is_not_skin_classification": True, "working_edge_is_not_damage_authority": True,
              "renderer_precision_executed": False, "rendered_composition_approved": False,
              "contact_cycle_approved": False, "normal_publication": False}
    with audit_path.open("x", encoding="utf-8", newline="\n") as file:
        file.write(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    with output.open("xb") as file:
        file.write(encoded)
    print(json.dumps(report, ensure_ascii=False))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--handoff-sha", required=True)
    parser.add_argument("--source-rig-qa", required=True)
    parser.add_argument("--qa-sha", required=True)
    parser.add_argument("--output", default="profile_pending01.json")
    try:
        build(parser.parse_args())
    except (ValueError, KeyError, TypeError, OSError) as error:
        raise SystemExit("Refused; no approved profile/publication created: " + str(error)) from error


if __name__ == "__main__":
    main()
