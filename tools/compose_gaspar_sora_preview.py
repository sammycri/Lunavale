"""Build Gaspar's and Sora's directional and station animations."""

from pathlib import Path

from compose_bento_preview import read_panels
from compose_bento_walk import VECTORS
from compose_e3_stride_repairs import (
    Leg, View, register_resident_panel, resident_standing_poses, write_resident_stride, write_resident_work,
)


ART = Path("assets/art")
CATALOG = ART / "npcs"
HEIGHTS = {"gaspar": 52, "sora": 54}
DIAGONALS = ("down_right", "down_left", "up_right", "up_left")
REVISIONS = {
    "gaspar": ("south_northeast_source.png", 2, ("down", "up_right")),
    "sora": ("southeast_source.png", 1, ("down_right",)),
}

GASPAR_VIEWS = {
    "down": View(VECTORS["down"], 49, (
        Leg((28, 47), (28, 59), (23, 47, 32, 54), (23, 53, 32, 60), 28),
        Leg((36, 47), (36, 59), (32, 47, 41, 54), (32, 53, 41, 60), 36),
    ), 2, ((18, 39), (45, 39)), edges=((15, 47, 23, 53),)),
    "down_right": View(VECTORS["down_right"], 49, (
        Leg((29, 47), (29, 59), (22, 47, 34, 54), (22, 53, 34, 60), 29),
        Leg((38, 47), (38, 56), (33, 47, 44, 53), (33, 52, 44, 57), 38, 0.88),
    ), 2, ((18, 40), (45, 39))),
    "right": View(VECTORS["right"], 49, (
        Leg((30, 47), (30, 59), (24, 47, 34, 54), (24, 53, 34, 60), 30),
        Leg((37, 47), (37, 59), (33, 47, 42, 55), (33, 54, 42, 60), 37),
    ), 2, ((23, 42),), edges=((17, 41, 23, 50),)),
    "up_right": View(VECTORS["up_right"], 49, (
        Leg((34, 47), (34, 59), (28, 47, 41, 55), (28, 54, 41, 60), 34),
        Leg((26, 47), (26, 55), (22, 47, 32, 53), (22, 52, 32, 56), 26, 0.88),
    ), 2, ((20, 43), (42, 40)), edges=((40, 47, 46, 53),)),
    "up": View(VECTORS["up"], 49, (
        Leg((36, 47), (36, 59), (32, 47, 41, 54), (32, 53, 41, 60), 36),
        Leg((28, 47), (28, 59), (24, 47, 32, 54), (24, 53, 32, 60), 28),
    ), 2, ((19, 39), (46, 39)), edges=((40, 46, 48, 51),)),
    "up_left": View(VECTORS["up_left"], 49, (
        Leg((31, 47), (31, 59), (23, 47, 36, 55), (23, 54, 36, 60), 31),
        Leg((37, 47), (37, 56), (32, 47, 43, 53), (32, 52, 43, 57), 37, 0.88),
    ), 2, ((22, 41), (45, 40)), 1),
    "left": View(VECTORS["left"], 49, (
        Leg((34, 47), (34, 59), (29, 47, 41, 54), (29, 53, 41, 60), 34),
        Leg((27, 47), (27, 59), (23, 47, 32, 55), (23, 54, 32, 60), 27),
    ), 2, ((42, 41),), 1, edges=((39, 40, 46, 50),)),
    "down_left": View(VECTORS["down_left"], 49, (
        Leg((36, 47), (36, 59), (31, 47, 42, 54), (31, 53, 42, 60), 36),
        Leg((26, 47), (26, 56), (21, 47, 31, 54), (21, 53, 31, 57), 26, 0.88),
    ), 2, ((22, 41), (46, 39)), 1, edges=((44, 45, 48, 48),)),
}

