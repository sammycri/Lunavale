"""Draw Lunavale's two Abyss species at their runtime resolution."""

from pathlib import Path

from PIL import Image, ImageDraw


INK = "#1b1b29"
STONE_DARK = "#3d3443"
STONE = "#6a5b62"
STONE_LIT = "#9d8980"
STONE_EDGE = "#c1a890"
GOLD_DARK = "#70402f"
GOLD = "#bd7640"
GOLD_LIT = "#eac181"
GOLD_EDGE = "#f8deb0"
MOTH_INK = "#1c2733"
WING_DARK = "#354849"
WING = "#587260"
WING_LIT = "#8d9e68"
WING_EDGE = "#becb89"
SPORE = "#dfda9d"

CELL = 80
FOOT = (40, 62)
FRAMES = (
    "idle", "stride_high", "stride_low", "anticipation", "commitment",
    "strike", "recovery", "hurt", "fall", "collapse", "remains", "follow_through",
)


def polygon(draw, points, fill, edge=None):
    draw.polygon(points, fill=fill, outline=edge)


def pixels(draw, points, color):
    for point in points:
        draw.point(point, fill=color)


def borer_leg(draw, root, joint, foot, front):
    x, y = root
    jx, jy = joint
    fx, fy = foot
    polygon(draw, [
        (x - 3, y - 1), (x + 2, y - 3), (jx + 3, jy - 2), (jx + 2, jy + 2),
        (fx + 5, fy - 3), (fx + 4, fy), (fx - 4, fy), (jx - 3, jy + 2),
    ], STONE if front else STONE_DARK, INK)
    draw.line(((x, y - 1), (jx, jy - 1), (fx - 1, fy - 2), (fx + 2, fy - 2)),
              STONE_EDGE if front else STONE, 1)
    draw.point((jx + 1, jy), fill=GOLD)


def borer_fragments(draw, index):
    pieces = [
        ([(20, 56), (26, 51), (36, 54), (39, 59), (36, 63), (23, 63)], STONE),
        ([(36, 55), (44, 51), (51, 54), (53, 59), (49, 63), (37, 63)], STONE_DARK),
        ([(48, 58), (54, 54), (62, 56), (65, 60), (60, 62), (49, 62)], GOLD),
    ]
    for points, color in pieces:
        polygon(draw, points, color, INK)
    draw.line(((22, 57), (27, 54), (34, 55)), STONE_EDGE, 1)
    draw.line(((52, 58), (57, 57), (60, 59)), GOLD_EDGE, 1)
    for px, py in [(19, 60), (27, 49), (56, 53), (66, 58), (69, 62), (35, 64)]:
        dx = (index - 9) * (1 if px > 40 else -1)
        pixels(draw, [(px + dx, py), (px + dx + 1, py)], GOLD if px > 40 else STONE_LIT)


