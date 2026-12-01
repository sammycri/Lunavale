"""Execute the exact legacy84 against the proposed normal rod+net Main."""
import argparse
import copy
import hashlib
import importlib.util
import json
import math
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
ROD_WORKER = ROOT / "docs/evidence/e1_rod_normal_support_20261111/run_legacy84_candidate02.py"
ROD_WORKER_SHA = "2af041022771fbde1066efd3fb2e380313843b50b86085401b65a2f77ff4b0f9"
NET_ROOT = ROOT / "assets/art/net_actions_v1"
NET_POINTER = NET_ROOT / "publication.json"
NET_PROFILE = NET_ROOT / "family_raised_candidate01.json"
NET_SHA = "6a6f504086bfcefb651e91a1fb0bc73ad035060247638edc07e9776f8e97f3da"
NET_LOADER_SHA = "66b5115301338e4891d650662f328dfc7139b62626c3c925a21e971a36f7b46a"
MAIN_SHA = "514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa"
MAIN_PROPOSAL = HERE / "main_net_after_rod_candidate01.gd.txt"
POSITIONS = {52: "test_motion_runstop64", 58: "test_touch_input_flow", 65: "test_integration",
             67: "test_tools_input_flow", 68: "test_net_contact"}
REPORTS = {"test_motion_runstop64": "motion_report_runstop64_net01",
           "test_touch_input_flow": "touch_input_flow_net01",
           "test_tools_input_flow": "tools_input_flow_net01",
           "test_net_contact": "net_contact_opening01"}
sys.dont_write_bytecode = True


def load_rod_worker():
    if hashlib.sha256(ROD_WORKER.read_bytes()).hexdigest() != ROD_WORKER_SHA:
        raise RuntimeError("Frozen rod regression worker changed")
    spec = importlib.util.spec_from_file_location("frozen_rod84", ROD_WORKER)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


rod = load_rod_worker()
require, sha, local, res, read = rod.require, rod.sha, rod.local, rod.res, rod.read


def exact_replacement(blob, before, after):
    require(blob.count(before) == 1, "Expected exactly one immutable closure anchor")
    return blob.replace(before, after, 1)


def net_sources(active):
    loader = ROOT / "scripts/net_motion_family.gd"
    require(sha(loader) == NET_LOADER_SHA and sha(NET_PROFILE) == NET_SHA, "Net reader or signed profile drift")
    require(sha(MAIN_PROPOSAL) == MAIN_SHA, "Exact post-rod Main proposal drift")
    paths = {loader, NET_PROFILE, MAIN_PROPOSAL}
    if NET_POINTER.exists():
        pointer = read(NET_POINTER)
        require(pointer.get("schema") == "lv_net_motion_publication01" and pointer.get("review_status") == "approved", "Normal net selection pointer is invalid")
        require(pointer.get("path") == res(NET_PROFILE) and pointer.get("sha256") == NET_SHA, "Normal net pointer does not select the signed combined family")
        paths.add(NET_POINTER)
    else:
        require(not active, "Normal regression requires the net pointer")
    data = read(NET_PROFILE)
    require(len(data["directions"]) == 8 and len(data["source_authority"]) == 88 and data["visual_tier"] == 0,
            "Full eight-view net family with one art required")
    for ref, descriptor in data["source_authority"].items():
        path = local(ref)
        require(sha(path) == descriptor["sha256"], "Signed net texture drift: " + ref)
        paths.add(path)
    return paths


