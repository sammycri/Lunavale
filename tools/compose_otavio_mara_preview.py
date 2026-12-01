"""Build directional movement and work clips for Otávio and Mara."""

from pathlib import Path

from compose_bento_preview import read_panels
from compose_bento_walk import VECTORS
from compose_e3_stride_repairs import (
    Leg, View, register_resident_panel, resident_standing_poses, write_resident_stride, write_resident_work,
)


ART = Path("assets/art")
CATALOG = ART / "npcs"
HEIGHTS = {"otavio": 55, "mara": 51}
DIAGONALS = ("down_right", "down_left", "up_right", "up_left")
MARA_REVISIONS = {
    "front_angles_source.png": ("down_right", "down_left"),
    "rear_angles_source.png": ("up_right", "up_left"),
}

OTAVIO_VIEWS = {
    "down": View(VECTORS["down"], 47, (
        Leg((27, 45), (27, 59), (21, 45, 33, 53), (21, 52, 33, 60), 27),
        Leg((38, 45), (38, 59), (32, 45, 45, 53), (32, 52, 45, 60), 38),
    ), 3, ((17, 39), (47, 40))),
    "down_right": View(VECTORS["down_right"], 47, (
        Leg((25, 45), (25, 59), (18, 45, 32, 53), (18, 52, 32, 60), 25),
        Leg((39, 45), (39, 59), (32, 45, 46, 53), (32, 52, 46, 60), 39),
    ), 3, ((17, 40), (48, 40))),
    "right": View(VECTORS["right"], 47, (
        Leg((26, 45), (26, 59), (20, 45, 33, 53), (20, 52, 33, 60), 26),
        Leg((38, 45), (38, 58), (31, 45, 45, 53), (31, 52, 45, 59), 38, 0.88),
    ), 3, ((19, 39), (43, 41))),
    "up_right": View(VECTORS["up_right"], 47, (
        Leg((38, 45), (38, 59), (32, 45, 46, 53), (32, 52, 46, 60), 38),
        Leg((25, 45), (25, 59), (19, 45, 32, 53), (19, 52, 32, 60), 25),
    ), 3, ((17, 40), (47, 40))),
    "up": View(VECTORS["up"], 47, (
        Leg((38, 45), (38, 59), (32, 45, 44, 53), (32, 52, 44, 60), 38),
        Leg((27, 45), (27, 59), (21, 45, 32, 53), (21, 52, 32, 60), 27),
    ), 3, ((17, 40), (47, 40))),
    "up_left": View(VECTORS["up_left"], 47, (
        Leg((26, 45), (26, 59), (19, 45, 33, 53), (19, 52, 33, 60), 26),
        Leg((39, 45), (39, 59), (33, 45, 46, 53), (33, 52, 46, 60), 39),
    ), 3, ((18, 40), (47, 40)), 1),
    "left": View(VECTORS["left"], 47, (
        Leg((36, 45), (36, 59), (30, 45, 44, 53), (30, 52, 44, 60), 36),
        Leg((27, 45), (27, 59), (21, 45, 33, 53), (21, 52, 33, 60), 27),
    ), 3, ((21, 38), (44, 40)), 1),
    "down_left": View(VECTORS["down_left"], 47, (
        Leg((39, 45), (39, 59), (32, 45, 47, 53), (32, 52, 47, 60), 39),
        Leg((25, 45), (25, 59), (19, 45, 32, 53), (19, 52, 32, 60), 25),
    ), 3, ((18, 39), (48, 41)), 1),
}

