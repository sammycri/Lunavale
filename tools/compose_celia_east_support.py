"""Compose the diagnostic east cycle on the production character's 64 px grid."""

import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw

EVIDENCE = Path("docs/evidence/e3_bl025_celia_diagonal01")
SOURCE = EVIDENCE / "leste_apoio01/celia_leste_atlas.png"
OUTPUT = EVIDENCE / "leste_sola02"
PIVOT = (32, 60)
TRAVEL = 30
STANCE_LENGTH = 15
START_SOLE = 40
OUTLINE = (19, 9, 8, 255)
NEAR_LEATHER = (109, 61, 39, 255)
FAR_LEATHER = (61, 34, 28, 255)
PHASE_POSES = [(0, 0), (6, 1), (15, 2), (19, 3), (25, 4)]
# Inclusive skirt spans below the last intact row in each torso pose.
SKIRT_ROWS = [
    (52, [(26, 41), (28, 41), (31, 38), (32, 35)]),
    (50, [(24, 41), (26, 41), (26, 40), (29, 37)]),
    (50, [(24, 43), (25, 43), (26, 43), (26, 42), (29, 39), (32, 38)]),
    (52, [(25, 42), (27, 41), (29, 37)]),
    (52, [(25, 38), (26, 38)]),
]
# X of the shoe's reference sole midpoint and Y of its bottom silhouette.
SWING_KEYS = [(0, 23, 57), (3, 25, 53), (7, 32, 52), (11, 38, 55), (14, 41, 58)]
# Templates specify outlines and leather clusters on the same 11 × 7 anchor.
NEAR_BOOT = (
    " ###       ",
    " #HL#      ",
    " #HL#      ",
    " #HLL###   ",
    " #MLLLLM## ",
    " #MMLLLLLL#",
    "  ######## ",
)
FAR_BOOT = (
    " ###       ",
    " #ML#      ",
    " #ML#      ",
    " #MLL##    ",
    " #MMLLL### ",
    " #MMLLLLLL#",
    "  ######## ",
)
LIFTED_BOOT = (
    " ###       ",
    " #HH#      ",
    "  #H###    ",
    "  #HLLM### ",
    "   #MMLLLL#",
    "   ####### ",
    "           ",
)

def hash_file(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def torso_poses(sheet, skirt_rows=SKIRT_ROWS):
    poses = []
    for index, (first, spans) in enumerate(skirt_rows):
        pose = sheet.crop((index * 64, 0, (index + 1) * 64, 64))
        lower = pose.crop((0, first, 64, 64))
        pose.paste((0, 0, 0, 0), (0, first, 64, 64))
        for row, (left, right) in enumerate(spans):
            strip = lower.crop((left, row, right + 1, row + 1))
            pose.paste(strip, (left, first + row))
        poses.append(pose)
    return poses

def swing_at(distance):
    for (first, x0, y0), (last, x1, y1) in zip(SWING_KEYS, SWING_KEYS[1:]):
        if distance <= last:
            progress = (distance - first) / (last - first)
            return round(x0 + (x1 - x0) * progress), round(y0 + (y1 - y0) * progress)
    return SWING_KEYS[-1][1:]

def make_boot(pattern, leather, high, mid):
    texture = Image.new("RGBA", (11, 7))
    colors = {"#": OUTLINE, "L": leather, "H": high, "M": mid}
    for y, row in enumerate(pattern):
        for x, symbol in enumerate(row):
            if symbol in colors:
                texture.putpixel((x, y), colors[symbol])
    return texture

def leg(frame, near, x, y, planted, join_ankle=True):
    leather = NEAR_LEATHER if near else FAR_LEATHER
    high = (132, 77, 47, 255) if near else (77, 44, 36, 255)
    mid = (82, 45, 32, 255) if near else (48, 26, 24, 255)
    ank_x, ank_y = x - 3, y - 4
    hip_x = 36 if near else 31
    if join_ankle:
        draw = ImageDraw.Draw(frame)
        draw.line((hip_x, 51, ank_x, ank_y), fill=OUTLINE, width=5)
        draw.line((hip_x, 51, ank_x, ank_y), fill=leather, width=3)
    if planted:
        boot = make_boot(NEAR_BOOT if near else FAR_BOOT, leather, high, mid)
    else:
        boot = make_boot(LIFTED_BOOT, leather, high, mid)
    foot_top = y - (6 if planted else 5)
    frame.alpha_composite(boot, (x - 5, foot_top))

def compose(poses, distance):
    near_stance = distance < STANCE_LENGTH
    within = distance % STANCE_LENGTH
    planted = (START_SOLE - within, 59)
    swung = swing_at(within)
    pose = max(i for point, i in PHASE_POSES if point <= distance)
    frame = Image.new("RGBA", (64, 64))
    leg(frame, False, *(swung if near_stance else planted), not near_stance)
    leg(frame, True, *(planted if near_stance else swung), near_stance)
    frame.alpha_composite(poses[pose])
    return frame, planted, pose

def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    atlas = Image.new("RGBA", (64 * TRAVEL, 64))
    poses = torso_poses(Image.open(SOURCE).convert("RGBA"))
    frames = []
    for distance in range(TRAVEL):
        frame, (sole_x, sole_y), pose = compose(poses, distance)
        atlas.paste(frame, (distance * 64, 0))
        frames.append({
            "rect": [distance * 64, 0, 64, 64],
            "pivot": PIVOT,
            "alpha_xyxy": frame.getbbox(),
            "support": "near" if distance < STANCE_LENGTH else "far",
            "sole_center": [sole_x, sole_y],
            "torso_pose": pose,
        })
    target = OUTPUT / "celia_leste_atlas.png"
    atlas.save(target)
    record = {
        "path": target.name,
        "sha256": hash_file(target),
        "source_sha256": hash_file(SOURCE),
        "source": "../leste_apoio01/celia_leste_atlas.png",
        "heading": "right",
        "pivot_travel_per_cycle": TRAVEL,
        "phase_starts": [distance / TRAVEL for distance in range(TRAVEL)],
        "frames": frames,
        "diagnostic": True,
    }
    (OUTPUT / "registro.json").write_text(json.dumps(record, indent=2) + "\n", encoding="utf-8")

if __name__ == "__main__":
    main()

