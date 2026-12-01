"""Mechanical import only: extracts approved neutral sprites, no repainting.

Both input identities retain their original RGBA pixels, nearest sampling.
Output matches the specialized animation service's 64px input canvas.
"""
from pathlib import Path
import json
from PIL import Image

ROOT = Path(__file__).resolve().parent
sources = {
    "hero": Image.open(ROOT.parent / "npcs/hero_directions_v2.png").crop((0, 0, 256, 256)),
    "rony": Image.open(ROOT / "rony_neutral_source.png"),
}
clovis_source = ROOT.parent / "npcs/clovis_neutral_reference_v3.png"
if clovis_source.exists(): sources["clovis"] = Image.open(clovis_source)
report = {}
for name, source in sources.items():
    rect = source.getchannel("A").point(lambda a: 255 if a > 100 else 0).getbbox()
    cropped = source.crop(rect)
    height = 56
    width = round(cropped.width * height / cropped.height)
    canvas = Image.new("RGBA", (64, 64))
    canvas.alpha_composite(cropped.resize((width, height), Image.Resampling.NEAREST), ((64 - width) // 2, 60 - height))
    canvas.save(ROOT / f"{name}_reference64.png")
    report[name] = {"source_rect": rect, "canvas": [64, 64], "height": height, "pivot": [32, 60]}
(ROOT / "reference_import.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
