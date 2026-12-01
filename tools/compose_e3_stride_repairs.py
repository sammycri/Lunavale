"""Build registered strides for residents from their own directional idle artwork."""

import json
from dataclasses import dataclass
from math import pi, sin
from pathlib import Path
from statistics import median, median_low

from PIL import Image, ImageEnhance

from compose_bento_walk import STANCE, TRAVEL, VECTORS, easing, mix_heel, project
from compose_bento_preview import digest, feet_center, normalize_alpha, read_panels, register
from compose_celia_turn_layers import LayerAtlas
from compose_iara_preview import ART as IARA_ART, source_poses as iara_source_poses


SOURCE = Path("assets/art/motion_v3/catalog.json")
OUTPUT = Path("assets/art/e3_resident_stride")
PIVOT = (32, 60)
CANVAS = (64, 72)
FIRST_CONTACT = 6
START_PHASE = STANCE - FIRST_CONTACT
START_TRAVEL = 11


@dataclass(frozen=True)
class Leg:
    hip: tuple[int, int]
    heel: tuple[int, int]
    limb: tuple[int, int, int, int]
    boot: tuple[int, int, int, int]
    heel_in_source: int
    shade: float = 1.0


@dataclass(frozen=True)
class View:
    direction: tuple[float, float]
    torso_bottom: int
    legs: tuple[Leg, Leg]
    lift: int
    wrists: tuple[tuple[int, int], ...]
    lead: int = 0
    edges: tuple[tuple[int, int, int, int], ...] = ()
    hem: tuple[tuple[int, int], ...] = ()


