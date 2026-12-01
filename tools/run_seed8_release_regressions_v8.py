"""Seed8 release82: import frozen v7 unchanged, append exactly two evidence suites.

The original80 execution order/definitions and27 fixed-report transactions are
owned by v7/v6/shared helper. No inventory regeneration, source mutation,
publication, import, export or GUI operation belongs to this worker.
"""
from pathlib import Path
import argparse
import copy
import hashlib
import importlib.util
import json
import math
import sys

ROOT = Path(__file__).resolve().parent.parent
SELF_REF = "res://tools/run_seed8_release_regressions_v8.py"
WRAPPER_REF = "res://tools/test-seed8-v8.ps1"
V7_REF = "res://tools/run_runstop64_release_regressions_v7.py"
V7_SHA = "918ca2f37cdabbd5f7fbda47c5ff0908ba15005153f8995a867bc285d7318ae0"
LOADER_FREEZE_REF = "res://docs/evidence/e1_seed_production_loader_20261030/source_freeze02.json"
LOADER_FREEZE_SHA = "96c4bd77830969ecf7b1c880505e621337d5d70ea93fba121fbdefe0e4d06e1a"
NORMAL_FREEZE_REF = "res://docs/evidence/e1_seed_publication_20261030/normal_matrix01/source_freeze01.json"
NORMAL_FREEZE_SHA = "a7b7e32ad9d8f222751e0e51809c7f22d9f4de5a940f09eb9a1724e66b7e4f37"
PUBLICATION_REF = "res://assets/art/body_actions_v1/publication.json"
EXTRA_SUITES = [
    dict(suite="test_body_action_publication02", source="res://tests/test_body_action_publication02.gd", source_sha256="1a7f4c548c4e9b740531b9fa30d55df00f9d43c106f73ff0bcfcd4aefa865c11", mode="evidence_root", fixed_files=[]),
    dict(suite="test_seed_family8_normal01", source="res://tests/test_seed_family8_normal01.gd", source_sha256="02a0deb10f35e2843322499c9f30732c7781dd1f5e37a8e00f64b452ffda366d", mode="evidence_root", fixed_files=[]),
]


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


require(digest(ROOT / V7_REF[6:]) == V7_SHA, "Frozen v7 worker changed")
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("lv_frozen_runstop_v7", ROOT / V7_REF[6:])
v7 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(v7)
base, v6 = v7.base, v7.v6
run_one, write_json = v7.run_one, v7.write_json


def closed_sources(reference, pin, member):
    source = base.resource(reference)
    require(digest(source) == pin, "Finite source freeze changed: " + reference)
    value = base.read_json(source)
    require(isinstance(value, dict) and isinstance(value.get(member), dict) and value[member], "Finite nonempty pin map required: " + reference)
    paths = {source}
    for ref, sha in value[member].items():
        target = base.resource(ref)
        require(isinstance(sha, str) and len(sha) == 64 and target.is_file() and digest(target) == sha, "Frozen Seed8 source drift: " + ref)
        paths.add(target)
    return paths


