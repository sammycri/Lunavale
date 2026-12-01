"""Bind the published sword battery to the exact mine wayfinding patch."""
import argparse
from difflib import unified_diff
from hashlib import sha256
import importlib.util
import json
import math
from pathlib import Path
import re
import sys
from unittest.mock import patch
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
EVIDENCE = HERE.parent
DISCOVERY = EVIDENCE / "e1_discovery_approach_20261111"
SWORD = EVIDENCE / "e1_sword_full_gate"
SWORD_RECEIPT = SWORD / "local_sword_release01.json"
SWORD_RECEIPT_SHA = "f683eacb0d812e5ed767e30212c163ae6dd4223323679d056031866855825999"
SWORD_WORKER = SWORD / "run_sword84_candidate01.py"
SWORD_REPORT = "e1_sword_full84_tx01/full84/report01.json"
WAYFINDING_PATCH = DISCOVERY / "wayfinding_sword01.patch.txt"
PATCH_SHA = "04c1d36181a72f308b65892a86445f52931f45a6e0ed051652cb82c428bc2097"
MAIN_SOURCE = "scripts/main.gd"
LANDMARK_SOURCE = "scripts/dungeon_landmarks.gd"
SWORD_MAIN = "a40672cf1a2b7fa3bab95fda50d009609a7bccbb57c3a2b73f8a21a564fef4a9"
SWORD_LANDMARK = "8515ff1ef21bd6e9f3ecf6ed8dd952d260b392a927f3851611dcd1e6eba9119c"
MAIN_SHA = "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26"
LANDMARK_SHA = "2b4f92de9c03f35147a7da674e4f40b8d70cb5ec5bae5f115194a1eea90134ef"
SWORD_MAIN_TEMPLATE = EVIDENCE / "e1_sword_rod_net_bridge_20261112/main_rod_net_sword_layout_candidate03.gd.txt"
OLD_FIXTURE = "res://tests/net_opening_regression_sword_fixture01.gd"
NEW_FIXTURE = "res://tests/net_opening_regression_wayfinding_fixture01.gd"
NET_SUITES = {52: "test_motion_runstop64", 58: "test_touch_input_flow", 65: "test_integration",
              67: "test_tools_input_flow", 68: "test_net_contact"}
MATRICES = {80: "pins", 81: "sources", 82: "pins", 83: "pins"}
SUCCESSORS = set(NET_SUITES) | {66} | set(MATRICES)
SIGN = ('\tif world.region=="stone":\r\n'
        '\t\tDungeonLandmarks.draw_sign(self,Vector2(846,640),"Mina da Aurora ↗")\r\n'
        '\t\tDungeonLandmarks.draw_sign(self,Vector2(1164,338),"Mina · siga os trilhos ↑")\r\n').encode()
SIGN_FUNCTION = b"static func draw_sign("
TOUCH_WITNESS = ROOT / "tests/test_touch_emulation_sword_normal01.gd"
TOUCH_WITNESS_SHA = ""

sys.dont_write_bytecode = True


def digest(raw):
    return sha256(raw).hexdigest()


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def replace_once(source, before, after):
    require(source.count(before) == 1, "Expected exactly one anchor: " + str(before[:100]))
    return source.replace(before, after, 1)


def verified(path, expected):
    raw = path.read_bytes()
    require(digest(raw) == expected, "Pinned file drift: " + str(path))
    return raw


def ref(path):
    return "res://" + path.relative_to(ROOT).as_posix()


