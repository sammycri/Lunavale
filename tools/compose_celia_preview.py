"""Package the eight-direction Célia candidate for its own review save."""

import json
from math import cos, hypot, pi, sin, tau
from pathlib import Path

from PIL import Image

import compose_celia_diagonal_support as diagonal
import compose_celia_east_support as east
import compose_celia_front_support as front
import compose_celia_rear_support as rear
from compose_celia_east_support import EVIDENCE, TRAVEL, hash_file
from compose_celia_turn_layers import LayerAtlas, draw_walking_frame, empty, walking_parts

OUTPUT = Path("assets/art/e3_celia_motion")
# Source poses with a readable free wrist and a hem that exposes both supports.
NEUTRAL_FRAMES = {"down_right": 23, "up_right": 8, "down_left": 8}
# Free hand, basket, and projected swing of the free wrist in each view.
UPPER_BODY_GUIDES = {
    "right": ((32, 43), (41, 38), (2.6, -0.85)),
    "down_right": ((27, 43), (41, 38), (1.45, 1.65)),
    "up": ((42, 37), (21, 38), (0.8, -1.9)),
    "up_right": ((41, 39), (22, 37), (2.3, -1.4)),
    "up_left": ((42, 39), (23, 40), (-1.4, -1.75)),
    "down": ((22, 40), (40, 40), (-0.9, 1.95)),
    "down_left": ((23, 40), (40, 40), (-1.7, 1.55)),
    "left": ((24, 43), (36, 40), (-1.65, 0.7)),
}
WALK_FOLDERS = ("leste_sola02", "sudeste_sola02", "caminhada_costas01", "caminhada_frente01")
STANDING_HEELS = {
    "right": ((34, 59), (31, 57)),
    "down_right": ((29, 59), (35, 57)),
    "up": ((35, 59), (29, 59)),
    "up_right": ((36, 59), (31, 57)),
    "up_left": ((33, 57), (27, 59)),
    "down": ((28, 59), (35, 59)),
    "down_left": ((29, 57), (34, 59)),
    "left": ((32, 57), (29, 59)),
}
FIRST_CONTACT = 5
START_DISTANCE = 10
START_PHASE = east.STANCE_LENGTH - FIRST_CONTACT


def read_atlas(directory):
    plan = json.loads((directory / "registro.json").read_text(encoding="utf-8"))
    path = directory / plan["path"]
    assert hash_file(path) == plan["sha256"]
    return plan, Image.open(path).convert("RGBA")


def cut(atlas, bounds):
    x, y, width, height = bounds
    return atlas.crop((x, y, x + width, y + height))


def unpack(atlas, layer):
    canvas = empty()
    canvas.paste(cut(atlas, layer["rect"]), tuple(layer["offset"]))
    return canvas


def contact(tile):
    if "sole_pixels" not in tile:
        x, y = tile["sole_center"]
        return [x + 0.5, y]
    row = tile["sole_pixels"]
    return [(row[0][0] + row[-1][0]) / 2, row[0][1]]


def smoothstep(start, end, value):
    t = min(max((value - start) / (end - start), 0), 1)
    return t * t * (3 - 2 * t)


def upper_body_field(direction):
    hand, basket, reach = UPPER_BODY_GUIDES[direction]
    # Keep the neck and lower hem fixed. The basket follows the supporting
    # arm separately so it stays close to the body during the free-arm swing.
    for y in range(29, 51):
        attachment = smoothstep(28, 37, y) * (1 - smoothstep(45, 51, y))
        for x in range(14, 51):
            distance_to_basket = hypot(x - basket[0], y - basket[1])
            basket_weight = attachment * (1 - smoothstep(5, 10, distance_to_basket))
            hand_weight = attachment * (1 - smoothstep(2, 10, hypot(x - hand[0], y - hand[1])))
            hand_weight *= smoothstep(5, 9, distance_to_basket)
            yield x, y, hand_weight * reach[0], hand_weight * reach[1], basket_weight