VIEWS = {
    ("rony", "down"): View((0, 1), 45, (
        Leg((28, 44), (27, 59), (22, 44, 32, 54), (21, 53, 32, 60), 27),
        Leg((36, 44), (37, 59), (32, 44, 42, 54), (32, 53, 43, 60), 37),
    ), 3, ((15, 38), (47, 38))),
    ("clovis", "right"): View((1, 0), 43, (
        Leg((31, 42), (34, 59), (26, 42, 36, 53), (30, 52, 41, 60), 34),
        Leg((34, 41), (36, 56), (26, 42, 36, 53), (30, 52, 41, 60), 34, 0.76),
    ), 4, ((30, 36),)),
    ("clovis", "left"): View((-1, 0), 43, (
        Leg((33, 42), (30, 59), (27, 42, 38, 53), (21, 52, 33, 60), 28),
        Leg((29, 41), (28, 56), (27, 42, 38, 53), (21, 52, 33, 60), 28, 0.76),
    ), 4, ((32, 37),), 1),
    ("rony", "down_right"): View(VECTORS["down_right"], 45, (
        Leg((30, 44), (29, 59), (24, 44, 34, 54), (23, 53, 35, 60), 29),
        Leg((35, 44), (37, 57), (24, 44, 34, 54), (23, 53, 35, 60), 29, 0.86),
    ), 3, ((18, 38), (45, 35))),
    ("rony", "right"): View(VECTORS["right"], 44, (
        Leg((31, 43), (33, 59), (26, 43, 35, 53), (25, 52, 40, 60), 33),
        Leg((34, 43), (36, 56), (26, 43, 35, 53), (25, 52, 40, 60), 33, 0.82),
    ), 3, ((26, 38),)),
    ("rony", "up_right"): View(VECTORS["up_right"], 46, (
        Leg((35, 45), (36, 59), (31, 45, 40, 54), (30, 53, 43, 60), 36),
        Leg((27, 45), (24, 57), (22, 45, 31, 53), (21, 52, 30, 58), 26, 0.88),
    ), 3, ((42, 39), (19, 36))),
    ("rony", "up"): View(VECTORS["up"], 47, (
        Leg((36, 46), (35, 59), (32, 46, 41, 54), (31, 53, 42, 60), 35),
        Leg((27, 46), (26, 59), (21, 46, 31, 54), (20, 53, 31, 60), 26),
    ), 3, ((46, 39), (16, 39))),
    ("rony", "up_left"): View(VECTORS["up_left"], 46, (
        Leg((29, 45), (28, 59), (24, 45, 33, 54), (21, 53, 34, 60), 28),
        Leg((35, 45), (39, 57), (33, 45, 40, 54), (34, 52, 42, 58), 37, 0.86),
    ), 3, ((21, 39), (42, 35)), 1),
    ("rony", "left"): View(VECTORS["left"], 44, (
        Leg((32, 43), (30, 59), (28, 43, 37, 53), (24, 52, 38, 60), 30),
        Leg((30, 43), (27, 56), (28, 43, 37, 53), (24, 52, 38, 60), 30, 0.82),
    ), 3, ((35, 38),), 1),
    ("rony", "down_left"): View(VECTORS["down_left"], 46, (
        Leg((34, 45), (35, 59), (30, 45, 40, 54), (29, 53, 41, 60), 35),
        Leg((29, 45), (22, 57), (25, 45, 32, 53), (20, 51, 29, 58), 24, 0.86),
    ), 3, ((45, 39), (15, 37)), 1),
    ("clovis", "down"): View(VECTORS["down"], 43, (
        Leg((27, 36), (26, 59), (20, 36, 31, 53), (20, 52, 31, 60), 26),
        Leg((37, 36), (37, 59), (32, 36, 43, 53), (32, 52, 43, 60), 37),
    ), 4, ((15, 36), (47, 36))),
    ("clovis", "down_right"): View(VECTORS["down_right"], 43, (
        Leg((28, 38), (28, 59), (22, 38, 33, 53), (21, 52, 33, 60), 28),
        Leg((36, 38), (39, 57), (33, 38, 42, 53), (35, 52, 45, 58), 39, 0.86),
    ), 4, ((19, 36), (43, 35))),
    ("clovis", "up_right"): View(VECTORS["up_right"], 45, (
        Leg((33, 40), (33, 59), (29, 40, 40, 53), (28, 52, 43, 60), 33),
        Leg((27, 40), (22, 57), (21, 40, 30, 53), (20, 52, 29, 58), 25, 0.86),
    ), 4, ((40, 35), (20, 33))),
    ("clovis", "up"): View(VECTORS["up"], 42, (
        Leg((37, 37), (37, 59), (32, 37, 42, 53), (32, 52, 43, 60), 37),
        Leg((26, 37), (26, 59), (21, 37, 31, 53), (20, 52, 31, 60), 26),
    ), 4, ((47, 36), (16, 36))),
    ("clovis", "up_left"): View(VECTORS["up_left"], 45, (
        Leg((29, 40), (29, 59), (24, 40, 34, 53), (20, 52, 36, 60), 29),
        Leg((38, 40), (41, 57), (34, 40, 43, 53), (35, 52, 43, 58), 38, 0.86),
    ), 4, ((21, 35), (42, 33)), 1),
    ("clovis", "down_left"): View(VECTORS["down_left"], 44, (
        Leg((36, 38), (35, 59), (31, 38, 43, 53), (30, 52, 43, 60), 35),
        Leg((27, 38), (23, 57), (21, 38, 31, 53), (19, 52, 29, 58), 23, 0.86),
    ), 4, ((47, 36), (18, 33)), 1),
    ("iara", "down"): View(VECTORS["down"], 45, (
        Leg((30, 44), (30, 59), (27, 43, 33, 51), (27, 48, 33, 60), 30),
        Leg((36, 44), (36, 59), (33, 43, 39, 51), (33, 48, 39, 60), 36),
    ), 3, ((25, 41), (42, 41)), edges=((14, 45, 21, 48),)),
    ("iara", "down_right"): View(VECTORS["down_right"], 45, (
        Leg((28, 44), (28, 59), (25, 43, 31, 51), (24, 48, 31, 60), 28),
        Leg((33, 44), (35, 56), (31, 43, 37, 51), (31, 48, 38, 57), 34, 0.87),
    ), 3, ((23, 40), (37, 37)), edges=((14, 45, 20, 48),)),
    ("iara", "right"): View(VECTORS["right"], 45, (
        Leg((35, 44), (35, 59), (30, 44, 36, 51), (29, 49, 38, 60), 35),
        Leg((36, 44), (38, 56), (30, 44, 36, 51), (29, 49, 38, 60), 35, 0.76),
    ), 3, ((30, 40),), edges=((16, 45, 24, 48),)),
    ("iara", "up_right"): View(VECTORS["up_right"], 45, (
        Leg((34, 44), (34, 59), (32, 43, 38, 52), (31, 49, 40, 60), 34),
        Leg((28, 44), (22, 57), (25, 43, 31, 52), (25, 49, 31, 58), 28, 0.88),
    ), 3, ((39, 39),), edges=((17, 45, 25, 49),)),
    ("iara", "up"): View(VECTORS["up"], 48, (
        Leg((35, 47), (35, 59), (32, 45, 38, 52), (32, 49, 38, 60), 35),
        Leg((29, 47), (29, 59), (26, 45, 32, 52), (26, 49, 32, 60), 29),
    ), 3, ((40, 40), (22, 40))),
    ("iara", "up_left"): View(VECTORS["up_left"], 45, (
        Leg((29, 44), (29, 59), (25, 43, 33, 52), (24, 49, 33, 60), 29),
        Leg((35, 44), (41, 57), (33, 43, 39, 52), (33, 49, 39, 58), 35, 0.88),
    ), 3, ((23, 40),), 1, ((39, 45, 46, 49),)),
    ("iara", "left"): View(VECTORS["left"], 45, (
        Leg((29, 44), (28, 59), (27, 44, 34, 51), (21, 48, 32, 60), 28),
        Leg((28, 44), (25, 56), (27, 44, 34, 51), (21, 48, 32, 60), 28, 0.76),
    ), 3, ((33, 40),), 1, ((40, 45, 48, 49),)),
    ("iara", "down_left"): View(VECTORS["down_left"], 45, (
        Leg((35, 44), (35, 59), (32, 43, 39, 52), (31, 49, 39, 60), 35),
        Leg((29, 44), (25, 58), (26, 43, 32, 51), (24, 49, 31, 58), 28, 0.87),
    ), 3, ((27, 39), (39, 40)), 1, ((43, 45, 49, 48),)),
}


