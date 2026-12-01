"""Build directional and work atlases for the two apiary residents."""

from pathlib import Path

from PIL import Image

from compose_bento_preview import normalize_alpha
from compose_bento_walk import VECTORS
from compose_e3_stride_repairs import (
    Leg, View, register_resident_panel, resident_standing_poses, write_resident_stride, write_resident_work,
)


ART = Path("assets/art")
CATALOG = ART / "npcs"
APIARY = ART / "e3_apiary"
CAIO_NORTHEAST = ART / "e3_caio" / "northeast_source.png"
HEADINGS = {
    "caio": ("down_right", "down_left", None, "up_right", "up_left", "up"),
    "ines": ("down_right", "down_left", "up_right", "up_left"),
}
HEIGHT = {"caio": 55, "ines": 53}
WORK_SECONDS = {
    "caio": (0.31, 0.28, 0.26, 0.40),
    "ines": (0.38, 0.31, 0.24, 0.49),
}

CAIO_VIEWS = {
    "down": View(VECTORS["down"], 45, (
        Leg((28, 44), (28, 59), (24, 44, 32, 54), (24, 53, 32, 60), 28),
        Leg((36, 44), (36, 59), (32, 44, 40, 54), (32, 53, 41, 60), 36),
    ), 3, ((18, 39), (45, 39)), edges=((36, 44, 42, 49),)),
    "down_right": View(VECTORS["down_right"], 45, (
        Leg((28, 44), (29, 59), (24, 44, 32, 54), (23, 53, 34, 60), 29),
        Leg((35, 44), (36, 56), (32, 44, 40, 53), (32, 51, 41, 57), 36, 0.86),
    ), 3, ((22, 40), (41, 39)), edges=((36, 44, 42, 49),)),
    "right": View(VECTORS["right"], 46, (
        Leg((30, 45), (31, 59), (24, 45, 35, 54), (24, 52, 36, 60), 31),
        Leg((34, 45), (34, 56), (24, 45, 35, 54), (24, 52, 36, 60), 31, 0.84),
    ), 3, ((26, 39),)),
    "up_right": View(VECTORS["up_right"], 46, (
        Leg((34, 45), (34, 59), (30, 45, 39, 54), (30, 53, 41, 60), 33),
        Leg((27, 45), (24, 57), (23, 45, 31, 54), (22, 52, 31, 58), 27, 0.86),
    ), 3, ((41, 39), (20, 39)), edges=((20, 44, 26, 48),)),
    "up": View(VECTORS["up"], 45, (
        Leg((35, 44), (35, 59), (31, 44, 40, 54), (31, 53, 41, 60), 35),
        Leg((27, 44), (28, 59), (23, 44, 32, 54), (23, 53, 32, 60), 28),
    ), 3, ((43, 39), (20, 39)), edges=((20, 44, 27, 49),)),
    "up_left": View(VECTORS["up_left"], 45, (
        Leg((29, 44), (29, 59), (24, 44, 33, 54), (22, 53, 34, 60), 29),
        Leg((36, 44), (39, 56), (32, 44, 40, 53), (33, 52, 40, 58), 36, 0.86),
    ), 3, ((21, 40), (42, 38)), 1, ((22, 44, 29, 49),)),
    "left": View(VECTORS["left"], 46, (
        Leg((34, 45), (33, 59), (29, 45, 40, 54), (27, 53, 41, 60), 33),
        Leg((29, 45), (28, 57), (29, 45, 40, 54), (27, 53, 41, 60), 33, 0.83),
    ), 3, ((38, 39),), 1, ((22, 44, 32, 50),)),
    "down_left": View(VECTORS["down_left"], 46, (
        Leg((35, 45), (35, 59), (32, 45, 40, 54), (30, 53, 40, 60), 35),
        Leg((29, 45), (26, 56), (24, 45, 32, 54), (22, 51, 32, 57), 27, 0.86),
    ), 3, ((43, 39), (23, 37)), 1, ((32, 44, 39, 49),)),
}

