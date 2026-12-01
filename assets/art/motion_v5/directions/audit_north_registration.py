"""Compare actual rendered native pixels at idle/source00 boundaries; no edits."""
import hashlib
import json
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
BASE = HERE.parent / "evidence/directions/north"
CROP = (400, 245, 480, 335)  # Fixed actual1x candidate origin, excludes changing labels.


def compare(folder, first, second):
    paths = [folder / f"{index:05}.png" for index in (first, second)]
    pixels = [Image.open(path).convert("RGBA").crop(CROP).tobytes() for path in paths]
    changed = sum(pixels[0][i:i+4] != pixels[1][i:i+4] for i in range(0, len(pixels[0]), 4))
    return {"frames": [first, second], "changed_native_pixels": changed,
            "frame_sha256": [hashlib.sha256(path.read_bytes()).hexdigest() for path in paths]}


report = {"scope": "Native actual Main bench pixels at a single fixed crop, no source edits or re-registration; source00 exact neutral at entry and closure. This tests a stationary rendering boundary, not controller movement.",
          "fixed_crop_ltrb": CROP, "before_constant_offset": [0, 0], "after_inherited_constant_offset": [0, 2],
          "old": {"entry": compare(BASE / "attempt01_missing_idle_registration/frames", 10, 11),
                  "exit": compare(BASE / "attempt01_missing_idle_registration/frames", 19, 20)},
          "new": {"entry": compare(BASE / "frames", 10, 11), "exit": compare(BASE / "frames", 19, 20)}}
assert report["new"]["entry"]["changed_native_pixels"] == 0
assert report["new"]["exit"]["changed_native_pixels"] == 0
assert report["old"]["entry"]["changed_native_pixels"] > 0
assert report["old"]["exit"]["changed_native_pixels"] > 0
(BASE / "registration_retake_audit.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
print(json.dumps(report, indent=2))