def plan():
    inventory_path, inventory, inherited80, all_fixed = v7.plan()
    require(len(inherited80) == 80 and len(all_fixed) == 27, "Literal80/27 v7 plan required")
    executions = copy.deepcopy(inherited80) + copy.deepcopy(EXTRA_SUITES)
    require(executions[:80] == inherited80 and executions[80:] == EXTRA_SUITES, "Exact v7 order and only two appended evidence suites")
    require(len(executions) == len({row["suite"] for row in executions}) == 82, "Unique release82 suites")
    require(all(row["mode"] == "evidence_root" and row["fixed_files"] == [] for row in executions[80:]), "New suites may not add fixed reports")
    extras = closed_sources(LOADER_FREEZE_REF, LOADER_FREEZE_SHA, "pins")
    extras.update(closed_sources(NORMAL_FREEZE_REF, NORMAL_FREEZE_SHA, "sources"))
    pointer_path = base.resource(PUBLICATION_REF)
    pointer = base.read_json(pointer_path)
    require(pointer.get("schema") == "lv_body_action_publication01" and pointer.get("actor") == "hero" and pointer.get("action") == "seed" and pointer.get("review_status") == "approved", "Installed normal seed pointer required")
    profile_path = base.resource(pointer["profile_path"])
    require(digest(profile_path) == pointer["profile_sha256"], "Normal Seed8 profile SHA mismatch")
    profile = base.read_json(profile_path)
    require(profile.get("status") == "approved" and profile.get("normal_publication") is True and len(profile.get("directions", {})) == 8 and len(profile.get("source_hashes", {})) == 45, "Whole installed8/45 family required")
    extras.update([pointer_path, profile_path])
    for ref, pin in profile["source_hashes"].items():
        target = base.resource(ref)
        require(digest(target) == pin, "Original normal Seed8 PNG drift: " + ref)
        extras.add(target)
    for row in EXTRA_SUITES:
        require(digest(base.resource(row["source"])) == row["source_sha256"], "New suite changed: " + row["suite"])
    return inventory_path, inventory, executions, all_fixed, extras


def snapshot(paths):
    # Dynamic union catches additions/deletions too, including .gd outside the
    # two historical helper directories. All paths are read-only protection.
    all_gd = set(ROOT.rglob("*.gd"))
    return v7.snapshot(paths | all_gd)