def upper_body_pose(reference, field, index, amplitude=1.0):
    phase = tau * index / TRAVEL
    counter_swing = -cos(phase) * amplitude
    basket_bob = -0.78 * cos(2 * phase - 0.5) * amplitude
    torso = reference.copy()
    for x, y, reach_x, reach_y, basket in field:
        source = (round(x - reach_x * counter_swing),
                  round(y - reach_y * counter_swing - basket * basket_bob))
        torso.putpixel((x, y), reference.getpixel(source))
    return torso


def drape_hem(torso, bottom):
    # The walking crop shows the lifted boot. Let the apron fall back down
    # in the stop, leaving the embroidery on the same colored pixels.
    waist = 46
    hem = torso.crop((0, waist, torso.width, torso.getbbox()[3]))
    result = torso.copy()
    result.paste(hem.resize((torso.width, bottom - waist), Image.Resampling.NEAREST), (0, waist))
    return result


def paint_leg(frame, heading, first_side, heel, planted, join=True):
    if heading == "right":
        east.leg(frame, first_side, *heel, planted, join)
    elif heading == "down_right":
        diagonal.draw_leg(frame, first_side, *heel, planted, join)
    elif heading == "left":
        front.draw_west_leg(frame, first_side, heel, planted, join)
    elif heading in front.VIEWS:
        front.draw_front_leg(frame, heading, first_side, heel, planted, join)
    else:
        rear.draw_leg(frame, first_side, heel, rear.VIEWS[heading][0][0], planted, join)


def standing_pose(heading, torso):
    legs = empty()
    for side, heel in sorted(enumerate(STANDING_HEELS[heading]), key=lambda foot: foot[1][1]):
        paint_leg(legs, heading, side == 0, heel, True)
    legs.alpha_composite(drape_hem(torso, 56))
    return legs


def move_heel(start, target, weight):
    return tuple(round(a + (b - a) * weight) for a, b in zip(start, target, strict=True))


def shift_point(heel, offset):
    return tuple(a + b for a, b in zip(heel, offset, strict=True))


def offset_between(target, source):
    return tuple(a - b for a, b in zip(target, source, strict=True))


def starting_heels(heading, distance, walk_heels):
    direction = {"right": (1, 0), "down_right": (rear.DIAGONAL, rear.DIAGONAL)}.get(heading)
    if direction is None:
        direction = (front.VIEWS if heading in front.VIEWS else rear.VIEWS)[heading][0]
    offset = tuple(map(int, rear.project(distance, direction)))
    handoff_offset = tuple(map(int, rear.project(FIRST_CONTACT, direction)))
    support, free = STANDING_HEELS[heading]
    if distance < FIRST_CONTACT:
        next_support, _ = walking_parts(heading, east.STANCE_LENGTH)[-1]
        contact_world = shift_point(next_support, handoff_offset)
        landing = move_heel(free, contact_world, smoothstep(0, FIRST_CONTACT, distance))
        lift = round(2 * sin(pi * distance / FIRST_CONTACT))
        return offset_between(support, offset), offset_between((landing[0], landing[1] - lift), offset)
    x, y = offset_between(support, offset)
    old_support = (x, min(y - 1, 63))
    return walk_heels[0], move_heel(old_support, walk_heels[1], smoothstep(FIRST_CONTACT, START_DISTANCE, distance))


def layered_pose(heading, index, cloth, layer, prior_support, heels, free_planted, support_planted,
                 foreground_on_tie):
    first_supports = index < east.STANCE_LENGTH
    support, free = heels
    planted_leg, free_leg, boot = empty(), empty(), empty()
    paint_leg(free_leg, heading, not first_supports, free, free_planted)
    paint_leg(planted_leg, heading, first_supports, support, support_planted)
    paint_leg(boot, heading, first_supports, support, support_planted, False)
    foreground = support[1] > free[1] or (support[1] == free[1] and foreground_on_tie)
    ankle = shift_point(layer["ankle"], offset_between(support, prior_support))
    pose = draw_walking_frame(cloth, free_leg, planted_leg, foreground)
    return pose, dict(layer, torso=cloth, swing=free_leg, boot=boot, ankle=ankle, foreground=foreground)


