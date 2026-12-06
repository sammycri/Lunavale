extends RefCounted
## Reachability and written directions use the same directed connections
## as the established atlas. No coordinates or passages are invented here.
const OLD := preload("res://scripts/vertical_slice_map.gd")
const Ink := preload("kit.gd")
const MID := {
	"farm:town": [.51, .04],
	"town:stone": [.49, -.035],
	"town:lake": [.43, -.022],
	"town:forest": [.44, .036],
	"forest:grove": [.46, .032],
	"forest:marsh": [.48, -.024],
	"stone:mine": [.57, .028]
}


static func route(from: String, to: String) -> PackedStringArray:
	var todo := PackedStringArray([from])
	var previous: Dictionary = {}
	previous[from] = ""
	var i := 0
	while i < todo.size():
		var base := todo[i]
		i += 1
		if base == to:
			var path := PackedStringArray()
			while not base.is_empty():
				path.append(base)
				base = previous[base]
			path.reverse()
			return path
		for edge: Array in OLD.ROUTES:
			var at: String = edge[1] if edge[0] == base else (edge[0] if edge[1] == base else "")
			if not at.is_empty() and not previous.has(at):
				previous[at] = base
				todo.append(at)
	return PackedStringArray()


static func leg(from: String, to: String) -> String:
	for edge: Array in OLD.ROUTES:
		if edge[0] == from and edge[1] == to:
			return edge[2]
		if edge[1] == from and edge[0] == to:
			return edge[3]
	return ""


static func instructions(path: PackedStringArray) -> String:
	const SOURCES = {
		"farm": "Da fazenda",
		"town": "Da praça",
		"stone": "De Pedra Clara",
		"lake": "Do Lago Sereno",
		"forest": "Do bosque",
		"grove": "De Verdelume",
		"marsh": "Do Brejo Manso",
		"mine": "Da Aurora"
	}
	var steps := PackedStringArray()
	for i: int in range(1, path.size()):
		var a: String = path[i - 1]
		var b: String = path[i]
		if a == "mine":
			steps.append("Suba a escada para Pedra Clara.")
		else:
			steps.append("%s, siga ao %s." % [SOURCES[a], leg(a, b)])
	return "\n".join(steps)


static func sketch(edge: Array, posts: Dictionary, extent: Vector2) -> PackedVector2Array:
	var from: Vector2 = posts[edge[0]]
	var to: Vector2 = posts[edge[1]]
	var key := "%s:%s" % [edge[0], edge[1]]
	var arc: Array = MID.get(key, [.45, 0.0])
	var tangent := from.direction_to(to)
	var offset := Vector2(-tangent.y, tangent.x) * float(arc[1]) * extent.y
	var center := from.lerp(to, float(arc[0])) + offset
	return PackedVector2Array(
		[from, from.lerp(center, .48).round(), center.round(), center.lerp(to, .47).round(), to]
	)


static func paint(target: Control, posts: Dictionary, path: PackedStringArray) -> void:
	if posts.size() != OLD.SPOTS.size():
		return
	for edge: Array in OLD.ROUTES:
		var track := sketch(edge, posts, target.size)
		var first := path.find(edge[0])
		var second := path.find(edge[1])
		var strong := first >= 0 and second >= 0 and absi(first - second) == 1
		Ink.stroke(target, track, strong, target.size.x < 400)
		if strong:
			Ink.arrow(target, track[1] if first < second else track[3], track[2])