def registered_frame(record):
    source = Image.open(record["path"].removeprefix("res://")).convert("RGBA")
    rect = record["rect"]
    x, y, width, height = rect
    sprite = source.crop((x, y, x + width, y + height))
    sprite.putalpha(sprite.getchannel("A").point(lambda alpha: 255 if alpha >= 128 else 0))
    px, py = record["pivot"]
    shift_x, shift_y = record["registration_offset"]
    canvas = Image.new("RGBA", CANVAS)
    canvas.paste(sprite, (round(PIVOT[0] - px + shift_x), round(PIVOT[1] - py + shift_y)))
    return canvas


def contacts(view, index):
    side = int(index >= STANCE)
    distance = index % STANCE
    progress = distance / STANCE
    ground = STANCE / 2 - distance
    swing = -STANCE / 2 + STANCE * easing(progress)
    lift = round(view.lift * 4 * progress * (1 - progress))
    heels = []
    for slot, leg in enumerate(view.legs):
        x, y = leg.heel
        initial_x, initial_y = project(ground if slot == side else swing, view.direction)
        if view.direction[1]:
            y -= round(4 * abs(view.direction[1]))
        heels.append((x + initial_x, y + initial_y - (lift if slot != side else 0)))
    return heels, side


def tinted(layer, strength):
    if strength == 1.0:
        return layer
    dark = ImageEnhance.Brightness(layer).enhance(strength)
    dark.putalpha(layer.getchannel("A"))
    return dark


