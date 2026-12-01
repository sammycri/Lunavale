"""Read-only source inventory; writes diagnostic boards, never game sprites."""
from pathlib import Path
from copy import deepcopy
import hashlib
import json
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").is_file())
assert not (HERE / "sources.json").exists(), "Preserve previous observations."
catalogs = [f"assets/art/motion_v{v}/{name}.json" for v, name in
            [(3, "catalog"), (3, "actions"), (4, "catalog"), (5, "catalog")]]
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
watched = {p: sha(ROOT / p) for p in catalogs + ["scripts/actor_motion_catalog.gd", "project.godot"]}
actors = {}
owners = {}
for path in catalogs:
    raw = json.loads((ROOT / path).read_text(encoding="utf-8-sig"))
    for actor_id, addition in raw.get("actors", {}).items():
        if actor_id not in actors:
            actors[actor_id] = deepcopy(addition)
        else:
            for state, views in addition.get("states", {}).items():
                actors[actor_id].setdefault("states", {}).setdefault(state, {}).update(deepcopy(views))
        if actor_id == "hero":
            for state, views in addition.get("states", {}).items():
                for direction in views:
                    owners[state, direction] = path

hero = actors["hero"]
result = {"scope": "Literal catalog resolution and registered source boards only. No stop route, timing, anatomy, Main, controller, input or publication acceptance.",
          "catalog_order": catalogs, "directions": {}, "new_game_pixels": 0, "engine_calls": 0}
for direction in ["up_right", "up_left", "down_right", "down_left"]:
    board = Image.new("RGB", (8 * 80, 3 * 108), "#1b3029")
    draw = ImageDraw.Draw(board)
    record = {"states": {}, "sources": []}
    for row, state in enumerate(["run", "walk", "idle"]):
        clip = deepcopy(hero["states"][state][direction])
        record["states"][state] = {"owner": owners[state, direction], "clip": clip}
        assert len(clip["frames"]) <= 8
        for index, frame in enumerate(clip["frames"]):
            path = frame.get("path", clip.get("path"))
            relative = path.removeprefix("res://")
            watched.setdefault(relative, sha(ROOT / relative))
            rect = frame.get("rect", [0, 0, 64, 64])
            pivot = frame.get("pivot", hero["pivot"])
            registration = frame.get("registration_offset", [0, 0])
            image = Image.open(ROOT / relative).convert("RGBA").crop(
                (rect[0], rect[1], rect[0] + rect[2], rect[1] + rect[3]))
            x, y = index * 80, row * 108
            feet = (x + 40, y + 98)
            placement = (feet[0] - pivot[0] + registration[0], feet[1] - pivot[1] + registration[1])
            assert all(float(v).is_integer() for v in placement), "Do not invent subpixel CPU placement."
            board.paste(image, tuple(int(v) for v in placement), image)
            draw.text((x + 2, y + 2), f"{state} {index}", fill="#ead7a8")
            draw.text((x + 2, y + 15), f"reg{registration}", fill="#b9c9ad")
            draw.line((x + 2, feet[1], x + 77, feet[1]), fill="#426049")
            record["sources"].append({"state": state, "index": index, "path": relative,
                                      "sha256": watched[relative], "rect": rect, "pivot": pivot,
                                      "registration_offset": registration, "literal_frame": frame})
    board.save(HERE / f"{direction}_native_1x.png")
    board.resize((board.width * 3, board.height * 3), Image.Resampling.NEAREST).save(HERE / f"{direction}_native_3x.png")
    result["directions"][direction] = record

assert all(sha(ROOT / path) == digest for path, digest in watched.items())
result["sources_before_after"] = watched
result["sources_stable"] = True
result["cpu_native_only"] = True
(HERE / "sources.json").write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(json.dumps({"directions": len(result["directions"]), "source_frames": sum(len(x["sources"]) for x in result["directions"].values()), "watched": len(watched), "stable": True}))
