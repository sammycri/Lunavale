"""Build Godot metadata from alpha inspection; PNG originals remain untouched."""
from pathlib import Path
import json
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parent
GROUPS = {
    'village_a': ['celia', 'bento', 'iara', 'nilo'],
    'village_b': ['dora', 'amelia', 'lia', 'teo'],
    'stone': ['otavio', 'mara', 'rui', 'clovis'],
    'lake': ['nara', 'gaspar', 'sora', 'baltazar'],
    'marsh': ['ema', 'davi', 'rony', 'joana'],
    'grove': ['flora', 'caio', 'sol', 'ines'],
}

def inspect(path):
    alpha = np.array(Image.open(path).getchannel('A'))
    assert alpha.shape == (1024, 1536), (path, 'unexpected canvas', alpha.shape)
    assert np.count_nonzero(alpha == 0) > alpha.size*.25, (path, 'missing transparent background')
    labels, _ = ndimage.label(alpha > 100)
    boxes = []
    for idx, obj in enumerate(ndimage.find_objects(labels)):
        if obj is None or np.count_nonzero(labels[obj] == idx+1) < 3000:
            continue
        y, x = obj
        boxes.append([int(x.start), int(y.start), int(x.stop-x.start), int(y.stop-y.start)])
    boxes.sort(key=lambda b: (int((b[1]+b[3]/2)/256), b[0]))
    assert len(boxes) == 24, (path, len(boxes))
    for row in range(4):
        assert sum(int((b[1]+b[3]/2)/256) == row for b in boxes) == 6, (path, 'bad row', row)
    return boxes

def entry(path, frames, directions):
    alpha = np.array(Image.open(path).getchannel('A'))
    pivots, foot_pivots = [], []
    for x, y, width, height in frames:
        mask = alpha[y:y+height, x:x+width] > 100
        # Structural torso band resists arm swings; foot baseline sets depth.
        torso = mask[int(height*.45):int(height*.65)]
        columns = np.nonzero(torso)[1]
        torso_x = float(np.median(columns)) if len(columns) else width/2
        feet = np.nonzero(mask[int(height*.8):])[1]
        foot_x = float((feet.min()+feet.max())/2) if len(feet) else width/2
        pivots.append([round(torso_x, 2), height])
        foot_pivots.append([round(foot_x, 2), height])
    return {'path': 'res://assets/art/npcs/'+path.name, 'frames': frames,
            'direction_frames': directions, 'fps': 12.0,
            'pivots': pivots, 'foot_pivots': foot_pivots,
            'source_height': max(b[3] for b in frames), 'idle_frame': 0 if path.name.startswith('hero_') else 5,
            'directions_complete': len(directions) == 4}

entries = {}
for sheet, ids in GROUPS.items():
    path = ROOT / (sheet+'_v2.png')
    boxes = inspect(path)
    for row, npc in enumerate(ids):
        entries[npc] = entry(path, boxes[row*6:row*6+6], {'down': list(range(6))})

for actor in ['hero'] + [actor for group in GROUPS.values() for actor in group]:
    path = ROOT / (actor+'_directions_v2.png')
    if (ROOT / (actor+'_directions_v3.png')).exists():
        path = ROOT / (actor+'_directions_v3.png')
    if path.exists():
        entries[actor] = entry(path, inspect(path), {
            d: list(range(row*6, row*6+6)) for row, d in enumerate(['down','up','left','right'])})

(ROOT/'frame_rects.json').write_text(json.dumps(entries, ensure_ascii=False, indent=2), encoding='utf-8')
lines = [
    'class_name NpcVisualCatalog', 'extends RefCounted', '',
    '## Original per-character animation art. Rectangles measured from alpha > 100.',
    '## Missing direction art is deliberately reported; down is a rendering fallback.',
    'const NPC_VISUALS: Dictionary = {']
for npc, data in entries.items():
    lines.append('\t"'+npc+'": '+json.dumps(data, ensure_ascii=False).replace('true','true').replace('false','false')+',')
lines += ['}', '', '''static func visual(id: String) -> Dictionary:
	return NPC_VISUALS.get(id, {})

static func frame_rect(id: String, index: int = 0) -> Rect2i:
	var data := visual(id)
	if data.is_empty():
		return Rect2i()
	var rect: Array = data.frames[posmod(index, data.frames.size())]
	return Rect2i(rect[0], rect[1], rect[2], rect[3])

static func frame_indices(id: String, direction: String = "down") -> Array:
	var data := visual(id)
	if data.is_empty():
		return []
	return data.direction_frames.get(direction, data.direction_frames.down)

static func draw_size(id: String, index: int = 0, height: float = 36.0) -> Vector2:
	var data := visual(id)
	if data.is_empty():
		return Vector2.ZERO
	return Vector2(frame_rect(id, index).size) * height / float(data.source_height)

static func animation_frame(id: String, direction: String, elapsed: float, moving: bool) -> int:
	var indices := frame_indices(id, direction)
	if indices.is_empty():
		return 0
	if not moving:
		return indices[clampi(int(visual(id).get("idle_frame", 5)), 0, indices.size() - 1)]
	return indices[int(elapsed * float(visual(id).fps)) % indices.size()]
''']
(ROOT.parents[2]/'scripts'/'npc_visual_catalog.gd').write_text('\n'.join(lines), encoding='utf-8')
print('Catalog:', len(entries), 'actors,', sum(len(x['frames']) for x in entries.values()), 'frames')
