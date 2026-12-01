"""Audit historical bytes and index this static package; never alter game rasters."""
from pathlib import Path
import hashlib
import json

HERE = Path(__file__).resolve().parent
PROJECTIONS = HERE.parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").is_file())

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

checks = []
for rel, key, expected_count in (
    ("layered_keyposes01/freeze_index.json", "sources", 185),
    ("main_holds01/handoff_freeze.json", "files", 161),
    ("canonical_entry_proposal01/index.json", "files", 6),
):
    index = PROJECTIONS / rel
    entries = json.loads(index.read_text(encoding="utf-8"))[key]
    mismatches = []
    for item in entries:
        source = index.parent / item["path"]
        if not source.is_file() or sha(source) != item["sha256"]:
            mismatches.append(item["path"])
    checks.append({"index": rel, "expected_count": expected_count,
                   "actual_count": len(entries), "mismatches": mismatches,
                   "pass": len(entries) == expected_count and not mismatches})

for rel, expected in (
    ("assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png", "2a50f9d80daa2f573dae891c0884040ef7b446e605ec4e3fc9e4f8bfd26381b4"),
    ("project.godot", "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06"),
):
    actual = sha(ROOT / rel)
    checks.append({"path": rel, "expected_sha256": expected, "actual_sha256": actual,
                   "pass": actual == expected})

audit = {"scope": "Historical local art/hold packets and proposal, not mutable current runtime",
         "checks": checks, "failed": [c for c in checks if not c["pass"]],
         "normal_runtime_compared_to_historical_snapshots": False,
         "game_rasters_mutated": False}
(HERE / "preservation_audit.json").write_text(json.dumps(audit, indent=2) + "\n", encoding="utf-8")
if audit["failed"]:
    raise SystemExit(json.dumps(audit["failed"], indent=2))

items = []
for path in sorted(HERE.rglob("*")):
    if not path.is_file() or path.name == "freeze_index.json" or path.suffix == ".import" or "__pycache__" in path.parts:
        continue
    items.append({"path": path.relative_to(HERE).as_posix(), "sha256": sha(path), "bytes": path.stat().st_size})
freeze = {"scope": "One static D canonical entry pose; pending independent and coordination review",
          "files": items, "file_count": len(items), "generation_jobs": 0, "included": 0, "usd": 0,
          "Main": False, "GPU": False, "transition_B_to_D_certified": False,
          "independent_review_outside_freeze": "../canonical_entry_independent_20261021/"}
(HERE / "freeze_index.json").write_text(json.dumps(freeze, indent=2) + "\n", encoding="utf-8")
print(json.dumps({"preservation_checks": len(checks), "failed": 0, "frozen_files": len(items),
                  "index_sha256": sha(HERE / "freeze_index.json")}, indent=2))
