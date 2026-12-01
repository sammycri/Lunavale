"""Compose Célia's southern and western diagnostic strides."""

import json

from PIL import Image, ImageDraw

from compose_celia_east_support import (
    EVIDENCE,
    FAR_LEATHER,
    NEAR_LEATHER,
    OUTLINE,
    PIVOT,
    STANCE_LENGTH,
    TRAVEL,
    hash_file,
    leg as draw_east_leg,
)
from compose_celia_rear_support import DIAGONAL, cut_apron, heel_placement, swing_placement

OUTPUT = EVIDENCE / "caminhada_frente01"
SOURCE = OUTPUT / "poses_fonte.png"
# Look direction and first-contact centers of the right and left heels.
VIEWS = {
    "down": ((0.0, 1.0), (25, 62), (38, 62)),
    "down_left": ((-DIAGONAL, DIAGONAL), (22, 60), (34, 62)),
    "left": ((-1.0, 0.0), (24, 57), (24, 60)),
}
GROUND_BOOT = (
    "  ###  ",
    " #ML#  ",
    " #HLL# ",
    " #HLL# ",
    " #MLL# ",
    " #LLLL#",
    "  #### ",
)
LIFTED_BOOT = (
    "  ###  ",
    " #HL#  ",
    " #HLL# ",
    "  #HL# ",
    "  #LL# ",
    "   ##  ",
)

def draw_front_leg(frame, heading, right_side, heel, planted, join_ankle=True):
    x, y = heel
    near = not right_side if heading == "down_left" else right_side
    leather = NEAR_LEATHER if near else FAR_LEATHER
    highlight = (129, 74, 43, 255) if near else (88, 51, 36, 255)
    shade = (82, 45, 28, 255) if near else (52, 30, 25, 255)
    hip = (26 if right_side else 37, 49)
    ankle = (x + 1, y - 4)
    if join_ankle:
        draw = ImageDraw.Draw(frame)
        draw.line((hip, ankle), fill=OUTLINE, width=5)
        draw.line((hip, ankle), fill=leather, width=3)
    pattern = GROUND_BOOT if planted else LIFTED_BOOT
    colors = {"#": OUTLINE, "L": leather, "H": highlight, "M": shade}
    for row, span in enumerate(pattern):
        toe_offset = round(2 * (1 - row / (len(pattern) - 1))) if heading == "down_left" else 0
        for column, pixel in enumerate(span):
            if pixel in colors:
                frame.putpixel((x + column - 3 + toe_offset, y + row - len(pattern) + 1), colors[pixel])
    return [(x + column - 3, y) for column, pixel in enumerate(pattern[-1]) if pixel == "#"]

def draw_west_leg(frame, right_side, heel, planted, join_ankle=True):
    x, y = heel
    reflected = Image.new("RGBA", (64, 64))
    draw_east_leg(reflected, not right_side, 63 - x, y, planted, join_ankle)
    frame.alpha_composite(reflected.transpose(Image.Transpose.FLIP_LEFT_RIGHT))
    return [(column, y) for column in range(x - 4, x + 4)]

def compose(heading, poses, distance):
    direction, right_seed, left_seed = VIEWS[heading]
    right_supports = distance < STANCE_LENGTH
    within = distance % STANCE_LENGTH
    right = (True, heel_placement(right_seed, direction, distance) if right_supports
             else swing_placement(right_seed, direction, within), right_supports)
    left = (False, swing_placement(left_seed, direction, within) if right_supports
            else heel_placement(left_seed, direction, distance), not right_supports)
    pose_index = distance * 4 // TRAVEL
    frame = Image.new("RGBA", (64, 64))
    sole = []
    for side, heel, planted in sorted([right, left], key=lambda point: point[1][1]):
        if heading == "left":
            span = draw_west_leg(frame, side, heel, planted)
        else:
            span = draw_front_leg(frame, heading, side, heel, planted)
        if planted:
            sole = span
    # West boots preserve the profile's original leather palette and outline.
    frame.alpha_composite(poses[pose_index])
    visible = [pixel for pixel in sole if frame.getpixel(pixel) == OUTLINE]
    return frame, sole, visible, pose_index

def main():
    source = Image.open(SOURCE).convert("RGBA")
    atlas = Image.new("RGBA", (64 * TRAVEL, 64 * len(VIEWS)))
    record = {
        "source": SOURCE.name,
        "source_sha256": hash_file(SOURCE),
        "pivot_travel_per_cycle": TRAVEL,
        "phase_starts": [distance/TRAVEL for distance in range(TRAVEL)],
        "sole_outline_rgba": OUTLINE,
        "diagnostic": True,
        "views": {},
    }
    for row, heading in enumerate(VIEWS):
        poses = [cut_apron(source.crop((phase*64, row*64, (phase+1)*64, (row+1)*64))) for phase in range(4)]
        frames = []
        for distance in range(TRAVEL):
            frame, sole, visible, pose = compose(heading, poses, distance)
            atlas.paste(frame, (distance*64, row*64))
            frames.append({
                "rect": [distance*64, row*64, 64, 64],
                "pivot": PIVOT,
                "alpha_xyxy": frame.getbbox(),
                "support": "right" if distance < STANCE_LENGTH else "left",
                "sole_pixels": sole,
                "visible_sole_pixels": visible,
                "torso_pose": pose,
            })
        record["views"][heading] = frames
    target = OUTPUT / "celia_frente_atlas.png"
    atlas.save(target)
    record.update(path=target.name, sha256=hash_file(target))
    (OUTPUT / "registro.json").write_text(json.dumps(record, indent=2) + "\n", encoding="utf-8")

if __name__ == "__main__":
    main()

