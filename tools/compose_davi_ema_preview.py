"""Build directional, joinery and linen animations for Davi and Ema."""

from pathlib import Path

from compose_bento_preview import read_panels
from compose_bento_walk import VECTORS
from compose_e3_stride_repairs import (
    Leg, View, register_resident_panel, resident_standing_poses, write_resident_stride, write_resident_work,
)


ART = Path("assets/art")
CATALOG = ART / "npcs"
HEIGHTS = {"davi": 56, "ema": 51}
DIAGONALS = ("down_right", "down_left", "up_right", "up_left")
# Only use the reviewed angles from each revision, in source order.
REVISIONS = {
    "davi": {"north_source.png": ((1, 1), ("up",))},
    "ema": {
        "diagonals_rear_source.png": ((2, 2), (None, None, "up_right", "up_left")),
        "south_source.png": ((2, 1), ("down_left", "down")),
    },
}

DAVI_VIEWS = {
    "down": View(VECTORS["down"], 45, (
        Leg((29, 43), (29, 59), (24, 43, 33, 53), (24, 52, 33, 60), 29),
        Leg((37, 43), (37, 59), (33, 43, 42, 53), (33, 52, 42, 60), 37),
    ), 3, ((22, 40), (44, 39))),
    "down_right": View(VECTORS["down_right"], 45, (
        Leg((28, 43), (28, 59), (23, 43, 33, 53), (23, 52, 33, 60), 28),
        Leg((36, 43), (36, 57), (32, 43, 41, 52), (32, 51, 41, 58), 36, 0.88),
    ), 3, ((22, 40), (40, 39))),
    "right": View(VECTORS["right"], 45, (
        Leg((30, 43), (30, 59), (24, 43, 35, 53), (24, 52, 35, 60), 30),
        Leg((35, 43), (35, 58), (31, 43, 41, 53), (31, 52, 41, 59), 35, 0.88),
    ), 3, ((24, 39), (39, 40))),
    "up_right": View(VECTORS["up_right"], 45, (
        Leg((33, 43), (33, 59), (29, 43, 40, 53), (29, 52, 40, 60), 33),
        Leg((27, 43), (27, 57), (23, 43, 31, 52), (23, 51, 31, 58), 27, 0.88),
    ), 3, ((24, 39), (42, 40))),
    "up": View(VECTORS["up"], 45, (
        Leg((36, 43), (36, 59), (32, 43, 42, 53), (32, 52, 42, 60), 36),
        Leg((27, 43), (27, 59), (23, 43, 32, 53), (23, 52, 32, 60), 27),
    ), 3, ((22, 38), (43, 41))),
    "up_left": View(VECTORS["up_left"], 45, (
        Leg((31, 43), (31, 59), (23, 43, 34, 53), (23, 52, 34, 60), 31),
        Leg((36, 43), (36, 57), (32, 43, 39, 52), (32, 51, 39, 58), 36, 0.88),
    ), 3, ((22, 40), (40, 38)), 1),
    "left": View(VECTORS["left"], 45, (
        Leg((34, 43), (34, 59), (29, 43, 40, 53), (29, 52, 40, 60), 34),
        Leg((29, 43), (29, 58), (24, 43, 33, 53), (24, 52, 33, 59), 29, 0.88),
    ), 3, ((27, 38), (40, 40)), 1),
    "down_left": View(VECTORS["down_left"], 45, (
        Leg((36, 43), (36, 59), (31, 43, 41, 53), (31, 52, 41, 60), 36),
        Leg((27, 43), (27, 57), (23, 43, 32, 52), (23, 51, 32, 58), 27, 0.88),
    ), 3, ((23, 38), (42, 40)), 1),
}