MARA_VIEWS = {
    "down": View(VECTORS["down"], 48, (
        Leg((29, 46), (29, 59), (24, 46, 33, 54), (24, 53, 33, 60), 29),
        Leg((36, 46), (36, 59), (32, 46, 41, 54), (32, 53, 41, 60), 36),
    ), 2, ((18, 39), (43, 39)), hem=((29, 44), (36, 44))),
    "down_right": View(VECTORS["down_right"], 47, (
        Leg((30, 45), (31, 59), (26, 45, 35, 55), (25, 54, 35, 60), 31),
        Leg((35, 45), (36, 57), (33, 45, 39, 55), (33, 54, 40, 58), 36, 0.88),
    ), 2, ((21, 39), (41, 39)), hem=((30, 43), (35, 43))),
    "right": View(VECTORS["right"], 47, (
        Leg((34, 45), (34, 59), (31, 45, 41, 55), (31, 54, 41, 60), 34),
        Leg((28, 45), (28, 59), (24, 45, 33, 55), (24, 54, 33, 60), 28),
    ), 2, ((21, 40), (39, 39)), hem=((34, 43), (28, 43))),
    "up_right": View(VECTORS["up_right"], 47, (
        Leg((35, 45), (36, 59), (32, 45, 40, 55), (32, 54, 41, 60), 36),
        Leg((29, 45), (29, 59), (25, 45, 32, 55), (25, 54, 32, 60), 29),
    ), 2, ((23, 40), (41, 39)), hem=((35, 43), (29, 43))),
    "up": View(VECTORS["up"], 48, (
        Leg((35, 46), (35, 59), (32, 46, 40, 55), (32, 54, 40, 60), 35),
        Leg((29, 46), (29, 59), (25, 46, 32, 55), (25, 54, 32, 60), 29),
    ), 2, ((20, 39), (44, 40)), hem=((35, 44), (29, 44))),
    "up_left": View(VECTORS["up_left"], 47, (
        Leg((29, 45), (28, 59), (24, 45, 32, 55), (24, 54, 32, 60), 28),
        Leg((34, 45), (35, 59), (32, 45, 39, 55), (32, 54, 39, 60), 35),
    ), 2, ((23, 40), (43, 40)), 1, hem=((29, 43), (34, 43))),
    "left": View(VECTORS["left"], 47, (
        Leg((35, 45), (35, 59), (31, 45, 41, 55), (31, 54, 41, 60), 35),
        Leg((28, 45), (28, 59), (24, 45, 32, 55), (24, 54, 32, 60), 28),
    ), 2, ((23, 38), (43, 40)), 1, hem=((35, 43), (28, 43))),
    "down_left": View(VECTORS["down_left"], 47, (
        Leg((32, 45), (32, 59), (29, 45, 39, 55), (28, 54, 39, 60), 32),
        Leg((28, 45), (27, 57), (24, 45, 31, 55), (24, 54, 31, 58), 27, 0.88),
    ), 2, ((23, 39), (41, 40)), 1, hem=((32, 43), (28, 43))),
}


def source_poses(actor):
    folder = ART / f"e3_{actor}"
    height = HEIGHTS[actor]
    if actor == "otavio":
        return resident_standing_poses(CATALOG, actor, height, folder / "diagonals_source.png", DIAGONALS)
    poses = resident_standing_poses(CATALOG, actor, height)
    for source, headings in MARA_REVISIONS.items():
        for heading, (panel, bounds) in zip(headings, read_panels(folder / source, 2, 1), strict=True):
            poses[heading] = register_resident_panel(panel, bounds, height)
    return poses


if __name__ == "__main__":
    for actor, views in (("otavio", OTAVIO_VIEWS), ("mara", MARA_VIEWS)):
        folder = ART / f"e3_{actor}"
        angle_sources = ("diagonals_source.png",) if actor == "otavio" else tuple(MARA_REVISIONS)
        sources = (CATALOG / f"{actor}_directions_v2.png", *(folder / source for source in angle_sources))
        write_resident_stride(folder, actor, views, source_poses(actor), sources, width=1536 if actor == "otavio" else 1152)
    write_resident_work(ART / "e3_otavio_mara", {
        "otavio": (ART / "e3_otavio/work_source.png", HEIGHTS["otavio"], (0.40, 0.26, 0.30, 0.38)),
        "mara": (ART / "e3_mara/work_source.png", HEIGHTS["mara"], (0.33, 0.27, 0.38, 0.37)),
    }, grids={"otavio": (4, 1), "mara": (4, 1)})
