"""Register the seed merchant's poses around the same ground contact."""

import json
from pathlib import Path

from PIL import Image

from compose_bento_preview import digest, feet_center, normalize_alpha, read_panels, register
from compose_bento_walk import VECTORS
from compose_celia_turn_layers import LayerAtlas
from compose_e3_stride_repairs import Leg, View, write_resident_stride


ART = Path("assets/art/e3_nilo")
CATALOG = Path("assets/art/npcs")
CARDINAL = CATALOG / "nilo_directions_v2.png"
ANGLES = ART / "diagonals_source.png"
PROFILE = ART / "north_east_source.png"
SEEDS = ART / "seeds_source.png"
DIAGONALS = ("down_right", "down_left", "up_right", "up_left")
SEED_SECONDS = (0.36, 0.34, 0.27, 0.45)
NATIVE_HEIGHT = 56

# Bounds isolate each limb below its hip and preserve the whole boot silhouette.
VIEWS = {
    "down": View(VECTORS["down"], 46, (
        Leg((28, 45), (27, 59), (25, 45, 32, 54), (24, 53, 32, 60), 27),
        Leg((36, 45), (36, 59), (32, 45, 39, 54), (32, 53, 40, 60), 36),
    ), 3, ((21, 37), (43, 37)), edges=((39, 40, 44, 46),)),
    "down_right": View(VECTORS["down_right"], 45, (
        Leg((27, 44), (27, 59), (23, 44, 30, 54), (22, 53, 31, 60), 27),
        Leg((34, 44), (35, 55), (31, 44, 38, 51), (31, 50, 41, 56), 35, 0.86),
    ), 3, ((20, 37), (41, 37))),
    "right": View(VECTORS["right"], 48, (
        Leg((31, 47), (31, 59), (27, 47, 35, 54), (26, 53, 39, 60), 31),
        Leg((33, 47), (33, 56), (27, 47, 35, 54), (26, 53, 39, 60), 31, 0.80),
    ), 3, ((27, 37),), edges=((26, 45, 31, 49),)),
    "up_right": View(VECTORS["up_right"], 45, (
        Leg((34, 44), (33, 59), (31, 44, 38, 54), (31, 53, 42, 60), 34),
        Leg((27, 44), (23, 57), (23, 44, 31, 53), (23, 52, 30, 58), 26, 0.86),
    ), 3, ((22, 38), (41, 38))),
    "up": View(VECTORS["up"], 46, (
        Leg((36, 45), (36, 59), (32, 45, 39, 54), (32, 53, 42, 60), 36),
        Leg((27, 45), (27, 59), (24, 45, 32, 54), (22, 53, 33, 60), 27),
    ), 3, ((42, 40), (21, 40)), edges=((21, 44, 26, 49), (38, 44, 44, 49))),
    "up_left": View(VECTORS["up_left"], 46, (
        Leg((29, 45), (29, 59), (25, 45, 33, 54), (22, 53, 33, 60), 29),
        Leg((37, 45), (37, 55), (33, 45, 41, 52), (33, 51, 41, 56), 37, 0.86),
    ), 3, ((22, 38), (41, 39)), 1),
    "left": View(VECTORS["left"], 47, (
        Leg((37, 46), (37, 59), (34, 46, 41, 54), (33, 53, 41, 60), 37),
        Leg((31, 46), (28, 57), (27, 46, 34, 54), (24, 53, 33, 58), 28, 0.86),
    ), 3, ((40, 36),), 1, ((38, 43, 44, 49),)),
    "down_left": View(VECTORS["down_left"], 45, (
        Leg((37, 44), (37, 59), (34, 44, 41, 54), (34, 53, 42, 60), 37),
        Leg((30, 44), (28, 56), (26, 44, 34, 52), (24, 51, 34, 57), 28, 0.86),
    ), 3, ((23, 38), (43, 38)), 1),
}


def source_poses():
    layout = json.loads((CATALOG / "frame_rects.json").read_text(encoding="utf-8"))["nilo"]
    source = Image.open(CARDINAL).convert("RGBA")
    poses = {}
    for heading in ("down", "left"):
        index = layout["direction_frames"][heading][-1]
        x, y, width, height = layout["frames"][index]
        panel, bounds = normalize_alpha(source.crop((x, y, x + width, y + height)))
        poses[heading] = register(panel, bounds, feet_center(panel, bounds), 55 / layout["source_height"])
    for path, headings in ((ANGLES, DIAGONALS), (PROFILE, ("up", "right"))):
        for heading, (panel, bounds) in zip(headings, read_panels(path, rows=len(headings) // 2), strict=True):
            poses[heading] = register(panel, bounds, feet_center(panel, bounds), 55 / (bounds[3] - bounds[1]))
    return poses


def build_stride():
    write_resident_stride(ART, "nilo", VIEWS, source_poses(), (CARDINAL, ANGLES, PROFILE))


def build_work():
    atlas = LayerAtlas(192)
    poses = []
    for (panel, bounds), seconds in zip(read_panels(SEEDS), SEED_SECONDS, strict=True):
        pose = register(panel, bounds, feet_center(panel, bounds), 55 / (bounds[3] - bounds[1]))
        poses.append(dict(atlas.add(pose), seconds=seconds))
    sheet = ART / "seeds.png"
    atlas.save(sheet)
    manifest = {"native_height": NATIVE_HEIGHT, "clips": {"nilo": {"frames": poses, "duration": sum(SEED_SECONDS)}},
                "source_sha256": digest(SEEDS), "atlas_sha256": digest(sheet)}
    (ART / "seeds.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    build_stride()
    build_work()