def quartz_borer(draw, index):
    if index in (9, 10):
        borer_fragments(draw, index)
        return

    pose = [
        (0, 0, 1, 0), (0, -2, 0, 1), (1, 1, 2, -1), (-4, -2, -4, 0),
        (-5, 1, -6, 3), (5, 0, 8, 3), (0, 3, 2, 0), (-3, 2, -2, -1),
        (-4, 6, -2, 4), (0, 0, 0, 0), (0, 0, 0, 0), (3, 1, 7, 3),
    ]
    dx, dy, extend, step = pose[index]
    x = FOOT[0] + dx
    y = FOOT[1] - 14 + dy
    planted = index in (3, 4, 5, 8, 11)
    foot_step = 0 if planted else step
    borer_leg(draw, (x - 9, y - 1), (25, 48), (19, 55), False)
    borer_leg(draw, (x + 6, y), (48, 47), (53, 52), False)
    borer_leg(draw, (x - 11, y + 3), (25, 56), (16 - foot_step, 60), False)
    borer_leg(draw, (x - 4, y + 6), (32 - foot_step, 59), (25 - foot_step, 63), True)
    borer_leg(draw, (x + 11, y + 4), (49 + foot_step, 57), (53 + foot_step, 62), True)
    if planted:
        draw.line(((18, 61), (16, 63)), STONE_LIT, 1)
        draw.line(((55, 62), (57, 63)), STONE_LIT, 1)

    def core(points, fill, edge=None):
        polygon(draw, [(x + u, y + v) for u, v in points], fill, edge)

    core([(-19, 0), (-17, -8), (-10, -13), (0, -14), (9, -10), (14, -3),
          (12, 5), (6, 9), (-6, 10), (-16, 6)], STONE_DARK, INK)
    core([(-18, -1), (-16, -8), (-8, -13), (1, -13), (8, -9), (12, -5),
          (4, -1), (-1, 5), (-11, 6)], STONE, INK)
    core([(-16, -6), (-8, -12), (1, -12), (7, -9), (1, -6), (-7, -7), (-13, -2)],
         STONE_LIT)
    core([(-16, -6), (-8, -12), (-6, -11), (-11, -8), (-11, -5), (-15, -3)], STONE_EDGE)
    core([(-13, -1), (-7, -6), (0, -5), (2, -2), (-2, 1), (-9, 2)], "#75686d", STONE_DARK)
    core([(-10, 7), (-6, 5), (-4, 7), (2, 5), (5, 6), (2, 8), (-7, 9)], "#4c414d")
    core([(3, -7), (8, -11), (15, -9), (18, -4), (16, 4), (10, 6), (4, 2)], "#49434e", INK)
    core([(6, -7), (10, -10), (14, -9), (17, -6), (11, -5)], STONE_LIT)
    core([(8, -4), (13, -6), (15, -3), (12, -1), (9, -1)], "#397975", INK)
    draw.point((x + 12, y - 4), fill="#a2d9c5")
    draw.point((x + 13, y - 3), fill="#65a997" if index != 7 else GOLD_EDGE)
    core([(-13, -10), (-12, -14), (-8, -17), (-5, -12), (-8, -9)], GOLD_DARK, INK)
    core([(-12, -13), (-8, -16), (-8, -12), (-11, -10)], GOLD_LIT)
    core([(-3, -12), (0, -16), (3, -14), (3, -11), (0, -10)], GOLD, INK)
    pixels(draw, [(x - 11, y - 6), (x - 7, y - 9), (x - 5, y - 9), (x - 2, y - 7),
                  (x - 12, y + 2), (x - 8, y + 4), (x + 4, y - 3)], STONE_EDGE)

    root = 50 + dx
    tip = 65 + extend
    qy = 47 + dy
    if index == 8:
        tip = 57
        qy = 54
    polygon(draw, [(root, qy - 6), (root + 6, qy - 7), (tip, qy - 2),
                   (tip + 3, qy), (tip, qy + 3), (root + 5, qy + 7), (root, qy + 4)],
            GOLD_DARK, INK)
    polygon(draw, [(root + 1, qy - 5), (root + 6, qy - 6), (tip + 2, qy),
                   (tip - 2, qy + 2), (root + 4, qy + 5), (root + 1, qy + 3)],
            GOLD, None)
    polygon(draw, [(root + 3, qy - 5), (root + 6, qy - 5), (tip + 1, qy),
                   (tip - 3, qy), (root + 3, qy + 1)], GOLD_LIT)
    for band in range(root + (7 if index == 11 else 5), tip - 2, 5):
        draw.line(((band, qy - 4), (band - 2, qy - 1), (band + 1, qy + 2)), GOLD_DARK, 1)
        draw.point((band + 1, qy - 3), fill=GOLD_EDGE)
    if index in (4, 5):
        pixels(draw, [(tip - 5, qy - 6), (tip + 1, qy - 5), (tip + 4, qy - 1),
                      (tip, qy + 5), (tip - 7, qy + 5)], GOLD_EDGE)
    elif index == 11:
        pixels(draw, [(tip - 4, qy - 8), (tip - 2, qy - 7), (tip + 4, qy - 6),
                      (tip + 2, qy + 7), (tip - 8, qy + 8)], GOLD_LIT)


WING_OUTLINE = [
    (1, 0), (7, -10), (16, -18), (25, -23), (29, -20), (29, -15), (25, -8),
    (21, -4), (23, -1), (22, 3), (19, 7), (15, 8), (10, 6), (5, 6),
]


