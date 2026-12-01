"""Compose Célia's three rear-view diagnostic strides from registered poses."""

import json
import math

from PIL import Image, ImageDraw

from compose_celia_east_support import EVIDENCE, FAR_LEATHER, NEAR_LEATHER, OUTLINE, PIVOT, STANCE_LENGTH, TRAVEL, hash_file

OUTPUT = EVIDENCE / "caminhada_costas01"
SOURCE = OUTPUT / "poses_fonte.png"
DIAGONAL = math.sqrt(0.5)
# Direction in screen coordinates and heel positions at first contact.
VIEWS = {
    "up": ((0.0, -1.0), (37, 48), (27, 48)),
    "up_right": ((DIAGONAL, -DIAGONAL), (41, 50), (33, 48)),
    "up_left": ((-DIAGONAL, -DIAGONAL), (30, 48), (23, 50)),
}
GROUND_BOOT = (
    "  ###  ",
    " #HLL# ",
    " #HLL# ",
    " #MLL# ",
    " #MLL# ",
    " #MLM# ",
    "  #### ",
)
LIFTED_BOOT = (
    "  ###  ",
    " #HL#  ",
    " #HLL# ",
    " #MLL# ",
    "  #LL# ",
    "   ##  ",
)

def cut_apron(pose):
    cloth = pose.copy()
    cloth.paste((0, 0, 0, 0), (0, 47, 64, 64))
    for y in range(47, 55):
        cream = [x for x in range(64) if is_apron(pose.getpixel((x, y)))]
        if not cream:
            break
        left, right = cream[0] - 1, cream[-1] + 2
        cloth.paste(pose.crop((left, y, right, y + 1)), (left, y))
    return cloth

def is_apron(pixel):
    red, green, blue, alpha = pixel
    return alpha > 0 and red > 132 and green > 102 and blue > 57

def project(distance, direction):
    return tuple(math.copysign(math.floor(abs(axis) * distance + 0.5), axis) for axis in direction)

def heel_placement(seed, direction, distance):
    within = distance % STANCE_LENGTH
    projected = project(distance, direction)
    stance_origin = project(distance - within, direction)
    return tuple(int(at - total + start) for at, total, start in zip(seed, projected, stance_origin))

def swing_placement(seed, direction, within):
    end = heel_placement(seed, direction, STANCE_LENGTH - 1)
    phase = (within + 1) / STANCE_LENGTH
    progress = phase * phase * (3 - 2 * phase)
    lift = math.sin(math.pi * phase) * 3
    return (round(end[0] + (seed[0] - end[0]) * progress),
            round(end[1] + (seed[1] - end[1]) * progress - lift))

def draw_leg(canvas, right_side, heel, toe_direction, planted, join_ankle=True):
    heel_x, heel_y = heel
    leather = NEAR_LEATHER if right_side else FAR_LEATHER
    highlight = (128, 75, 49, 255) if right_side else (89, 50, 34, 255)
    shade = (84, 46, 34, 255) if right_side else (44, 25, 22, 255)
    hip = (36 if right_side else 28, 49)
    ankle = (heel_x, heel_y - 4)
    if join_ankle:
        draw = ImageDraw.Draw(canvas)
        draw.line((hip, ankle), fill=OUTLINE, width=5)
        draw.line((hip, ankle), fill=leather, width=3)
    pattern = GROUND_BOOT if planted else LIFTED_BOOT
    colors = {"#": OUTLINE, "L": leather, "H": highlight, "M": shade}
    for row, span in enumerate(pattern):
        toe_offset = round(toe_direction * 3 * (1 - row / (len(pattern) - 1)))
        for column, pixel in enumerate(span):
            if pixel in colors:
                canvas.putpixel((heel_x + column - 3 + toe_offset, heel_y + row - len(pattern) + 1), colors[pixel])
    return [(heel_x + col - 3, heel_y) for col, pixel in enumerate(pattern[-1]) if pixel == "#"]

def compose(heading, poses, distance):
    direction, right_seed, left_seed = VIEWS[heading]
    right_supports = distance < STANCE_LENGTH
    within = distance % STANCE_LENGTH
    right_heel = heel_placement(right_seed, direction, distance) if right_supports else swing_placement(right_seed, direction, within)
    left_heel = swing_placement(left_seed, direction, within) if right_supports else heel_placement(left_seed, direction, distance)
    pose_index = distance * 4 // TRAVEL
    frame = Image.new("RGBA", (64, 64))
    right = (True, right_heel, right_supports)
    left = (False, left_heel, not right_supports)
    sole = []
    for side, heel, planted in sorted([right, left], key=lambda point: point[1][1]):
        span = draw_leg(frame, side, heel, direction[0], planted)
        if planted:
            sole = span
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
        "phase_starts": [distance / TRAVEL for distance in range(TRAVEL)],
        "sole_outline_rgba": OUTLINE,
        "diagnostic": True,
        "views": {},
    }
    for row, heading in enumerate(VIEWS):
        poses = [cut_apron(source.crop((phase*64, row*64, (phase+1)*64, (row+1)*64))) for phase in range(4)]
        frames = []
        for distance in range(TRAVEL):
            frame, sole, visible, pose = compose(heading, poses, distance)
            atlas.paste(frame, (distance * 64, row * 64))
            frames.append({
                "rect": [distance * 64, row * 64, 64, 64],
                "pivot": PIVOT,
                "alpha_xyxy": frame.getbbox(),
                "support": "right" if distance < STANCE_LENGTH else "left",
                "sole_pixels": sole,
                "visible_sole_pixels": visible,
                "torso_pose": pose,
            })
        record["views"][heading] = frames
    target = OUTPUT / "celia_costas_atlas.png"
    atlas.save(target)
    record.update(path=target.name, sha256=hash_file(target))
    (OUTPUT / "registro.json").write_text(json.dumps(record, indent=2) + "\n", encoding="utf-8")

if __name__ == "__main__":
    main()

