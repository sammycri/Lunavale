"""Normalize Iara's original cardinals and new local sources for the E3 atlas."""

import json
from pathlib import Path

from PIL import Image

from compose_bento_preview import PIVOT, digest, feet_center, normalize_alpha, register
from compose_celia_turn_layers import LayerAtlas

ART = Path("assets/art/e3_iara")
NPC = Path("assets/art/npcs")
DIAGONALS = ("down_right", "down_left", "up_right", "up_left")
# Crop bounds are measured on the unchanged source PNGs.
DIAGONAL_REGIONS = ((220, 34, 513, 527), (786, 32, 1080, 529),
                    (232, 581, 521, 1101), (788, 582, 1076, 1102))
JOURNAL_REGIONS = ((206, 64, 463, 551), (755, 64, 1014, 551),
                   (201, 662, 465, 1154), (755, 662, 1017, 1154))
JOURNAL_SECONDS = (0.31, 0.29, 0.20, 0.35)
# State, time in seconds, and the grasping palm in the untouched source.
FISHING_FRAMES = (
    ("ready", 0.36, (355, 231)),
    ("windup", 0.24, (698, 154)),
    ("cast", 0.32, (1383, 187)),
    ("wait", 5.20, (353, 765)),
    ("reel", 0.57, (843, 748)),
    ("recover", 0.30, (1320, 775)),
)


def from_panels(path, regions, heights):
    source = Image.open(path).convert("RGBA")
    for region, height in zip(regions, heights, strict=True):
        panel, bounds = normalize_alpha(source.crop(region))
        yield register(panel, bounds, feet_center(panel, bounds), height / (bounds[3] - bounds[1]))


def source_poses():
    geometry = json.loads((NPC / "frame_rects.json").read_text(encoding="utf-8"))["iara"]
    cardinal = Image.open(NPC / "iara_directions_v2.png").convert("RGBA")
    angles = {}
    for heading, sequence in geometry["direction_frames"].items():
        index = geometry.get("idle_frames", {}).get(heading, sequence[-1])
        x, y, width, height = geometry["frames"][index]
        panel, bounds = normalize_alpha(cardinal.crop((x, y, x + width, y + height)))
        angles[heading] = register(panel, bounds, geometry["pivots"][index][0], 56 / geometry["source_height"])
    angles.update(zip(DIAGONALS, from_panels(ART / "diagonals_source.png", DIAGONAL_REGIONS, (54, 54, 54, 54)), strict=True))
    north, bounds = normalize_alpha(Image.open(ART / "north_source.png").convert("RGBA"))
    angles["up"] = register(north, bounds, feet_center(north, bounds), 54 / (bounds[3] - bounds[1]))
    return angles


def build_journal():
    source = ART / "notebook_source.png"
    atlas = LayerAtlas(208)
    cells = [dict(atlas.add(pose), seconds=seconds)
             for pose, seconds in zip(from_panels(source, JOURNAL_REGIONS, (54,) * 4), JOURNAL_SECONDS, strict=True)]
    sheet = ART / "journal.png"
    atlas.save(sheet)
    manifest = {"native_height": 56, "clips": {"iara": {"frames": cells, "duration": sum(JOURNAL_SECONDS)}},
                "source_sha256": digest(source), "atlas_sha256": digest(sheet)}
    (ART / "journal.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


def build_fishing():
    source = ART / "fishing_source.png"
    original = Image.open(source).convert("RGBA")
    atlas = LayerAtlas(300)
    cells = []
    scale = 56 / 437
    for index, (stage, seconds, hand) in enumerate(FISHING_FRAMES):
        x, y = index % 3 * 512, index // 3 * 512
        panel, bounds = normalize_alpha(original.crop((x, y, x + 512, y + 512)))
        pivot_x = feet_center(panel, bounds)
        sprite = register(panel, bounds, pivot_x, scale)
        left, top, _, bottom = bounds
        grip = (round((hand[0] - x - left) * scale) - round((pivot_x - left) * scale),
                round((hand[1] - y - top) * scale) - round((bottom - top) * scale))
        palm = sprite.getpixel((PIVOT[0] + grip[0], PIVOT[1] + grip[1]))
        assert palm[3] == 255 and palm[0] > palm[1] > palm[2], (stage, grip, palm)
        cells.append(dict(atlas.add(sprite), stage=stage, seconds=seconds, grip=grip))
    sheet = ART / "fishing.png"
    atlas.save(sheet)
    pack = {"frames": cells, "duration": sum(frame["seconds"] for frame in cells)}
    manifest = {"native_height": 56, "clips": {"iara_fishing": pack},
                "source_sha256": digest(source), "atlas_sha256": digest(sheet)}
    (ART / "fishing.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    build_journal()
    build_fishing()