def moth_wing(draw, origin, side, span, rise, slope, charging):
    x, y = origin

    def at(point):
        u, v = point
        return x + round(u * span * side), y + round(v * rise + slope * u)

    def patch(points, fill, edge=None):
        polygon(draw, [at(point) for point in points], fill, edge)

    patch(WING_OUTLINE, WING_DARK, MOTH_INK)
    patch([(3, 0), (8, -10), (17, -17), (25, -21), (28, -18),
           (26, -12), (22, -6), (11, 0), (8, 4)], WING)
    patch([(8, -9), (16, -17), (25, -21), (28, -18), (26, -15),
           (21, -14), (17, -10), (12, -7)], WING_LIT)
    patch([(9, 0), (15, -2), (21, -5), (20, -1), (21, 1),
           (18, 6), (14, 7), (9, 3)], WING)
    patch([(13, 1), (17, -2), (20, 1), (18, 5), (15, 5)], WING_LIT, WING_DARK)
    patch([(19, -12), (22, -16), (26, -16), (27, -13),
           (24, -10), (21, -9)], SPORE if charging else WING_EDGE, WING_DARK)
    pixels(draw, [at(point) for point in ((24, -14), (22, -12), (25, -17), (18, 3), (15, 4))], SPORE)
    draw.line([at(point) for point in ((4, 1), (10, -2), (15, -8), (18, -10), (20, -13))],
              WING_DARK, 1)
    pixels(draw, [at(point) for point in ((28, -18), (28, -16), (20, -7), (13, -4), (10, -7),
                                        (17, 7), (19, 5), (7, 3))], WING_EDGE)


def spore_moth(draw, index):
    span, rise, tilt, lift = [
        (0.87, 0.71, -0.11, 0), (1.0, 1.0, -0.10, -1), (0.93, 0.62, 0.36, 1),
        (0.71, 0.89, -0.26, -1), (0.61, 0.97, -0.35, -1), (1.06, 0.85, 0.03, 0),
        (0.83, 0.47, 0.39, 1), (0.81, 0.59, 0.16, 2),
        (0.94, 0.49, 0.25, 5), (0.91, 0.33, 0.18, 9), (0.83, 0.25, 0.12, 10),
        (0.97, 0.57, 0.27, 0),
    ][index]
    x = FOOT[0] + (2 if index in (6, 7, 8) else 0)
    y = FOOT[1] - 14 + lift
    if index == 8:
        moth_wing(draw, (x - 3, y), -1, span, rise, tilt, False)
        moth_wing(draw, (x + 1, y - 4), 1, 0.84, 0.69, -0.16, False)
    else:
        moth_wing(draw, (x - 2, y - 1), -1, span * 0.87, rise, tilt, index in (3, 4, 5))
        moth_wing(draw, (x + 2, y), 1, span, rise, tilt, index in (3, 4, 5))
    polygon(draw, [(x - 5, y - 5), (x + 5, y - 4), (x + 6, y + 3),
                   (x + 3, y + 9), (x - 1, y + 11), (x - 3, y + 8),
                   (x - 5, y + 4)], "#52664e", MOTH_INK)
    draw.line(((x - 3, y + 2), (x + 4, y + 3)), "#94a377", 1)
    draw.line(((x - 2, y + 6), (x + 3, y + 6)), "#7f936f", 1)
    polygon(draw, [(x - 5, y - 2), (x - 4, y - 8), (x + 1, y - 10), (x + 6, y - 8),
                   (x + 8, y - 4), (x + 5, y), (x - 1, y + 1)], "#9a9b71", MOTH_INK)
    polygon(draw, [(x - 3, y - 6), (x, y - 9), (x + 4, y - 8), (x + 5, y - 5),
                   (x + 2, y - 4), (x - 2, y - 3)], "#c0bc89")
    living = index < 8 or index == 11
    eye = MOTH_INK if living else WING_DARK
    if living:
        draw.line(((x + 2, y - 9), (x + 4, y - 13), (x + 8, y - 15)), WING_EDGE, 1)
        draw.line(((x + 5, y - 8), (x + 8, y - 11), (x + 12, y - 11)), WING_EDGE, 1)
    pixels(draw, [(x + 5, y - 5), (x + 6, y - 5), (x, y - 5)], eye)
    if index in (4, 5, 8, 9, 10, 11):
        reach = {4: 5, 5: 12, 8: 5, 9: 10, 10: 15, 11: 16}[index]
        pixels(draw, [(x + reach, y - 16), (x - reach - 7, y - 13), (x - reach, y + 12),
                      (x + reach + 3, y + 10)], SPORE)


def render(painter, name):
    atlas = Image.new("RGBA", (CELL * 3, CELL * 4))
    for index in range(len(FRAMES)):
        frame = Image.new("RGBA", (CELL, CELL))
        painter(ImageDraw.Draw(frame), index)
        atlas.paste(frame, ((index % 3) * CELL, (index // 3) * CELL))
    atlas.save(Path(__file__).parent / f"{name}_poses.png", optimize=True)


if __name__ == "__main__":
    render(quartz_borer, "quartz_borer")
    render(spore_moth, "spore_moth")