def new_main_bridge(original, previous, rod_main_sha, current_sha, active, install):
    previous_source = rod.verify_binding({"ref": previous["source"], "sha256": previous["source_sha256"]})
    previous_freeze = rod.verify_binding(previous["freeze"])
    index = previous["position"] - 79
    freeze = HERE / f"net_regression84_freeze_{index:02}.json"
    source = ROOT / "tests" / (previous_source.stem.removesuffix("_rod84_bridge01") + "_net84_bridge01.gd")
    old_pin = f'"res://scripts/main.gd": "{rod_main_sha}"'.encode()
    new_pin = f'"res://scripts/main.gd": "{MAIN_SHA}"'.encode()
    freeze_bytes = exact_replacement(previous_freeze.read_bytes(), old_pin, new_pin)
    source_bytes = exact_replacement(previous_source.read_bytes(), res(previous_freeze).encode(), res(freeze).encode())
    if install:
        for path, data in ((freeze, freeze_bytes), (source, source_bytes)):
            require(not path.exists() or path.read_bytes() == data, "Refusing to replace an edited successor: " + res(path))
            path.write_bytes(data)
    for path, data in ((freeze, freeze_bytes), (source, source_bytes)):
        require(not path.exists() or path.read_bytes() == data, "Successor drift: " + res(path))
        require(not active or path.is_file(), "Run --prepare-tests before normal regression: " + res(path))
    closed = json.loads(freeze_bytes.decode("utf-8-sig"))[previous["freeze"]["member"]]
    for ref, pin in closed.items():
        require(sha(local(ref)) == (current_sha if ref == "res://scripts/main.gd" else pin), "Bridge dependency drift: " + ref)
    execution = copy.deepcopy(original)
    execution.update(source=res(source), source_sha256=hashlib.sha256(source_bytes).hexdigest())
    return execution, {previous_source, previous_freeze, freeze, source} | {local(ref) for ref in closed}


def checked_net_successors(active):
    manifest_path = HERE / "regression_sources02.json"
    data = read(manifest_path)
    require(data.get("schema") == "lv_net_opening_regression_sources02", "Missing generated net regressions")
    require(set(data["suites"]) == set(POSITIONS.values()) | {"test_motion"}, "Exactly five active suite replacements plus historical motion expected")
    helper = local(data["helper"])
    template = HERE / (helper.name + ".txt")
    require(sha(template) == data["helper_sha256"], "Test fixture helper drift")
    require(not helper.exists() or sha(helper) == data["helper_sha256"], "Installed test fixture helper drift")
    require(not active or helper.is_file(), "Prepare test fixture helper before normal regression")
    paths = {manifest_path, helper, template, HERE / "build_regressions02.py"}
    for key, row in data["suites"].items():
        old, new = local(row["original"]), local(row["source"])
        template = HERE / (new.name + ".txt")
        require(sha(old) == row["original_sha256"], "Historical test changed: " + key)
        require(sha(template) == row["source_sha256"], "Prepared successor drift: " + key)
        require(not new.exists() or sha(new) == row["source_sha256"], "Installed successor drift: " + key)
        require(not active or new.is_file(), "Prepare tests before normal regression: " + key)
        paths.update({old, new, template})
    return data["suites"], paths


