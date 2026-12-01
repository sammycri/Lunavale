"""Build Bento's distance-driven stride from his own registered coat and boots."""

from math import copysign, floor, pi, sin, sqrt

from PIL import Image, ImageDraw


TRAVEL = 28
STANCE = TRAVEL // 2
FIRST_CONTACT = 6
ENTRY_TRAVEL = 11
ENTRY_PHASE = STANCE - FIRST_CONTACT
DIAGONAL = sqrt(0.5)
VECTORS = {
    "down": (0, 1), "down_right": (DIAGONAL, DIAGONAL), "right": (1, 0),
    "up_right": (DIAGONAL, -DIAGONAL), "up": (0, -1), "up_left": (-DIAGONAL, -DIAGONAL),
    "left": (-1, 0), "down_left": (-DIAGONAL, DIAGONAL),
}

# Anatomical right and left, in native image coordinates. Each boot span
# is cropped from Bento's own standing pose, including its original toe.
# Entries store (hip x, heel x, heel y, crop left, crop right).
BOOTS = {
    "down": ((27, 26, 59, 21, 31), (37, 37, 59, 33, 43)),
    "down_right": ((28, 27, 59, 22, 32), (35, 38, 57, 32, 43)),
    "right": ((30, 33, 59, 25, 38), (29, 35, 56, 31, 42)),
    "up_right": ((30, 32, 59, 26, 42), (24, 24, 56, 19, 28)),
    "up": ((37, 37, 59, 32, 44), (28, 26, 59, 21, 31)),
    "up_left": ((38, 41, 56, 36, 45), (32, 32, 59, 26, 38)),
    "left": ((33, 29, 56, 23, 33), (34, 34, 59, 26, 40)),
    "down_left": ((29, 27, 57, 22, 33), (36, 37, 59, 33, 44)),
}

OUTLINE = (23, 17, 15, 255)
TROUSER_SHADE = (24, 29, 28, 255)
TROUSER_MID = (35, 43, 41, 255)
TROUSER_LIGHT = (47, 55, 50, 255)
WRISTS = {
    "down": ((18, 40), (46, 40)), "down_right": ((22, 42), (46, 39)),
    "right": ((25, 41),), "up_right": ((39, 41), (18, 37)),
    "up": ((46, 41), (18, 40)), "up_left": ((46, 38), (25, 41)),
    "left": ((23, 40), (39, 40)), "down_left": ((22, 39), (43, 42)),
}


def project(distance, axes):
    return tuple(int(copysign(floor(abs(axis * distance) + 0.5), axis * distance)) for axis in axes)


def offset(heel, dx, dy):
    return heel[0] + dx, heel[1] + dy


def boot_layers(pose, heading):
    return [
        pose.crop((left, y - 6, right, y + 1))
        for _, _, y, left, right in BOOTS[heading]
    ]


def heels_for(heading, distance):
    """Returns each heel and the planted side at one pixel of body travel."""
    axes = VECTORS[heading]
    support = int(distance >= STANCE)
    within = distance % STANCE
    reach = STANCE / 2
    seed_x, seed_y = project(reach, axes)
    dx, dy = project(distance, axes)
    base_x, base_y = project(distance - within, axes)
    phase = within / STANCE
    swing = phase * phase * (3 - 2 * phase)
    free_x, free_y = project(-reach + 2 * reach * swing, axes)
    lift = round(3 * sin(phase * pi))
    heels = []
    for side, (_, x, y, _, _) in enumerate(BOOTS[heading]):
        # The anchor stays stationary for the full stance. Raising its home
        # projection for north/south prevents an unnaturally long shin.
        y -= round(3 * abs(axes[1]))
        if side == support:
            heels.append((x + seed_x - dx + base_x, y + seed_y - dy + base_y))
        else:
            heels.append((x + free_x, y + free_y - lift))
    return heels, support


def render_leg(frame, heading, side, heel, boot):
    hip, boot_x, _, left, _ = BOOTS[heading][side]
    ankle = offset(heel, 0, -5)
    bend = 1 if heel[0] > hip else -1
    knee = (round(hip * 0.48 + ankle[0] * 0.52) + bend, round(45 * 0.46 + ankle[1] * 0.54))
    draw = ImageDraw.Draw(frame)
    draw.line([(hip, 45), knee], fill=OUTLINE, width=9)
    draw.line([knee, ankle], fill=OUTLINE, width=6)
    draw.line([(hip, 45), knee], fill=TROUSER_MID, width=7)
    draw.line([knee, ankle], fill=TROUSER_SHADE, width=4)
    draw.line([(hip - 1, 45), (knee[0] - 1, knee[1])], fill=TROUSER_LIGHT, width=2)
    frame.alpha_composite(boot, (heel[0] + left - boot_x, heel[1] - 6))


