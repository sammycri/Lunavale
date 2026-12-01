"""Build registered torso, swing and boot layers for the eight-direction turn test."""

import json
import math

from PIL import Image, ImageChops

import compose_celia_diagonal_support as southeast
import compose_celia_east_support as east
import compose_celia_front_support as front
import compose_celia_rear_support as rear

OUTPUT = east.EVIDENCE / "apoio_curvas01"
ATLAS_WIDTH = 512
CELL = 64


class LayerAtlas:
    """Store each distinct registered layer once in a bounded texture."""

    def __init__(self, width=ATLAS_WIDTH):
        self.width = width
        self.layers = []
        self.index = {}
        self.x = 0
        self.y = 0
        self.row_height = 0

    def add(self, layer):
        x0, y0, x1, y1 = layer.getbbox()
        region = layer.crop((x0, y0, x1, y1))
        key = (region.size, region.tobytes())
        if key not in self.index:
            if self.x + region.width > self.width:
                self.x = 0
                self.y += self.row_height
                self.row_height = 0
            bounds = [self.x, self.y, region.width, region.height]
            self.layers.append((region, (self.x, self.y)))
            self.index[key] = bounds
            self.x += region.width
            self.row_height = max(self.row_height, region.height)
        return {"rect": self.index[key], "offset": [x0, y0]}

    def save(self, destination):
        atlas = Image.new("RGBA", (self.width, self.y + self.row_height))
        for region, position in self.layers:
            atlas.paste(region, position)
        atlas.save(destination)
        return atlas.size


def empty():
    return Image.new("RGBA", (CELL, CELL))


def eastern_parts(distance):
    near = distance < east.STANCE_LENGTH
    x, y = east.START_SOLE - distance % east.STANCE_LENGTH, 59
    swing = empty()
    free = east.swing_at(distance % east.STANCE_LENGTH)
    east.leg(swing, not near, *free, False)
    pose = max(index for start, index in east.PHASE_POSES if start <= distance)
    return (pose, swing, lambda layer, join: east.leg(layer, near, x, y, True, join),
            (36 if near else 31, 51), (x - 3, y - 4), near, near, ((x, y), free))


def southeast_parts(distance):
    near = distance < east.STANCE_LENGTH
    within = distance % east.STANCE_LENGTH
    offset = math.floor(distance / math.sqrt(2) + 0.5) - math.floor((distance - within) / math.sqrt(2) + 0.5)
    seed_x, seed_y = southeast.CONTACT[near]
    x, y = seed_x - offset, seed_y - offset
    swing = empty()
    free = southeast.swing_at(not near, within)
    southeast.draw_leg(swing, not near, *free, False)
    return (distance * 4 // east.TRAVEL, swing,
            lambda layer, join: southeast.draw_leg(layer, near, x, y, True, join),
            (28 if near else 36, 50), (x - 2, y - 4), near, near, ((x, y), free))


def regional_parts(heading, distance):
    looking_front = heading in front.VIEWS
    direction, right_seed, left_seed = (front.VIEWS if looking_front else rear.VIEWS)[heading]
    right = distance < east.STANCE_LENGTH
    plant_heel = rear.heel_placement(right_seed if right else left_seed, direction, distance)
    swing_heel = rear.swing_placement(left_seed if right else right_seed, direction, distance % east.STANCE_LENGTH)
    foreground = plant_heel[1] > swing_heel[1] or (plant_heel[1] == swing_heel[1] and not right)
    x, y = plant_heel
    if heading == "left":
        def draw(layer, side, heel, planted, join):
            front.draw_west_leg(layer, side, heel, planted, join)
        hip, ankle, bright = (32 if right else 27, 51), (x + 3, y - 4), not right
    elif looking_front:
        def draw(layer, side, heel, planted, join):
            front.draw_front_leg(layer, heading, side, heel, planted, join)
        hip, ankle, bright = (26 if right else 37, 49), (x + 1, y - 4), not right if heading == "down_left" else right
    else:
        def draw(layer, side, heel, planted, join):
            rear.draw_leg(layer, side, heel, direction[0], planted, join)
        hip, ankle, bright = (36 if right else 28, 49), (x, y - 4), right
    swing = empty()
    draw(swing, not right, swing_heel, False, True)
    return (distance * 4 // east.TRAVEL, swing,
            lambda layer, join: draw(layer, right, plant_heel, True, join), hip, ankle, bright, foreground,
            (plant_heel, swing_heel))


def walking_parts(heading, distance):
    if heading == "right":
        return eastern_parts(distance)
    if heading == "down_right":
        return southeast_parts(distance)
    return regional_parts(heading, distance)


def draw_walking_frame(torso, swing, planted_leg, foreground):
    first, second = (swing, planted_leg) if foreground else (planted_leg, swing)
    frame = Image.alpha_composite(first, second)
    frame.alpha_composite(torso)
    return frame


def register(layers, groups, heading, bodies, original):
    frames = []
    for index in range(east.TRAVEL):
        pose, swing, paint_boot, hip, ankle, bright, foreground, _ = walking_parts(heading, index)
        torso = bodies[pose]
        boot, leg = empty(), empty()
        paint_boot(boot, False)
        paint_boot(leg, True)
        recomposed = draw_walking_frame(torso, swing, leg, foreground)
        reference = original.crop((CELL * index, 0, CELL * (index + 1), CELL))
        difference = ImageChops.difference(recomposed, reference)
        assert not any(band.getbbox() for band in difference.split()), (heading, index)
        frames.append({
            "torso": layers.add(torso), "swing": layers.add(swing), "boot": layers.add(boot),
            "hip": hip, "ankle": ankle, "foreground": foreground,
            "leather": east.NEAR_LEATHER if bright else east.FAR_LEATHER,
        })
    groups[heading] = frames


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    layers = LayerAtlas()
    groups, sources = {}, {}
    for heading, source, folder, skirt in [
        ("right", east.SOURCE, east.OUTPUT, east.SKIRT_ROWS),
        ("down_right", southeast.SOURCE, southeast.OUTPUT, southeast.SKIRT_ROWS),
    ]:
        plan = json.loads((folder / "registro.json").read_text(encoding="utf-8"))
        final_atlas = folder / plan["path"]
        bodies = east.torso_poses(Image.open(source).convert("RGBA"), skirt)
        sources[heading] = east.hash_file(final_atlas)
        register(layers, groups, heading, bodies, Image.open(final_atlas).convert("RGBA"))
    for module in (rear, front):
        plan = json.loads((module.OUTPUT / "registro.json").read_text(encoding="utf-8"))
        final_atlas = module.OUTPUT / plan["path"]
        original = Image.open(final_atlas).convert("RGBA")
        source = Image.open(module.SOURCE).convert("RGBA")
        for row, heading in enumerate(module.VIEWS):
            bodies = [rear.cut_apron(source.crop((i * CELL, row * CELL, (i + 1) * CELL, (row + 1) * CELL))) for i in range(4)]
            base = original.crop((0, row * CELL, original.width, (row + 1) * CELL))
            sources[heading] = east.hash_file(final_atlas)
            register(layers, groups, heading, bodies, base)
    target = OUTPUT / "camadas.png"
    size = layers.save(target)
    record = {
        "path": target.name, "sha256": east.hash_file(target), "atlas_size": size,
        "sources_sha256": sources, "outline": east.OUTLINE, "views": groups,
    }
    (OUTPUT / "registro.json").write_text(json.dumps(record, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"{len(groups)} directions, {sum(map(len, groups.values()))} poses, {len(layers.layers)} unique layers, {size} px")

if __name__ == "__main__":
    main()

