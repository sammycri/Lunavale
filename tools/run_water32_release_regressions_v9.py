"""INACTIVE TEXT until Root reviews and installs exact bytes under tools/.
Water32 release84: literal v7 execution80 plus one Seed FREEZE-only and one explicit plane-compatibility successor and two Water.
No inventory regeneration, publication, GUI, import or export in this worker.
"""
from pathlib import Path
import argparse
import copy
import hashlib
import importlib.util
import json
import math
import sys
ROOT=Path(__file__).resolve().parent.parent
SELF_REF="res://tools/run_water32_release_regressions_v9.py"
WRAPPER_REF="res://tools/test-water32-v9.ps1"
V7_REF="res://tools/run_runstop64_release_regressions_v7.py"
V7_SHA="918ca2f37cdabbd5f7fbda47c5ff0908ba15005153f8995a867bc285d7318ae0"
MAIN_SHA="03559686c64ca0191fedaccbc89e5da47d71b1e6230300579e468422aec2d86e"
GATE_REF="res://docs/evidence/e1_watering_publication_20261030/final_normal_review01/review01.json"
GATE_SHA="c3c40343d53e3c8235c0ea1cf14867102f1c8f264bde8010aded353ad1bf7d21"
SEED_POINTER="res://assets/art/body_actions_v1/publication.json"
WATER_POINTER="res://assets/art/rigid_actions_v1/watering/publication.json"
CLOSURES=[{'ref': 'res://docs/evidence/e1_watering_publication_20261030/normal_validation01/seed_loader/source_freeze01.json', 'sha256': '010f617168bae086c6adc562538106617b5368487d4ed2c449aff70ba0c2f005', 'member': 'pins'}, {'ref': 'res://docs/evidence/e1_watering_publication_20261030/normal_validation01/seed_normal/source_freeze02.json', 'sha256': 'eeff70c9ecfda0c07203b5b60bb7d6d881cb88b3caf5d0361a0651b37e890213', 'member': 'sources'}, {'ref': 'res://docs/evidence/e1_watering_publication_20261030/normal_validation01/water_loader/source_freeze01.json', 'sha256': 'c277f2a863a63fdf48e57855892a4e1008587442e30ac2d91f221a78b7bbef52', 'member': 'pins'}, {'ref': 'res://docs/evidence/e1_watering_publication_20261030/normal_validation01/water_normal/source_freeze01.json', 'sha256': '53d14d9e8a3e0f6c8df0cac74bde0775cd622fe99f7b18a21b38ec557f0dcdad', 'member': 'pins'}]
EXTRA_SUITES=[{'suite': 'test_body_action_publication_water01', 'source': 'res://tests/test_body_action_publication_water01.gd', 'source_sha256': 'fb647534a57f76f78d0622bb41ae77a0bf810786345970201a5dc9fd78db7aa7', 'mode': 'evidence_root', 'fixed_files': [], 'native_report': 'report01.json'}, {'suite': 'test_seed_family8_normal_water02', 'source': 'res://tests/test_seed_family8_normal_water02.gd', 'source_sha256': '269bc99ca12fc1efedf266ae2b926c1dfe9bafb2a6aae8dca383e10119ea5bb2', 'mode': 'evidence_root', 'fixed_files': [], 'native_report': 'report01.json'}, {'suite': 'test_watering_publication_normal01', 'source': 'res://tests/test_watering_publication_normal01.gd', 'source_sha256': '0a6a9806e05df356655b72709b5c7e2f767ce4eb1244ed9e32fa566f53ff3fdf', 'mode': 'evidence_root', 'fixed_files': [], 'native_report': 'report01.json'}, {'suite': 'test_watering_family32_normal01', 'source': 'res://tests/test_watering_family32_normal01.gd', 'source_sha256': 'a6c95a16d514c0f3894ccb1c0ff88ee5283ab5e0abfe782abc1005a5db5165af', 'mode': 'evidence_root', 'fixed_files': [], 'native_report': 'logic_result.json'}]

