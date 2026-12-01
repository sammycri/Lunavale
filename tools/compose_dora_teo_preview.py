"""Build directional and activity atlases for Dora and Téo."""

from pathlib import Path

from compose_bento_walk import VECTORS
from compose_e3_stride_repairs import Leg, View, resident_standing_poses, write_resident_stride, write_resident_work


ART = Path("assets/art")
CATALOG = ART / "npcs"
WORK = ART / "e3_dora_teo"
HEIGHTS = {"dora": 55, "teo": 48}
DIAGONALS = ("down_right", "down_left", "up_right", "up_left")

DORA_VIEWS = {
    "down": View(VECTORS["down"], 53, (
        Leg((28, 51), (28, 59), (25, 51, 32, 55), (25, 54, 32, 60), 28),
        Leg((35, 51), (35, 58), (32, 51, 40, 55), (32, 54, 40, 59), 35),
    ), 2, ((18, 41), (45, 41)), hem=((28, 49), (36, 49))),
    "down_right": View(VECTORS["down_right"], 52, (
        Leg((28, 50), (28, 59), (24, 50, 32, 55), (23, 54, 33, 60), 28),
        Leg((35, 50), (37, 57), (32, 50, 40, 54), (32, 53, 42, 58), 36, 0.88),
    ), 2, ((18, 41), (44, 41)), hem=((27, 48), (37, 48))),
    "right": View(VECTORS["right"], 53, (
        Leg((30, 51), (30, 59), (25, 51, 35, 55), (24, 54, 35, 60), 30),
        Leg((34, 51), (34, 57), (25, 51, 35, 55), (24, 54, 35, 60), 30, 0.83),
    ), 2, ((22, 41),), hem=((28, 49), (36, 49))),
    "up_right": View(VECTORS["up_right"], 53, (
        Leg((35, 51), (35, 59), (32, 51, 40, 55), (32, 54, 42, 60), 35),
        Leg((28, 51), (24, 58), (24, 51, 32, 55), (22, 54, 32, 59), 27, 0.87),
    ), 2, ((20, 42), (44, 42)), hem=((36, 49), (26, 49))),
    "up": View(VECTORS["up"], 52, (
        Leg((35, 50), (35, 59), (32, 50, 40, 55), (32, 54, 40, 60), 35),
        Leg((28, 50), (28, 59), (24, 50, 32, 55), (24, 54, 32, 60), 28),
    ), 2, ((17, 41), (47, 41)), hem=((36, 48), (27, 48))),
    "up_left": View(VECTORS["up_left"], 53, (
        Leg((29, 51), (29, 59), (24, 51, 32, 55), (22, 54, 34, 60), 29),
        Leg((35, 51), (39, 57), (32, 51, 40, 55), (33, 54, 42, 58), 36, 0.87),
    ), 2, ((19, 42), (43, 41)), 1, hem=((27, 49), (36, 49))),
    "left": View(VECTORS["left"], 53, (
        Leg((34, 51), (34, 59), (30, 51, 40, 55), (29, 54, 40, 60), 34),
        Leg((30, 51), (29, 57), (30, 51, 40, 55), (29, 54, 40, 60), 34, 0.84),
    ), 2, ((42, 41),), 1, hem=((36, 49), (28, 49))),
    "down_left": View(VECTORS["down_left"], 52, (
        Leg((35, 50), (35, 59), (32, 50, 40, 55), (31, 54, 41, 60), 35),
        Leg((28, 50), (25, 57), (24, 50, 32, 55), (22, 53, 32, 58), 27, 0.88),
    ), 2, ((20, 41), (45, 41)), 1, hem=((37, 48), (27, 48))),
}

TEO_VIEWS = {
    "down": View(VECTORS["down"], 47, (
        Leg((29, 46), (29, 59), (24, 46, 32, 54), (24, 53, 32, 60), 29),
        Leg((35, 46), (35, 59), (32, 46, 40, 54), (32, 53, 40, 60), 35),
    ), 2, ((19, 44), (46, 43)), edges=((40, 46, 47, 48),)),
    "down_right": View(VECTORS["down_right"], 47, (
        Leg((28, 46), (28, 59), (23, 46, 32, 54), (23, 53, 33, 60), 28),
        Leg((34, 46), (36, 57), (31, 46, 38, 54), (32, 52, 40, 58), 35, 0.87),
    ), 2, ((21, 43), (41, 42))),
    "right": View(VECTORS["right"], 48, (
        Leg((30, 47), (29, 59), (24, 47, 33, 54), (24, 53, 32, 60), 29),
        Leg((34, 47), (36, 58), (32, 47, 39, 54), (32, 52, 39, 60), 35, 0.88),
    ), 2, ((23, 44), (39, 43))),
    "up_right": View(VECTORS["up_right"], 48, (
        Leg((34, 47), (33, 59), (31, 47, 38, 54), (30, 53, 40, 60), 33),
        Leg((28, 47), (25, 57), (24, 47, 31, 54), (23, 52, 31, 58), 27, 0.87),
    ), 2, ((21, 43), (40, 43))),
    "up": View(VECTORS["up"], 48, (
        Leg((35, 47), (35, 59), (32, 47, 39, 54), (32, 53, 39, 60), 35),
        Leg((28, 47), (28, 59), (24, 47, 32, 54), (25, 53, 32, 60), 28),
    ), 2, ((45, 42), (20, 42))),
    "up_left": View(VECTORS["up_left"], 48, (
        Leg((30, 47), (30, 59), (25, 47, 34, 54), (24, 53, 34, 60), 30),
        Leg((36, 47), (39, 57), (33, 47, 40, 54), (33, 52, 40, 58), 36, 0.87),
    ), 2, ((24, 43), (43, 43)), 1),
    "left": View(VECTORS["left"], 48, (
        Leg((35, 47), (35, 59), (31, 47, 40, 54), (31, 53, 40, 60), 35),
        Leg((30, 47), (28, 57), (24, 47, 32, 54), (24, 52, 32, 58), 28, 0.86),
    ), 2, ((40, 43),), 1),
    "down_left": View(VECTORS["down_left"], 48, (
        Leg((35, 47), (35, 59), (32, 47, 40, 54), (31, 53, 40, 60), 35),
        Leg((29, 47), (25, 57), (25, 47, 32, 54), (23, 52, 32, 58), 27, 0.88),
    ), 2, ((22, 43), (42, 44)), 1),
}


def source_poses(actor):
    source = ART / f"e3_{actor}" / "diagonals_source.png"
    return resident_standing_poses(CATALOG, actor, HEIGHTS[actor], source, DIAGONALS)


if __name__ == "__main__":
    for actor, views in (("dora", DORA_VIEWS), ("teo", TEO_VIEWS)):
        folder = ART / f"e3_{actor}"
        sources = (CATALOG / f"{actor}_directions_v2.png", folder / "diagonals_source.png")
        write_resident_stride(folder, actor, views, source_poses(actor), sources, width=1152)
    write_resident_work(WORK, {
        "dora": (ART / "e3_dora/prep_source.png", HEIGHTS["dora"], (0.37, 0.26, 0.25, 0.40)),
        "dora_hearth": (ART / "e3_dora/hearth_source.png", HEIGHTS["dora"], (0.32, 0.27, 0.39, 0.27)),
        "teo": (ART / "e3_teo/work_source.png", HEIGHTS["teo"], (0.36, 0.22, 0.26, 0.42)),
    })
