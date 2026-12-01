"""Register Rony's log and Clóvis's inspection poses to their resident scale."""

import json
from pathlib import Path

from compose_bento_preview import digest, read_panels, register
from compose_celia_turn_layers import LayerAtlas, empty


EVIDENCE = Path("docs/evidence/e3_bl025_rony_clovis01")
OUTPUT = Path("assets/art/e3_resident_work")
NATIVE_HEIGHT = 56
# One scale per clip and a measured center between the two feet in each pose.
REGISTRATION = {
    "rony": (57 / 396, (356, 205, 356, 205), (0.28, 0.19, 0.31, 0.38)),
    "clovis": (56 / 492, (325, 277, 327, 275), (0.38, 0.24, 0.60, 0.37)),
}
RONY_OVERLAP = (39, 17, 57, 38)


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    atlas = LayerAtlas(256)
    clips, sources = {}, {}
    for id, (scale, centers, durations) in REGISTRATION.items():
        path = EVIDENCE / f"{id}_fonte.png"
        frames = []
        for (panel, bounds), center, seconds in zip(read_panels(path), centers, durations, strict=True):
            pose = register(panel, bounds, center, scale)
            frame = dict(atlas.add(pose), seconds=seconds)
            if id == "rony":
                overlap = empty()
                overlap.paste(pose.crop(RONY_OVERLAP), RONY_OVERLAP[:2])
                frame["over_table"] = atlas.add(overlap)
            frames.append(frame)
        clips[id] = {"frames": frames, "duration": sum(durations)}
        sources[id] = digest(path)
    atlas_path = OUTPUT / "poses.png"
    size = atlas.save(atlas_path)
    manifest = {"native_height": NATIVE_HEIGHT, "clips": clips,
                "source_sha256": sources, "atlas_sha256": digest(atlas_path)}
    (OUTPUT / "work.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(f"Two resident clips with four poses each, atlas {size}.")


if __name__ == "__main__":
    main()
