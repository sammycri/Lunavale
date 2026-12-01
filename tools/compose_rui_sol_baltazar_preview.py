"""Build movement and work clips for the freight, cartography and mail routes."""

from pathlib import Path

from compose_bento_preview import read_panels
from compose_bento_walk import VECTORS
from compose_e3_stride_repairs import (
    Leg, View, register_resident_panel, resident_standing_poses, write_resident_stride, write_resident_work,
)


ART = Path("assets/art")
CATALOG = ART / "npcs"
HEIGHTS = {"rui": 53, "sol": 52, "baltazar": 54}
DIAGONALS = ("down_right", "down_left", "up_right", "up_left")
REVISIONS = {
    "rui": ("rope_northeast_source.png", ("up_right",)),
    "sol": ("tube_angles_source.png", ("down_right", "up_left")),
}

RUI_VIEWS = {
    "down": View(VECTORS["down"], 47, (
        Leg((26, 45), (26, 59), (19, 45, 33, 53), (19, 52, 33, 60), 26),
        Leg((39, 45), (39, 59), (33, 45, 45, 53), (33, 52, 45, 60), 39),
    ), 2, ((17, 39), (48, 40))),
    "down_right": View(VECTORS["down_right"], 48, (
        Leg((28, 46), (28, 59), (22, 46, 36, 54), (22, 53, 36, 60), 28),
        Leg((39, 46), (39, 56), (34, 46, 46, 53), (34, 52, 46, 57), 39, 0.88),
    ), 2, ((19, 39), (46, 39))),
    "right": View(VECTORS["right"], 48, (
        Leg((28, 46), (28, 59), (20, 46, 34, 54), (20, 53, 34, 60), 28),
        Leg((37, 46), (37, 59), (33, 46, 44, 54), (33, 53, 44, 60), 37),
    ), 2, ((20, 39), (38, 41)), edges=((15, 44, 22, 51),)),
    "up_right": View(VECTORS["up_right"], 48, (
        Leg((35, 46), (35, 59), (30, 46, 43, 54), (30, 53, 43, 60), 35),
        Leg((25, 46), (25, 56), (20, 46, 32, 53), (20, 52, 32, 57), 25, 0.88),
    ), 2, ((21, 39), (45, 41))),
    "up": View(VECTORS["up"], 48, (
        Leg((38, 46), (38, 59), (32, 46, 45, 54), (32, 53, 45, 60), 38),
        Leg((27, 46), (27, 59), (20, 46, 33, 54), (20, 53, 33, 60), 27),
    ), 2, ((17, 40), (46, 39))),
    "up_left": View(VECTORS["up_left"], 48, (
        Leg((30, 46), (30, 59), (23, 46, 35, 54), (23, 53, 35, 60), 30),
        Leg((39, 46), (39, 56), (34, 46, 45, 53), (34, 52, 45, 57), 39, 0.88),
    ), 2, ((19, 40), (43, 39)), 1),
    "left": View(VECTORS["left"], 48, (
        Leg((35, 46), (35, 59), (29, 46, 44, 54), (29, 53, 44, 60), 35),
        Leg((26, 46), (26, 57), (21, 46, 32, 53), (21, 52, 32, 58), 26, 0.88),
    ), 2, ((24, 39), (45, 40)), 1),
    "down_left": View(VECTORS["down_left"], 48, (
        Leg((36, 46), (36, 59), (29, 46, 44, 54), (29, 53, 44, 60), 36),
        Leg((25, 46), (25, 56), (20, 46, 31, 53), (20, 52, 31, 57), 25, 0.88),
    ), 2, ((22, 40), (47, 39)), 1),
}

SOL_VIEWS = {
    "down": View(VECTORS["down"], 45, (
        Leg((28, 43), (28, 59), (24, 43, 32, 54), (24, 53, 32, 60), 28),
        Leg((35, 43), (35, 57), (32, 43, 39, 53), (32, 52, 39, 58), 35, 0.88),
    ), 3, ((20, 38), (45, 38))),
    "down_right": View(VECTORS["down_right"], 46, (
        Leg((28, 44), (28, 59), (23, 44, 32, 54), (23, 53, 32, 60), 28),
        Leg((36, 44), (36, 56), (32, 44, 41, 53), (32, 52, 41, 57), 36, 0.88),
    ), 3, ((19, 39), (39, 40))),
    "right": View(VECTORS["right"], 46, (
        Leg((36, 44), (36, 59), (32, 44, 41, 54), (32, 53, 41, 60), 36),
        Leg((27, 44), (27, 57), (23, 44, 32, 53), (23, 52, 32, 58), 27, 0.88),
    ), 3, ((24, 40), (39, 40)), edges=((14, 38, 21, 46),)),
    "up_right": View(VECTORS["up_right"], 46, (
        Leg((34, 44), (34, 59), (31, 44, 41, 54), (31, 53, 41, 60), 34),
        Leg((27, 44), (27, 57), (23, 44, 31, 53), (23, 52, 31, 58), 27, 0.88),
    ), 3, ((22, 39), (40, 39)), edges=((18, 38, 23, 43),)),
    "up": View(VECTORS["up"], 46, (
        Leg((35, 44), (35, 59), (32, 44, 40, 54), (32, 53, 40, 60), 35),
        Leg((28, 44), (28, 59), (25, 44, 33, 54), (25, 53, 33, 60), 28),
    ), 3, ((18, 40), (44, 39)), edges=((15, 37, 21, 44),)),
    "up_left": View(VECTORS["up_left"], 46, (
        Leg((30, 44), (30, 59), (23, 44, 34, 54), (23, 53, 34, 60), 30),
        Leg((37, 44), (37, 57), (34, 44, 41, 54), (34, 53, 41, 58), 37, 0.88),
    ), 3, ((25, 40), (44, 40)), 1),
    "left": View(VECTORS["left"], 46, (
        Leg((28, 44), (28, 59), (22, 44, 32, 54), (22, 53, 32, 60), 28),
        Leg((37, 44), (37, 59), (33, 44, 43, 54), (33, 53, 43, 60), 37),
    ), 3, ((25, 41), (42, 40)), 1, edges=((43, 39, 51, 46),)),
    "down_left": View(VECTORS["down_left"], 46, (
        Leg((35, 44), (35, 59), (31, 44, 42, 54), (31, 53, 42, 60), 35),
        Leg((28, 44), (28, 56), (24, 44, 32, 53), (24, 52, 32, 57), 28, 0.88),
    ), 3, ((25, 39), (40, 40)), 1),
}