def draw_leg(canvas, spec, heel, limbs):
    shaft, boot = limbs
    hip_x, hip_y = spec.hip
    heel_x, heel_y = heel
    top = hip_y
    bottom = max(top + 3, heel_y - boot.height + 2)
    shape = shaft.resize((shaft.width, bottom - top + 1), Image.Resampling.NEAREST)
    # Shift the cross-section toward the grounded boot without squeezing it.
    # An extra overlap row keeps the original knee plate joined to the boot.
    foot_root_x = heel_x + spec.limb[0] - spec.heel_in_source
    source_root_x = hip_x - (spec.limb[2] - spec.limb[0]) // 2
    for row in range(shape.height):
        weight = row / (shape.height - 1)
        x, _ = mix_heel((source_root_x, 0), (foot_root_x, 0), weight)
        canvas.alpha_composite(shape.crop((0, row, shape.width, row + 1)), (x, top + row))
    canvas.alpha_composite(boot, (heel_x + spec.boot[0] - spec.heel_in_source, heel_y + 1 - boot.height))


def animated_torso(pose, view, phase, amplitude):
    torso = pose.crop((0, 0, CANVAS[0], view.torso_bottom))
    original = torso.copy()
    for side, (hand_x, hand_y) in enumerate(view.wrists):
        swing = sin(pi * phase / STANCE) * amplitude * (1 if side == 0 else -1)
        for y in range(hand_y - 5, min(hand_y + 5, view.torso_bottom)):
            for x in range(hand_x - 5, hand_x + 6):
                reach = max(0, 1 - abs(x - hand_x) / 6) * max(0, 1 - abs(y - hand_y) / 7)
                shift = round(swing * reach * 2)
                sample_x = x - round(shift * view.direction[0])
                sample_y = y - round(shift * view.direction[1])
                if 0 <= sample_y < torso.height:
                    torso.putpixel((x, y), original.getpixel((sample_x, sample_y)))
    # Let the cloth lift over the advancing knee while the waist stays registered.
    for side, (hem_x, hem_y) in enumerate(view.hem):
        advance = max(0.0, sin(pi * phase / STANCE) * (1 if side == 0 else -1)) * amplitude
        for y in range(hem_y, torso.height):
            for x in range(hem_x - 5, hem_x + 6):
                weight = (1 - abs(x - hem_x) / 6) * min(1.0, (y - hem_y + 1) / 3)
                if advance * weight >= 0.5:
                    lifted = original.getpixel((x, y + 1)) if y + 1 < torso.height else (0, 0, 0, 0)
                    torso.putpixel((x, y), lifted)
    if view.edges:
        extended = Image.new("RGBA", CANVAS)
        extended.alpha_composite(torso)
        for bounds in view.edges:
            extended.alpha_composite(pose.crop(bounds), bounds[:2])
        return extended
    return torso


def pack_pose(atlas, pose, view, limbs, heels, side, phase, amplitude=1.0, exact=None):
    image = Image.new("RGBA", CANVAS)
    torso = animated_torso(pose, view, phase, amplitude)
    support, free = (Image.new("RGBA", CANVAS) for _ in range(2))
    draw_leg(support, view.legs[side], heels[side], limbs[side])
    draw_leg(free, view.legs[1 - side], heels[1 - side], limbs[1 - side])
    order = sorted(range(2), key=lambda n: (heels[n][1], view.legs[n].shade))
    for member in order:
        image.alpha_composite(support if member == side else free)
    image.alpha_composite(torso)
    image = image if exact is None else exact
    ax, ay = heels[side]
    spec = view.legs[side]
    shaft, boot = limbs[side]
    row = boot.getbbox()[3] - 1
    y = ay + 1 - boot.height + row
    x = ax + spec.boot[0] - spec.heel_in_source
    sole = [(x + dx, y) for dx in range(boot.width) if boot.getpixel((dx, row))[3]]
    assert sole
    boot_layer = Image.new("RGBA", CANVAS)
    boot_layer.alpha_composite(boot, (x, ay + 1 - boot.height))
    hip_x, hip_y = spec.hip
    contact = [median_low([p[0] for p in sole]), y]
    layer = {"torso": atlas.add(torso), "swing": atlas.add(free), "boot": atlas.add(boot_layer),
             "shaft": atlas.add(shaft), "shaft_height": shaft.height, "boot_height": boot.height,
             "hip_left": hip_x - shaft.width // 2, "heel_left": ax + spec.limb[0] - spec.heel_in_source,
             "hip": [hip_x, hip_y], "ankle": [ax, ay + 1 - boot.height], "heel_y": ay,
             "foreground": order[-1] == side}
    return dict(atlas.add(image), foot=side ^ view.lead, sole=sole, layer=layer,
                visible_sole=sum(image.getpixel(p) == boot.getpixel((p[0] - x, row)) for p in sole),
                contact=contact)