def plan(active=False, install=False):
    require(sha(rod.MANIFEST) == rod.MANIFEST_SHA, "Frozen rod84 manifest changed")
    prior = read(rod.MANIFEST)
    water = rod.prior_worker(prior["original_worker"])
    inventory_path, inventory, inherited, fixed = water.v7.plan()
    require(len(inherited) == 80 and inherited == prior["unchanged_executions"], "Exact inherited 80 order required")
    require(len(fixed) == 27 and sorted(res(path) for path in fixed) == sorted(prior["fixed_report_targets"]), "Preserve all 27 inherited fixed reports")
    require(inventory_path == rod.verify_binding(prior["original_inventory"]), "Historical inventory drift")
    gate = rod.verify_binding(prior["normal_water_gate"])
    water_gate = read(gate)
    require(water_gate.get("accepted") is True and water_gate.get("normal_Main_sha256") == water.MAIN_SHA == prior["Main"]["original"], "Historical normal watering gate changed")
    patch = HERE / "main_net_after_rod_proposed01.patch"
    receipt = read(HERE / "main_patch_receipt01.json")["candidate_proposals"]["net_after_rod"]
    require(receipt["base"] == prior["Main"]["candidate"] and receipt["candidate"] == MAIN_SHA and sha(patch) == receipt["diff_sha"], "Post-rod net Main patch drift")
    current = sha(ROOT / "scripts/main.gd")
    require(current in {prior["Main"]["original"], prior["Main"]["candidate"], MAIN_SHA}, "Unexpected Main at preflight")
    require(not active or current == MAIN_SHA, "Run only with the exact combined rod+net Main active")
    successors, extras = checked_net_successors(active)
    extras.update({Path(__file__).resolve(), rod.MANIFEST, ROD_WORKER, gate, patch, ROOT / "project.godot"})
    extras.update(net_sources(active))
    extras.update(rod.rod_sources(active))
    extras.update(water.installed_family(water.SEED_POINTER, "seed", 45))
    extras.update(water.installed_family(water.WATER_POINTER, "watering", 93))
    executions = copy.deepcopy(inherited)
    for position, name in POSITIONS.items():
        old = inherited[position]
        new = successors[name]
        require(old["suite"] == name and old["source"] == new["original"] and old["source_sha256"] == new["original_sha256"], "Affected suite identity changed")
        executions[position].update(source=new["source"], source_sha256=new["source_sha256"])
        if name in REPORTS:
            report = "res://test-results/" + REPORTS[name] + ".json"
            executions[position]["fixed_files"] = [{"path": report, "conditional": False}]
            fixed.add(water.base.fixed_target(report))
        else:
            require(not old["fixed_files"], "Unexpected report for integration successor")
    require(all(a == b for i, (a, b) in enumerate(zip(executions, inherited, strict=True)) if i not in POSITIONS), "All 75 unaffected executions must match")
    for i, (original, previous) in enumerate(zip(water.EXTRA_SUITES, prior["additive_main_only_successors"], strict=True)):
        require(previous["position"] == 80 + i and previous["original_freeze"] == water.CLOSURES[i], "Water closure identity changed")
        extras.update(rod.verify_bridge(previous, original, prior["Main"]["original"], prior["Main"]["candidate"], current))
        execution, bindings = new_main_bridge(original, previous, prior["Main"]["candidate"], current, active, install)
        executions.append(execution)
        extras.update(bindings)
    require(len(executions) == len({row["suite"] for row in executions}) == 84 and len(fixed) == 31, "Exact 84/31 scope required")
    return water, inventory_path, inventory, executions, fixed, extras, current


