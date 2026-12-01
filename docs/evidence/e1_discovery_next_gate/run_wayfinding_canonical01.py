"""Derive the default wayfinding route without editing the signed sword runner."""
import argparse
import json
from pathlib import Path
import sys
from types import SimpleNamespace
from unittest.mock import patch

import run_wayfinding84_candidate01 as candidate

ROOT = candidate.ROOT
HERE = candidate.HERE
OLD_WRAPPER = candidate.SWORD / "test-sword-release84.ps1.txt"
OLD_FORWARDER = candidate.SWORD / "test_forwarder_sword01.ps1.txt"
OLD_CANONICAL = candidate.SWORD / "run_sword_canonical01.py"
OLD_CANONICAL_SHA = "fb5aebd723f47b11ac1f0746b69dad2b1e12a83659ad392f1133be857c166375"
WRAPPER = ROOT / "tools/test-wayfinding-release84.ps1"
FORWARDER = ROOT / "tools/test.ps1"


def default_files(receipt):
    pins = receipt["expected"]
    wrapper = candidate.verified(OLD_WRAPPER, pins["wrapper"])
    forwarder = candidate.verified(OLD_FORWARDER, pins["forwarder"])
    wrapper = candidate.replace_once(wrapper, b"docs/evidence/e1_sword_full_gate/run_sword_canonical01.py",
                                     b"docs/evidence/e1_discovery_next_gate/run_wayfinding_canonical01.py")
    forwarder = candidate.replace_once(forwarder, b"test-sword-release84.ps1", WRAPPER.name.encode())
    return {WRAPPER: wrapper, FORWARDER: forwarder}


def stage_defaults(receipt, water, output):
    files = default_files(receipt)
    pins = {path.relative_to(ROOT).as_posix(): candidate.digest(raw) for path, raw in files.items()}
    if output:
        directory = water.base.fixed_target(output)
        candidate.require(not directory.exists(), "Use a fresh evidence directory")
        directory.mkdir(parents=True)
        for path, raw in files.items():
            (directory / (path.name + ".txt")).write_bytes(raw)
    print(json.dumps(pins, indent=2))


def release_plan(released):
    candidate.require(released, "Canonical wayfinding requires the released default route")
    original = candidate.read_release

    def read_release():
        sword, touch, water, receipt, previous, archive = original()
        files = default_files(receipt)
        for path, raw in files.items():
            candidate.verified(path, candidate.digest(raw))
        # The historical receipt remains untouched. Bind only the installed forwarder in this run.
        receipt = receipt | {"expected": receipt["expected"] | {"forwarder": candidate.digest(files[FORWARDER])}}
        return sword, touch, water, receipt, previous, archive

    with patch.object(candidate, "read_release", read_release):
        sword, planned, _ = candidate.plan()
    planned[4].update({Path(__file__).resolve(), OLD_CANONICAL, OLD_WRAPPER, OLD_FORWARDER, WRAPPER})
    return planned, sword


def run_canonical():
    candidate.verified(OLD_CANONICAL, OLD_CANONICAL_SHA)
    sys.path.insert(0, str(candidate.SWORD))
    try:
        import run_sword_canonical01 as canonical
    finally:
        sys.path.pop(0)
    selected = None

    def plan(released):
        nonlocal selected
        planned, selected = release_plan(released)
        return planned

    def run(args, planned):
        return candidate.run(args, selected, planned)

    worker = SimpleNamespace(plan=plan, require=candidate.require, run=run,
                             read=lambda path: json.loads(path.read_bytes()))
    with patch.object(canonical, "worker", worker), patch.object(canonical, "WRAPPER", WRAPPER):
        return canonical.main()


def main():
    if "--stage-default" in sys.argv[1:]:
        parser = argparse.ArgumentParser(description=__doc__)
        parser.add_argument("--stage-default", action="store_true")
        parser.add_argument("--output")
        args = parser.parse_args()
        _, _, water, receipt, _, _ = candidate.read_release()
        stage_defaults(receipt, water, args.output)
        return 0
    return run_canonical()


if __name__ == "__main__":
    sys.exit(main())