def runtime_patch(staged):
    signed_patch = verified(WAYFINDING_PATCH, PATCH_SHA)
    prior_main = verified(SWORD_MAIN_TEMPLATE, SWORD_MAIN)
    drawing_path = DISCOVERY / "mine_approach01.gd.txt"
    signs_path = DISCOVERY / "main_stone_wayfinding01.gd.txt"
    drawing = drawing_path.read_bytes()
    signs = signs_path.read_bytes().replace(b"\n", b"\r\n")
    active_main = (ROOT / MAIN_SOURCE).read_bytes()
    active_landmarks = (ROOT / LANDMARK_SOURCE).read_bytes()
    active_pair = {MAIN_SOURCE: digest(active_main), LANDMARK_SOURCE: digest(active_landmarks)}
    old_pair = {MAIN_SOURCE: SWORD_MAIN, LANDMARK_SOURCE: SWORD_LANDMARK}
    candidate_pair = {MAIN_SOURCE: MAIN_SHA, LANDMARK_SOURCE: LANDMARK_SHA}
    require(active_pair == candidate_pair or staged and active_pair == old_pair,
            "Select the exact wayfinding Main and landmarks together")
    prior_landmarks = active_landmarks
    if active_pair == candidate_pair:
        prior_landmarks = replace_once(active_landmarks, drawing + SIGN_FUNCTION, SIGN_FUNCTION)
    require(digest(prior_landmarks) == SWORD_LANDMARK, "Original dungeon landmark bytes drifted")
    candidate_main = replace_once(prior_main, SIGN, signs)
    candidate_landmarks = replace_once(prior_landmarks, SIGN_FUNCTION, drawing + SIGN_FUNCTION)
    require(digest(candidate_main) == MAIN_SHA and digest(candidate_landmarks) == LANDMARK_SHA,
            "Wayfinding edits differ from the signed runtime")
    patches = []
    for name, old, new in ((MAIN_SOURCE, prior_main, candidate_main), (LANDMARK_SOURCE, prior_landmarks, candidate_landmarks)):
        patches.append(f"diff --git a/{name} b/{name}\n")
        patches.extend(unified_diff(old.decode().splitlines(keepends=True), new.decode().splitlines(keepends=True),
                                    fromfile=f"a/{name}", tofile=f"b/{name}"))
    require("".join(patches).encode() == signed_patch, "Runtime edits no longer reproduce the exact two-file patch")
    return active_pair, {WAYFINDING_PATCH, SWORD_MAIN_TEMPLATE, drawing_path, signs_path}


def read_release():
    receipt = json.loads(verified(SWORD_RECEIPT, SWORD_RECEIPT_SHA))
    require(receipt["passed"] and receipt["state"] == "activated" and receipt["normal_publication"]
            and not receipt["build_exported"] and receipt["proof"]["suites"] == 84
            and receipt["proof"]["fixed_reports"] == 31, "Historical release was not approved")
    verified(SWORD_WORKER, receipt["expected"]["worker"])
    spec = importlib.util.spec_from_file_location("wayfinding_sword_predecessor", SWORD_WORKER)
    sword = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(sword)
    archive_path = SWORD / receipt["native_suite_archive"]
    verified(archive_path, receipt["archive_sha256"])
    with ZipFile(archive_path) as archive:
        raw = archive.read(SWORD_REPORT)
    require(digest(raw) == receipt["proof"]["full_sha256"], "Archived native predecessor changed")
    previous = json.loads(raw)
    rows = previous["exact_execution_plan"]
    require(previous["passed"] and previous["scope"] == "exact84" and not previous["failures"]
            and not previous["build_exported"] and previous["Main_sha256"] == SWORD_MAIN
            and len(rows) == previous["suites_executed"] == len({row["suite"] for row in rows}) == 84
            and [row["suite"] for row in rows] == [row["suite"] for row in previous["records"]]
            and all(row["passed"] and row["fixed_reports_restored"] for row in previous["records"])
            and previous["sources_before"] == previous["sources_after"]
            and previous["fixed_reports_before"] == previous["fixed_reports_after"], "Archived sword plan or proof drift")
    touch, water, _ = sword.read_baseline()
    return sword, touch, water, receipt, previous, archive_path


def campaign(source):
    before = SWORD_MAIN.encode()
    source = replace_once(source, before, MAIN_SHA.encode())
    newline = b"\r\n" if b"\r\n" in source else b"\n"
    anchor = b'const MAIN_SCENE := "res://scenes/main.tscn"'
    pins = newline.join((f'const LANDMARK_SOURCE := "res://{LANDMARK_SOURCE}"'.encode(),
                         f'const LANDMARK_SHA := "{LANDMARK_SHA}"'.encode(), anchor))
    source = replace_once(source, anchor, pins)
    anchor = b'"main":FileAccess.get_sha256(MAIN_SOURCE),"scene":'
    source = replace_once(source, anchor, b'"landmarks":FileAccess.get_sha256(LANDMARK_SOURCE),' + anchor)
    anchor = b'sources.main==MAIN_SHA and sources.scene==MAIN_SCENE_SHA'
    source = replace_once(source, anchor, b'sources.main==MAIN_SHA and sources.landmarks==LANDMARK_SHA and sources.scene==MAIN_SCENE_SHA')
    anchor = b'["scripts/main.gd","scripts/world.gd"'
    return replace_once(source, anchor, b'["scripts/main.gd","scripts/dungeon_landmarks.gd","scripts/world.gd"')


