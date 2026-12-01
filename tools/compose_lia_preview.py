"""Register Lia's directional poses and the field desk animation."""

import json
from pathlib import Path
from statistics import median

from PIL import Image

from compose_bento_preview import digest, feet_center, normalize_alpha, read_panels, register
from compose_bento_walk import VECTORS
from compose_celia_turn_layers import LayerAtlas
from compose_e3_stride_repairs import Leg, View, write_resident_stride


ART = Path("assets/art/e3_lia")
CATALOG = Path("assets/art/npcs")
CARDINALS = CATALOG / "lia_directions_v2.png"
DIAGONALS = ART / "diagonals_source.png"
NOTEBOOK = ART / "notebook_source.png"
DIAGONAL_HEADINGS = ("down_right", "down_left", "up_right", "up_left")
NOTEBOOK_SECONDS = (0.34, 0.26, 0.26, 0.42)

VIEWS = {
    "down": View(VECTORS["down"], 46, (
        Leg((29, 45), (29, 59), (24, 45, 32, 54), (25, 52, 32, 60), 29),
        Leg((35, 45), (35, 59), (32, 45, 40, 54), (32, 52, 39, 60), 35),
    ), 3, ((19, 41), (44, 41))),
    "down_right": View(VECTORS["down_right"], 46, (
        Leg((29, 45), (29, 59), (24, 45, 32, 54), (24, 52, 34, 60), 29),
        Leg((34, 45), (36, 56), (32, 45, 39, 53), (32, 51, 41, 57), 35, 0.87),
    ), 3, ((21, 40), (43, 39))),
    "right": View(VECTORS["right"], 47, (
        Leg((31, 46), (30, 59), (25, 46, 34, 54), (24, 52, 34, 60), 30),
        Leg((34, 46), (34, 56), (25, 46, 34, 54), (24, 52, 34, 60), 30, 0.83),
    ), 3, ((34, 43),)),
    "up_right": View(VECTORS["up_right"], 46, (
        Leg((35, 45), (34, 59), (31, 45, 40, 54), (31, 52, 42, 60), 34),
        Leg((28, 45), (25, 57), (24, 45, 31, 53), (23, 52, 31, 58), 27, 0.88),
    ), 3, ((21, 40), (43, 40))),
    "up": View(VECTORS["up"], 46, (
        Leg((35, 45), (35, 59), (32, 45, 39, 54), (32, 52, 39, 60), 35),
        Leg((28, 45), (28, 59), (24, 45, 32, 54), (24, 52, 32, 60), 28),
    ), 3, ((43, 41), (20, 41))),
    "up_left": View(VECTORS["up_left"], 46, (
        Leg((29, 45), (29, 59), (24, 45, 33, 54), (23, 52, 34, 60), 29),
        Leg((35, 45), (38, 57), (33, 45, 40, 54), (33, 52, 41, 58), 36, 0.87),
    ), 3, ((43, 40), (20, 40)), 1),
    "left": View(VECTORS["left"], 47, (
        Leg((35, 46), (35, 59), (31, 46, 40, 54), (29, 52, 41, 60), 36),
        Leg((31, 46), (29, 56), (31, 46, 40, 54), (29, 52, 41, 60), 36, 0.83),
    ), 3, ((40, 43),), 1),
    "down_left": View(VECTORS["down_left"], 46, (
        Leg((35, 45), (35, 59), (32, 45, 40, 54), (30, 52, 41, 60), 35),
        Leg((28, 45), (25, 56), (25, 45, 32, 54), (23, 52, 31, 58), 27, 0.88),
    ), 3, ((42, 40), (21, 39)), 1),
}


def source_poses():
    layout = json.loads((CATALOG / "frame_rects.json").read_text(encoding="utf-8"))["lia"]
    source = Image.open(CARDINALS).convert("RGBA")
    poses = {}
    for heading, sequence in layout["direction_frames"].items():
        index = layout.get("idle_frames", {}).get(heading, sequence[-1])
        x, y, width, height = layout["frames"][index]
        panel, bounds = normalize_alpha(source.crop((x, y, x + width, y + height)))
        poses[heading] = register(panel, bounds, feet_center(panel, bounds), 55 / (bounds[3] - bounds[1]))
    for heading, (panel, bounds) in zip(DIAGONAL_HEADINGS, read_panels(DIAGONALS), strict=True):
        poses[heading] = register(panel, bounds, feet_center(panel, bounds), 55 / (bounds[3] - bounds[1]))
    return poses


def build_work():
    atlas = LayerAtlas(224)
    panels = list(read_panels(NOTEBOOK))
    scale = 55 / median(bounds[3] - bounds[1] for _, bounds in panels)
    frames = []
    for (panel, bounds), seconds in zip(panels, NOTEBOOK_SECONDS, strict=True):
        pose = register(panel, bounds, feet_center(panel, bounds), scale)
        frames.append(dict(atlas.add(pose), seconds=seconds))
    sheet = ART / "notebook.png"
    atlas.save(sheet)
    manifest = {"native_height": 56, "clips": {"lia": {"frames": frames, "duration": sum(NOTEBOOK_SECONDS)}},
                "source_sha256": digest(NOTEBOOK), "atlas_sha256": digest(sheet)}
    (ART / "notebook.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    write_resident_stride(ART, "lia", VIEWS, source_poses(), (CARDINALS, DIAGONALS), width=1280)
    build_work()
