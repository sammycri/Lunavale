"""Run import and the signed sword regressions through the normal test command."""
import argparse
from datetime import datetime
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import subprocess
import sys

import run_sword84_candidate01 as worker

ROOT = worker.ROOT
WRAPPER = ROOT / "tools/test-sword-release84.ps1"
RECEIPT = "wrapper_report.json"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preflight-only", action="store_true")
    parser.add_argument("--output")
    parser.add_argument("--godot", type=Path)
    args = parser.parse_args()
    worker.require(args.preflight_only or args.godot and args.godot.is_file(), "Existing Godot executable required")
    plan = worker.plan(released=True)
    _, water, executions, fixed, protected, active, _ = plan
    reference = args.output or f"res://test-results/sword_release84_{datetime.now():%Y%m%d_%H%M%S_%f}_{os.getpid()}"
    output = water.base.fixed_target(reference)
    worker.require(not output.exists() and output != ROOT / "test-results", "Use a fresh test-results child directory")
    output.mkdir(parents=True)
    (ROOT / "test-results/.gdignore").touch(exist_ok=True)
    paths = protected | {WRAPPER, Path(__file__).resolve()}
    before = water.snapshot(paths)
    receipt = {"schema":"lv_sword_default84_v1", "preflight_only":args.preflight_only, "GodotStarted":False,
               "Main_sha256":active,"suites":len(executions),"fixed_reports":len(fixed),"passed":False,"build_exported":False}
    try:
        if args.preflight_only:
            receipt["passed"] = True
        else:
            receipt["GodotStarted"] = True
            argv = [str(args.godot.resolve()), "--headless", "--path", str(ROOT), "--editor", "--import"]
            result = subprocess.run(argv, cwd=ROOT, timeout=600, capture_output=True)
            logs = result.stdout + b"\n" + result.stderr
            (output / "import.stdout.log").write_bytes(result.stdout)
            (output / "import.stderr.log").write_bytes(result.stderr)
            worker.require(result.returncode == 0 and not re.search(rb"(?m)^\s*(?:SCRIPT ERROR|ERROR|WARNING):",logs),
                           "Godot import did not pass. See the import logs.")
            worker.require(water.snapshot(paths) == before, "Import changed protected source bytes")
            args.output = reference.rstrip("/") + "/suites"
            args.timeout = 720.0
            status = worker.run(args, plan)
            native = output / "suites/report01.json"
            report = worker.read(native)
            worker.require(status == 0 and report["passed"] and report["suites_executed"] == 84,
                           "The sword regression suite did not pass")
            receipt["worker_report_sha256"] = sha256(native.read_bytes()).hexdigest()
            receipt["passed"] = True
    except Exception as error:
        receipt["error"] = str(error)
    finally:
        receipt["sources_stable"] = before == water.snapshot(paths)
        receipt["passed"] = receipt["passed"] and receipt["sources_stable"]
        water.write_json(output / RECEIPT, receipt)
    print(json.dumps(receipt | {"evidence":reference}, ensure_ascii=False))
    return 0 if receipt["passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