def fixture_paths(row, source, local, index):
    match = re.findall(rb'res://[^"\s]+/sword_normal_freeze_\d+\.json', source)
    require(len(match) == 1, "Expected exactly one signed matrix freeze in " + row["source"])
    old_ref = match[0].decode()
    old_path = local(old_ref)
    return old_path, HERE / f"wayfinding_freeze_{index}.json"


def matrix(row, source, local, previous, index):
    prior_path, output_path = fixture_paths(row, source, local, index)
    prior = verified(prior_path, previous[prior_path.relative_to(ROOT).as_posix()])
    member = MATRICES[index]
    pins = json.loads(prior)[member]
    expected = {f"res://{MAIN_SOURCE}": SWORD_MAIN}
    updated = {f"res://{MAIN_SOURCE}": MAIN_SHA}
    if index in {81, 83}:
        expected[f"res://{LANDMARK_SOURCE}"] = SWORD_LANDMARK
        updated[f"res://{LANDMARK_SOURCE}"] = LANDMARK_SHA
    require(set(updated) & set(pins) == set(updated) and all(pins.get(key) == value for key, value in expected.items()),
            "Historical matrix pins changed")
    if index in {80, 82}:
        require(f"res://{LANDMARK_SOURCE}" not in pins, "New dependency in the historical loader matrix")
    payload = prior
    for key, after in updated.items():
        payload = replace_once(payload, f'"{key}": "{expected[key]}"'.encode(), f'"{key}": "{after}"'.encode())
    require(json.loads(payload)[member] == pins | updated, "Matrix metadata changed outside the two runtime bindings")
    rebound = replace_once(source, ref(prior_path).encode(), ref(output_path).encode())
    return rebound, prior_path, output_path, payload


def stage_files(templates, additions, prepare_templates=False, prepare_tests=False, staged=False):
    source_files = {HERE / (path.name + ".txt"): raw for path, raw in templates.items()}
    for path, raw in source_files.items():
        if path.exists() or not prepare_templates:
            require(path.is_file() and path.read_bytes() == raw, "Staged script drift: " + str(path))
    for path, raw in (templates | additions).items():
        if path.exists() or not (prepare_tests or staged or prepare_templates):
            require(path.is_file() and path.read_bytes() == raw, "Missing or changed executable fixture: " + str(path))
    if prepare_templates:
        for path, raw in source_files.items():
            if not path.exists():
                with path.open("xb") as handle:
                    handle.write(raw)
    if prepare_tests:
        for path, raw in (templates | additions).items():
            if not path.exists():
                with path.open("xb") as handle:
                    handle.write(raw)
    return set(source_files) | set(templates) | set(additions)


def plan(staged=False, prepare_templates=False, prepare_tests=False):
    sword, touch, water, receipt, previous, archive = read_release()
    active, protected = runtime_patch(staged)
    historical = previous["sources_before"]
    expected = receipt["expected"]
    overrides = active | {"tools/test.ps1": expected["forwarder"], SWORD_WORKER.relative_to(ROOT).as_posix(): expected["worker"]}
    for name, pin in historical.items():
        path = touch.local("res://" + name)
        now = overrides.get(name, pin)
        if now is None:
            require(not path.exists(), "Previously absent protected path appeared: " + name)
        else:
            verified(path, now)
        protected.add(path)
    wrapper = ROOT / "tools/test-sword-release84.ps1"
    verified(wrapper, expected["wrapper"])
    verified(touch.local(sword.POINTER), expected["sword"])
    protected.update({wrapper, SWORD_RECEIPT, SWORD_WORKER, archive, Path(__file__).resolve()})
    old_fixture = touch.local(OLD_FIXTURE)
    raw_fixture = verified(old_fixture, historical[old_fixture.relative_to(ROOT).as_posix()])
    templates = {touch.local(NEW_FIXTURE): replace_once(raw_fixture, SWORD_MAIN.encode(), MAIN_SHA.encode())}
    additions = {}
    executions, freezes = [], {}
    for index, row in enumerate(previous["exact_execution_plan"]):
        source = touch.local(row["source"])
        raw = verified(source, row["source_sha256"])
        protected.add(source)
        if index not in SUCCESSORS:
            executions.append(row)
            continue
        target = ROOT / "tests" / (row["suite"] + "_wayfinding84_bridge01.gd")
        if index == 66:
            require(row["suite"] == "test_campaign" and row["mode"] == "fixed_reports_transaction", "Historical campaign identity drift")
            changed = campaign(raw)
        elif index in NET_SUITES:
            count = 2 if index in {58, 68} else 1
            require(row["suite"] == NET_SUITES[index] and raw.count(OLD_FIXTURE.encode()) == count, "Historical net fixture binding drift")
            changed = raw.replace(OLD_FIXTURE.encode(), NEW_FIXTURE.encode())
            if count == 2:
                changed = replace_once(changed, row["source"].encode(), ref(target).encode())
        else:
            changed, prior, freeze, payload = matrix(row, raw, touch.local, historical, index)
            additions[freeze] = payload
            freezes[index] = {"ref": ref(freeze), "sha256": digest(payload)}
            protected.add(prior)
        templates[target] = changed
        executions.append({**row, "source": ref(target), "source_sha256": digest(changed)})
    fixed = {path: water.base.fixed_target(path) for path in previous["fixed_reports_before"]}
    touched = {definition["path"] for row in executions for definition in row["fixed_files"]}
    require(len(fixed) == 31 and len(touched) == 24 and touched < set(fixed), "Historical fixed-report coverage drift")
    protected.update(stage_files(templates, additions, prepare_templates, prepare_tests, staged))
    return sword, (touch, water, executions, fixed, protected, active[MAIN_SOURCE], freezes), active


