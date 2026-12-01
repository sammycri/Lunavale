"""Run the historical suite against the normal mine's combat feedback revision."""

import json
import os
from pathlib import Path
import sys
from types import SimpleNamespace
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
HERE = Path(__file__).resolve().parent
WAYFINDING = ROOT / "docs/evidence/e1_discovery_next_gate"
RECEIPT = HERE / "combat_feedback_regressions01.json"
WRAPPER = HERE / "test-wayfinding-release84.ps1"
FOCUSED = ROOT / "tests/test_combat_feedback_normal01.gd"
# Audited runtime bindings for the E2 corrections. Historical receipts stay intact.
E2_PREVIEW_SOURCES = {
    "project.godot": "80d7e98f3b4cefe9256b69a1bfacd9ef974ce696f47b028de10deb87bb2a57ea",
    "scripts/npc_routine.gd": "4edc032e4ce66d0c2d15a8bb1282cdf3b683a64ce2b3e4c8809845192171bf25",
    "scripts/interface.gd": "d6ad297478d96b1e0b216003265a9ad5b21c2365916bf1f09fab8b404f13a981",
    "scripts/inventory_view.gd": "0bf41d77c924c5d102c0418cfed31f49dfaea6b3e8f3935b93e007bf2a676d86",
    "scripts/farm_visuals.gd": "b3308ef8691988ecf9afcc91d609cfdc50a5433c28b7e34d7b53b71ce36271a3",
    "scripts/main.gd": "e59752003d41845cf31ac29bf1cfa1d24d762b54e474aa9093f696b47b71c834",
    "scripts/player_preferences.gd": "139a9ab6dfdf1e009995b74ce3642e632d7e8d6e82ff7013ccc6588ff5206bde",
    "scripts/game_state.gd": "7f1c7aab0d8c344d127b7b65731660a1d1718ea482dfd30e8c5d2d36292a3ac8",
    "scripts/world.gd": "05a9b5ed0cd3bdf7d92baca8aab9848c61838318bf1f02b9b70dda4c29b2b3bb",
    "tests/real_input_driver.gd": "4ee1b0e55734eb5676034337b2d74a91758daa1d54c25fda57fccb5306b15475",
}
sys.dont_write_bytecode = True
sys.path.insert(0, str(WAYFINDING))
import run_wayfinding_canonical01 as previous

candidate = previous.candidate


def bind(raw, old, new):
    candidate.require(old in raw, f"Missing predecessor binding: {old.decode()}")
    return raw.replace(old, new)


def write_binding(path, raw):
    if not path.exists():
        try:
            with path.open("xb") as handle:
                handle.write(raw)
        except FileExistsError:
            pass
    candidate.verified(path, candidate.digest(raw))


