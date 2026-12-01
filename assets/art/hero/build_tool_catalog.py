"""Read alpha to measure existing artwork; never modifies raster images."""
from pathlib import Path
import json
import numpy as np
from PIL import Image
from scipy.ndimage import label, find_objects

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
visuals = {}
for name in ("hoe", "pickaxe", "watering"):
    path = HERE / f"hero_{name}_v2.png"
    if not path.exists():
        continue
    alpha = np.asarray(Image.open(path))[:, :, 3]
    labels, _ = label(alpha > 100)
    boxes = []
    details = []
    for index, section in enumerate(find_objects(labels)):
        if section is None:
            continue
        area = (labels[section] == index + 1).sum()
        y, x = section
        box = [x.start, y.start, x.stop - x.start, y.stop - y.start]
        if area >= 1200:
            boxes.append(box)
        elif area >= 6:
            details.append(box)
    assert len(boxes) == 24, (name, len(boxes))
    # Pose centres determine rows, including raised tools extending above heads.
    boxes.sort(key=lambda b: ((b[1] + b[3] / 2) // 256, b[0]))
    pivots = []
    for x, y, width, height in boxes:
        band = alpha[y + int(height * .78):y + int(height * .96), x:x + width]
        _, columns = np.where(band > 100)
        pivots.append([round(float(columns.mean()), 2), height])
    # Include disconnected water drops without letting them move the feet pivot.
    originals = [box[:] for box in boxes]
    for x, y, width, height in details:
        nearest = min(range(24), key=lambda i: (x+width/2-originals[i][0]-originals[i][2]/2)**2
                      +(y+height/2-originals[i][1]-originals[i][3]/2)**2)
        old = boxes[nearest]
        left, top = min(old[0], x), min(old[1], y)
        right, bottom = max(old[0]+old[2], x+width), max(old[1]+old[3], y+height)
        pivots[nearest][0] += old[0]-left
        pivots[nearest][1] += old[1]-top
        boxes[nearest] = [left, top, right-left, bottom-top]
    visuals[f"hero_{name}"] = {
        "path": f"res://assets/art/hero/hero_{name}_v2.png",
        "frames": boxes, "pivots": pivots, "source_height": 215,
        "fps": 6 / .42, "idle_frame": 5, "directions_complete": True,
        "direction_frames": dict(zip(("down", "up", "left", "right"),
                                     [list(range(i*6, (i+1)*6)) for i in range(4)])),
    }

source = '''class_name HeroToolCatalog
extends RefCounted
## Six original tool poses in four directions, a 0.42-second non-looping action.
const VISUALS: Dictionary = ''' + json.dumps(visuals, ensure_ascii=False) + '''

static func visual(id: String) -> Dictionary:
	return VISUALS.get(id,{})

static func frame_rect(id: String, index: int = 0) -> Rect2i:
	var data := visual(id)
	if data.is_empty(): return Rect2i()
	var rect: Array = data.frames[posmod(index,data.frames.size())]
	return Rect2i(rect[0],rect[1],rect[2],rect[3])

static func frame_indices(id: String, direction: String = "down") -> Array:
	var data := visual(id)
	if data.is_empty(): return []
	return data.direction_frames.get(direction,data.direction_frames.down)

static func draw_size(id: String, index: int = 0, height: float = 47.0) -> Vector2:
	var data := visual(id)
	if data.is_empty(): return Vector2.ZERO
	return Vector2(frame_rect(id,index).size)*height/float(data.source_height)

static func animation_frame(id: String, direction: String, elapsed: float, _moving: bool) -> int:
	var data := visual(id)
	if data.is_empty(): return 0
	return frame_indices(id,direction)[clampi(int(elapsed*float(data.fps)),0,5)]
'''
(ROOT / 'scripts/hero_tool_catalog.gd').write_text(source, encoding='utf-8')
print({key: len(value['frames']) for key, value in visuals.items()})