def run(args, sword, planned):
    touch, water, _, _, _, _, _ = planned
    original_oracle = sword.verify_native

    def verify_native(touch, water, index, row, output, record, freezes):
        result = original_oracle(touch, water, index, row, output, record, freezes)
        if index == 66:
            report = sword.read(touch.local(result["path"]))
            require(report["source_pins"]["landmarks"] == LANDMARK_SHA, "Campaign did not pin the wayfinding landmark script")
        if index in {81, 83}:
            report = sword.read(touch.local(result["path"]))
            require(report["sources_before"][f"res://{LANDMARK_SOURCE}"] == LANDMARK_SHA,
                    "Matrix did not pin the wayfinding landmark script")
        return result

    with (patch.object(sword, "CANDIDATE_MAIN", MAIN_SHA), patch.object(sword, "HISTORICAL_MAIN", SWORD_MAIN),
          patch.object(sword, "verify_native", verify_native)):
        status = sword.run(args, planned)
    output = water.base.fixed_target(args.output + "/report01.json").parent
    native = output / "report01.json"
    report = sword.read(native)
    passed = status == 0 and report["passed"] and report["suites_executed"] == 84
    water.write_json(output / "wayfinding_report01.json", {
        "schema": "lv_wayfinding84_candidate01", "passed": passed, "patch_sha256": PATCH_SHA,
        "Main_sha256": MAIN_SHA, "landmarks_sha256": LANDMARK_SHA, "historical_Main_sha256": SWORD_MAIN,
        "native_report_sha256": digest(native.read_bytes()), "suites_executed": report["suites_executed"],
        "fixed_reports_preserved": len(report["fixed_reports_after"]) if report["fixed_reports_before"] == report["fixed_reports_after"] else 0,
        "sources_stable": report["sources_before"] == report["sources_after"], "build_exported": False,
    })
    return 0 if passed else 1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--prepare-templates", action="store_true", help="Write only .gd.txt in the evidence folder")
    modes.add_argument("--prepare-tests", action="store_true", help="Materialize the exact fixtures and freezes for the local runner")
    modes.add_argument("--verify-staged", action="store_true")
    modes.add_argument("--preflight-only", action="store_true")
    parser.add_argument("--godot", type=Path)
    parser.add_argument("--output")
    parser.add_argument("--timeout", type=float, default=720.0)
    args = parser.parse_args()
    staged = args.verify_staged or args.prepare_templates or args.prepare_tests
    checking = staged or args.preflight_only
    require(math.isfinite(args.timeout) and args.timeout > 0, "Finite positive suite timeout required")
    require(not checking or not args.godot and not args.output, "Preflight does not run Godot")
    sword, planned, active = plan(staged, args.prepare_templates, args.prepare_tests)
    if checking:
        _, _, rows, fixed, protected, _, freezes = planned
        print(json.dumps({"preflight": args.preflight_only, "staged_verified": staged,
                          "active": active, "planned_suites": len(rows), "protected_reports": len(fixed),
                          "protected_paths": len(protected), "rebound_positions": sorted(SUCCESSORS),
                          "matrix_freezes": freezes, "engine_started": False}, indent=2))
        return 0
    return run(args, sword, planned)


if __name__ == "__main__":
    sys.exit(main())
