"""INERT combined NE/NW fullbody assembly, requiring two pinned source/rig gates.

Prepared from the reviewed N builder b9ccb81e694076a359fa21fb9d86e4707a2752fcefba5b58c9a4f061a0cc6f93.
Import/inspection creates nothing. Only an explicit root invocation may create
one NEW pending JSON and audit, after both real handoffs and QA hashes exist.
No PNG, existing profile, runtime, catalog, pointer or engine is modified/run.
A need for front partitions or a new projection remains a rejection, not a fix.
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
BASE = "res://assets/art/action_v6/mining_north_body_pilot01/integration01/profile_pending01.json"
BASE_SHA = "ff61821116622e4f3cb682b4813ea37626f238a997ae27ecf16dd4c4e197ebea"
FAMILY_ID = "BL01105_mining_back_repair01"
TIERS = ("starter", "copper", "iron", "lunar")
DIRECTIONS = ("right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right")
VISUAL_FIELDS = ("layers", "sockets", "tool", "palm_provenance")
CLIP_PROTECTED = ("rigid_trajectory", "contact_phase", "contact_frame", "canvas", "pivot",
                  "registration_offset", "scale_height", "contact_native")
TARGETS = {
    "ne": {"direction": "up_right", "dataset_id": "BL01105_northeast_body_pilot01",
           "root": "res://assets/art/action_v6/mining_northeast_body_pilot01/",
           "views": ("up_right_canonical_east", "up_right_north_short"), "old_body_sources": 2},
    "nw": {"direction": "up_left", "dataset_id": "BL01105_northwest_body_pilot01",
           "root": "res://assets/art/action_v6/mining_northwest_body_pilot01/",
           "views": ("up_left_canonical_east", "up_left_north_middle", "up_left_north_short"), "old_body_sources": 4},
}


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


def assemble_direction(base, label, configuration, args):
    direction, art_root = configuration["direction"], configuration["root"]
    dataset, views = configuration["dataset_id"], configuration["views"]
    handoff_path = art_root + "source_handoff01.json"
    handoff_sha = getattr(args, label + "_handoff_sha")
    qa_path, qa_sha = getattr(args, label + "_source_rig_qa"), getattr(args, label + "_qa_sha")
    handoff = read_json(handoff_path, handoff_sha)
    qa = read_json(qa_path, qa_sha)
    evidence = evidence_refs(qa)
    bind(evidence, handoff_path, handoff_sha)
    patch_ref = handoff["clip_patch"]
    require(set(patch_ref) == {"path", "sha256"}, "Exact clip-fragment reference required")
    bind(evidence, patch_ref["path"], patch_ref["sha256"])
    patch = read_json(patch_ref["path"], patch_ref["sha256"])
    basis = {"path": BASE, "sha256": BASE_SHA}
    require(literal(handoff.get("profile_source"), basis) and literal(patch.get("profile_source"), basis),
            "Each direction must use the exact ff618 basis, not the other candidate")
    require(handoff.get("dataset_id") == patch.get("dataset_id") == dataset
            and set(patch["direction_patches"]) == {direction}, "Direction/dataset handoff mismatch")
    fragment = patch["direction_patches"][direction]
    require(set(fragment) == {"frames", "observations"}
            and set(fragment["frames"]) == set(map(str, range(5))), "Only five frames plus observations allowed")
    observed_ref = fragment["observations"]
    require(set(observed_ref) == {"path", "sha256"}, "Exact observation reference required")
    bind(evidence, observed_ref["path"], observed_ref["sha256"])
    observed = read_json(observed_ref["path"], observed_ref["sha256"])
    old_clip = base["directions"][direction]["clip"]
    require(observed.get("direction") == direction and observed.get("dataset_id") == dataset
            and all(literal(observed.get(key), old_clip[key]) for key in
                    ("canvas", "pivot", "registration_offset", "scale_height")), "Observed native contract differs")
    poses = observed.get("poses")
    require(isinstance(poses, list) and len(poses) == 5 and [pose.get("index") for pose in poses] == list(range(5)),
            "Five ordered real observations required")
    additions, pixels_added = patch["source_hashes_added"], patch["source_pixel_hashes_added"]
    atlas_path = art_root + "atlas01/body_full.png"
    require(isinstance(additions, dict) and set(additions) == set(pixels_added) == {atlas_path}
            and atlas_path not in base["source_hashes"], "Exactly one new fullbody atlas per direction; partitions remain out of scope")
    bind(evidence, atlas_path, additions[atlas_path])
    atlas = image(atlas_path)
    require(atlas.size == (320, 64) and pixel_sha(atlas) == pixels_added[atlas_path], "Native320x64 atlas/pixel hash mismatch")
    clip = copy.deepcopy(old_clip)
    rasters, native_sources, audits = set(), set(), []
    for index, observation in enumerate(poses):
        frame = copy.deepcopy(fragment["frames"][str(index)])
        old_frame = old_clip["frames"][index]
        require(set(frame) == set(old_frame) and all(literal(frame[key], value)
                for key, value in old_frame.items() if key not in VISUAL_FIELDS),
                (direction, index, "All nonvisual fields/start_phase/authored_key must stay literal"))
        raw_path, raw_sha = observation["whole_source"], observation["whole_source_sha256"]
        require(raw_path == art_root + f"raw01/{index:02d}.png", "Raw frame ordinal/path mismatch")
        bind(evidence, raw_path, raw_sha)
        raw_image = image(raw_path)
        require(raw_image.size == (64, 64), "Five native64x64 bodies required")
        layer = [{"path": atlas_path, "rect": [index * 64, 0, 64, 64], "depth": 0}]
        require(literal(frame["layers"], layer) and literal(observation["layers"], layer)
                and literal(observation["layer_sha256"], additions)
                and literal(observation["frame_tool"], frame["tool"]), "Only the exact QA-bound fullbody layer and frame rig may be used")
        region = atlas.crop(crop_rect(layer[0]["rect"], atlas))
        require(region.tobytes() == raw_image.tobytes(), "Fullbody union differs from raw RGBA; no masks/recolor/fitted source allowed")
        raster = hashlib.sha256(region.tobytes()).hexdigest()
        rasters.add(raster); native_sources.add(raw_sha)
        audits.append({"key": index, "whole_source": raw_path, "whole_source_sha256": raw_sha,
                       "render_path": atlas_path, "rect": layer[0]["rect"], "rgba_sha256": raster,
                       "fullbody_RGBA_equal": True, "palm_audit": palm_audit(raw_image, frame, observation, views)})
        clip["frames"][index] = frame
    require(len(rasters) == len(native_sources) == 5, "Five distinct new native body rasters required per direction")
    clip["dataset_id"], clip["review_status"], clip["revision"] = dataset, "pending", int(old_clip["revision"]) + 1
    require(all(literal(clip[key], old_clip[key]) for key in CLIP_PROTECTED), "Clip clock/canvas/pivot/registration/contact geometry changed")
    require(base["directions"][direction]["duration_seconds"] == .475
            and base["directions"][direction]["contact_seconds"] == .14, "Both diagonals retain475/140")
    lineage = {"base": basis, "handoff": {"path": handoff_path, "sha256": handoff_sha},
               "clip_fragment": patch_ref, "observations": observed_ref,
               "source_layers_rig_QA": {"path": qa_path, "sha256": qa_sha},
               "old_dataset_id": old_clip["dataset_id"], "new_dataset_id": dataset,
               "inherited_review_metadata_is_historical": True,
               "source_layout": "One literal native320x64fullbody atlas; no artificial front layer",
               "hidden_guides_are_not_certified_palms": True,
               "rendered_contact_cycle_approved": False, "normal_publication": False}
    clip.setdefault("provenance", {})["back_repair01"] = copy.deepcopy(lineage)
    return {"clip": clip, "source_hashes_added": additions, "source_pixel_hashes_added": pixels_added,
            "evidence": evidence, "lineage": lineage, "body_regions": audits,
            "primary_inputs": {handoff_path: handoff_sha, qa_path: qa_sha}}


def build(args):
    base = read_json(BASE, BASE_SHA)
    require(base["family_id"] == "BL01105_mining_north_body_pilot01" and base["review_status"] == "pending",
            "Exact experimental N basis required; no transfer of old approvals")
    require(set(base["directions"]) == set(DIRECTIONS) and set(base["equipment"]) == set(TIERS)
            and sum(len(tier) for tier in base["equipment"].values()) == 64
            and len(base["source_hashes"]) == len(base["source_pixel_hashes"]) == 49, "Complete8x4/64-equipment/49-source basis required")
    # Retain a byte freeze for all49 old sources, even six no longer rendered.
    frozen = {BASE: BASE_SHA}
    for name, expected in base["source_hashes"].items():
        require(sha(local(name)) == expected, (name, "Preexisting source changed"))
        frozen[name] = expected
    results = {}
    for label, configuration in TARGETS.items():
        result = assemble_direction(base, label, configuration, args)
        results[label] = result
        for name, expected in (result["evidence"] | result["primary_inputs"]).items():
            require(frozen.get(name, expected) == expected, "Conflicting direction evidence SHA")
            frozen[name] = expected
    candidate = copy.deepcopy(base)
    candidate["family_id"], candidate["review_status"] = FAMILY_ID, "pending"
    expected_equipment = copy.deepcopy(base["equipment"])
    old_body, added_paths, rebindings = set(), {}, []
    for label, configuration in TARGETS.items():
        direction, views, dataset = configuration["direction"], configuration["views"], configuration["dataset_id"]
        result = results[label]
        prior = base["directions"][direction]["clip"]
        prior_paths = {layer["path"] for frame in prior["frames"] for layer in frame["layers"]}
        require(len(prior_paths) == configuration["old_body_sources"], "Unexpected old direction source closure")
        old_body |= prior_paths
        candidate["directions"][direction]["clip"] = result["clip"]
        require(not set(added_paths) & set(result["source_hashes_added"]), "Two direction atlases must be independent paths")
        added_paths.update(result["source_hashes_added"])
        for tier in TIERS:
            directional = {view for view in expected_equipment[tier] if view.startswith(direction + "_")}
            require(directional == set(views), "A new/missing projection requires a separate root decision")
            for view in views:
                definition = expected_equipment[tier][view]
                require(definition["dataset_id"] == prior["dataset_id"], "Unexpected inherited directional dataset")
                definition["dataset_id"] = dataset
                rebindings.append(f"equipment.{tier}.{view}.dataset_id")
    candidate["equipment"] = expected_equipment
    require(len(rebindings) == 20, "Exactly8NE+12NW dataset bindings required")
    # Constructing the expected descriptors permits no other equipment delta.
    require(literal(candidate["equipment"], expected_equipment), "Equipment changed beyond20dataset bindings")
    for tier in TIERS:
        for view, definition in candidate["equipment"][tier].items():
            protected = copy.deepcopy(definition)
            protected["dataset_id"] = base["equipment"][tier][view]["dataset_id"]
            require(literal(protected, base["equipment"][tier][view]), "An equipment field/PNG/geometry was changed")
    untouched = set(DIRECTIONS) - {configuration["direction"] for configuration in TARGETS.values()}
    require(untouched == {"up", "right", "down_right", "down", "down_left", "left"}, "Exactly N plus five views remain untouched")
    for direction in untouched:
        require(literal(candidate["directions"][direction], base["directions"][direction]), "N or another protected view changed")
    required = {layer["path"] for entry in candidate["directions"].values()
                for frame in entry["clip"]["frames"] for layer in frame["layers"]}
    required.update(view["path"] for tier in candidate["equipment"].values() for view in tier.values())
    require(len(old_body) == 6 and len(added_paths) == 2 and not old_body & required
            and required == (set(base["source_hashes"]) - old_body) | set(added_paths)
            and len(required) == 45, "Exact45-source closure required:49minus6oldbodyrefsplus2newatlases")
    added_pixels = {name: expected for result in results.values() for name, expected in result["source_pixel_hashes_added"].items()}
    candidate["source_hashes"], candidate["source_pixel_hashes"] = {}, {}
    for name in sorted(required):
        actual, pixels = sha(local(name)), pixel_sha(image(name))
        require(actual == base["source_hashes"].get(name, added_paths.get(name))
                and pixels == base["source_pixel_hashes"].get(name, added_pixels.get(name)), (name, "Source bytes/canonical pixels differ"))
        candidate["source_hashes"][name], candidate["source_pixel_hashes"][name] = actual, pixels
    candidate.setdefault("provenance", {})["back_repair01"] = {
        "base": {"path": BASE, "sha256": BASE_SHA},
        "directions": {TARGETS[label]["direction"]: result["lineage"] for label, result in results.items()},
        "scope": "Pending complete8x4; source/rig permission is not rendered composition/contact/cycle/publication approval",
        "N_plus_other_five_views_literal": True, "inherited_review_metadata_is_historical": True,
        "contact_cycle_approved": False, "normal_publication": False}
    encoded = (json.dumps(candidate, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
    output = HERE / args.output
    audit = HERE / (output.stem + "_assembly_audit.json")
    require(output.parent == HERE and output.name == args.output and output.suffix == ".json", "Plain sibling JSON filename required")
    require(not output.exists() and not audit.exists(), "Never overwrite an earlier candidate/audit")
    current = {name: sha(local(name)) for name in frozen}
    require(current == frozen, "A base/QA/handoff/raw/atlas changed during assembly")
    report = {"scope": "Combined pending NE/NW metadata-only assembly; no engine or raster authoring/publication",
              "profile_path": "res://" + output.relative_to(PROJECT).as_posix(),
              "profile_sha256": hashlib.sha256(encoded).hexdigest(), "builder_sha256": sha(Path(__file__)),
              "base_sha256": BASE_SHA, "status": "pending", "source_count": 45,
              "retained_render_sources": 43, "removed_render_references_only": sorted(old_body),
              "new_render_sources": added_paths, "old_source_files_deleted": False,
              "N_and_other_five_views_literal": True, "direction_clocks_native_geometry_literal": True,
              "equipment_definition_count": 64, "only_equipment_changes": rebindings,
              "body_regions": {TARGETS[label]["direction"]: result["body_regions"] for label, result in results.items()},
              "source_hashes_before": frozen, "source_hashes_after": current,
              "hidden_guides_are_not_certified_palms": True, "renderer_precision_executed": False,
              "rendered_composition_approved": False, "contact_cycle_approved": False, "normal_publication": False}
    with audit.open("x", encoding="utf-8", newline="\n") as file:
        file.write(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    with output.open("xb") as file:
        file.write(encoded)
    print(json.dumps(report, ensure_ascii=False))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for label in TARGETS:
        parser.add_argument("--" + label + "-handoff-sha", required=True)
        parser.add_argument("--" + label + "-source-rig-qa", required=True)
        parser.add_argument("--" + label + "-qa-sha", required=True)
    parser.add_argument("--output", default="profile_pending01.json")
    try:
        build(parser.parse_args())
    except (ValueError, KeyError, TypeError, OSError) as error:
        raise SystemExit("Refused; no approved profile/publication created: " + str(error)) from error


if __name__ == "__main__":
    main()