EMA_VIEWS = {
    "down": View(VECTORS["down"], 51, (
        Leg((29, 49), (29, 59), (26, 49, 32, 54), (26, 53, 32, 60), 29),
        Leg((35, 49), (35, 59), (32, 49, 39, 54), (32, 53, 39, 60), 35),
    ), 2, ((23, 40), (42, 39)), hem=((29, 46), (35, 46))),
    "down_right": View(VECTORS["down_right"], 50, (
        Leg((30, 48), (30, 59), (26, 48, 33, 55), (26, 54, 33, 60), 30),
        Leg((35, 48), (35, 57), (32, 48, 39, 55), (32, 54, 39, 58), 35, 0.88),
    ), 2, ((22, 41), (39, 40)), hem=((30, 45), (35, 45))),
    "right": View(VECTORS["right"], 50, (
        Leg((30, 48), (30, 59), (25, 48, 34, 55), (25, 54, 34, 60), 30),
        Leg((35, 48), (35, 59), (33, 48, 39, 55), (33, 54, 39, 60), 35),
    ), 2, ((35, 40),), hem=((30, 45), (35, 45))),
    "up_right": View(VECTORS["up_right"], 50, (
        Leg((32, 48), (32, 59), (29, 48, 37, 55), (29, 54, 37, 60), 32),
        Leg((28, 48), (28, 57), (25, 48, 31, 54), (25, 53, 31, 58), 28, 0.88),
    ), 2, ((23, 40), (40, 39)), hem=((32, 45), (28, 45))),
    "up": View(VECTORS["up"], 51, (
        Leg((34, 49), (34, 59), (32, 49, 38, 55), (32, 54, 38, 60), 34),
        Leg((29, 49), (29, 59), (26, 49, 32, 55), (26, 54, 32, 60), 29),
    ), 2, ((22, 39), (42, 40)), hem=((34, 46), (29, 46))),
    "up_left": View(VECTORS["up_left"], 50, (
        Leg((32, 48), (32, 59), (26, 48, 35, 55), (26, 54, 35, 60), 32),
        Leg((35, 48), (35, 57), (33, 48, 39, 54), (33, 53, 39, 58), 35, 0.88),
    ), 2, ((23, 40), (41, 40)), 1, hem=((32, 45), (35, 45))),
    "left": View(VECTORS["left"], 51, (
        Leg((34, 49), (34, 59), (31, 49, 39, 55), (31, 54, 39, 60), 34),
        Leg((29, 49), (29, 59), (25, 49, 32, 55), (25, 54, 32, 60), 29),
    ), 2, ((42, 40),), 1, hem=((34, 46), (29, 46))),
    "down_left": View(VECTORS["down_left"], 50, (
        Leg((33, 48), (33, 59), (31, 48, 38, 55), (31, 54, 38, 60), 33),
        Leg((28, 48), (28, 57), (25, 48, 32, 55), (25, 54, 32, 58), 28, 0.88),
    ), 2, ((21, 41), (40, 40)), 1, hem=((33, 45), (28, 45))),
}


def source_poses(actor):
    folder = ART / f"e3_{actor}"
    height = HEIGHTS[actor]
    poses = resident_standing_poses(CATALOG, actor, height, folder / "diagonals_source.png", DIAGONALS)
    for source, ((columns, rows), headings) in REVISIONS[actor].items():
        for heading, (panel, bounds) in zip(headings, read_panels(folder / source, columns, rows), strict=True):
            if heading is not None:
                poses[heading] = register_resident_panel(panel, bounds, height)
    return poses


if __name__ == "__main__":
    for actor, views in (("davi", DAVI_VIEWS), ("ema", EMA_VIEWS)):
        folder = ART / f"e3_{actor}"
        sources = (CATALOG / f"{actor}_directions_v2.png", folder / "diagonals_source.png",
                   *(folder / source for source in REVISIONS[actor]))
        write_resident_stride(folder, actor, views, source_poses(actor), sources, width=1152)
    write_resident_work(ART / "e3_davi_ema", {
        "davi": (ART / "e3_davi/work_rear_source.png", HEIGHTS["davi"], (0.38, 0.30, 0.18, 0.36)),
        "ema": (ART / "e3_ema/work_linen_source.png", HEIGHTS["ema"], (0.34, 0.29, 0.34, 0.40)),
    }, grids={"davi": (4, 1)})
