"""Build registered movement and work clips for Joana and Amélia."""

from pathlib import Path

from compose_bento_walk import VECTORS
from compose_e3_stride_repairs import Leg, View, resident_standing_poses, write_resident_stride, write_resident_work


ART = Path("assets/art")
CATALOG = ART / "npcs"
HEIGHTS = {"joana": 54, "amelia": 55}
HEADINGS = {
    "joana": ("down_right", "down_left", "down", "up_right", "up_left", "up"),
    "amelia": ("down_right", "down_left", "up_right", "up_left"),
}

JOANA_VIEWS = {
    "down": View(VECTORS["down"], 52, (
        Leg((28, 51), (28, 59), (24, 51, 32, 55), (24, 54, 32, 60), 28),
        Leg((36, 51), (36, 59), (32, 51, 41, 55), (32, 54, 41, 60), 36),
    ), 2, ((21, 43), (43, 43)), hem=((28, 48), (36, 48))),
    "down_right": View(VECTORS["down_right"], 53, (
        Leg((28, 52), (28, 59), (23, 52, 32, 55), (23, 54, 32, 60), 28),
        Leg((36, 52), (36, 57), (32, 52, 42, 55), (32, 54, 42, 58), 36, 0.88),
    ), 2, ((21, 44), (42, 43)), hem=((28, 49), (36, 49))),
    "right": View(VECTORS["right"], 53, (
        Leg((29, 52), (29, 59), (24, 52, 33, 55), (24, 54, 33, 60), 29),
        Leg((36, 52), (36, 59), (33, 52, 40, 55), (33, 54, 40, 60), 36),
    ), 2, ((35, 43),), hem=((29, 49), (36, 49))),
    "up_right": View(VECTORS["up_right"], 54, (
        Leg((34, 53), (34, 59), (31, 53, 41, 56), (31, 55, 41, 60), 34),
        Leg((27, 53), (27, 57), (23, 53, 31, 55), (23, 54, 31, 58), 27, 0.88),
    ), 2, ((22, 43), (41, 42)), hem=((34, 50), (27, 50))),
    "up": View(VECTORS["up"], 54, (
        Leg((36, 53), (36, 59), (32, 53, 41, 55), (32, 54, 41, 60), 36),
        Leg((27, 53), (27, 59), (23, 53, 32, 55), (23, 54, 32, 60), 27),
    ), 2, ((21, 42), (44, 43)), hem=((36, 50), (27, 50))),
    "up_left": View(VECTORS["up_left"], 54, (
        Leg((30, 53), (30, 59), (23, 53, 33, 56), (23, 55, 33, 60), 30),
        Leg((36, 53), (36, 57), (33, 53, 41, 55), (33, 54, 41, 58), 36, 0.88),
    ), 2, ((23, 43), (41, 42)), 1, hem=((30, 50), (36, 50))),
    "left": View(VECTORS["left"], 54, (
        Leg((35, 53), (35, 59), (32, 53, 40, 56), (32, 55, 40, 60), 35),
        Leg((28, 53), (28, 57), (25, 53, 32, 55), (25, 54, 32, 58), 28, 0.88),
    ), 2, ((30, 43),), 1, hem=((35, 50), (28, 50))),
    "down_left": View(VECTORS["down_left"], 53, (
        Leg((36, 52), (36, 59), (32, 52, 42, 55), (32, 54, 42, 60), 36),
        Leg((28, 52), (28, 57), (23, 52, 32, 55), (23, 54, 32, 58), 28, 0.88),
    ), 2, ((22, 43), (43, 43)), 1, hem=((36, 49), (28, 49))),
}

AMELIA_VIEWS = {
    "down": View(VECTORS["down"], 51, (
        Leg((29, 50), (29, 59), (25, 50, 32, 55), (25, 54, 32, 60), 29),
        Leg((35, 50), (35, 59), (32, 50, 39, 55), (32, 54, 39, 60), 35),
    ), 2, ((22, 39), (39, 38)), hem=((29, 47), (35, 47))),
    "down_right": View(VECTORS["down_right"], 50, (
        Leg((29, 49), (29, 59), (26, 49, 32, 55), (26, 54, 32, 60), 29),
        Leg((35, 49), (35, 57), (32, 49, 39, 55), (32, 54, 39, 58), 35, 0.88),
    ), 2, ((21, 39), (38, 39)), hem=((29, 46), (35, 46))),
    "right": View(VECTORS["right"], 50, (
        Leg((30, 49), (30, 59), (25, 49, 33, 55), (25, 54, 33, 60), 30),
        Leg((35, 49), (35, 57), (33, 49, 40, 55), (33, 54, 40, 58), 35, 0.88),
    ), 2, ((25, 39),), hem=((30, 46), (35, 46))),
    "up_right": View(VECTORS["up_right"], 51, (
        Leg((34, 50), (34, 59), (32, 50, 39, 55), (32, 54, 39, 60), 34),
        Leg((29, 50), (29, 59), (25, 50, 32, 55), (25, 54, 32, 60), 29),
    ), 2, ((25, 39), (40, 38)), hem=((34, 47), (29, 47))),
    "up": View(VECTORS["up"], 51, (
        Leg((35, 50), (35, 59), (32, 50, 38, 55), (32, 54, 38, 60), 35),
        Leg((29, 50), (29, 59), (26, 50, 32, 55), (26, 54, 32, 60), 29),
    ), 2, ((24, 39), (42, 39)), hem=((35, 47), (29, 47))),
    "up_left": View(VECTORS["up_left"], 51, (
        Leg((30, 50), (30, 59), (25, 50, 33, 55), (25, 54, 33, 60), 30),
        Leg((35, 50), (35, 59), (33, 50, 39, 55), (33, 54, 39, 60), 35),
    ), 2, ((24, 39), (41, 39)), 1, hem=((30, 47), (35, 47))),
    "left": View(VECTORS["left"], 51, (
        Leg((34, 50), (34, 59), (32, 50, 40, 55), (32, 54, 40, 60), 34),
        Leg((28, 50), (28, 57), (25, 50, 32, 55), (25, 54, 32, 58), 28, 0.88),
    ), 2, ((40, 39),), 1, hem=((34, 47), (28, 47))),
    "down_left": View(VECTORS["down_left"], 51, (
        Leg((34, 50), (34, 59), (32, 50, 39, 55), (32, 54, 39, 60), 34),
        Leg((29, 50), (29, 57), (25, 50, 32, 55), (25, 54, 32, 58), 29, 0.88),
    ), 2, ((23, 39), (40, 39)), 1, hem=((34, 47), (29, 47))),
}


def source_poses(actor):
    source = ART / f"e3_{actor}" / "diagonals_source.png"
    return resident_standing_poses(CATALOG, actor, HEIGHTS[actor], source, HEADINGS[actor])


if __name__ == "__main__":
    for actor, views in (("joana", JOANA_VIEWS), ("amelia", AMELIA_VIEWS)):
        folder = ART / f"e3_{actor}"
        sources = (CATALOG / f"{actor}_directions_v2.png", folder / "diagonals_source.png")
        write_resident_stride(folder, actor, views, source_poses(actor), sources, width=1152)
    write_resident_work(ART / "e3_joana_amelia", {
        "joana": (ART / "e3_joana/work_source.png", HEIGHTS["joana"], (0.34, 0.29, 0.27, 0.40)),
        "amelia": (ART / "e3_amelia/work_source.png", HEIGHTS["amelia"], (0.41, 0.23, 0.24, 0.42)),
    })