def verify_net_report(name, record):
    refs = record.get("fixed_reports", [])
    require(record.get("fixed_reports_restored") and len(refs) == 1 and refs[0].get("new_copy"), "Missing new net successor report or its exact restore")
    artifact = ROOT / refs[0]["new_copy"]
    require(sha(artifact) == refs[0]["new"]["sha256"], "Archived successor report drift")
    report = read(artifact)
    require(report.get("failures") == [] and type(report.get("checks")) is int and report["checks"] > 0, "Successor report missing completed checks")
    if name == "test_net_contact":
        cases = [row for row in report["observations"] if row["case"] == "legacy_cone_outside_mouth"]
        require(len(report["observations"]) == 42 and {row["rate"] for row in cases} == {30, 60, 144}, "All 42 net contact cases and rates are required")
        require(all(row.get("opening_intersects") is False for row in cases), "Former cone fixtures must remain genuine misses")
        require(report.get("source_sha256", {}).get("res://scripts/main.gd") == MAIN_SHA, "Actual Main pin is required in the net contact report")
    elif name == "test_motion_runstop64":
        cases = report["measurements"].get("net_old_cone", [])
        require(len(cases) == 10 and sum(row["captured"] is True for row in cases) == 2, "Eight former cone misses and two valid rear controls required")
        require(all(row["captured"] is row["expected_capture"] for row in cases), "Motion regression did not preserve aperture decisions")
    elif name == "test_touch_input_flow":
        require(report.get("source_before") == report.get("source_after") and report["source_before"].get("res://scripts/main.gd") == MAIN_SHA, "Touch regression must protect actual Main")
        require(any(row["case"] == "touch_net_old_cone_miss" for row in report["observations"]), "Touch must exercise the former cone miss")
    elif name == "test_tools_input_flow":
        require(any(row["case"] == "net former cone misses opening" for row in report["fixtures"]), "Keyboard tools must exercise the former cone miss")
    return {"path": res(artifact), "sha256": sha(artifact), "checks": report["checks"]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preflight-only", action="store_true")
    parser.add_argument("--prepare-tests", action="store_true")
    parser.add_argument("--only-net", action="store_true", help="Execute only the five changed gameplay suites")
    parser.add_argument("--godot")
    parser.add_argument("--output")
    parser.add_argument("--timeout", type=float, default=600.0)
    args = parser.parse_args()
    require(math.isfinite(args.timeout) and args.timeout > 0, "Finite per-suite timeout required")
    require(not args.prepare_tests or args.preflight_only, "Preparation is separate from execution")
    if args.prepare_tests:
        import subprocess
        subprocess.run([sys.executable, "-B", str(HERE / "build_regressions02.py"), "--install-tests"], check=True)
    water, inventory_path, inventory, executions, fixed, extras, current = plan(not args.preflight_only, args.prepare_tests)
    selected = [(i, row) for i, row in enumerate(executions) if not args.only_net or i in POSITIONS]
    if args.preflight_only:
        require(not args.godot and not args.output, "Preflight does not run Godot")
        print(json.dumps({"preflight": True, "inherited_suites": 84, "selected_suites": len(selected), "behavior_successors": POSITIONS,
                          "freeze_only_successors": 4, "fixed_report_targets": len(fixed), "Main_sha256": current,
                          "rod_pointer_present": rod.ROD_POINTER.is_file(), "net_pointer_present": NET_POINTER.is_file(), "engine_started": False}))
        return 0
    require(args.godot and Path(args.godot).is_file() and args.output, "Existing Godot executable and fresh output required")
    output = water.base.fixed_target(args.output)
    require(not output.exists(), "Fresh output required")
    protected = water.v7.protected_paths(inventory_path) | extras
    protected.update(local(ref) for ref in [water.SELF_REF, water.WRAPPER_REF, water.V7_REF, "res://tools/run_seed8_release_regressions_v8.py",
                     "res://tools/test-seed8-v8.ps1", "res://tools/test-runstop64-v7.ps1", water.v7.V6_REF, water.v6.HELPER_REF,
                     water.v6.BASE_REF, inventory["historical_manifest"]["path"], "res://tools/test-save5-v6.ps1"])
    protected.update(local(ref) for ref in water.v6.PREDECESSOR_PINS)
    before = water.snapshot(protected)
    fixed_before = {res(path): water.base.state(path) for path in sorted(fixed)}
    output.mkdir(parents=True)
    reports, failures = [], []
    try:
        for index, row in selected:
            name, source = row["suite"], local(row["source"])
            command = [args.godot, "--headless", "--path", str(ROOT), "--script", str(source)]
            if row["mode"] == "evidence_root":
                command += ["--", "--evidence-root=" + args.output + "/" + name]
            elif row["mode"] == "report_path":
                command += ["--", "--report-path=" + args.output + "/" + name + "/result.json"]
            record = water.run_one(name, source, command, output, row["fixed_files"], args.timeout)
            if record["passed"]:
                try:
                    if index >= 80:
                        record["native_report"] = rod.validate_old_oracle(water, name, output / name / row["native_report"], current)
                    elif name in REPORTS:
                        record["native_report"] = verify_net_report(name, record)
                except Exception as error:
                    record.update(passed=False, native_report_error=str(error))
            reports.append(record)
            water.write_json(output / (name + "_record.json"), record)
            print(name + ": " + ("PASS" if record["passed"] else "FAIL"), flush=True)
            if not record["passed"]:
                failures.append(name)
                break
    except Exception as error:
        failures.append("runner_error:" + str(error))
    finally:
        after = water.snapshot(protected)
        fixed_after = {res(path): water.base.state(path) for path in sorted(fixed)}
        if before != after:
            failures.append("protected_sources_changed")
        if fixed_before != fixed_after:
            failures.append("fixed_reports_not_restored")
        passed = not failures and len(reports) == len(selected)
        water.write_json(output / "report01.json", {
            "schema": "lv_net_release_legacy84_candidate02", "passed": passed, "scope": "changed5" if args.only_net else "exact84",
            "suites_expected": len(selected), "suites_executed": len(reports), "failures": failures, "records": reports,
            "exact_execution_plan": executions, "sources_before": before, "sources_after": after,
            "fixed_reports_before": fixed_before, "fixed_reports_after": fixed_after, "Main_sha256": current, "build_exported": False,
        })
    print(json.dumps({"passed": passed, "suites": len(reports), "failures": failures}))
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())

