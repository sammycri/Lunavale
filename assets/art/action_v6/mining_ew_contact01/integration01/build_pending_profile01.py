"""Build ONE pending E/W sibling only after explicit partition/rig QA.

Metadata and read-only PNG validation. Never writes images, old profiles,
runtime, catalogs or publication pointers. No Godot is launched.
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
PROJECT = next(p for p in HERE.parents if (p / "project.godot").is_file())
BASE = "res://assets/art/action_v6/mining_tile_contact01/profile_pending02.json"
BASE_SHA = "a07158b4d2f99616b7927813706bf73de323761fd7fb76954c3c311a55594241"
HANDOFF = "res://assets/art/action_v6/mining_ew_contact01/partitions_handoff01.json"
DIRECTIONS = ("right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right")
TIERS = ("starter", "copper", "iron", "lunar")
PALMS = {"right": {2: ((36, 40), (44, 40)), 3: ((36, 42), (44, 42))},
         "left": {2: ((28, 41), (20, 41)), 3: ((28, 43), (20, 43))}}
ANGLES = {"right": math.pi / 2, "left": -1.849095985800008}


def require(condition: bool, message: object) -> None:
    if not condition:
        raise ValueError(str(message))


def local(path: str) -> Path:
    require(isinstance(path, str) and "\\" not in path, "Expected normalized project path")
    relative = path.removeprefix("res://")
    require(relative and ".." not in Path(relative).parts and not Path(relative).is_absolute(), path)
    result = (PROJECT / relative).resolve()
    require(result.is_relative_to(PROJECT), path)
    return result


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read_json(path: str, expected_sha: str) -> dict:
    require(isinstance(expected_sha, str) and len(expected_sha) == 64
            and all(c in "0123456789abcdef" for c in expected_sha), "Explicit lowercase SHA256 required")
    file = local(path)
    require(file.is_file() and sha(file) == expected_sha, (path, "missing/hash mismatch"))
    result = json.loads(file.read_text(encoding="utf-8"))
    require(isinstance(result, dict), (path, "object required"))
    return result


def image(path: str) -> Image.Image:
    require(path.startswith("res://assets/art/") and path.endswith(".png"), path)
    with Image.open(local(path)) as opened:
        return opened.convert("RGBA")


def pixel_sha(source: Image.Image) -> str:
    # Same imported-source contract as MiningFamily.canonical_texture_hash.
    rgba = bytearray(source.tobytes())
    for offset in range(0, len(rgba), 4):
        if rgba[offset + 3] == 0:
            rgba[offset:offset + 3] = b"\0\0\0"
    return hashlib.sha256(rgba).hexdigest()


def refs(qa: dict) -> dict[str, str]:
    require(qa.get("approved_partition_and_experimental_rig") is True,
            "QA must explicitly approve partitions AND experimental rig; native body QA is insufficient")
    entries = qa.get("evidence_refs")
    require(isinstance(entries, list), "QA evidence_refs required")
    result = {}
    for entry in entries:
        require(isinstance(entry, dict), "Invalid QA reference")
        path, expected = entry.get("path"), entry.get("sha256")
        normalized = "res://" + str(path).removeprefix("res://")
        require(normalized not in result, (normalized, "duplicate QA reference"))
        require(local(normalized).is_file() and sha(local(normalized)) == expected,
                (normalized, "QA evidence changed"))
        result[normalized] = expected
    return result


def regions(clip: dict) -> list[dict]:
    require(len(clip["frames"]) == 5, "Exactly five body frames required")
    identities, rasters, report = set(), set(), []
    for index, frame in enumerate(clip["frames"]):
        bases = [layer for layer in frame["layers"] if layer["depth"] == 0]
        require(len(bases) == 1, (index, "one body base required"))
        layer = bases[0]
        rectangle = layer["rect"]
        require(len(rectangle) == 4 and all(isinstance(v, (int, float))
                and not isinstance(v, bool) and math.isfinite(v) and v == int(v) for v in rectangle),
                (index, "integer finite crop required"))
        x, y, width, height = map(int, rectangle)
        source = image(layer["path"])
        require(width == height == 64 and x >= 0 and y >= 0
                and x + width <= source.width and y + height <= source.height, (index, "invalid crop"))
        digest = hashlib.sha256(source.crop((x, y, x + width, y + height)).tobytes()).hexdigest()
        identities.add((layer["path"], x, y, width, height))
        rasters.add(digest)
        report.append({"key": index, "path": layer["path"], "rect": rectangle, "rgba_sha256": digest})
    require(len(identities) == len(rasters) == 5, "Five distinct real body regions/rasters remain mandatory")
    return report


def build(args: argparse.Namespace) -> None:
    base = read_json(BASE, BASE_SHA)
    handoff = read_json(HANDOFF, args.handoff_sha)
    qa = read_json(args.partition_qa, args.qa_sha)
    evidence = refs(qa)
    require(evidence.get(HANDOFF) == args.handoff_sha, "QA must bind the exact partition handoff")
    patch_ref = handoff["clip_patch"]
    require(evidence.get(patch_ref["path"]) == patch_ref["sha256"], "QA must bind the exact clip fragment")
    patch = read_json(patch_ref["path"], patch_ref["sha256"])
    require(patch["profile_source"] == {"path": BASE, "sha256": BASE_SHA}, "Unexpected fragment basis")
    require(set(base["directions"]) == set(DIRECTIONS) and set(base["equipment"]) == set(TIERS), "8x4 basis required")
    require(len(base["source_hashes"]) == len(base["source_pixel_hashes"]) == 44, "44 frozen inherited sources required")
    require(set(patch["direction_patches"]) == {"right", "left"}, "Only E/W may change")
    require(set(patch["source_hashes_added"]) == set(patch["source_pixel_hashes_added"])
            and len(patch["source_hashes_added"]) == 4, "Exactly four new render layers required")
    candidate = copy.deepcopy(base)
    candidate["review_status"] = "pending"
    observations, partition_audit = {}, {}
    for direction in ("right", "left"):
        fragment = patch["direction_patches"][direction]
        clip = candidate["directions"][direction]["clip"]
        old_clip = base["directions"][direction]["clip"]
        require(fragment["source_clip_dataset_id_unchanged"] == old_clip["dataset_id"], direction)
        require(set(fragment["frames"]) == {"2", "3"}, "Only contact and settle slots may be replaced")
        palm_ref = fragment["observed_palms"]
        palm_sha = fragment["observed_palms_sha256"]
        require(evidence.get(palm_ref) == palm_sha, (direction, "QA must bind observed palms"))
        observed = read_json(palm_ref, palm_sha)
        whole = observed["whole_source"]
        require(evidence.get(whole) == observed["whole_source_sha256"]
                and sha(local(whole)) == observed["whole_source_sha256"], (direction, "whole body must be QA-bound"))
        raw = image(whole)
        require(raw.size == (64, 64), "New body remains native64x64")
        for key in (2, 3):
            frame = copy.deepcopy(fragment["frames"][str(key)])
            expected_phase = (140 if key == 2 else 180) / 475
            require(abs(frame["start_phase"] - expected_phase) < 1e-12, (direction, key, "wrong slot time"))
            primary, secondary = PALMS[direction][key]
            require(frame["sockets"] == {"primary_hand": list(primary), "secondary_hand": list(secondary), "secondary_active": True},
                    (direction, key, "observed sockets changed"))
            require(frame["tool"]["origin"] == list(primary)
                    and frame["tool"]["rotation"] == ANGLES[direction]
                    and frame["tool"]["visible"] is True and frame["tool"]["depth"] == 10,
                    (direction, key, "fixed rigid rig changed"))
            if key == 2:
                require(frame["layers"] == old_clip["frames"][3]["layers"], "K2 must use literal old K3 body")
                expected_tool = copy.deepcopy(old_clip["frames"][3]["tool"])
                if direction == "right":
                    expected_tool.update(origin=[36, 40], rotation=math.pi / 2)
                require(frame["tool"] == expected_tool, "K2 cannot replace the equipment view or depth")
            else:
                require(frame["layers"] == observed["layers"] and frame["tool"] == observed["frame_tool"], "K3 must match the exact observed handoff")
            clip["frames"][key] = frame
        # Exact union check in memory only; do not write/re-render any source.
        layers = sorted(observed["layers"], key=lambda layer: layer["depth"])
        require([layer["depth"] for layer in layers] == [0, 20], "Expected complementary base/front")
        decoded = []
        for layer in layers:
            path = layer["path"]
            require(evidence.get(path) == observed["layer_sha256"][path]
                    == patch["source_hashes_added"][path] == sha(local(path)), (path, "unbound source"))
            require(layer["rect"] == [0, 0, 64, 64], "New layers must retain their authored canvas")
            decoded.append(image(path))
        base_bytes, front_bytes, body_bytes = [im.tobytes() for im in (*decoded, raw)]
        require(all(im.size == (64, 64) for im in decoded), "Invalid new layer canvas")
        overlap = loss = 0
        for offset in range(0, len(body_bytes), 4):
            back, front, body = (buffer[offset:offset + 4] for buffer in (base_bytes, front_bytes, body_bytes))
            overlap += int(back[3] > 0 and front[3] > 0)
            loss += int((front if front[3] else back) != body)
        require(overlap == loss == 0, (direction, "partition overlap/loss/recolor"))
        for witness in observed["observed_actual_palms"]:
            require(witness["visible"] is True, "Observed active palm must be visible")
            actual = "#" + bytes(raw.getpixel(tuple(witness["native"]))).hex()
            require(actual == witness["actual_rgba"], (direction, "palm color differs from body"))
        clip["review_status"] = "pending"
        clip["revision"] = int(old_clip["revision"]) + 1
        clip.setdefault("provenance", {})["ew_contact_integration01"] = {
            "basis_profile_sha256": BASE_SHA, "clip_patch_sha256": patch_ref["sha256"],
            "partition_rig_QA": {"path": args.partition_qa, "sha256": args.qa_sha},
            "role_change": "OriginalK3 body becomesK2; new distinct authored settlement becomesK3",
            "prior_clip_review_status": old_clip["review_status"],
            "new_contact_cycle_approved": False, "dataset_binding_preserved": True,
        }
        for key in (0, 1, 4):
            require(clip["frames"][key] == old_clip["frames"][key], (direction, key, "protected frame changed"))
        protected = ("dataset_id", "rigid_trajectory", "contact_phase", "contact_frame", "canvas", "pivot", "registration_offset", "scale_height", "contact_native")
        require(all(clip[key] == old_clip[key] for key in protected), "Protected clip geometry/clock changed")
        require(candidate["directions"][direction]["duration_seconds"] == 0.475
                and candidate["directions"][direction]["contact_seconds"] == 0.14, "E/W clock changed")
        partition_audit[direction] = {"overlap": overlap, "loss_or_recolor": loss, "whole_body_sha256": observed["whole_source_sha256"]}
        observations[direction] = {"path": palm_ref, "sha256": palm_sha}
    require(candidate["equipment"] == base["equipment"], "Every equipment field/source/tier must stay literal")
    for direction in DIRECTIONS:
        if direction not in ("right", "left"):
            require(candidate["directions"][direction] == base["directions"][direction], "Other view changed")
    required = {layer["path"] for entry in candidate["directions"].values()
                for frame in entry["clip"]["frames"] for layer in frame["layers"]}
    required.update(view["path"] for tier in candidate["equipment"].values() for view in tier.values())
    require(required == set(base["source_hashes"]) | set(patch["source_hashes_added"])
            and len(required) == 48, "Exact48-source set required; no filler/history files in render index")
    candidate["source_hashes"], candidate["source_pixel_hashes"] = {}, {}
    for path in sorted(required):
        actual, pixels = sha(local(path)), pixel_sha(image(path))
        expected_raw = base["source_hashes"].get(path, patch["source_hashes_added"].get(path))
        expected_pixels = base["source_pixel_hashes"].get(path, patch["source_pixel_hashes_added"].get(path))
        require(actual == expected_raw and pixels == expected_pixels, (path, "source bytes/pixels changed"))
        candidate["source_hashes"][path], candidate["source_pixel_hashes"][path] = actual, pixels
    body_regions = {direction: regions(candidate["directions"][direction]["clip"]) for direction in DIRECTIONS}
    candidate.setdefault("provenance", {})["ew_contact_integration01"] = {
        "base": {"path": BASE, "sha256": BASE_SHA},
        "handoff": {"path": HANDOFF, "sha256": args.handoff_sha},
        "clip_fragment": patch_ref,
        "partition_rig_QA": {"path": args.partition_qa, "sha256": args.qa_sha},
        "observations": observations,
        "minimal_scope_decision": "Keep dataset IDs AND entire equipment literal; new profile hash/sources and incremented clip revisions identify the new private capture. This replaces the optional dataset-renaming approach in integration_family_ew_plan03.",
        "scope": "Pending complete8x4 profile; experimental partition/rig QA is not contact/cycle/normal-publication approval.",
        "contact_cycle_approved": False, "normal_publication": False,
    }
    encoded = (json.dumps(candidate, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
    output = HERE / args.output
    audit = HERE / (output.stem + "_assembly_audit.json")
    require(output.parent == HERE and output.name == args.output and output.suffix == ".json", "Plain JSON output name required")
    require(not output.exists() and not audit.exists(), "Never overwrite an earlier candidate/audit; choose a new name")
    require(sha(local(BASE)) == BASE_SHA and sha(local(HANDOFF)) == args.handoff_sha
            and sha(local(args.partition_qa)) == args.qa_sha, "Input changed during metadata assembly")
    report = {"scope": "Metadata-only pending assembly; no Godot, raster authoring or normal publication",
              "profile_path": "res://" + output.relative_to(PROJECT).as_posix(),
              "profile_sha256": hashlib.sha256(encoded).hexdigest(),
              "builder_sha256": sha(Path(__file__)), "base_sha256": BASE_SHA,
              "handoff_sha256": args.handoff_sha, "QA_sha256": args.qa_sha,
              "source_count": len(required), "body_regions": body_regions,
              "partition_audit": partition_audit, "protected_equipment_exact": True,
              "other_six_views_exact": True, "frames_0_1_4_exact": True,
              "dataset_ids_preserved": True, "status": "pending"}
    # Each new file is exclusively created. No current profile/pointer changes.
    with audit.open("x", encoding="utf-8", newline="\n") as file:
        file.write(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    with output.open("xb") as file:
        file.write(encoded)
    print(json.dumps(report, ensure_ascii=False))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--handoff-sha", required=True)
    parser.add_argument("--partition-qa", required=True)
    parser.add_argument("--qa-sha", required=True)
    parser.add_argument("--output", default="profile_pending01.json")
    try:
        build(parser.parse_args())
    except (ValueError, KeyError, TypeError, OSError) as error:
        raise SystemExit("Refused; no approved profile/publication created: " + str(error)) from error


if __name__ == "__main__":
    main()
