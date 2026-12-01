"""Build the southeast support study on the same 64 px actor canvas."""

import json
import math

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
    torso_poses,
)

SOURCE = EVIDENCE / "celia_se_piloto_atlas.png"
OUTPUT = EVIDENCE / "sudeste_sola02"
# Inclusive apron edges in the first rows where the original boots overlap.
SKIRT_ROWS = [
    (54, [(28, 40), (31, 34)]),
    (54, [(28, 39)]),
    (53, [(23, 40), (26, 40), (29, 34)]),
    (52, [(29, 40), (32, 40), (33, 38)]),
]
CONTACT = {True: (33, 62), False: (43, 60)}
SWING_KEYS = {
    True: [(0, 23, 51), (4, 22, 51), (8, 25, 54), (12, 29, 58), (14, 32, 60)],
    False: [(0, 33, 49), (4, 34, 47), (8, 36, 51), (12, 41, 56), (14, 43, 58)],
}
GROUND_BOOT = (
    " ###    ",
    " #HL#   ",
    " #HLL#  ",
    " #HLLL# ",
    " #MLLL# ",
    "  #LLLL#",
    "   #### ",
)
SWING_BOOT = (
    " ###    ",
    " #HH#   ",
    "  #HLL# ",
    "  #MLL# ",
    "   #LLL#",
    "    ### ",
)

def swing_at(near, distance):
    keys = SWING_KEYS[near]
    for (first, x0, y0), (last, x1, y1) in zip(keys, keys[1:]):
        if distance <= last:
            fraction = (distance - first) / (last - first)
            return round(x0 + (x1 - x0) * fraction), round(y0 + (y1 - y0) * fraction)
    return keys[-1][1:]

def draw_leg(frame, near, x, y, planted, join_ankle=True):
    leather = NEAR_LEATHER if near else FAR_LEATHER
    highlight = (127, 73, 47, 255) if near else (78, 44, 33, 255)
    shade = (82, 45, 32, 255) if near else (46, 25, 23, 255)
    hip_x = 28 if near else 36
    ankle = (x - 2, y - 4)
    if join_ankle:
        draw = ImageDraw.Draw(frame)
        draw.line(((hip_x, 50), ankle), fill=OUTLINE, width=5)
        draw.line(((hip_x, 50), ankle), fill=leather, width=3)
    pattern = GROUND_BOOT if planted else SWING_BOOT
    colors = {"#": OUTLINE, "L": leather, "H": highlight, "M": shade}
    for row, pixels in enumerate(pattern):
        for column, pixel in enumerate(pixels):
            if pixel in colors:
                frame.putpixel((x - 4 + column, y - len(pattern) + 1 + row), colors[pixel])
    return [(x - 4 + column, y) for column, pixel in enumerate(pattern[-1]) if pixel == "#"]

def compose(poses, distance):
    near_stance = distance < STANCE_LENGTH
    within = distance % STANCE_LENGTH
    # Quantize projected positions in one coordinate system across both stances.
    diagonal_scale = math.sqrt(2)
    projected = math.floor(distance / diagonal_scale + 0.5)
    stance_origin = math.floor((distance - within) / diagonal_scale + 0.5)
    offset = projected - stance_origin
    seed_x, seed_y = CONTACT[near_stance]
    planted = (seed_x - offset, seed_y - offset)
    swinging = swing_at(not near_stance, within)
    pose_index = min(3, distance * 4 // TRAVEL)
    frame = Image.new("RGBA", (64, 64))
    far_sole = draw_leg(frame, False, *(swinging if near_stance else planted), not near_stance)
    near_sole = draw_leg(frame, True, *(planted if near_stance else swinging), near_stance)
    frame.alpha_composite(poses[pose_index])
    sole = near_sole if near_stance else far_sole
    visible = [point for point in sole if frame.getpixel(point) == OUTLINE]
    return frame, sole, visible, pose_index

def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    atlas = Image.new("RGBA", (64 * TRAVEL, 64))
    poses = torso_poses(Image.open(SOURCE).convert("RGBA"), SKIRT_ROWS)
    frames = []
    for distance in range(TRAVEL):
        frame, sole, visible, pose = compose(poses, distance)
        atlas.paste(frame, (distance * 64, 0))
        frames.append({
            "rect": [distance * 64, 0, 64, 64],
            "pivot": PIVOT,
            "alpha_xyxy": frame.getbbox(),
            "support": "near" if distance < STANCE_LENGTH else "far",
            "sole_pixels": sole,
            "visible_sole_pixels": visible,
            "torso_pose": pose,
        })
    target = OUTPUT / "celia_sudeste_atlas.png"
    atlas.save(target)
    record = {
        "path": target.name,
        "sha256": hash_file(target),
        "source_sha256": hash_file(SOURCE),
        "source": "../celia_se_piloto_atlas.png",
        "heading": "down_right",
        "pivot_travel_per_cycle": TRAVEL,
        "phase_starts": [distance / TRAVEL for distance in range(TRAVEL)],
        "sole_outline_rgba": OUTLINE,
        "frames": frames,
        "diagnostic": True,
    }
    (OUTPUT / "registro.json").write_text(json.dumps(record, indent=2) + "\n", encoding="utf-8")

if __name__ == "__main__":
    main()

