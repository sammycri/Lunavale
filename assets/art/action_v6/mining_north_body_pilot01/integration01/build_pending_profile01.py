"""INERT preparation: assemble a pending N sibling only after pinned source/rig QA.

No profile is created by importing or inspecting this file. An explicit invocation
requires the exact source handoff and independent source-layers/experimental-rig
QA SHA. It writes two NEW JSON files only; no PNG, existing profile, runtime,
catalog or publication pointer is changed, and no Godot is launched.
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
BASE = "res://assets/art/action_v6/mining_nw_contact01/integration01/profile_pending01.json"
BASE_SHA = "6f953cdabc391405d3570c3866f8e145038761a5b7bff860a54aadb6a2bb47a6"
HANDOFF = "res://assets/art/action_v6/mining_north_body_pilot01/source_handoff01.json"
ART_ROOT = "res://assets/art/action_v6/mining_north_body_pilot01/"
FAMILY_ID = "BL01105_mining_north_body_pilot01"
DATASET_ID = "BL01105_north_body_pilot01"
TIERS = ("starter", "copper", "iron", "lunar")
DIRECTIONS = ("right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right")
N_VIEWS = ("up_north_long", "up_north_short")
VISUAL_FIELDS = ("layers", "sockets", "tool", "palm_provenance")
CLIP_PROTECTED = ("rigid_trajectory", "contact_phase", "contact_frame", "canvas", "pivot",
                  "registration_offset", "scale_height", "contact_native")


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


def palm_audit(raw, frame, observed):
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
    require(type(tool.get("visible")) is bool and tool.get("view_id") in N_VIEWS
            and isinstance(tool.get("rotation"), (int, float)) and not isinstance(tool["rotation"], bool)
            and math.isfinite(tool["rotation"]) and tool.get("depth") == -10,
            "Only original N projections with the authored behind-body depth are in scope")
    if not tool["visible"]:
        require(tool.get("visibility_reason") == "authored_occluded", "Hidden tool needs an authored occlusion reason")
    return {"primary": primary, "secondary": secondary,
            "hidden_primary_is_not_certified_palm": not primary["visible"]}


def build(args):
    base = read_json(BASE, BASE_SHA)
    handoff = read_json(HANDOFF, args.handoff_sha)
    qa = read_json(args.source_rig_qa, args.qa_sha)
    evidence = evidence_refs(qa)
    bind(evidence, HANDOFF, args.handoff_sha)
    patch_ref = handoff["clip_patch"]
    bind(evidence, patch_ref["path"], patch_ref["sha256"])
    patch = read_json(patch_ref["path"], patch_ref["sha256"])
    basis = {"path": BASE, "sha256": BASE_SHA}
    require(handoff.get("profile_source") == patch.get("profile_source") == basis, "Exact6f953 basis required")
    require(base["family_id"] == "BL01105_mining_nw_contact01" and base["review_status"] == "pending",
            "Experimental basis must not transfer a normal publication status")
    require(set(base["directions"]) == set(DIRECTIONS) and set(base["equipment"]) == set(TIERS)
            and sum(len(views) for views in base["equipment"].values()) == 64,
            "Complete8x4/64-equipment basis required")
    require(len(base["source_hashes"]) == len(base["source_pixel_hashes"]) == 50, "Exact50-source inherited index required")
    require(patch.get("dataset_id") == DATASET_ID and set(patch["direction_patches"]) == {"up"}, "Only the explicit new N dataset may change")
    fragment = patch["direction_patches"]["up"]
    require(set(fragment) == {"frames", "observations"}, "Only five frames plus an observation reference are permitted")
    require(set(fragment["frames"]) == set(map(str, range(5))), "Exactly five new N frames required")
    observations_ref = fragment["observations"]
    bind(evidence, observations_ref["path"], observations_ref["sha256"])
    observations = read_json(observations_ref["path"], observations_ref["sha256"])
    old_clip = base["directions"]["up"]["clip"]
    require(observations.get("direction") == "up" and observations.get("dataset_id") == DATASET_ID
            and all(observations.get(key) == old_clip[key] for key in
                    ("canvas", "pivot", "registration_offset", "scale_height")), "Observed native contract changed")
    poses = observations.get("poses")
    require(isinstance(poses, list) and len(poses) == 5 and [pose.get("index") for pose in poses] == list(range(5)),
            "Five ordered native observations required")
    additions = patch["source_hashes_added"]
    pixel_additions = patch["source_pixel_hashes_added"]
    require(isinstance(additions, dict) and len(additions) == 1 and set(additions) == set(pixel_additions)
            and not (set(additions) & set(base["source_hashes"])), "One NEW fullbody atlas; no empty front layer is in scope")
    atlas_path = next(iter(additions))
    require(atlas_path.startswith(ART_ROOT) and "/raw01/" not in atlas_path, "New render atlas must be an authored sibling")
    bind(evidence, atlas_path, additions[atlas_path])
    atlas = image(atlas_path)
    require(atlas.size == (320, 64) and pixel_sha(atlas) == pixel_additions[atlas_path], "Exact native320x64 atlas/RGBA hash required")
    candidate = copy.deepcopy(base)
    candidate["family_id"], candidate["review_status"] = FAMILY_ID, "pending"
    clip = candidate["directions"]["up"]["clip"]
    audits, raw_hashes, raster_hashes = [], set(), set()
    for index, observed in enumerate(poses):
        frame = copy.deepcopy(fragment["frames"][str(index)])
        old = old_clip["frames"][index]
        require(set(frame) == set(old) and all(frame[key] == value for key, value in old.items() if key not in VISUAL_FIELDS),
                (index, "Every nonvisual frame field/start_phase/authored_key must remain literal"))
        raw_path, expected_raw_sha = observed["whole_source"], observed["whole_source_sha256"]
        require(raw_path == ART_ROOT + f"raw01/{index:02d}.png", "New raw frame ordinal/path differs")
        bind(evidence, raw_path, expected_raw_sha)
        raw = image(raw_path)
        require(raw.size == (64, 64), "Five native64x64 raw bodies required")
        expected_layers = [{"path": atlas_path, "rect": [index * 64, 0, 64, 64], "depth": 0}]
        require(frame["layers"] == observed["layers"] == expected_layers
                and observed["layer_sha256"] == additions and frame["tool"] == observed["frame_tool"],
                "Frame layers/tool must exactly match the QA-bound single-atlas observations")
        region = atlas.crop(crop_rect(frame["layers"][0]["rect"], atlas))
        require(region.tobytes() == raw.tobytes(), "Literal fullbody union differs from accepted raw RGBA")
        raster_sha = hashlib.sha256(region.tobytes()).hexdigest()
        raw_hashes.add(expected_raw_sha)
        raster_hashes.add(raster_sha)
        audits.append({"key": index, "whole_source": raw_path, "whole_source_sha256": expected_raw_sha,
                       "render_source": atlas_path, "rect": frame["layers"][0]["rect"],
                       "rgba_sha256": raster_sha, "fullbody_RGBA_equal": True,
                       "palm_audit": palm_audit(raw, frame, observed)})
        clip["frames"][index] = frame
    require(len(raw_hashes) == len(raster_hashes) == 5, "Five distinct actual body rasters required; no repeated filler")
    clip["dataset_id"], clip["review_status"], clip["revision"] = DATASET_ID, "pending", int(old_clip["revision"]) + 1
    require(all(clip[key] == old_clip[key] for key in CLIP_PROTECTED), "N canvas/pivot/registration/contact/timing changed")
    require(candidate["directions"]["up"]["duration_seconds"] == .475
            and candidate["directions"]["up"]["contact_seconds"] == .14, "N475/140 clock changed")
    expected_equipment = copy.deepcopy(base["equipment"])
    for tier in TIERS:
        require(all(view in expected_equipment[tier] for view in N_VIEWS), "Existing N views required in each tier")
        require({name for name in expected_equipment[tier] if name.startswith("up_")
                 and not name.startswith(("up_left_", "up_right_"))} == set(N_VIEWS), "An extra N projection needs a separate root gate")
        for view in N_VIEWS:
            require(expected_equipment[tier][view]["dataset_id"] == old_clip["dataset_id"], "Unexpected old N dataset")
            expected_equipment[tier][view]["dataset_id"] = DATASET_ID
    candidate["equipment"] = expected_equipment
    # Reconstructing the expected dictionary limits all64 descriptors to the
    # eight explicit dataset bindings; no PNG/geometry/review/id/view is changed.
    for direction in DIRECTIONS:
        if direction != "up":
            require(candidate["directions"][direction] == base["directions"][direction], "Other seven clips must remain literal")
    required = {layer["path"] for entry in candidate["directions"].values()
                for frame in entry["clip"]["frames"] for layer in frame["layers"]}
    required.update(view["path"] for views in candidate["equipment"].values() for view in views.values())
    old_n_paths = {layer["path"] for frame in old_clip["frames"] for layer in frame["layers"]}
    require(len(old_n_paths) == 2 and required == (set(base["source_hashes"]) - old_n_paths) | set(additions)
            and len(required) == 49, "Exact49-source closure required:48 inherited plus1new atlas")
    candidate["source_hashes"], candidate["source_pixel_hashes"] = {}, {}
    for path in sorted(required):
        actual, pixels = sha(local(path)), pixel_sha(image(path))
        require(actual == base["source_hashes"].get(path, additions.get(path))
                and pixels == base["source_pixel_hashes"].get(path, pixel_additions.get(path)), (path, "source bytes/pixels changed"))
        candidate["source_hashes"][path], candidate["source_pixel_hashes"][path] = actual, pixels
    lineage = {"base": basis, "handoff": {"path": HANDOFF, "sha256": args.handoff_sha},
               "clip_fragment": patch_ref, "observations": observations_ref,
               "source_layers_rig_QA": {"path": args.source_rig_qa, "sha256": args.qa_sha},
               "old_dataset_id": old_clip["dataset_id"], "new_dataset_id": DATASET_ID,
               "inherited_review_metadata_is_historical": True, "body_rasters": 5,
               "source_layout": "One literal native320x64fullbody atlas, no artificial front layer",
               "hidden_guides_are_not_certified_palms": True,
               "rendered_contact_cycle_approved": False, "normal_publication": False}
    clip.setdefault("provenance", {})["north_body_pilot01"] = copy.deepcopy(lineage)
    candidate.setdefault("provenance", {})["north_body_pilot01"] = lineage
    encoded = (json.dumps(candidate, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
    output = HERE / args.output
    audit = HERE / (output.stem + "_assembly_audit.json")
    require(output.parent == HERE and output.name == args.output and output.suffix == ".json", "Plain sibling JSON output name required")
    require(not output.exists() and not audit.exists(), "Never overwrite any earlier profile/audit")
    require(sha(local(BASE)) == BASE_SHA and sha(local(HANDOFF)) == args.handoff_sha
            and sha(local(args.source_rig_qa)) == args.qa_sha, "Primary input changed during assembly")
    for path, expected in evidence.items():
        require(sha(local(path)) == expected, (path, "QA-bound evidence changed during assembly"))
    for path, expected in candidate["source_hashes"].items():
        require(sha(local(path)) == expected, (path, "Render source changed during assembly"))
    report = {"scope": "Pending N body metadata assembly only; no Godot, raster authoring or normal publication",
              "profile_path": "res://" + output.relative_to(PROJECT).as_posix(),
              "profile_sha256": hashlib.sha256(encoded).hexdigest(), "builder_sha256": sha(Path(__file__)),
              "base_sha256": BASE_SHA, "handoff_sha256": args.handoff_sha, "source_layers_rig_QA_sha256": args.qa_sha,
              "source_count": 49, "retained_source_count": 48, "new_render_sources": additions,
              "removed_render_references_only": sorted(old_n_paths), "old_files_deleted": False,
              "body_regions": audits, "other_seven_clips_literal": True,
              "equipment_definition_count": 64, "equipment_changes_only_eight_N_dataset_bindings": True,
              "all_nonvisual_frame_fields_literal": True, "protected_N_geometry_and_clock_literal": True,
              "renderer_precision_executed": False, "grip_tolerance_not_changed": 2.0,
              "contact_cycle_approved": False, "normal_publication": False, "status": "pending"}
    with audit.open("x", encoding="utf-8", newline="\n") as file:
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