def plan():
    receipt = json.loads(RECEIPT.read_bytes())
    candidate.require(receipt["schema"] == "lv_combat_feedback_regression_binding01", "Invalid combat receipt")
    pins = receipt["pins"]
    for relative, value in pins.items():
        candidate.verified(ROOT / relative, E2_PREVIEW_SOURCES.get(relative, value))
    released = json.loads((WAYFINDING / "local_wayfinding_release01.json").read_bytes())
    checked = released["expected"]
    candidate.require(released["passed"] and released["state"] == "activated", "Wayfinding must be released")
    candidate.require(checked["main"] == candidate.MAIN_SHA and checked["landmarks"] == candidate.LANDMARK_SHA,
                      "Unexpected wayfinding baseline")
    active = {
        candidate.MAIN_SOURCE: pins[candidate.MAIN_SOURCE],
        candidate.LANDMARK_SOURCE: checked["landmarks"],
        # The later mining witness adds optional cell clipping. Its exact bytes
        # are included in the current suite rather than restoring an old helper.
        "scripts/review/contact_fx_witness_depth01.gd": pins["scripts/review/contact_fx_witness_depth01.gd"],
    }
    candidate.verified(ROOT / candidate.LANDMARK_SOURCE, active[candidate.LANDMARK_SOURCE])
    mining_manifest = HERE / "mining_candidate_binding01.json"
    mining = json.loads(mining_manifest.read_bytes())
    active.update(mining["active"])
    active.update(E2_PREVIEW_SOURCES)
    for name, digest in active.items():
        candidate.verified(ROOT / name, digest)
    original_release = candidate.read_release

    def read_release():
        sword, touch, water, receipt, baseline, archive = original_release()
        receipt = receipt | {"expected": receipt["expected"] | {"forwarder": checked["forwarder"]}}
        return sword, touch, water, receipt, baseline, archive

    def runtime_patch(staged):
        candidate.require(not staged, "Combat feedback binds the released scene")
        return active, {
            candidate.WAYFINDING_PATCH, candidate.SWORD_MAIN_TEMPLATE,
            WAYFINDING / "local_wayfinding_release01.json",
            candidate.DISCOVERY / "mine_approach01.gd.txt",
            candidate.DISCOVERY / "main_stone_wayfinding01.gd.txt",
        }

    with patch.object(candidate, "read_release", read_release), patch.object(candidate, "runtime_patch", runtime_patch):
        sword, planned, _ = candidate.plan()
    touch, water, executions, fixed, protected, main_sha, freezes = planned
    water.snapshot = snapshot
    protected.update({RECEIPT, Path(__file__).resolve(), WRAPPER})
    protected.add(mining_manifest)
    protected.update(ROOT / name for name in active)
    protected.update(ROOT / relative for relative in pins)
    old_sha = candidate.MAIN_SHA.encode()
    current_sha = main_sha.encode()
    bindings = ROOT / "test-results/combat_feedback_bindings01" / main_sha[:16]
    bindings = bindings.with_name(bindings.name + "_" + candidate.digest(mining_manifest.read_bytes())[:12]
                                  + "_" + candidate.digest(Path(__file__).read_bytes())[:12])
    bindings.mkdir(parents=True, exist_ok=True)
    fixture_old = touch.local(candidate.NEW_FIXTURE)
    protected.add(fixture_old)
    fixture = bindings / fixture_old.name
    write_binding(fixture, bind(fixture_old.read_bytes(), old_sha, current_sha))
    protected.add(fixture)
    for position in sorted(candidate.SUCCESSORS):
        row = executions[position]
        source = touch.local(row["source"])
        migrated = bindings / (source.stem + "_combat01.gd" if position == 66 else source.name)
        raw = source.read_bytes()
        if position == 66:
            raw = bind(raw, old_sha, current_sha)
            raw = candidate.replace_once(raw,
                b'const PROJECT_SHA := "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06"',
                f'const PROJECT_SHA := "{active["project.godot"]}"'.encode())
            old_layout = "scripts/combat_feedback_layout.gd"
            new_layout = "scripts/mine_combat_feedback_layout.gd"
            raw = bind(raw, old_layout.encode(), new_layout.encode())
            raw = bind(raw, pins[old_layout].encode(), pins[new_layout].encode())
        if position in candidate.NET_SUITES:
            raw = bind(raw, candidate.NEW_FIXTURE.encode(), touch.res(fixture).encode())
        if row["source"].encode() in raw:
            raw = bind(raw, row["source"].encode(), touch.res(migrated).encode())
        if position in freezes:
            old_ref = freezes[position]["ref"]
            old = touch.local(old_ref)
            new = bindings / old.name
            binding = bind(old.read_bytes(), old_sha, current_sha)
            member = candidate.MATRICES[position]
            values = json.loads(binding)[member]
            for name, before in mining["before"].items():
                reference = "res://" + name
                if name == candidate.MAIN_SOURCE or reference not in values:
                    continue
                after = mining["active"][name]
                if values[reference] == after:
                    continue
                candidate.require(values[reference] == before, "Historical freeze drift at " + reference)
                predecessor = f'"{reference}": "{before}"'.encode()
                successor = f'"{reference}": "{after}"'.encode()
                binding = candidate.replace_once(binding, predecessor, successor)
            values = json.loads(binding)[member]
            for name, after in E2_PREVIEW_SOURCES.items():
                reference = "res://" + name
                before = values.get(reference)
                if before is not None and before != after:
                    binding = candidate.replace_once(binding, f'"{reference}": "{before}"'.encode(),
                                                     f'"{reference}": "{after}"'.encode())
            write_binding(new, binding)
            raw = bind(raw, old_ref.encode(), touch.res(new).encode())
            protected.add(new)
            freezes[position] = {"ref": touch.res(new), "sha256": candidate.digest(binding)}
        write_binding(migrated, raw)
        protected.add(migrated)
        executions[position] = row | {"source": touch.res(migrated), "source_sha256": candidate.digest(raw)}
    for change in mining["suite_successors"]:
        index = change["index"]
        row = executions[index]
        candidate.require(row["suite"] == change["suite"] and row["source"] == change["before_ref"]
                          and row["source_sha256"] == change["before_sha256"], "Historical suite drift")
        script = ROOT / change["after_ref"].removeprefix("res://")
        candidate.verified(script, change["after_sha256"])
        protected.add(script)
        executions[index] = row | {"source": change["after_ref"], "source_sha256": change["after_sha256"]}
    # BL-022.01 replaces the historical display policy while retaining its
    # camera, occlusion, collision and real-input coverage.
    index = next(index for index, row in enumerate(executions) if row["suite"] == "test_visual_space_flow")
    row = executions[index]
    source = touch.local(row["source"])
    raw = candidate.replace_once(source.read_bytes(),
        b'=="integer","Production prevents fractional window scaling")',
        b'=="fractional","Production fills the window with fractional scaling")\n'
        b'\t_check(str(ProjectSettings.get_setting("display/window/stretch/aspect"))=="expand",'
        b'"Production expands the viewport while preserving aspect ratio")')
    successor = bindings / "test_visual_space_responsive_e2.gd"
    write_binding(successor, raw)
    protected.add(successor)
    executions[index] = row | {"source": touch.res(successor), "source_sha256": candidate.digest(raw)}
    return sword, planned