SORA_VIEWS = {
    "down": View(VECTORS["down"], 50, (
        Leg((30, 48), (30, 59), (27, 48, 33, 54), (27, 53, 33, 60), 30),
        Leg((35, 48), (35, 59), (32, 48, 39, 54), (32, 53, 39, 60), 35),
    ), 3, ((20, 41), (43, 41)), edges=((21, 45, 28, 51), (39, 46, 46, 52)), hem=((30, 45), (35, 45))),
    "down_right": View(VECTORS["down_right"], 49, (
        Leg((30, 47), (30, 59), (25, 47, 34, 55), (25, 54, 34, 60), 30),
        Leg((34, 47), (34, 57), (32, 47, 38, 54), (32, 53, 38, 58), 34, 0.88),
    ), 3, ((22, 39), (43, 40)), edges=((21, 43, 28, 51), (37, 46, 42, 51)), hem=((30, 44), (34, 44))),
    "right": View(VECTORS["right"], 49, (
        Leg((30, 47), (30, 59), (24, 47, 34, 55), (24, 54, 34, 60), 30),
        Leg((36, 47), (36, 59), (33, 47, 41, 55), (33, 54, 41, 60), 36),
    ), 3, ((43, 37),), edges=((38, 44, 45, 50),), hem=((30, 44), (36, 44))),
    "up_right": View(VECTORS["up_right"], 50, (
        Leg((33, 48), (33, 59), (29, 48, 40, 55), (29, 54, 40, 60), 33),
        Leg((28, 48), (28, 57), (25, 48, 33, 54), (25, 53, 33, 58), 28, 0.88),
    ), 3, ((22, 40), (41, 42)), hem=((33, 45), (28, 45))),
    "up": View(VECTORS["up"], 50, (
        Leg((34, 48), (34, 59), (31, 48, 39, 55), (31, 54, 39, 60), 34),
        Leg((29, 48), (29, 57), (27, 48, 33, 54), (27, 53, 33, 58), 29, 0.88),
    ), 3, ((20, 40), (43, 42)), edges=((21, 45, 27, 51), (38, 45, 45, 51)), hem=((34, 45), (29, 45))),
    "up_left": View(VECTORS["up_left"], 49, (
        Leg((31, 47), (31, 59), (25, 47, 34, 55), (25, 54, 34, 60), 31),
        Leg((35, 47), (35, 57), (32, 47, 39, 54), (32, 53, 39, 58), 35, 0.88),
    ), 3, ((23, 43), (43, 38)), 1, hem=((31, 44), (35, 44))),
    "left": View(VECTORS["left"], 49, (
        Leg((34, 47), (34, 59), (29, 47, 40, 55), (29, 54, 40, 60), 34),
        Leg((27, 47), (27, 59), (23, 47, 32, 55), (23, 54, 32, 60), 27),
    ), 3, ((23, 42),), 1, edges=((20, 43, 27, 51),), hem=((34, 44), (27, 44))),
    "down_left": View(VECTORS["down_left"], 50, (
        Leg((32, 48), (32, 59), (29, 48, 38, 55), (29, 54, 38, 60), 32),
        Leg((28, 48), (28, 57), (25, 48, 32, 54), (25, 53, 32, 58), 28, 0.88),
    ), 3, ((21, 42), (44, 40)), 1, edges=((20, 43, 26, 52), (39, 44, 44, 52)), hem=((32, 45), (28, 45))),
}


def source_poses(actor):
    folder = ART / f"e3_{actor}"
    source = folder / "diagonals_source.png"
    height = HEIGHTS[actor]
    poses = resident_standing_poses(CATALOG, actor, height, source, DIAGONALS)
    correction, columns, headings = REVISIONS[actor]
    for heading, (panel, bounds) in zip(headings, read_panels(folder / correction, columns, 1), strict=True):
        poses[heading] = register_resident_panel(panel, bounds, height)
    return poses


if __name__ == "__main__":
    for actor, views in (("gaspar", GASPAR_VIEWS), ("sora", SORA_VIEWS)):
        folder = ART / f"e3_{actor}"
        sources = (CATALOG / f"{actor}_directions_v2.png", folder / "diagonals_source.png",
                   folder / REVISIONS[actor][0])
        write_resident_stride(folder, actor, views, source_poses(actor), sources, width=1152)
    write_resident_work(ART / "e3_gaspar_sora", {
        "gaspar": (ART / "e3_gaspar/work_net_source.png", HEIGHTS["gaspar"], (0.35, 0.26, 0.29, 0.38)),
        "sora": (ART / "e3_sora/work_source.png", HEIGHTS["sora"], (0.37, 0.26, 0.29, 0.39)),
        "sora_scope": (ART / "e3_sora/scope_source.png", HEIGHTS["sora"], (0.33, 0.26, 0.52, 0.31)),
    })
