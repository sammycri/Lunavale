"""INERT K4-only NE recovery assembly. Root must supply actual atlas/rig QA.

No operation occurs merely by reading/AST-parsing this file. A future explicit
invocation may create a NEW pending JSON/audit, never raster, engine or runtime.
The native100ms preview is provenance only: runtime remains75/475/140ms.
"""
from __future__ import annotations
import argparse
import copy
import hashlib
import json
import runpy
from pathlib import Path

HERE = Path(__file__).resolve().parent
PROJECT = next(p for p in HERE.parents if (p / "project.godot").is_file())
ROOT = "res://assets/art/action_v6/mining_northeast_lowered_pilot01/"
BASE = ROOT + "integration01/profile_pending01.json"
BASE_SHA = "d1143749253d4d2083448d912db10f96cf632d9f2bd37bb69d00427814bdd31c"
HELPER = ROOT + "integration01/build_pending_profile01.py"
HELPER_SHA = "d2182a578d46fc413d498e507f32741ad688870f42284cb7954a79e2bfdb24e6"
OLD_OBSERVATIONS = ROOT + "observations01.json"
OLD_OBSERVATIONS_SHA = "5d1a901525bd22c7fa8bd255c0640048509b8bd08b567c524099b168326c1853"
NATIVE_SOURCE = ROOT + "recover04_native04/source_handoff01.json"
NATIVE_SOURCE_SHA = "a0b9ff95248df9d2f4d52769caa41c915bb6755d42f51cbdfa698ac490aaee3f"
SOURCE_LINK_QA = "res://docs/evidence/e1_tile_alignment_20261022/qa_NE_recovery_native04_source_link_review.json"
SOURCE_LINK_QA_SHA = "93af8229a89ace162814afd30bb00f13c08361bff5d8c74a11b563f658299d67"
OLD_ATLAS, ATLAS = ROOT + "atlas01/body_full.png", ROOT + "atlas02/body_full.png"
DATASET = "BL01105_northeast_lowered_pilot01"
FAMILY = "BL01105_mining_northeast_recovery_native01"
VISUAL = ("layers", "sockets", "tool", "palm_provenance")