def move(point, dx, dy):
    return point[0] + dx, point[1] + dy


def start_heels(view, distance, regular):
    foot_a, foot_b = (leg.heel for leg in view.legs)
    dx, dy = project(distance, view.direction)
    if distance < FIRST_CONTACT:
        next_support = contacts(view, STANCE)[0][1]
        tx, ty = project(FIRST_CONTACT, view.direction)
        target = move(next_support, tx, ty)
        progress = distance / FIRST_CONTACT
        swing = mix_heel(foot_b, target, easing(progress))
        return [move(foot_a, -dx, -dy), move(swing, -dx, -dy - round(2 * sin(pi * progress)))]
    progress = (distance - FIRST_CONTACT) / (START_TRAVEL - FIRST_CONTACT)
    return [mix_heel(move(foot_a, -dx, -dy - 1), regular[0], easing(progress)), regular[1]]


def stop_poses(atlas, pose, view, limbs, heels, side, phase):
    frames = []
    for free_weight, grounded_weight, arm_weight in ((0.67, 0.0, 0.64), (1.0, 0.0, 0.30), (1.0, 0.72, 0.10)):
        ending = [mix_heel(point, leg.heel, grounded_weight if slot == side else free_weight)
                  for slot, (point, leg) in enumerate(zip(heels, view.legs, strict=True))]
        if grounded_weight:
            ending[side] = move(ending[side], 0, -1)
        frames.append(pack_pose(atlas, pose, view, limbs, ending, side, phase, arm_weight))
    return frames


def compose_view(atlas, pose, view):
    limbs = [(tinted(pose.crop(leg.limb), leg.shade), tinted(pose.crop(leg.boot), leg.shade))
             for leg in view.legs]
    frames = {key: [] for key in ("walk", "start", "stop", "start_stop")}
    for index in range(TRAVEL):
        heels, side = contacts(view, index)
        frames["walk"].append(pack_pose(atlas, pose, view, limbs, heels, side, index))
        frames["stop"].append(stop_poses(atlas, pose, view, limbs, heels, side, index))
        traveled = index - START_PHASE
        if 0 <= traveled < START_TRAVEL:
            opening = start_heels(view, traveled, heels)
            frames["start"].append(pack_pose(atlas, pose, view, limbs, opening, side, index,
                                             easing(traveled / START_TRAVEL), exact=pose if traveled == 0 else None))
            frames["start_stop"].append(stop_poses(atlas, pose, view, limbs, opening, side, index))
    return dict(frames, lead=view.lead)


