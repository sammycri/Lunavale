"""Register Nara's own directional sprites and rope work for the E3 preview."""

import json
from pathlib import Path

from PIL import Image

from compose_bento_preview import digest, normalize_alpha, register
from compose_bento_walk import TRAVEL, VECTORS
from compose_celia_turn_layers import LayerAtlas
from compose_e3_stride_repairs import Leg, View, START_PHASE, START_TRAVEL, compose_view
from compose_iara_preview import from_panels

ART = Path("assets/art/e3_nara")
NPC = Path("assets/art/npcs")
CARDINAL_SOURCE = NPC / "nara_directions_v2.png"
DIAGONAL_SOURCE = ART / "diagonals_source.png"
DIAGONALS = ("down_right", "down_left", "up_right", "up_left")
DIAGONAL_REGIONS = ((251, 85, 488, 586), (742, 82, 998, 586),
                    (236, 667, 488, 1163), (742, 667, 976, 1165))
WORK_REGIONS = ((331, 16, 559, 456), (929, 16, 1199, 456),
                (336, 526, 560, 968), (965, 526, 1200, 968))
WORK_SECONDS = (0.32, 0.24, 0.28, 0.43)


VIEWS = {
    "down": View(VECTORS["down"], 43, (
        Leg((28, 41), (28, 59), (24, 41, 32, 55), (24, 54, 32, 60), 28),
        Leg((35, 41), (35, 59), (32, 41, 40, 55), (32, 54, 39, 60), 35),
    ), 3, ((20, 39), (42, 39)), edges=((40, 43, 45, 47),)),
    "down_right": View(VECTORS["down_right"], 44, (
        Leg((27, 42), (27, 59), (22, 42, 31, 54), (23, 53, 31, 60), 27),
        Leg((34, 42), (35, 57), (31, 42, 38, 54), (31, 53, 39, 58), 35, 0.88),
    ), 3, ((21, 41), (40, 39)), edges=((37, 44, 43, 47),)),
    "right": View(VECTORS["right"], 44, (
        Leg((31, 42), (31, 59), (26, 42, 35, 55), (25, 54, 37, 60), 31),
        Leg((33, 42), (34, 56), (26, 42, 35, 55), (25, 54, 37, 60), 31, 0.80),
    ), 3, ((30, 40),), edges=((20, 44, 27, 48),)),
    "up_right": View(VECTORS["up_right"], 44, (
        Leg((34, 42), (34, 59), (31, 42, 38, 55), (31, 53, 39, 60), 34),
        Leg((28, 42), (24, 57), (24, 42, 31, 54), (23, 53, 31, 58), 27, 0.87),
    ), 3, ((22, 39), (40, 40)), edges=((20, 44, 25, 47),)),
    "up": View(VECTORS["up"], 44, (
        Leg((35, 42), (35, 59), (31, 42, 40, 55), (31, 54, 40, 60), 35),
        Leg((28, 42), (28, 59), (24, 42, 32, 55), (24, 54, 32, 60), 28),
    ), 3, ((42, 39), (21, 39))),
    "up_left": View(VECTORS["up_left"], 45, (
        Leg((29, 43), (29, 59), (25, 43, 33, 55), (23, 53, 33, 60), 29),
        Leg((35, 43), (39, 57), (33, 43, 40, 55), (33, 53, 40, 58), 36, 0.87),
    ), 3, ((22, 40), (40, 39)), 1, ((20, 45, 26, 48),)),
    "left": View(VECTORS["left"], 45, (
        Leg((32, 43), (30, 59), (27, 43, 36, 55), (23, 54, 35, 60), 30),
        Leg((29, 43), (27, 56), (27, 43, 36, 55), (23, 54, 35, 60), 30, 0.80),
    ), 3, ((34, 39),), 1, ((36, 45, 43, 49),)),
    "down_left": View(VECTORS["down_left"], 44, (
        Leg((36, 42), (35, 59), (32, 42, 40, 54), (32, 53, 40, 60), 35),
        Leg((29, 42), (25, 57), (25, 42, 33, 54), (24, 53, 32, 58), 28, 0.88),
    ), 3, ((24, 40), (42, 40)), 1, ((40, 44, 45, 47),)),
}


def source_poses():
    layout = json.loads((NPC / "frame_rects.json").read_text(encoding="utf-8"))["nara"]
    original = Image.open(CARDINAL_SOURCE).convert("RGBA")
    angles = {}
    for heading, frames in layout["direction_frames"].items():
        index = layout.get("idle_frames", {}).get(heading, frames[-1])
        x, y, width, height = layout["frames"][index]
        panel, bounds = normalize_alpha(original.crop((x, y, x + width, y + height)))
        angles[heading] = register(panel, bounds, layout["pivots"][index][0], 56 / layout["source_height"])
    diagonals = from_panels(DIAGONAL_SOURCE, DIAGONAL_REGIONS, (54, 54, 54, 54))
    angles.update(zip(DIAGONALS, diagonals, strict=True))
    return angles


def build_work():
    source = ART / "hull_source.png"
    atlas = LayerAtlas(192)
    poses = from_panels(source, WORK_REGIONS, (54,) * 4)
    frames = [dict(atlas.add(pose), seconds=seconds)
              for pose, seconds in zip(poses, WORK_SECONDS, strict=True)]
    sheet = ART / "hull.png"
    atlas.save(sheet)
    manifest = {"native_height": 56, "clips": {"nara": {"frames": frames, "duration": sum(WORK_SECONDS)}},
                "source_sha256": digest(source), "atlas_sha256": digest(sheet)}
    (ART / "hull.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


def build_stride():
    poses = source_poses()
    atlas = LayerAtlas(896)
    frames = {}
    for heading, view in VIEWS.items():
        pose = poses[heading]
        frames[heading] = dict(compose_view(atlas, pose, view), idle=atlas.add(pose))
    sheet = ART / "poses.png"
    size = atlas.save(sheet)
    sources = {"res://" + path.as_posix(): digest(path) for path in (CARDINAL_SOURCE, DIAGONAL_SOURCE)}
    plan = {"native_height": 56, "stride_pixels": TRAVEL, "start_phase": START_PHASE,
            "actors": {"nara": frames}, "display_heights": {"nara": 48.0}, "atlas_size": size,
            "sources": sources, "atlas_sha256": digest(sheet)}
    (ART / "stride.json").write_text(json.dumps(plan, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"Nara: {len(VIEWS)} views, {TRAVEL * len(VIEWS)} cycle poses, {START_TRAVEL * len(VIEWS)} starts, atlas {size}.")


if __name__ == "__main__":
    build_stride()
    build_work()