BALTAZAR_VIEWS = {
    "down": View(VECTORS["down"], 47, (
        Leg((28, 45), (28, 59), (24, 45, 32, 54), (24, 53, 32, 60), 28),
        Leg((35, 45), (35, 59), (32, 45, 39, 54), (32, 53, 39, 60), 35),
    ), 3, ((20, 39), (45, 40))),
    "down_right": View(VECTORS["down_right"], 47, (
        Leg((30, 45), (30, 59), (24, 45, 34, 55), (24, 54, 34, 60), 30),
        Leg((35, 45), (35, 57), (32, 45, 39, 55), (32, 54, 39, 58), 35, 0.88),
    ), 3, ((22, 40), (39, 40))),
    "right": View(VECTORS["right"], 47, (
        Leg((30, 45), (30, 59), (23, 45, 33, 54), (23, 53, 33, 60), 30),
        Leg((36, 45), (36, 59), (32, 45, 42, 55), (32, 54, 42, 60), 36),
    ), 3, ((22, 40), (41, 39))),
    "up_right": View(VECTORS["up_right"], 47, (
        Leg((34, 45), (34, 59), (30, 45, 39, 55), (30, 54, 39, 60), 34),
        Leg((28, 45), (28, 57), (25, 45, 32, 54), (25, 53, 32, 58), 28, 0.88),
    ), 3, ((22, 40), (40, 40))),
    "up": View(VECTORS["up"], 47, (
        Leg((36, 45), (36, 59), (32, 45, 40, 54), (32, 53, 40, 60), 36),
        Leg((28, 45), (28, 59), (24, 45, 33, 54), (24, 53, 33, 60), 28),
    ), 3, ((22, 40), (45, 39)), edges=((19, 41, 24, 47),)),
    "up_left": View(VECTORS["up_left"], 47, (
        Leg((32, 45), (32, 59), (26, 45, 35, 55), (26, 54, 35, 60), 32),
        Leg((36, 45), (36, 57), (33, 45, 40, 54), (33, 53, 40, 58), 36, 0.88),
    ), 3, ((24, 40), (43, 40)), 1),
    "left": View(VECTORS["left"], 47, (
        Leg((35, 45), (35, 59), (31, 45, 42, 55), (31, 54, 42, 60), 35),
        Leg((28, 45), (28, 59), (23, 45, 33, 55), (23, 54, 33, 60), 28),
    ), 3, ((28, 40), (43, 40)), 1),
    "down_left": View(VECTORS["down_left"], 47, (
        Leg((33, 45), (33, 59), (30, 45, 39, 55), (30, 54, 39, 60), 33),
        Leg((28, 45), (28, 57), (25, 45, 32, 54), (25, 53, 32, 58), 28, 0.88),
    ), 3, ((25, 40), (42, 39)), 1),
}


def source_poses(actor):
    folder = ART / f"e3_{actor}"
    height = HEIGHTS[actor]
    poses = resident_standing_poses(CATALOG, actor, height, folder / "diagonals_source.png", DIAGONALS)
    if actor in REVISIONS:
        source, headings = REVISIONS[actor]
        for heading, (panel, bounds) in zip(headings, read_panels(folder / source, len(headings), 1), strict=True):
            poses[heading] = register_resident_panel(panel, bounds, height)
    return poses


if __name__ == "__main__":
    for actor, views in (("rui", RUI_VIEWS), ("sol", SOL_VIEWS), ("baltazar", BALTAZAR_VIEWS)):
        folder = ART / f"e3_{actor}"
        sources = [CATALOG / f"{actor}_directions_v2.png", folder / "diagonals_source.png"]
        if actor in REVISIONS:
            sources.append(folder / REVISIONS[actor][0])
        write_resident_stride(folder, actor, views, source_poses(actor), sources, width=1536 if actor == "rui" else 1152)
    write_resident_work(ART / "e3_rui_sol_baltazar", {
        "rui": (ART / "e3_rui/work_source.png", HEIGHTS["rui"], (0.38, 0.30, 0.27, 0.39)),
        "sol": (ART / "e3_sol/work_source.png", HEIGHTS["sol"], (0.37, 0.30, 0.33, 0.41)),
        "baltazar": (ART / "e3_baltazar/work_source.png", HEIGHTS["baltazar"], (0.35, 0.29, 0.31, 0.41)),
    })
