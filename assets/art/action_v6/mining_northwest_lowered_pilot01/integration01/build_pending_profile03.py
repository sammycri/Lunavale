"""INERT native-settle NW assembly; it writes nothing until explicitly run.

Sibling03 preserves builders01/02. First-job output2 may become explicit
newK2; newK3 must be an actually recovered native Workbench drawing with a
QA-bound recipe/input/receipt. It is NOT an AI generation job. This script
grants neither draw permission nor source/rig/cycle acceptance.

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
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
PROJECT = next(path for path in HERE.parents if (path / "project.godot").is_file())
BASE = "res://assets/art/action_v6/mining_back_repair01/integration01/profile_pending01.json"
BASE_SHA = "96716c61638458261826074b4e9139d07ecc29d39ba42037db21b9a8a3801c36"
ART_ROOT = "res://assets/art/action_v6/mining_northwest_lowered_pilot01/"
OLD_ROOT = "res://assets/art/action_v6/mining_northwest_body_pilot01/"
OLD_OBSERVATIONS = OLD_ROOT + "observations01.json"
OLD_OBSERVATIONS_SHA = "775d12c47d7200f9b91edb56efe5cecbd16c62526222e3f162aaa1758d4fb5aa"
FAMILY_ID = "BL01105_mining_northwest_lowered_pilot01"
DATASET_ID = "BL01105_northwest_lowered_pilot01"
LINEAGE_CONTRACT = "res://docs/evidence/e1_tile_alignment_20261022/nw_native_settle_plan01/source_lineage_proposed03.json"
LINEAGE_CONTRACT_SHA = "6452a4731b3cba806331e4213881d5578eb72694ac42c7a7155768cea0747d6a"
FIRST_JOB_ID = "8e45b334-ee06-4307-966e-7c0140f3f22e"
CONTACT_RAW = ART_ROOT + "raw01/02.png"
CONTACT_RAW_SHA = "abd7cfdbb3cf974174c1941ecb89299ce5d61a3a1e43de64bb33038358946480"
SETTLE_ROOT = ART_ROOT + "settle03_native01/"
NATIVE_RECIPE = "res://docs/evidence/e1_tile_alignment_20261022/nw_native_settle_plan01/recipe_proposed01.json"
NATIVE_RECIPE_SHA = "9a31056dc8c83970c466e12f4c1ea2ac086ef76e727921cffdb9abf178bf3ead"
NATIVE_RECEIPT = SETTLE_ROOT + "receipt_draw01.json"
DIRECTION = "up_left"
TIERS = ("starter", "copper", "iron", "lunar")
DIRECTIONS = ("right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right")
VIEWS = ("up_left_canonical_east", "up_left_north_middle", "up_left_north_short")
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


def build(args):
    # This proposal pins lineage only; it is NOT source, rig or edit authority.
    read_json(LINEAGE_CONTRACT, LINEAGE_CONTRACT_SHA)
    read_json(NATIVE_RECIPE, NATIVE_RECIPE_SHA)
    base = read_json(BASE, BASE_SHA)
    require(base.get("family_id") == "BL01105_mining_back_repair01"
            and base.get("review_status") == "pending", "Exact retained A basis required")
    require(set(base["directions"]) == set(DIRECTIONS) and set(base["equipment"]) == set(TIERS)
            and sum(len(tier) for tier in base["equipment"].values()) == 64
            and len(base["source_hashes"]) == len(base["source_pixel_hashes"]) == 45,
            "Complete8x4/64-equipment/45-source basis required")
    old_entry = base["directions"][DIRECTION]
    old_clip = old_entry["clip"]
    require(old_clip["dataset_id"] == "BL01105_northwest_body_pilot01"
            and old_entry["duration_seconds"] == .475 and old_entry["contact_seconds"] == .14,
            "NW dataset and475/140 contract differ")
    require(len(old_clip["frames"]) == 5, "Five original keys required")
    frozen = {BASE: BASE_SHA, OLD_OBSERVATIONS: OLD_OBSERVATIONS_SHA, LINEAGE_CONTRACT: LINEAGE_CONTRACT_SHA,
              NATIVE_RECIPE: NATIVE_RECIPE_SHA, CONTACT_RAW: CONTACT_RAW_SHA}
    for name, expected in base["source_hashes"].items():
        require(sha(local(name)) == expected, (name, "Base source changed"))
        frozen[name] = expected
    old_observations = read_json(OLD_OBSERVATIONS, OLD_OBSERVATIONS_SHA)
    require([pose.get("index") for pose in old_observations["poses"]] == list(range(5)),
            "Pinned old observations differ")
    old_atlas_paths = {layer["path"] for frame in old_clip["frames"] for layer in frame["layers"]}
    require(old_atlas_paths == {OLD_ROOT + "atlas01/body_full.png"}, "One old NW atlas expected")
    old_atlas = image(next(iter(old_atlas_paths)))
    require(old_atlas.size == (320, 64), "Old native320x64 contract changed")
    handoff_path = ART_ROOT + "source_handoff01.json"
    handoff = read_json(handoff_path, args.handoff_sha)
    qa = read_json(args.source_rig_qa, args.qa_sha)
    evidence = evidence_refs(qa)
    bind(evidence, handoff_path, args.handoff_sha)
    patch_ref = handoff["clip_patch"]
    require(set(patch_ref) == {"path", "sha256"}, "Exact clip-fragment reference required")
    require(patch_ref["path"].startswith(ART_ROOT), "Clip fragment must belong to this sibling")
    bind(evidence, patch_ref["path"], patch_ref["sha256"])
    patch = read_json(patch_ref["path"], patch_ref["sha256"])
    basis = {"path": BASE, "sha256": BASE_SHA}
    require(literal(handoff.get("profile_source"), basis) and literal(patch.get("profile_source"), basis)
            and handoff.get("dataset_id") == patch.get("dataset_id") == DATASET_ID,
            "Handoff/patch must pin96716 and the new NW dataset")
    require(set(patch["direction_patches"]) == {DIRECTION}, "Only NW is in scope")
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
            require(type(observation.get("source_output_index")) is int, "Explicit output identity required")
            if index == 2:
                require(raw_path == CONTACT_RAW and raw_sha == CONTACT_RAW_SHA
                        and observation.get("source_job_id") == FIRST_JOB_ID
                        and observation["source_output_index"] == 2,
                        "NewK2 must explicitly reuse first-job output2; its historical candidateK3 role is not rewritten")
            else:
                operation_id = observation.get("source_operation_id")
                require(raw_path.startswith(SETTLE_ROOT) and observation["source_output_index"] == 0
                        and observation.get("operation_type") == "pixelart_workbench.draw"
                        and isinstance(operation_id, str) and operation_id == operation_id.strip()
                        and 0 < len(operation_id) <= 128 and all(ord(character) >= 32 for character in operation_id)
                        and operation_id.lower() not in ("pending", "unknown", "null", "tbd", "placeholder")
                        and "source_job_id" not in observation and "source_generation_job_id" not in observation
                        and observation.get("input_source") == CONTACT_RAW
                        and observation.get("input_source_sha256") == CONTACT_RAW_SHA,
                        "NewK3 requires real native drawing identity, not an invented AI job; literal raw2 input required")
                recipe_ref = observation.get("recipe")
                receipt_ref = observation.get("operation_receipt")
                require(literal(recipe_ref, {"path": NATIVE_RECIPE, "sha256": NATIVE_RECIPE_SHA})
                        and isinstance(receipt_ref, dict) and set(receipt_ref) == {"path", "sha256"}
                        and receipt_ref["path"] == NATIVE_RECEIPT,
                        "Actual recipe and native drawing receipt references required")
                bind(evidence, NATIVE_RECIPE, NATIVE_RECIPE_SHA)
                bind(evidence, CONTACT_RAW, CONTACT_RAW_SHA)
                bind(evidence, receipt_ref["path"], receipt_ref["sha256"])
                read_json(receipt_ref["path"], receipt_ref["sha256"])
                native_input = image(CONTACT_RAW)
                require(raw_image.crop((0, 35, 64, 64)).tobytes() == native_input.crop((0, 35, 64, 64)).tobytes(),
                        "Native recipe protected rows35..63 must preserve exact input hands/cuffs/hips/boots/support RGBA")
            new_raws.add(raw_path)
            require(set(frame["tool"]) == set(old_frame["tool"])
                    and all(literal(frame["tool"][key], value) for key, value in old_frame["tool"].items()
                            if key not in ("origin", "rotation", "view_id"))
                    and frame["tool"]["view_id"] == "up_left_north_middle"
                    and frame["tool"]["visible"] is True,
                    "K2/K3 use existing visible middle only; no tool resize/alias/visibility workaround")
            require(set(frame["sockets"]) == set(old_frame["sockets"])
                    and all(literal(frame["sockets"][key], value) for key, value in old_frame["sockets"].items()
                            if key not in ("primary_hand", "secondary_hand"))
                    and frame["sockets"].get("secondary_active") is True,
                    "Secondary activity/other socket fields cannot be disabled to hide a missed grip")
            audit = palm_audit(raw_image, frame, observation, ("up_left_north_middle",))
            for role, side, relation in (("primary", "LEFT", "near"), ("secondary", "RIGHT", "far")):
                witness = audit[role]
                require(witness["visible"] is True and witness["active"] is True
                        and witness.get("character_side") == side and witness.get("camera_relation") == relation,
                        "K2/K3 need two visible real witnesses with unchanged LEFT-butt/RIGHT-upper identity")
        raster = pixel_sha(region)
        rasters.add(raster)
        audits.append({"key": index, "whole_source": raw_path, "whole_source_sha256": raw_sha,
                       "source_output_index": observation.get("source_output_index"),
                       "source_generation_job_id": observation.get("source_job_id"),
                       "native_operation_type": observation.get("operation_type"),
                       "native_source_operation_id": observation.get("source_operation_id"),
                       "native_recipe": observation.get("recipe"),
                       "native_operation_receipt": observation.get("operation_receipt"),
                       "native_protected_rows35_to63_exact": index == 3,
                       "edit_input_source": observation.get("input_source"),
                       "edit_input_source_sha256": observation.get("input_source_sha256"),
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
               "source_lineage_contract": {"path": LINEAGE_CONTRACT, "sha256": LINEAGE_CONTRACT_SHA},
               "first_job_id": FIRST_JOB_ID, "first_job_control0_and_retained1_not_integrated": True,
               "K2_historical_role": "First-job output2 was candidateK3; now explicitly proposed as new experimental K2",
               "K3_native_operation_type": poses[3]["operation_type"],
               "K3_native_source_operation_id": poses[3]["source_operation_id"],
               "K3_native_output_index": poses[3]["source_output_index"],
               "K3_native_recipe": poses[3]["recipe"], "K3_native_operation_receipt": poses[3]["operation_receipt"],
               "native_operation_is_not_AI_generation_job": True,
               "inherited_review_metadata_is_historical": True,
               "rendered_contact_cycle_approved": False, "normal_publication": False}
    clip.setdefault("provenance", {})["northwest_lowered01"] = copy.deepcopy(lineage)
    candidate = copy.deepcopy(base)
    candidate["family_id"], candidate["review_status"] = FAMILY_ID, "pending"
    candidate["directions"][DIRECTION]["clip"] = clip
    bindings = []
    for tier in TIERS:
        views = {view for view in candidate["equipment"][tier] if view.startswith(DIRECTION + "_")}
        require(views == set(VIEWS), "Only three existing NW projections may be rebound")
        for view in VIEWS:
            entry = candidate["equipment"][tier][view]
            require(entry["dataset_id"] == old_clip["dataset_id"], "Inherited equipment dataset differs")
            entry["dataset_id"] = DATASET_ID
            bindings.append(f"equipment.{tier}.{view}.dataset_id")
    require(len(bindings) == 12, "Exactly12 NW dataset-only bindings required")
    for tier in TIERS:
        for view, entry in candidate["equipment"][tier].items():
            normalized = copy.deepcopy(entry)
            normalized["dataset_id"] = base["equipment"][tier][view]["dataset_id"]
            require(literal(normalized, base["equipment"][tier][view]), "Equipment PNG/geometry/other field changed")
    for direction in set(DIRECTIONS) - {DIRECTION}:
        require(literal(candidate["directions"][direction], base["directions"][direction]),
                "All seven other directions, including retained NE and newN, stay literal")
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
    candidate.setdefault("provenance", {})["northwest_lowered01"] = copy.deepcopy(lineage)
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
    report = {"scope": "Inert-until-invoked NW pending metadata assembly; no engine/raster/publication",
              "profile_path": "res://" + output.relative_to(PROJECT).as_posix(),
              "profile_sha256": hashlib.sha256(encoded).hexdigest(), "builder_sha256": sha(Path(__file__)),
              "base_sha256": BASE_SHA, "status": "pending", "source_count": 45,
              "retained_render_sources": 44, "removed_render_references_only": sorted(old_atlas_paths),
              "new_render_sources": additions, "old_source_files_deleted": False,
              "locked_frames_only_layer_path_changed": list(LOCKED_KEYS), "other_seven_views_literal": True,
              "direction_clocks_native_geometry_literal": True, "equipment_definition_count": 64,
              "only_equipment_changes": bindings, "body_regions": audits,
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
