class_name HeroActionCatalog
extends RefCounted
## Six original sword poses per direction. Contact occurs at 0.12 s of a 0.34 s swing.
const DATA: Dictionary = {"path": "res://assets/art/hero/hero_attack_v2.png", "frames": [[46, 39, 187, 213], [343, 12, 154, 242], [568, 43, 207, 209], [832, 46, 202, 209], [1086, 43, 145, 211], [1290, 40, 182, 215], [80, 292, 181, 217], [315, 261, 149, 246], [556, 297, 233, 212], [820, 299, 228, 213], [1076, 296, 200, 212], [1335, 296, 177, 213], [55, 540, 170, 209], [325, 513, 150, 236], [513, 544, 229, 205], [788, 547, 204, 204], [1060, 544, 178, 206], [1318, 540, 156, 213], [73, 780, 155, 211], [324, 758, 152, 239], [572, 784, 232, 214], [824, 791, 206, 204], [1073, 787, 187, 211], [1331, 784, 152, 214]], "pivots": [[94.55, 213], [67.35, 242], [76.51, 209], [95.76, 209], [66.86, 211], [98.9, 215], [80.43, 217], [77.89, 246], [74.49, 212], [100.36, 213], [88.57, 212], [77.03, 213], [93.58, 209], [83.55, 236], [162.68, 205], [114.92, 204], [93.11, 206], [86.83, 213], [73.79, 211], [72.23, 239], [70.11, 214], [92.34, 204], [85.52, 211], [71.42, 214]], "source_height": 215, "fps": 17.64705882352941, "directions_complete": true, "idle_frame": 5, "direction_frames": {"down": [0, 1, 2, 3, 4, 5], "up": [6, 7, 8, 9, 10, 11], "left": [12, 13, 14, 15, 16, 17], "right": [18, 19, 20, 21, 22, 23]}}

static func visual(id: String) -> Dictionary:
	return DATA if id == "hero_attack" else {}

static func frame_rect(id: String, index: int = 0) -> Rect2i:
	if visual(id).is_empty(): return Rect2i()
	var rect: Array = DATA.frames[posmod(index,24)]
	return Rect2i(rect[0],rect[1],rect[2],rect[3])

static func frame_indices(id: String, direction: String = "down") -> Array:
	if visual(id).is_empty(): return []
	return DATA.direction_frames.get(direction,DATA.direction_frames.down)

static func draw_size(id: String, index: int = 0, height: float = 47.0) -> Vector2:
	if visual(id).is_empty(): return Vector2.ZERO
	return Vector2(frame_rect(id,index).size)*height/float(DATA.source_height)

static func animation_frame(id: String, direction: String, elapsed: float, _moving: bool) -> int:
	if visual(id).is_empty(): return 0
	return frame_indices(id,direction)[clampi(int(elapsed*float(DATA.fps)),0,5)]