def snapshot(paths):
    # Disc copies and caches under test-results are not part of the game.
    # The generated bindings and every predecessor input are pinned explicitly.
    sources = set(paths)
    for directory in ("assets", "docs", "scenes", "scripts", "tests", "tools"):
        for folder, children, files in os.walk(ROOT / directory, followlinks=False):
            base = Path(folder)
            children[:] = [name for name in children if not (base / name).is_symlink() and not
                           getattr(base / name, "is_junction", lambda: False)()]
            sources.update(base / name for name in files if name.endswith(".gd"))
    sources.update(ROOT.glob("*.gd"))
    return {path.relative_to(ROOT).as_posix(): candidate.digest(path.read_bytes()) if path.is_file() else None
            for path in sorted(sources)}


def main():
    candidate.verified(previous.OLD_CANONICAL, previous.OLD_CANONICAL_SHA)
    sys.path.insert(0, str(candidate.SWORD))
    try:
        import run_sword_canonical01 as canonical
    finally:
        sys.path.pop(0)
    sword = None

    def prepare(released):
        nonlocal sword
        candidate.require(released, "Use the installed combat feedback scene")
        sword, planned = plan()
        return planned

    def run(args, planned):
        status = 1
        with patch.object(candidate, "MAIN_SHA", planned[5]):
            status = candidate.run(args, sword, planned)
        if status:
            return status
        _, water, _, _, _, _, _ = planned
        output = water.base.fixed_target(args.output.rstrip("/") + "/combat_feedback_normal01_record.json").parent
        command = [str(args.godot.resolve()), "--headless", "--path", str(ROOT), "--script", str(FOCUSED)]
        result = water.run_one("combat_feedback_normal01", FOCUSED, command, output, [], args.timeout)
        water.write_json(output / "combat_feedback_normal01_record.json", result)
        print("Combat feedback:", "PASS" if result["passed"] else "FAIL", flush=True)
        return 0 if result["passed"] else 1

    worker = SimpleNamespace(plan=prepare, require=candidate.require, run=run, read=lambda path: json.loads(path.read_bytes()))
    with patch.object(canonical, "worker", worker), patch.object(canonical, "WRAPPER", WRAPPER):
        return canonical.main()


if __name__ == "__main__":
    sys.exit(main())