def build(args):
    # Reuse only pure, SHA-pinned helpers; run_name is deliberately not __main__.
    helper_path = PROJECT / HELPER[6:]
    if hashlib.sha256(helper_path.read_bytes()).hexdigest() != HELPER_SHA:
        raise ValueError("Frozen helper source changed")
    helpers = runpy.run_path(str(helper_path), run_name="inert_ne_recovery_helpers")
    require, local, sha, read = (helpers[k] for k in ("require", "local", "sha", "read_json"))
    image, pixels, rect, literal = (helpers[k] for k in ("image", "pixel_sha", "crop_rect", "literal"))
    refs, bind, palms = (helpers[k] for k in ("evidence_refs", "bind", "palm_audit"))
    base, previous = read(BASE, BASE_SHA), read(OLD_OBSERVATIONS, OLD_OBSERVATIONS_SHA)
    require(base["review_status"] == "pending" and len(base["directions"]) == 8
            and len(base["equipment"]) == 4 and sum(map(len, base["equipment"].values())) == 68
            and len(base["source_hashes"]) == len(base["source_pixel_hashes"]) == 45,
            "Exact d114 basis:8directions/4tiers/68definitions/45sources")
    old_entry, atlas_old = base["directions"]["up_right"], image(OLD_ATLAS)
    old_clip = old_entry["clip"]
    require(old_clip["dataset_id"] == DATASET and len(old_clip["frames"]) == 5
            and old_entry["duration_seconds"] == .475 and old_entry["contact_seconds"] == .14
            and literal(old_clip["frames"][4]["start_phase"], 400 / 475)
            and old_clip["frames"][4]["authored_key"] == "recover",
            "Runtime K4 starts400ms/lasts75ms; total475/contact140 remain literal")
    frozen = {BASE: BASE_SHA, HELPER: HELPER_SHA, OLD_OBSERVATIONS: OLD_OBSERVATIONS_SHA}
    for path, digest in base["source_hashes"].items():
        require(sha(local(path)) == digest, (path, "Base bytes changed"))
        frozen[path] = digest
    qa = read(args.source_rig_qa, args.qa_sha)
    evidence = refs(qa)  # This requires the NEW atlas+rig gate, not body-only QA.
    handoff_path = ROOT + "source_handoff02.json"
    handoff = read(handoff_path, args.handoff_sha)
    bind(evidence, handoff_path, args.handoff_sha)
    for path, digest in ((NATIVE_SOURCE, NATIVE_SOURCE_SHA), (SOURCE_LINK_QA, SOURCE_LINK_QA_SHA)):
        bind(evidence, path, digest)
    native, source_qa = read(NATIVE_SOURCE, NATIVE_SOURCE_SHA), read(SOURCE_LINK_QA, SOURCE_LINK_QA_SHA)
    require(source_qa["approved_source_anatomy"] is True
            and source_qa["approved_for_literal_atlas_join"] is True,
            "Source04 must retain its separate03→04 literal-body gate")
    for reference in source_qa["evidence_refs"]:
        bind(evidence, "res://" + reference["path"].removeprefix("res://"), reference["sha256"])
    patch_ref = handoff["clip_patch"]
    bind(evidence, patch_ref["path"], patch_ref["sha256"])
    patch = read(patch_ref["path"], patch_ref["sha256"])
    basis = {"path": BASE, "sha256": BASE_SHA}
    require(literal(handoff["profile_source"], basis) and literal(patch["profile_source"], basis)
            and handoff["dataset_id"] == patch["dataset_id"] == DATASET
            and set(patch["direction_patches"]) == {"up_right"}, "Only current NE K4 is in scope")
    fragment = patch["direction_patches"]["up_right"]
    require(set(fragment) == {"frames", "observations"} and set(fragment["frames"]) == set(map(str, range(5))),
            "Five explicit fullbody frame slots and observations required")
    observed_ref = fragment["observations"]
    bind(evidence, observed_ref["path"], observed_ref["sha256"])
    observed = read(observed_ref["path"], observed_ref["sha256"])
    require(observed["direction"] == "up_right" and observed["dataset_id"] == DATASET
            and all(literal(observed[k], old_clip[k]) for k in ("canvas", "pivot", "registration_offset", "scale_height"))
            and [p["index"] for p in observed["poses"]] == list(range(5)), "Native body contract changed")
    additions, pixel_additions = patch["source_hashes_added"], patch["source_pixel_hashes_added"]
    require(set(additions) == set(pixel_additions) == {ATLAS}, "Exactly one new atlas; no extra layer or source")
    bind(evidence, ATLAS, additions[ATLAS])
    atlas = image(ATLAS)
    require(atlas.size == atlas_old.size == (320, 64) and pixels(atlas) == pixel_additions[ATLAS], "Atlas dimensions/RGBA changed")
    clip, raster_hashes, audits = copy.deepcopy(old_clip), set(), []
    for index, observation in enumerate(observed["poses"]):
        old = old_clip["frames"][index]
        frame = copy.deepcopy(fragment["frames"][str(index)])
        require(set(frame) == set(old) and all(literal(frame[k], value) for k, value in old.items() if k not in VISUAL),
                (index, "Every nonvisual field, including start_phase/authored_key, remains literal"))
        layers = [{"path": ATLAS, "rect": [index * 64, 0, 64, 64], "depth": 0}]
        require(literal(frame["layers"], layers) and literal(observation["layers"], layers)
                and literal(observation["layer_sha256"], additions) and literal(observation["frame_tool"], frame["tool"]),
                "Fullbody region/observation mismatch")
        raw_path, raw_sha = observation["whole_source"], observation["whole_source_sha256"]
        bind(evidence, raw_path, raw_sha)
        raw, region = image(raw_path), atlas.crop(rect(layers[0]["rect"], atlas))
        require(raw.size == (64, 64) and raw.tobytes() == region.tobytes(), "Atlas must be a literal accepted raw crop")
        if index < 4:
            expected = copy.deepcopy(old)
            expected["layers"][0]["path"] = ATLAS
            old_observed = copy.deepcopy(previous["poses"][index])
            old_observed.update(layers=layers, layer_sha256=additions)
            require(literal(frame, expected) and literal(observation, old_observed)
                    and region.tobytes() == atlas_old.crop(rect(old["layers"][0]["rect"], atlas_old)).tobytes(),
                    (index, "K0..3 frame, source and observations locked except atlas reference"))
        else:
            for key in ("operation_type", "source_operation_id", "source_output_index", "input_source",
                        "input_source_sha256", "recipe", "operation_receipt"):
                require(literal(observation[key], native[key]), (key, "K4 requires actual native04 lineage"))
            require("source_job_id" not in observation and native["operation_type"] == "pixelart_workbench.draw"
                    and native["source_operation_id"] == "a77b3bd3-6a14-4111-91cb-9e4c1f8f16e8"
                    and type(native["source_output_index"]) is int and native["source_output_index"] == 0
                    and raw_path == native["whole_source"] and raw_sha == native["whole_source_sha256"]
                    and native["native_static_preview_ms"] == 100 and native["runtime_K4_ms"] == 75,
                    "Native draw provenance and preview100 must not become runtime timing")
            require(native["input_source"] == previous["poses"][3]["whole_source"]
                    and native["input_source_sha256"] == previous["poses"][3]["whole_source_sha256"], "Native input must be real current K3")
            for key in ("recipe", "operation_receipt"):
                reference = native[key]
                bind(evidence, reference["path"], reference["sha256"])
            original03 = ROOT + "recover04_native03/candidate01.png"
            bind(evidence, original03, source_qa["actual04"]["PNG_sha256"])
            require(local(original03).read_bytes() == local(raw_path).read_bytes()
                    and image(original03).tobytes() == raw.tobytes()
                    and hashlib.sha256(raw.tobytes()).hexdigest() == source_qa["actual04"]["RGBA_sha256"],
                    "Native04 must be whole-PNG/whole-RGBA identical to accepted03, not a silent new body")
            expected_tool = copy.deepcopy(old_clip["frames"][3]["tool"])
            expected_tool["origin"] = [41, 47]
            require(literal(frame["tool"], expected_tool)
                    and literal(frame["sockets"], {"primary_hand": [41, 47], "secondary_hand": [47, 43], "secondary_active": True}),
                    "K4 uses real active palms and literal K3 middle/rotation; no alias, hidden guide or fit")
        palm_audit = palms(raw, frame, observation, ("up_right_canonical_east", "up_right_north_middle"))
        if index == 4:
            for role, side, relation, rgba in (("primary", "LEFT", "far", "#fea15bff"), ("secondary", "RIGHT", "near", "#f8c17dff")):
                witness = palm_audit[role]
                require(witness["visible"] is True and witness["active"] is True and witness["actual_rgba"] == rgba
                        and witness["character_side"] == side and witness["camera_relation"] == relation,
                        "Both K4 grips require accepted visible native witnesses with unchanged identity")
        raster_hashes.add(pixels(region))
        audits.append({"key": index, "whole_source": raw_path, "sha256": raw_sha,
                       "crop_RGBA_sha256": pixels(region), "raw_crop_exact": True, "palm_audit": palm_audit})
        clip["frames"][index] = frame
    require(len(raster_hashes) == 5, "Five distinct body rasters remain mandatory")
    lineage = {"base": basis, "handoff": {"path": handoff_path, "sha256": args.handoff_sha}, "clip_patch": patch_ref,
               "observations": observed_ref, "atlas_rig_QA": {"path": args.source_rig_qa, "sha256": args.qa_sha},
               "native_source": {"path": NATIVE_SOURCE, "sha256": NATIVE_SOURCE_SHA},
               "native_preview_ms": 100, "runtime_K4_ms": 75, "runtime_total_ms": 475, "runtime_contact_ms": 140,
               "locked_keys": [0, 1, 2, 3], "rendered_cycle_approved": False, "publication": False}
    clip["review_status"], clip["revision"] = "pending", old_clip["revision"] + 1
    clip.setdefault("provenance", {})["northeast_native_recovery02"] = copy.deepcopy(lineage)
    candidate = copy.deepcopy(base)
    candidate["family_id"], candidate["review_status"] = FAMILY, "pending"
    candidate["directions"]["up_right"]["clip"] = clip
    candidate.setdefault("provenance", {})["northeast_native_recovery02"] = copy.deepcopy(lineage)
    required = {layer["path"] for entry in candidate["directions"].values() for frame in entry["clip"]["frames"] for layer in frame["layers"]}
    required.update(item["path"] for tier in candidate["equipment"].values() for item in tier.values())
    require(required == (set(base["source_hashes"]) - {OLD_ATLAS}) | {ATLAS} and len(required) == 45,
            "Exact45 source closure:44 retained plus atlas02, old references removed only")
    candidate["source_hashes"] = {p: sha(local(p)) for p in sorted(required)}
    candidate["source_pixel_hashes"] = {p: pixels(image(p)) for p in sorted(required)}
    for p in required:
        require(candidate["source_hashes"][p] == base["source_hashes"].get(p, additions.get(p))
                and candidate["source_pixel_hashes"][p] == base["source_pixel_hashes"].get(p, pixel_additions.get(p)), "Source bytes/RGBA changed")
    for p, digest in (evidence | {args.source_rig_qa: args.qa_sha}).items():
        require(frozen.get(p, digest) == digest, "Conflicting pinned reference")
        frozen[p] = digest
    frozen["res://" + Path(__file__).resolve().relative_to(PROJECT).as_posix()] = sha(Path(__file__).resolve())
    after = {p: sha(local(p)) for p in frozen}
    require(after == frozen and literal(candidate["equipment"], base["equipment"])
            and all(literal(candidate["directions"][d], e) for d, e in base["directions"].items() if d != "up_right"),
            "All evidence,68equipment definitions and other7directions must remain literal")
    output, audit = HERE / args.output, HERE / (Path(args.output).stem + "_assembly_audit.json")
    require(output.name == args.output and output.parent == HERE and output.suffix == ".json"
            and not output.exists() and not audit.exists(), "Only NEW sibling JSON/audit; no overwrite")
    encoded = (json.dumps(candidate, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
    report = {"scope": "K4-only pending assembly, no raster/engine/cycle/publication acceptance", "profile_sha256": hashlib.sha256(encoded).hexdigest(),
              "builder_sha256": sha(Path(__file__).resolve()), "pure_helper_path": HELPER, "pure_helper_sha256": HELPER_SHA,
              "profile_path": "res://" + output.relative_to(PROJECT).as_posix(), "base_sha256": BASE_SHA, "source_count": 45,
              "equipment_definition_count": 68, "equipment_entirely_literal": True, "other_seven_directions_literal": True,
              "K0_to_K3_only_atlas_reference_changed": True, "native_preview100_not_runtime": True, "runtime_ms": [475, 140, 75],
              "body_regions": audits, "source_hashes_before": frozen, "source_hashes_after": after,
              "RGBA_witness_does_not_classify_skin": True, "working_edge_not_damage_authority": True, "publication": False}
    with audit.open("x", encoding="utf-8", newline="\n") as file:
        file.write(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    with output.open("xb") as file:
        file.write(encoded)
    print(json.dumps(report, ensure_ascii=False))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--handoff-sha", required=True)
    parser.add_argument("--source-rig-qa", required=True)
    parser.add_argument("--qa-sha", required=True)
    parser.add_argument("--output", default="profile_pending01.json")
    try:
        build(parser.parse_args())
    except (ValueError, KeyError, TypeError, OSError) as error:
        raise SystemExit("Refused; no approved profile created: " + str(error)) from error
