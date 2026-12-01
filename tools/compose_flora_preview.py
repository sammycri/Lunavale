"""Register Flora's gait and potting animation at a consistent scale."""

import json
from pathlib import Path
from statistics import median

from PIL import Image

from compose_bento_preview import digest, feet_center, normalize_alpha, read_panels, register
from compose_bento_walk import VECTORS
from compose_celia_turn_layers import LayerAtlas
from compose_e3_stride_repairs import Leg, View, write_resident_stride


ART = Path("assets/art/e3_flora")
CATALOG = Path("assets/art/npcs")
CARDINALS = CATALOG / "flora_directions_v2.png"
ANGLES = ART / "directions_source.png"
REAR = ART / "rear_source.png"
POTTING = ART / "potting_source.png"
NEW_HEADINGS = ("down_right", "down_left", "right", "up_right", "up_left", "up")
POTTING_STAGES = (("hold", 0.30), ("reach", 0.29), ("press", 0.28), ("lower", 0.47))

VIEWS = {
    "down": View(VECTORS["down"], 48, (
        Leg((28, 47), (28, 59), (25, 47, 32, 54), (25, 53, 32, 60), 28),
        Leg((35, 47), (35, 59), (32, 47, 39, 54), (32, 53, 39, 60), 35),
    ), 3, ((23, 43),), edges=((37, 44, 42, 49),)),
    "down_right": View(VECTORS["down_right"], 46, (
        Leg((28, 45), (28, 59), (24, 45, 32, 54), (24, 53, 33, 60), 28),
        Leg((34, 45), (36, 57), (31, 45, 38, 53), (31, 52, 41, 58), 36, 0.88),
    ), 3, ((23, 40),)),
    "right": View(VECTORS["right"], 47, (
        Leg((30, 46), (31, 59), (26, 46, 35, 54), (26, 53, 38, 60), 32),
        Leg((32, 46), (32, 56), (26, 46, 35, 54), (26, 53, 38, 60), 32, 0.81),
    ), 3, ((28, 39),)),
    "up_right": View(VECTORS["up_right"], 47, (
        Leg((34, 46), (34, 59), (32, 46, 38, 55), (32, 54, 39, 60), 34),
        Leg((28, 45), (26, 57), (26, 45, 32, 54), (26, 53, 32, 60), 29, 0.86),
    ), 3, ((40, 40),), edges=((20, 44, 25, 49),)),
    "up": View(VECTORS["up"], 48, (
        Leg((35, 47), (35, 59), (32, 47, 39, 54), (32, 53, 40, 60), 35),
        Leg((28, 47), (28, 59), (24, 47, 32, 54), (24, 53, 32, 60), 28),
    ), 3, ((40, 40),), edges=((21, 43, 27, 51),)),
    "up_left": View(VECTORS["up_left"], 47, (
        Leg((29, 46), (29, 59), (25, 46, 32, 54), (24, 53, 32, 60), 29),
        Leg((35, 45), (38, 57), (31, 45, 38, 54), (32, 53, 37, 60), 34, 0.86),
    ), 3, ((40, 40),), 1, ((21, 44, 27, 49),)),
    "left": View(VECTORS["left"], 48, (
        Leg((33, 47), (32, 59), (26, 47, 38, 54), (24, 53, 39, 60), 31),
        Leg((30, 47), (29, 56), (26, 47, 38, 54), (24, 53, 39, 60), 31, 0.81),
    ), 3, (), 1),
    "down_left": View(VECTORS["down_left"], 47, (
        Leg((36, 46), (35, 59), (32, 46, 40, 54), (32, 53, 40, 60), 35),
        Leg((30, 46), (27, 57), (25, 46, 33, 54), (23, 53, 33, 58), 28, 0.88),
    ), 3, ((23, 36),), 1),
}


def source_poses():
    layout = json.loads((CATALOG / "frame_rects.json").read_text(encoding="utf-8"))["flora"]
    source = Image.open(CARDINALS).convert("RGBA")
    poses = {}
    for heading in ("down", "left"):
        index = layout.get("idle_frames", {}).get(heading, layout["direction_frames"][heading][-1])
        x, y, width, height = layout["frames"][index]
        panel, bounds = normalize_alpha(source.crop((x, y, x + width, y + height)))
        poses[heading] = register(panel, bounds, feet_center(panel, bounds), 55 / (bounds[3] - bounds[1]))
    for heading, (panel, bounds) in zip(NEW_HEADINGS, read_panels(ANGLES, columns=3), strict=True):
        if heading not in ("up_right", "up_left"):
            poses[heading] = register(panel, bounds, feet_center(panel, bounds), 55 / (bounds[3] - bounds[1]))
    for heading, (panel, bounds) in zip(("up_right", "up_left"), read_panels(REAR, rows=1), strict=True):
        poses[heading] = register(panel, bounds, feet_center(panel, bounds), 55 / (bounds[3] - bounds[1]))
    return poses


def build_work():
    atlas = LayerAtlas(224)
    panels = list(read_panels(POTTING))
    scale = 55 / median(bounds[3] - bounds[1] for _, bounds in panels)
    frames = []
    for (panel, bounds), (stage, seconds) in zip(panels, POTTING_STAGES, strict=True):
        sprite = register(panel, bounds, feet_center(panel, bounds), scale)
        frames.append(dict(atlas.add(sprite), stage=stage, seconds=seconds))
    sheet = ART / "potting.png"
    atlas.save(sheet)
    manifest = {"native_height": 56, "clips": {"flora": {"frames": frames,
                "duration": sum(frame["seconds"] for frame in frames)}},
                "source_sha256": digest(POTTING), "atlas_sha256": digest(sheet)}
    (ART / "potting.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    write_resident_stride(ART, "flora", VIEWS, source_poses(), (CARDINALS, ANGLES, REAR))
    build_work()