def write_resident_stride(folder, actor, views, poses, sources, *, width=896):
    atlas = LayerAtlas(width)
    frames = {heading: dict(compose_view(atlas, poses[heading], view), idle=atlas.add(poses[heading]))
              for heading, view in views.items()}
    sheet = folder / "poses.png"
    size = atlas.save(sheet)
    source_hashes = {"res://" + path.as_posix(): digest(path) for path in sources}
    plan = {"native_height": 56, "stride_pixels": TRAVEL, "start_phase": START_PHASE,
            "actors": {actor: frames}, "display_heights": {actor: 48.0}, "atlas_size": size,
            "sources": source_hashes, "atlas_sha256": digest(sheet)}
    (folder / "stride.json").write_text(json.dumps(plan, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"{actor}: {len(frames)} views, {TRAVEL * len(frames)} cycle poses, atlas {size}.")


def register_resident_panel(panel, bounds, height):
    return register(panel, bounds, feet_center(panel, bounds), height / (bounds[3] - bounds[1]))


def resident_standing_poses(catalog, actor, height, additions=None, headings=()):
    layout = json.loads((catalog / "frame_rects.json").read_text(encoding="utf-8"))[actor]
    original = Image.open(catalog / f"{actor}_directions_v2.png").convert("RGBA")
    poses = {}
    for heading, sequence in layout["direction_frames"].items():
        if heading in headings:
            continue
        index = layout.get("idle_frames", {}).get(heading, sequence[-1])
        x, y, width, length = layout["frames"][index]
        panel, bounds = normalize_alpha(original.crop((x, y, x + width, y + length)))
        poses[heading] = register_resident_panel(panel, bounds, height)
    if additions is not None:
        panels = read_panels(additions, columns=len(headings) // 2)
        for heading, (panel, bounds) in zip(headings, panels, strict=True):
            if heading is not None:
                poses[heading] = register_resident_panel(panel, bounds, height)
    return poses


def write_resident_work(folder, specifications, *, grids=None):
    grids = grids or {}
    atlas = LayerAtlas(192)
    clips = {}
    sources = {}
    for cue, (source, height, timings) in specifications.items():
        columns, rows = grids.get(cue, (2, 2))
        panels = list(read_panels(source, columns=columns, rows=rows))
        scale = height / median(bounds[3] - bounds[1] for _, bounds in panels)
        frames = []
        for (panel, bounds), seconds in zip(panels, timings, strict=True):
            pose = register(panel, bounds, feet_center(panel, bounds), scale)
            frames.append(dict(atlas.add(pose), seconds=seconds))
        clips[cue] = {"frames": frames, "duration": sum(timings)}
        sources[cue] = digest(source)
    sheet = folder / "work.png"
    atlas.save(sheet)
    manifest = {"native_height": 56, "clips": clips, "sources": sources, "atlas_sha256": digest(sheet)}
    (folder / "work.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    catalogue = json.loads(SOURCE.read_text(encoding="utf-8"))["actors"]
    atlas = LayerAtlas(2048)
    iara_poses = iara_source_poses()
    actors = {}
    source_hashes = {}
    for (id, heading), view in VIEWS.items():

        if id == "iara":
            pose = iara_poses[heading]
        else:
            original = catalogue[id]["states"]["idle"][heading]["frames"][0]
            pose = registered_frame(original)
            source_hashes[original["path"]] = digest(Path(original["path"].removeprefix("res://")))
        frames = compose_view(atlas, pose, view)
        if id == "iara":
            frames["idle"] = atlas.add(pose)
        actors.setdefault(id, {})[heading] = frames
    for path in (IARA_ART / "north_source.png", IARA_ART / "diagonals_source.png", Path("assets/art/npcs/iara_directions_v2.png")):
        source_hashes["res://" + path.as_posix()] = digest(path)
    sheet = OUTPUT / "poses.png"
    size = atlas.save(sheet)
    data = {"native_height": 56, "stride_pixels": TRAVEL, "start_phase": START_PHASE,
            "actors": actors, "display_heights": {"iara": 48.0}, "sources": source_hashes, "atlas_size": size, "atlas_sha256": digest(sheet)}
    (OUTPUT / "stride.json").write_text(json.dumps(data, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"{len(VIEWS)} stride views, {TRAVEL * len(VIEWS)} cycle poses, {START_TRAVEL * len(VIEWS)} start poses, atlas {size}.")


if __name__ == "__main__":
    main()
