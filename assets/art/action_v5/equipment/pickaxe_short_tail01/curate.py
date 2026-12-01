"""Copy approved Workbench originals exactly into an importable candidate folder."""
from pathlib import Path
import hashlib
import json
import shutil

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").is_file())
SOURCE = ROOT / "assets/art/action_v5/pickaxe_tail_revision01"
PLAN = ROOT / "assets/art/action_v5/pickaxe_tail_plan01"
REVIEW = ROOT / "assets/art/action_v5/pickaxe_tail_independent01/readback.json"
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(SOURCE / "index.json") == "b6c6731f6b775b6d473077d5ab440e4def71b7933e6528786e754d55a63bcfca"
assert sha(PLAN / "index.json") == "811e032f951eaf03047b78b1b7484b82d54fe76070b81cd7cfdb7d537e23eb05"
assert json.loads(REVIEW.read_text(encoding="utf-8"))["mechanical_contracts_passed"] is True
for row in json.loads((SOURCE / "index.json").read_text(encoding="utf-8"))["files"]:
    assert sha(SOURCE / row["path"]) == row["sha256"]
expected = {
    "east": "744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215",
    "north_long": "e3a134d09def913609a4e5ac0402f26a9a9ba3c075a18fd2a39dd82dbcc6fd44",
    "north_middle": "98fefe2a7e97d070f173036a01a1523ea4f0374dabaebb742abdd46819f6dd02",
    "north_short": "f82e8976909b18ef7ed64a235b2f18b78e8867d799d81229ee38578d85e29ead",
}
project = sha(ROOT / "project.godot")
manifest = ROOT / "assets/art/action_v5/manifest.json"
manifest_digest = sha(manifest)
plan = json.loads((PLAN / "summary.json").read_text(encoding="utf-8"))
records = []
assert not (HERE / "provenance.json").exists()
for view, digest in expected.items():
    source = SOURCE / view / "revision_original.png"
    target = HERE / (view + ".png")
    assert not target.exists() and sha(source) == digest
    shutil.copyfile(source, target)
    assert source.read_bytes() == target.read_bytes() and sha(target) == digest
    geometry = next(x for x in plan["views"] if x["id"] == view)
    records.append({"view": view, "path": "res://" + target.relative_to(ROOT).as_posix(),
                    "original": source.relative_to(ROOT).as_posix(), "sha256": digest,
                    "canvas": geometry["canvas"], "grip_primary": geometry["P"],
                    "grip_secondary": geometry["S"], "working_edge": geometry["edge"],
                    "scale_height": 56, "original_bytes_identical": True})
assert sha(ROOT / "project.godot") == project and sha(manifest) == manifest_digest
result = {"scope": "Importable copies of four statically reviewed short-tail PNGs only. No production registration, body/cycle/physics or native import approval.",
          "source_index": {"path": (SOURCE / "index.json").relative_to(ROOT).as_posix(), "sha256": sha(SOURCE / "index.json")},
          "independent_readback": {"path": REVIEW.relative_to(ROOT).as_posix(), "sha256": sha(REVIEW)},
          "views": records, "production_manifest_unchanged": manifest_digest, "user_project_unchanged": project,
          "pixel_edits": 0, "Godot_import_GPU": False}
(HERE / "provenance.json").write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(json.dumps({"copied_sources": len(records), "literal_bytes": True, "normal_manifest_unchanged": True}))