def require(ok,message):
    if not ok:raise RuntimeError(message)
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
require(digest(ROOT/V7_REF[6:])==V7_SHA,"Frozen v7 worker changed")
sys.dont_write_bytecode=True
spec=importlib.util.spec_from_file_location("lv_frozen_runstop_v7",ROOT/V7_REF[6:])
v7=importlib.util.module_from_spec(spec);spec.loader.exec_module(v7)
base,v6=v7.base,v7.v6
run_one,write_json=v7.run_one,v7.write_json

def closed_sources(reference,pin,member):
    source=base.resource(reference)
    require(digest(source)==pin,"Finite active freeze changed: "+reference)
    value=base.read_json(source)
    require(isinstance(value,dict) and isinstance(value.get(member),dict) and value[member],"Finite active pin map required")
    paths={source}
    for ref,sha in value[member].items():
        target=base.resource(ref)
        require(isinstance(sha,str) and len(sha)==64 and target.is_file() and digest(target)==sha,"Frozen active source drift: "+ref)
        paths.add(target)
    require(value[member].get("res://scripts/main.gd")==MAIN_SHA,"Active freeze must pin installed0355Main")
    return paths

def installed_family(pointer_ref,action,count):
    pointer_path=base.resource(pointer_ref);pointer=base.read_json(pointer_path)
    require(pointer.get("actor")=="hero" and pointer.get("action")==action and pointer.get("review_status")=="approved","Installed approved family pointer required: "+action)
    require(pointer.get("schema")==("lv_body_action_publication01" if action=="seed" else "lv_watering_publication01"),"Normal pointer schema mismatch")
    profile_path=base.resource(pointer["profile_path"])
    require(digest(profile_path)==pointer["profile_sha256"],"Normal profile SHA mismatch")
    profile=base.read_json(profile_path)
    require(profile.get("status")=="approved" and profile.get("normal_publication") is True and len(profile.get("source_hashes",{}))==count,"Whole installed family required: "+action)
    if action=="seed":require(len(profile.get("directions",{}))==8,"Whole Seed8 required")
    else:
        require(len(profile.get("actors",{}).get("hero",{}).get("families",{}).get("watering",{}).get("directions",{}))==8 and len(profile.get("equipment",{}).get("watering",{}))==4,"Whole Water32 required")
        require(profile["publication"]["source_gate"]["sha256"]=="ce0bc6445d67c2f3d816eeac7364ece58b210b180edb914e10a5b126fe9873f5","Approved private Water32 source gate changed")
    paths={pointer_path,profile_path}
    for ref,pin in profile["source_hashes"].items():
        target=base.resource(ref);require(digest(target)==pin,"Original normal PNG drift: "+ref);paths.add(target)
    return paths

def plan():
    inventory_path,inventory,inherited80,all_fixed=v7.plan()
    require(len(inherited80)==80 and len(all_fixed)==27,"Literal80/27 v7 plan required")
    executions=copy.deepcopy(inherited80)+copy.deepcopy(EXTRA_SUITES)
    require(executions[:80]==inherited80 and executions[80:]==EXTRA_SUITES,"Exact v7 order, exactly four explicit successors")
    require(len(executions)==len({row["suite"] for row in executions})==84,"Unique84 suite identities required")
    require(all(row["mode"]=="evidence_root" and row["fixed_files"]==[] for row in executions[80:]),"No new fixed report paths")
    extras=set()
    for entry in CLOSURES:extras.update(closed_sources(entry["ref"],entry["sha256"],entry["member"]))
    gate_path=base.resource(GATE_REF);require(digest(gate_path)==GATE_SHA,"Final normalWater incremental gate changed")
    gate=base.read_json(gate_path)
    require(gate.get("accepted") is True and gate.get("status")=="APPROVED_NORMAL_WATER32_INTEGRATION_AND_BOUNDED_OPTICS_REGRESSION84_PENDING" and gate.get("normal_Main_sha256")==MAIN_SHA,"NormalWater gate required before regression84")
    require(digest(base.resource("res://scripts/main.gd"))==MAIN_SHA,"Installed normalMain0355 required")
    extras.add(gate_path);extras.update(installed_family(SEED_POINTER,"seed",45));extras.update(installed_family(WATER_POINTER,"watering",93))
    for row in EXTRA_SUITES:require(digest(base.resource(row["source"]))==row["source_sha256"],"Appended source changed: "+row["suite"])
    return inventory_path,inventory,executions,all_fixed,extras