def torso_for(pose, heading, distance, amplitude=1.0):
    # Keep the original apron and hammer registered. Only the two cuffs
    # outside the bib have a small opposite swing in the walking cycle.
    hem = {"down": 49, "up": 49, "up_right": 48, "up_left": 48}.get(heading, 49)
    torso = Image.new("RGBA", (64, 72))
    top = pose.crop((0, 0, 64, hem))
    torso.paste(top, (0, 0))
    dx, dy = VECTORS[heading]
    for side, (cx, cy) in enumerate(WRISTS[heading]):
        pulse = sin(pi * distance / STANCE) * amplitude * (1 if side == 0 else -1)
        for y in range(cy - 5, min(cy + 5, hem - 2)):
            for x in range(cx - 4, cx + 5):
                reach = max(0, 1 - abs(x - cx) / 5) * max(0, 1 - abs(y - cy) / 6)
                shift = pulse * reach * 1.95
                torso.putpixel((x, y), top.getpixel((x - round(dx * shift), y - round(dy * shift))))
    return torso


def pack_pose(atlas, support_atlas, torso, heading, heels, support, boots, exact=None):
    legs = [Image.new("RGBA", (64, 72)) for _ in heels]
    for side, heel in enumerate(heels):
        render_leg(legs[side], heading, side, heel, boots[side])
    first, second = sorted(range(2), key=lambda index: heels[index][1])
    frame = Image.alpha_composite(legs[first], legs[second])
    frame.alpha_composite(torso)
    x, y = heels[support]
    hip, boot_x, _, left, _ = BOOTS[heading][support]
    grounded = Image.new("RGBA", (64, 72))
    grounded.alpha_composite(boots[support], (x + left - boot_x, y - 6))
    return dict(atlas.add(frame if exact is None else exact), sole=heels[support], foot=support), {
        "torso": support_atlas.add(torso), "swing": support_atlas.add(legs[1 - support]),
        "boot": support_atlas.add(grounded), "foreground": support == second,
        "hip": [hip, 45], "ankle": [x, y - 5], "leather": TROUSER_MID,
    }


def mix_heel(first, last, amount):
    return tuple(round(a + (b - a) * amount) for a, b in zip(first, last, strict=True))


def easing(amount):
    return amount * amount * (3 - 2 * amount)


def standing_heels(heading):
    return [(x, y) for _, x, y, _, _ in BOOTS[heading]]


def starting_heels(heading, distance, cycle_heels):
    right, left = standing_heels(heading)
    dx, dy = project(distance, VECTORS[heading])
    if distance < FIRST_CONTACT:
        touchdown, _ = heels_for(heading, STANCE)
        spread_x, spread_y = project(FIRST_CONTACT, VECTORS[heading])
        target = offset(touchdown[1], spread_x, spread_y)
        progress = distance / FIRST_CONTACT
        free = mix_heel(left, target, easing(progress))
        return [offset(right, -dx, -dy), offset(free, -dx, -dy - round(2 * sin(pi * progress)))]
    released = offset(right, -dx, -dy - 1)
    progress = (distance - FIRST_CONTACT) / (ENTRY_TRAVEL - FIRST_CONTACT)
    return [mix_heel(released, cycle_heels[0], easing(progress)), cycle_heels[1]]


def stop_poses(atlas, support_atlas, pose, heading, distance, heels, planted, boots):
    rest = standing_heels(heading)
    free = 1 - planted
    frames, layers = [], []
    for free_progress, support_progress, torso_weight in ((0.62, 0, 0.65), (1.0, 0, 0.36), (1.0, 0.72, 0.12)):
        ending = list(heels)
        ending[free] = mix_heel(heels[free], rest[free], free_progress)
        ending[planted] = mix_heel(heels[planted], rest[planted], support_progress)
        if support_progress:
            ending[planted] = offset(ending[planted], 0, -1)
        torso = torso_for(pose, heading, distance, torso_weight)
        frame, layer = pack_pose(atlas, support_atlas, torso, heading, ending, planted, boots)
        frames.append(frame)
        layers.append(layer)
    return frames, layers


def compose_walk(atlas, support_atlas, pose, heading):
    boots = boot_layers(pose, heading)
    frames = {key: [] for key in ("walk", "stop", "start", "start_stop")}
    layers = {key: [] for key in ("views", "stop", "start", "start_stop")}
    for distance in range(TRAVEL):
        heels, planted = heels_for(heading, distance)
        torso = torso_for(pose, heading, distance)
        frame, layer = pack_pose(atlas, support_atlas, torso, heading, heels, planted, boots)
        tail, tail_layers = stop_poses(atlas, support_atlas, pose, heading, distance, heels, planted, boots)
        frames["walk"].append(frame)
        layers["views"].append(layer)
        frames["stop"].append(tail)
        layers["stop"].append(tail_layers)
        traveled = distance - ENTRY_PHASE
        if not 0 <= traveled < ENTRY_TRAVEL:
            continue
        opening = starting_heels(heading, traveled, heels)
        torso = torso_for(pose, heading, distance, easing(traveled / ENTRY_TRAVEL))
        frame, layer = pack_pose(atlas, support_atlas, torso, heading, opening, planted, boots,
                                 exact=pose if traveled == 0 else None)
        tail, tail_layers = stop_poses(atlas, support_atlas, pose, heading, distance, opening, planted, boots)
        frames["start"].append(frame)
        layers["start"].append(layer)
        frames["start_stop"].append(tail)
        layers["start_stop"].append(tail_layers)
    return frames, layers