def validate_extra_report(suite, report_path):
    require(report_path.is_file(), "Evidence suite exited without its native report")
    report = base.read_json(report_path)
    require(isinstance(report, dict) and report.get("failures") == [] and isinstance(report.get("checks"), int) and report["checks"] > 0, "Native report is incomplete or failed")
    require(report.get("sources_before") == report.get("sources_after") and report.get("sources_before"), "Native source snapshots absent or changed")
    if suite == "test_body_action_publication02":
        require(report.get("sample_count") == 6768 and report.get("strong_source_count") == 45 and report.get("resolver_PNG_decodes") == 45, "Exact6768/45 loader bridge incomplete")
        status = report.get("normal_selection_status", {})
        require(report.get("normal_publication") is True and status.get("selected") is True and status.get("success") is True, "Public normal selection was not executed")
        require(report.get("normal_pointer_before") == report.get("normal_pointer_after") and report.get("normal_pointer_modified") is False, "Normal pointer changed during private loader fixtures")
    elif suite == "test_seed_family8_normal01":
        require(report.get("capture") is False and len(report.get("cases", [])) == 192 and len(report.get("guards", [])) == 73, "Whole normal192/73 headless matrix incomplete")
        require(all(guard.get("passed") is True for guard in report["guards"]), "A normal-entry lifecycle guard failed")
        require(report.get("personal_save_accessed") is False and report.get("teardown", {}).get("released") is True, "Private progress/teardown contract failed")
    else:
        raise RuntimeError("Unknown appended suite")
    return dict(path="res://" + report_path.relative_to(ROOT).as_posix(), sha256=digest(report_path), checks=report["checks"], passed=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preflight-only", action="store_true")
    parser.add_argument("--godot")
    parser.add_argument("--output")
    parser.add_argument("--timeout", type=float, default=600.0)
    args = parser.parse_args()
    require(math.isfinite(args.timeout) and args.timeout > 0, "Finite positive timeout required")
    inventory_path, inventory, executions, all_fixed, extras = plan()
    if args.preflight_only:
        require(not args.godot and not args.output, "Preflight is metadata-only")
        print(json.dumps(dict(preflight=True, suites=82, unchanged_v7_executions=80, appended_suites=[row["suite"] for row in EXTRA_SUITES], protected_fixed_union=len(all_fixed), normal_seed_PNGs=45, finite_seed_dependency_paths=len(extras), engine_started=False)))
        return 0
    require(args.godot and Path(args.godot).is_file() and args.output, "Existing --godot executable and fresh --output required")
    output = base.fixed_target(args.output)
    require(not output.exists(), "Fresh bounded output directory required")
    paths = v7.protected_paths(inventory_path) | extras
    paths.update(base.resource(ref) for ref in [SELF_REF, WRAPPER_REF, V7_REF, "res://tools/test-runstop64-v7.ps1", v7.V6_REF, v6.HELPER_REF, v6.BASE_REF, inventory["historical_manifest"]["path"], "res://tools/test-save5-v6.ps1"])
    paths.update(base.resource(ref) for ref in v6.PREDECESSOR_PINS)
    before = snapshot(paths)
    fixed_before = {path.relative_to(ROOT).as_posix(): base.state(path) for path in sorted(all_fixed)}
    output.mkdir(parents=True)
    records, failures = [], []
    try:
        for index, execution in enumerate(executions):
            suite = execution["suite"]
            source = base.resource(execution["source"])
            command = [args.godot, "--headless", "--path", str(ROOT), "--script", str(source)]
            if execution["mode"] == "evidence_root":
                command += ["--", "--evidence-root=" + args.output + "/" + suite]
            elif execution["mode"] == "report_path":
                command += ["--", "--report-path=" + args.output + "/" + suite + "/result.json"]
            record = run_one(suite, source, command, output, execution["fixed_files"], args.timeout)
            if index < 80:
                row = inventory["suites"][index]
                record["frozen_v6_suite"] = row["execution"]["suite"]
                record["historical_suite"] = row["suite"] if row["suite"] not in v6.FOCUSED else None
            elif record["passed"]:
                try:
                    record["native_report"] = validate_extra_report(suite, output / suite / "report01.json")
                except Exception as error:
                    record["passed"] = False
                    record["native_report_error"] = str(error)
            records.append(record)
            write_json(output / (suite + "_record.json"), record)
            print(suite + ": " + ("PASS" if record["passed"] else "FAIL"), flush=True)
            if not record["passed"]:
                failures.append(suite)
                break
    except Exception as error:
        failures.append("runner_error:" + str(error))
    finally:
        after = snapshot(paths)
        fixed_after = {path.relative_to(ROOT).as_posix(): base.state(path) for path in sorted(all_fixed)}
        if before != after:
            failures.append("protected_sources_changed")
        if fixed_before != fixed_after:
            failures.append("fixed_reports_not_restored")
        passed = not failures and len(records) == 82
        write_json(output / "report01.json", dict(schema="seed8_release82_regressions08", passed=passed,
            suites_expected=82, suites_executed=len(records), failures=failures, records=records,
            sources_before=before, sources_after=after, fixed_reports_before=fixed_before, fixed_reports_after=fixed_after,
            frozen_inventory=dict(path=v7.INVENTORY_REF, sha256=v7.INVENTORY_SHA), frozen_v7_worker=dict(path=V7_REF, sha256=V7_SHA),
            execution_plan=executions, inherited_execution_count=80, appended_suites=EXTRA_SUITES, fixed_union_count=len(all_fixed),
            seed_closures=[dict(path=LOADER_FREEZE_REF, sha256=LOADER_FREEZE_SHA), dict(path=NORMAL_FREEZE_REF, sha256=NORMAL_FREEZE_SHA)],
            transaction_helper=dict(path=v6.HELPER_REF, sha256=v6.HELPER_SHA),
            runner_requested_import_or_export=False, publication_mutations=0,
            scope="Frozen v7 exact80 order/definitions and27 fixed-report union unchanged; two evidence-root suites appended. Dynamic all-project .gd and installed Seed8 pointer/profile/45PNGs protected before/after. Strict original logs/timeouts/report transactions. No optical/device/E1 approval."))
    print(json.dumps(dict(suites=len(records), failures=failures, sources_stable=before == after, fixed_reports_restored=fixed_before == fixed_after)))
    return 0 if not failures and len(records) == 82 else 1


if __name__ == "__main__":
    sys.exit(main())