INES_VIEWS = {
    "down": View(VECTORS["down"], 49, (
        Leg((28, 48), (28, 59), (25, 48, 32, 54), (24, 53, 33, 60), 28),
        Leg((35, 48), (35, 59), (32, 48, 40, 54), (33, 52, 40, 58), 35),
    ), 2, ((22, 45), (40, 45))),
    "down_right": View(VECTORS["down_right"], 50, (
        Leg((28, 48), (30, 59), (25, 48, 33, 54), (24, 53, 34, 60), 30),
        Leg((34, 48), (36, 57), (32, 48, 40, 54), (33, 52, 41, 58), 36, 0.87),
    ), 2, ((24, 45), (41, 44))),
    "right": View(VECTORS["right"], 49, (
        Leg((33, 48), (35, 59), (31, 48, 40, 54), (30, 53, 41, 60), 35),
        Leg((30, 48), (30, 58), (31, 48, 40, 54), (30, 53, 41, 60), 35, 0.84),
    ), 2, ((23, 44),)),
    "up_right": View(VECTORS["up_right"], 50, (
        Leg((34, 48), (34, 59), (31, 48, 39, 55), (31, 53, 40, 60), 34),
        Leg((28, 48), (25, 58), (25, 48, 32, 54), (24, 52, 32, 58), 28, 0.86),
    ), 2, ((22, 45), (41, 44))),
    "up": View(VECTORS["up"], 49, (
        Leg((35, 48), (36, 59), (32, 48, 40, 53), (32, 51, 40, 57), 36),
        Leg((28, 48), (28, 59), (24, 48, 32, 54), (24, 53, 33, 60), 28),
    ), 2, ((22, 43), (42, 43))),
    "up_left": View(VECTORS["up_left"], 50, (
        Leg((29, 48), (29, 59), (24, 48, 33, 54), (24, 53, 34, 60), 29),
        Leg((35, 48), (39, 58), (33, 48, 39, 54), (33, 52, 40, 58), 36, 0.87),
    ), 2, ((23, 45), (41, 45)), 1),
    "left": View(VECTORS["left"], 49, (
        Leg((30, 48), (29, 59), (24, 48, 34, 54), (24, 53, 34, 60), 29),
        Leg((34, 48), (35, 57), (24, 48, 34, 54), (24, 53, 34, 60), 29, 0.84),
    ), 2, ((39, 44),), 1),
    "down_left": View(VECTORS["down_left"], 50, (
        Leg((34, 48), (34, 59), (31, 48, 39, 54), (31, 53, 40, 60), 34),
        Leg((29, 48), (25, 57), (25, 48, 32, 54), (24, 52, 32, 58), 28, 0.87),
    ), 2, ((22, 45), (41, 43)), 1),
}


def source_poses(actor):
    additions = ART / f"e3_{actor}" / "diagonals_source.png"
    height = HEIGHT[actor]
    poses = resident_standing_poses(CATALOG, actor, height, additions, HEADINGS[actor])
    if actor == "caio":
        panel, bounds = normalize_alpha(Image.open(CAIO_NORTHEAST).convert("RGBA"))
        poses["up_right"] = register_resident_panel(panel, bounds, height)
    return poses


if __name__ == "__main__":
    for actor, views in (("caio", CAIO_VIEWS), ("ines", INES_VIEWS)):
        folder = ART / f"e3_{actor}"
        sources = (CATALOG / f"{actor}_directions_v2.png", folder / "diagonals_source.png")
        if actor == "caio":
            sources += (CAIO_NORTHEAST,)
        write_resident_stride(folder, actor, views, source_poses(actor), sources, width=1200)
    write_resident_work(APIARY, {actor: (ART / f"e3_{actor}" / "work_source.png", HEIGHT[actor], timings)
                                  for actor, timings in WORK_SECONDS.items()})
