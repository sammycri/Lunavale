"""Register the new Bento drawings to the NPC's 48 px game scale."""

import hashlib
import json
from pathlib import Path

from PIL import Image

from compose_bento_walk import ENTRY_PHASE, ENTRY_TRAVEL, FIRST_CONTACT, OUTLINE, STANCE, TRAVEL, compose_walk
from compose_celia_turn_layers import LayerAtlas, empty


EVIDENCE = Path("docs/evidence/e3_bl025_bento01")
OUTPUT = Path("assets/art/e3_bento_review")
PIVOT = (32, 60)
HEADINGS = ("down_right", "down_left", "up_right", "up_left")
NPC_ART = Path("assets/art/npcs")
# Ground center measured between Bento's two boots in the original quadrants.
FORGE_PIVOTS_X = (355, 315, 355, 315)
FORGE_SECONDS = (0.32, 0.20, 0.11, 0.37)
STRIKE_POINT = (147, 360)
# The hammer passes over the steel plate. Keep the apron and tongs behind it.
ANVIL_OVERLAP = (4, 32, 23, 42)
# Register the ImageGen belt edit independently, preserving the accepted
# north-east view outside the apron and its accessories.
BELT_REPLACEMENT = (19, 34, 39, 49)


def read_panels(path, columns=2, rows=2):
    source = Image.open(path).convert("RGBA")
    for row in range(rows):
        for column in range(columns):
            panel = source.crop((column * source.width // columns, row * source.height // rows,
                                 (column + 1) * source.width // columns, (row + 1) * source.height // rows))
            yield normalize_alpha(panel)


def normalize_alpha(panel):
    panel.putalpha(panel.getchannel("A").point(lambda alpha: 255 if alpha >= 128 else 0))
    return panel, panel.getbbox()


def register(panel, bounds, pivot_x, scale):
    left, top, right, bottom = bounds
    crop = panel.crop(bounds)
    sprite = crop.resize((round((right - left) * scale), round((bottom - top) * scale)),
                         Image.Resampling.NEAREST)
    frame = empty()
    x = PIVOT[0] - round((pivot_x - left) * scale)
    y = PIVOT[1] - sprite.height
    assert x >= 0 and x + sprite.width <= frame.width and y >= 0
    frame.alpha_composite(sprite, (x, y))
    return frame


def feet_center(panel, bounds):
    bottom = bounds[3]
    # At roughly the ankle the span includes both boots even in a diagonal view.
    ankle_row = bottom - round((bottom - bounds[1]) * 0.077)
    row = panel.getchannel("A").crop((0, ankle_row, panel.width, ankle_row + 1)).getbbox()
    return (row[0] + row[2] - 1) / 2


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def standing_poses(cardinal_source, diagonal_source, rear_source, belt_source):
    geometry = json.loads((NPC_ART / "frame_rects.json").read_text(encoding="utf-8"))["bento"]
    cardinal = Image.open(cardinal_source).convert("RGBA")
    angles = {}
    for heading, ordered_frames in geometry["direction_frames"].items():
        index = ordered_frames[-1]
        x, y, width, height = geometry["frames"][index]
        panel, bounds = normalize_alpha(cardinal.crop((x, y, x + width, y + height)))
        angles[heading] = register(panel, bounds, geometry["pivots"][index][0], 48 / (bounds[3] - bounds[1]))
    diagonals = list(read_panels(diagonal_source))[:2] + list(read_panels(rear_source, rows=1))
    for heading, (panel, bounds) in zip(HEADINGS, diagonals, strict=True):
        angles[heading] = register(panel, bounds, feet_center(panel, bounds), 48 / (bounds[3] - bounds[1]))
    panel, bounds = next(read_panels(belt_source, rows=1))
    revision = register(panel, bounds, feet_center(panel, bounds), 48 / (bounds[3] - bounds[1]))
    angles["up_right"].paste(revision.crop(BELT_REPLACEMENT), BELT_REPLACEMENT[:2])
    return angles


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    diagonal_source = EVIDENCE / "diagonais_fonte.png"
    rear_source = EVIDENCE / "costas_fonte.png"
    belt_source = EVIDENCE / "cinto_fonte.png"
    cardinal_source = NPC_ART / "bento_directions_v3.png"
    forge_source = EVIDENCE / "bigorna_fonte.png"
    atlas = LayerAtlas(768)
    support_atlas = LayerAtlas(768)
    standing = standing_poses(cardinal_source, diagonal_source, rear_source, belt_source)
    idle = {heading: atlas.add(pose) for heading, pose in standing.items()}
    clips = {name: {} for name in ("walk", "stop", "start", "start_stop")}
    support = {name: {} for name in ("views", "stop", "start", "start_stop")}
    for heading, pose in standing.items():
        frames, layers = compose_walk(atlas, support_atlas, pose, heading)
        assert len(frames["start"]) == ENTRY_TRAVEL
        for name, values in frames.items():
            clips[name][heading] = values
        for name, values in layers.items():
            support[name][heading] = values

    frames = []
    scale = 48 / 512
    for index, ((panel, bounds), pivot_x, seconds) in enumerate(
        zip(read_panels(forge_source), FORGE_PIVOTS_X, FORGE_SECONDS, strict=True)
    ):
        pose = register(panel, bounds, pivot_x, scale)
        record = dict(atlas.add(pose), seconds=seconds)
        overlap = pose.crop(ANVIL_OVERLAP)
        if overlap.getbbox():
            foreground = empty()
            foreground.paste(overlap, ANVIL_OVERLAP[:2])
            record["over_anvil"] = atlas.add(foreground)
        if index == 2:
            record["contact"] = [round((STRIKE_POINT[0] - pivot_x) * scale),
                                 round((STRIKE_POINT[1] - bounds[3]) * scale)]
        frames.append(record)

    sprite = OUTPUT / "poses.png"
    support_path = OUTPUT / "apoios.png"
    size = atlas.save(sprite)
    support_size = support_atlas.save(support_path)
    plan = {"pivot": PIVOT, "native_height": 48, "idle": idle, **clips, "stride_pixels": TRAVEL, "forge": frames,
            "start_phase": ENTRY_PHASE, "first_contact": FIRST_CONTACT,
            "support": {**support, "atlas_size": support_size, "outline": OUTLINE,
                        "half_stride": STANCE, "protect_ground_contact": True, "shin_width": 6,
                        "ankle_height": 5, "use_source_sole_palette": True},
            "source_sha256": {path.name: digest(path) for path in
                              (cardinal_source, diagonal_source, rear_source, belt_source, forge_source)},
            "atlas_sha256": digest(sprite), "support_sha256": digest(support_path)}
    (OUTPUT / "bento.json").write_text(json.dumps(plan, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"Eight views of rest, start, walk and stop, four forge poses, atlas {size}, support atlas {support_size}.")


if __name__ == "__main__":
    main()
