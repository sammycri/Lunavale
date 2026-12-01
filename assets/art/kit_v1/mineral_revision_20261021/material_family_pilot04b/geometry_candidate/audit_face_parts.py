"""Read-only source-part audit; writes only evidence/part_mask_audit.json."""
from pathlib import Path
from hashlib import sha256
import importlib.util
import json
import numpy as np

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("fixed_ray_math", HERE / "analysis/approach_ranges.py")
geometry = importlib.util.module_from_spec(spec)
spec.loader.exec_module(geometry)
raw_bytes = (HERE / "candidate_geometry.json").read_bytes()
raw = json.loads(raw_bytes)
source = HERE.parent / "crystal/source_original.png"
archive = HERE.parent / "crystal/layers_original.npz"
assert sha256(source.read_bytes()).hexdigest() == raw["source_sha256"]
poly = [(p[0] + 20, p[1] + 33) for p in raw["face_polygon_native"]]
layers = np.load(archive, allow_pickle=False)
counts = {"face_quarter_native_samples": 0, "opaque_foreground_prism_samples": 0,
          "opaque_foreground_facet_samples": 0}
for y in range(160):
    for x in range(160):
        p = (x / 4, y / 4)
        if not geometry.inside(p, poly):
            continue
        counts["face_quarter_native_samples"] += 1
        counts["opaque_foreground_prism_samples"] += int(layers["prisms"][0, int(p[1]), int(p[0]), 3] > 0)
        counts["opaque_foreground_facet_samples"] += int(layers["facets"][0, int(p[1]), int(p[0]), 3] > 0)
assert counts["opaque_foreground_prism_samples"] == 0
assert counts["opaque_foreground_facet_samples"] == 0
report = {"scope": "Read-only Workbench part-alpha check for the manual central host face; occupancy, not height proof.",
          **counts, "layer_archive_sha256": sha256(archive.read_bytes()).hexdigest(),
          "metadata_sha256": sha256(raw_bytes).hexdigest(), "source_sha256": raw["source_sha256"],
          "audit_script_sha256": sha256(Path(__file__).read_bytes()).hexdigest(),
          "no_prism_tip_or_outline_used": True}
(HERE / "evidence/part_mask_audit.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
print(json.dumps(report, indent=2))