def pack_layer(atlas, layer):
    return dict(layer, **{key: atlas.add(layer[key]) for key in ("torso", "swing", "boot")})


def stop_frames(body_atlas, support_atlas, heading, index, reference, field, layer, heels):
    first_supports = index < east.STANCE_LENGTH
    support, free = heels
    neutral = STANDING_HEELS[heading]
    support_goal, free_goal = neutral if first_supports else neutral[::-1]
    frames, correction_layers = [], []
    stages = ((0.0, 0.58, 0.66, 55), (0.0, 1.0, 0.34, 56), (0.72, 1.0, 0.12, 56))
    for stage, (support_weight, free_weight, torso_weight, hem) in enumerate(stages):
        new_support = move_heel(support, support_goal, support_weight)
        new_free = move_heel(free, free_goal, free_weight)
        if stage == 2:
            new_support = (new_support[0], new_support[1] - 1)
        cloth = drape_hem(upper_body_pose(reference, field, index, torso_weight), hem)
        pose, parts = layered_pose(heading, index, cloth, layer, support, (new_support, new_free),
                                   stage > 0, stage < 2, layer["foreground"])
        frames.append(body_atlas.add(pose))
        correction_layers.append(pack_layer(support_atlas, parts))
    return frames, correction_layers


def walking_frames(body_atlas, support_atlas, support_plan, support_source, plan, atlas):
    groups = plan["views"] if "views" in plan else {plan["heading"]: plan["frames"]}
    walk, footing, idle, stops, stop_footing = {}, {}, {}, {}, {}
    starts, start_footing, start_stops, start_stop_footing = {}, {}, {}, {}
    for direction, tiles in groups.items():
        original_layers = support_plan["views"][direction]
        reference_layer = original_layers[NEUTRAL_FRAMES.get(direction, 7)]["torso"]
        reference = Image.alpha_composite(empty(), unpack(support_source, reference_layer))
        field = list(upper_body_field(direction))
        idle[direction] = body_atlas.add(standing_pose(direction, reference))
        frames, layers, settling, settling_layers = [], [], [], []
        entering, entering_layers, early_stops, early_stop_layers = [], [], [], []
        for index, (tile, layer) in enumerate(zip(tiles, original_layers, strict=True)):
            _, swing, paint_boot, _, _, _, foreground, heels = walking_parts(direction, index)
            planted_leg = empty()
            paint_boot(planted_leg, True)
            original = unpack(support_source, layer["torso"])
            assert draw_walking_frame(original, swing, planted_leg, foreground).tobytes() == cut(atlas, tile["rect"]).tobytes()
            body = upper_body_pose(reference, field, index)
            pose = draw_walking_frame(body, swing, planted_leg, foreground)
            frames.append(dict(body_atlas.add(pose), sole=contact(tile)))
            layers.append(dict(layer, torso=support_atlas.add(body),
                               swing=support_atlas.add(unpack(support_source, layer["swing"])),
                               boot=support_atlas.add(unpack(support_source, layer["boot"]))))
            tail, tail_layers = stop_frames(body_atlas, support_atlas, direction, index, reference, field, layer, heels)
            settling.append(tail)
            settling_layers.append(tail_layers)
            traveled = index - START_PHASE
            if 0 <= traveled < START_DISTANCE:
                entry_heels = starting_heels(direction, traveled, heels)
                ratio = smoothstep(0, START_DISTANCE, traveled)
                cloth = upper_body_pose(reference, field, index, ratio)
                hem_bottom = round(56 + (cloth.getbbox()[3] - 56) * ratio)
                cloth = drape_hem(cloth, hem_bottom)
                step, parts = layered_pose(direction, index, cloth, layer, heels[0], entry_heels,
                                           traveled == 0, True, index >= east.STANCE_LENGTH)
                if traveled == 0:
                    assert step.tobytes() == standing_pose(direction, reference).tobytes(), direction
                sole = shift_point(contact(tile), offset_between(entry_heels[0], heels[0]))
                entering.append(dict(body_atlas.add(step), sole=sole))
                entering_layers.append(pack_layer(support_atlas, parts))
                tail, tail_layers = stop_frames(body_atlas, support_atlas, direction, index, reference, field,
                                               parts, entry_heels)
                early_stops.append(tail)
                early_stop_layers.append(tail_layers)
        walk[direction] = frames
        footing[direction] = layers
        stops[direction] = settling
        stop_footing[direction] = settling_layers
        starts[direction] = entering
        start_footing[direction] = entering_layers
        start_stops[direction] = early_stops
        start_stop_footing[direction] = early_stop_layers
    return ({"walk": walk, "idle": idle, "start": starts, "stop": stops, "start_stop": start_stops},
            {"views": footing, "start": start_footing, "stop": stop_footing, "start_stop": start_stop_footing})


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    body_atlas, support_atlas = LayerAtlas(768), LayerAtlas()
    footing_plan, footing_source = read_atlas(EVIDENCE / "apoio_curvas01")
    clips = {key: {} for key in ("walk", "idle", "start", "stop", "start_stop")}
    layers = {key: {} for key in ("views", "start", "stop", "start_stop")}
    sources = {}
    for folder in WALK_FOLDERS:
        plan, atlas = read_atlas(EVIDENCE / folder)
        group, group_layers = walking_frames(
            body_atlas, support_atlas, footing_plan, footing_source, plan, atlas
        )
        assert not (clips["walk"].keys() & group["walk"].keys())
        for key, value in group.items():
            clips[key].update(value)
        for key, value in group_layers.items():
            layers[key].update(value)
        sources[folder] = plan["sha256"]
    assert set(clips["walk"]) == set(UPPER_BODY_GUIDES)
    assert all(len(clip) == TRAVEL for clip in clips["walk"].values())
    assert all(len(clip) == START_DISTANCE for clip in clips["start"].values())
    gesture_plan, gesture_source = read_atlas(EVIDENCE / "gestos01")
    gestures = {}
    for key, clip in gesture_plan["gestures"].items():
        poses = [dict(body_atlas.add(cut(gesture_source, frame["rect"])), seconds=frame["seconds"])
                 for frame in clip["frames"]]
        gestures[key] = {"heading": clip["heading"], "frames": poses,
                         "duration": sum(frame["seconds"] for frame in clip["frames"])}
    sources.update(gestos01=gesture_plan["sha256"], apoio_curvas01=footing_plan["sha256"])
    pose_path, layer_path = OUTPUT / "poses.png", OUTPUT / "apoios.png"
    size = body_atlas.save(pose_path)
    support_size = support_atlas.save(layer_path)
    plan = {"pivot": [32, 60], "native_height": 48, **clips, "gestures": gestures,
            "support": {**layers, "outline": footing_plan["outline"], "atlas_size": support_size},
            "start_phase": START_PHASE, "first_contact": FIRST_CONTACT,
            "sources_sha256": sources, "head_registration_rows": dict.fromkeys(clips["walk"], 29),
            "upper_body_reference_frames": {heading: NEUTRAL_FRAMES.get(heading, 7) for heading in clips["walk"]},
            "standing_heels": STANDING_HEELS,
            "hashes": {path.name: hash_file(path) for path in (pose_path, layer_path)}}
    (OUTPUT / "celia.json").write_text(json.dumps(plan, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"240 walk frames, eight idle directions, two gestures; pose atlas {size}; support atlas {support_size}")

if __name__ == "__main__":
    main()

