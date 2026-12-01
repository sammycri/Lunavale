"""Read-only verification of isolated source and receipts; no rendering/contact test."""
from pathlib import Path
import hashlib
import json
import math
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
checks = []
def check(name, value):
    checks.append({"name": name, "pass": bool(value)})
def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()
def load(path):
    return json.loads(path.read_text(encoding="utf-8"))

contract = load(HERE / "tool_contract.json")
source = HERE / "pickaxe_starter_north.png"
image = Image.open(source).convert("RGBA")
pixels = list(image.get_flattened_data())
check("source_sha256", sha(source) == contract["source_sha256"])
check("canvas_40", list(image.size) == [40, 40])
check("transparent_binary_alpha", {p[3] for p in pixels} == {0, 255})
check("occupied_bbox", list(image.getchannel("A").getbbox()) == [5, 5, 37, 34])
palette = {p[:3] for p in pixels if p[3]}
east = ROOT / "assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png"
east_image = Image.open(east).convert("RGBA")
east_palette = {p[:3] for p in east_image.get_flattened_data() if p[3]}
check("east_original_sha256", sha(east) == contract["east_source_sha256"])
check("palette_exactly_east_seven", palette == east_palette and len(palette) == 7)
check("steel_working_edge", image.getpixel(tuple(contract["working_edge"])) == (185, 200, 189, 255))
check("wood_primary", image.getpixel(tuple(contract["grip_primary"])) == (189, 138, 78, 255))
check("wood_secondary", image.getpixel(tuple(contract["grip_secondary"])) == (189, 138, 78, 255))
p = contract["grip_primary"]
s = contract["grip_secondary"]
check("native_grip_separation_5", math.dist(p, s) == 5)
samples = [(13 + i / 40, 11 + j / 40) for i in range(31) for j in range(31) if i + j <= 30]
check("working_triangle_496_opaque_samples", len(samples) == 496 and all(image.getpixel((int(x), int(y)))[3] == 255 for x, y in samples))
exports = load(HERE / "exports_manifest.json")["original_exports"]
check("five_original_exports_match_hashes_and_sizes", len(exports) == 5 and all(sha(HERE / e["path"]) == e["sha256"] and (HERE / e["path"]).stat().st_size == e["bytes"] for e in exports))
check("native_evidence_byte_identical", source.read_bytes() == (HERE / "evidence/isolated_north_1x.png").read_bytes())
receipt = (HERE / "tool_receipt.json").read_text(encoding="utf-8")
check("original_receipt_has_drawing_id", "da086e95-0306-4ef0-a857-91229e3ac421" in receipt)
ledger = load(HERE.parent / "ledger.json")
check("zero_included_and_usd_no_correction", ledger["included_charged"] == 0 and ledger["included_reserved"] == 0 and ledger["usd_spent"] == 0 and ledger["free_corrections_used"] == 0)
for mode in ("before", "after"):
    balance = (HERE / ("balance_" + mode + ".json")).read_text(encoding="utf-8")
    check("balance_" + mode + "_848_usd0", "generations_remaining: 848" in balance and "credits: $0.00" in balance)
check("user_project_preserved", sha(ROOT / "project.godot") == "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06")
report = {"scope": "Isolated static source/provenance only; no body, rendering, trajectory, solver or World/input certification.", "checks": checks, "passed": sum(c["pass"] for c in checks), "failed": sum(not c["pass"] for c in checks)}
(HERE / "verification.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
print(json.dumps({"passed": report["passed"], "failed": report["failed"]}))
raise SystemExit(1 if report["failed"] else 0)