def snapshot(paths):
    # Catch additions/deletions of .gd too; all authors freeze during84.
    return v7.snapshot(paths|set(ROOT.rglob("*.gd")))

def validate_extra_report(suite,report_path):
    require(report_path.is_file(),"Evidence suite exited without native report")
    report=base.read_json(report_path)
    require(isinstance(report,dict) and report.get("failures")==[] and type(report.get("checks")) is int and report["checks"]>0,"Native report incomplete or failed")
    require(report.get("sources_before")==report.get("sources_after") and report.get("sources_before"),"Native source snapshot missing/changed")
    require(report["sources_before"].get("res://scripts/main.gd")==MAIN_SHA,"Native report did not protect current normalMain")
    if suite in ["test_body_action_publication_water01","test_watering_publication_normal01"]:
        water=suite=="test_watering_publication_normal01"
        require(report.get("samples" if water else "sample_count")== (3888 if water else 6768),"Loader finite bridge incomplete")
        require(report.get("strong_texture_count" if water else "strong_source_count")== (93 if water else 45) and report.get("resolver_unique_decodes" if water else "resolver_PNG_decodes")== (93 if water else 45),"Loader strong source/decode count incomplete")
        status=report.get("normal_selection_status",{})
        require(report.get("normal_publication") is True and status.get("selected") is True and status.get("success") is True and status.get("reason_code")=="","Actual public normal selection required")
        require(report.get("normal_pointer_before")==report.get("normal_pointer_after") and report.get("normal_pointer_modified") is False,"Normal pointer changed by private fixture")
        require(report.get("Main_executed") is False and report.get("PCK_executed") is False,"Loader scope must be honest")
        if water:
            c=report.get("configure",{})
            require(report.get("source_keys")==100 and report.get("equipment_keys")==64 and c.get("configure_count")==1 and c.get("sample_decodes")==100 and c.get("gear_decodes")==64 and c.get("texture_requests")==93 and report.get("normal_pointer_present") is True,"Whole100/64/93 Water normal loader required")
    elif suite in ["test_seed_family8_normal_water02","test_watering_family32_normal01"]:
        water=suite=="test_watering_family32_normal01"
        require(report.get("capture") is False and len(report.get("cases",[]))==(288 if water else 192) and len(report.get("guards",[]))==(99 if water else 73),"Full normal headless matrix incomplete")
        require(all(row.get("passed") is True for row in report["guards"]),"Normal lifecycle guard failed")
        if water:require(all(row.get("passed") is True for row in report["cases"]),"NormalWater case failed")
        else:
            combos={(row.get("direction"),row.get("seed"),row.get("rate"),row.get("condition")) for row in report["cases"]}
            require(len(combos)==192 and all(row.get("tokens")==1 and row.get("condition") in ["valid","empty","incompatible","no_seed"] and row.get("planted") is (row.get("condition")=="valid") and abs(float(row.get("energy",-1))-(97.0 if row.get("condition")=="valid" else 100.0))<0.000001 for row in report["cases"]),"NormalSeed summary schema/plant/cost/tokens incomplete")
        require(report.get("personal_save_accessed") is False and report.get("teardown",{}).get("released") is True and not report.get("teardown",{}).get("retained"),"Private progress/normal teardown failed")
        if water:
            require(report.get("normal_publication") is True and report.get("normal_Main_path")=="res://scripts/main.gd" and report.get("semantic_motion_preview") is False and report.get("script_injection") is False,"Actual normalMain without preview/injection required")
            status=report.get("normal_selection_status",{})
            require(status.get("selected") is True and status.get("success") is True and report.get("hashes_stable") is True and report.get("normal_source_changed") is False and report.get("capture_focus_lost") is False and report.get("dependent_guard_chain_blocked") is False,"NormalWater selection/stability/guard chain failed")
            c=report.get("cache",{});require(c.get("configure_count")==1 and c.get("sample_decodes")==100 and c.get("gear_decodes")==64 and c.get("strong_texture_count")==93 and c.get("texture_requests")==93,"NormalWater cache100/64/93 required")
            transitions=report.get("new_story_transitions",[])
            require(len(transitions)==7 and all(row.get("passed") is True and row.get("private_replacement_confirmation_activated") is True for row in transitions),"Seven actual private-save confirmations required")
        else:require(report.get("focus_lost") is False,"NormalSeed focus/lifecycle failed")
    else:raise RuntimeError("Unknown appended suite")
    return dict(path="res://"+report_path.relative_to(ROOT).as_posix(),sha256=digest(report_path),checks=report["checks"],passed=True)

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
        print(json.dumps(dict(preflight=True, suites=84, unchanged_v7_executions=80, appended_suites=[row["suite"] for row in EXTRA_SUITES], protected_fixed_union=len(all_fixed), normal_seed_PNGs=45, normal_water_PNGs=93, finite_dependency_paths=len(extras), engine_started=False)))
        return 0
    require(args.godot and Path(args.godot).is_file() and args.output, "Existing --godot executable and fresh --output required")
    output = base.fixed_target(args.output)
    require(not output.exists(), "Fresh bounded output directory required")
    paths = v7.protected_paths(inventory_path) | extras
    paths.update(base.resource(ref) for ref in [SELF_REF, WRAPPER_REF, V7_REF, "res://tools/run_seed8_release_regressions_v8.py", "res://tools/test-seed8-v8.ps1", "res://tools/test-runstop64-v7.ps1", v7.V6_REF, v6.HELPER_REF, v6.BASE_REF, inventory["historical_manifest"]["path"], "res://tools/test-save5-v6.ps1"])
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
                    record["native_report"] = validate_extra_report(suite, output / suite / execution["native_report"])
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
        passed = not failures and len(records) == 84
        write_json(output / "report01.json", dict(schema="water32_release84_regressions09", passed=passed,
            suites_expected=84, suites_executed=len(records), failures=failures, records=records,
            sources_before=before, sources_after=after, fixed_reports_before=fixed_before, fixed_reports_after=fixed_after,
            frozen_inventory=dict(path=v7.INVENTORY_REF, sha256=v7.INVENTORY_SHA), frozen_v7_worker=dict(path=V7_REF, sha256=V7_SHA),
            execution_plan=executions, inherited_execution_count=80, appended_suites=EXTRA_SUITES, fixed_union_count=len(all_fixed),
            active_closures=CLOSURES, normal_water_gate=dict(path=GATE_REF, sha256=GATE_SHA),
            transaction_helper=dict(path=v6.HELPER_REF, sha256=v6.HELPER_SHA),
            runner_requested_import_or_export=False, publication_mutations=0,
            scope="Frozen v7 exact80 order/definitions and27 fixed-report union unchanged; four evidence-root suites appended: Seed loader changes only FREEZE; Seed normal02 also updates one obsolete non-Seedwater plane assertion/message, plus two Water suites. Dynamic all-project .gd and installed Seed8/Water32 pointer/profile/45+93PNGs protected before/after. Strict original logs/timeouts/report transactions. No optical/device/E1 approval."))
    print(json.dumps(dict(suites=len(records), failures=failures, sources_stable=before == after, fixed_reports_restored=fixed_before == fixed_after)))
    return 0 if not failures and len(records) == 84 else 1


if __name__ == "__main__":
    sys.exit(main())
