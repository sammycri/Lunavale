extends RefCounted
## Uses the authored K2 metal and the signed surface to place an effect only.
const Witness = preload("res://scripts/review/contact_fx_witness_depth01.gd")
const Renderer = preload("res://scripts/semantic_renderer.gd")
const Family = preload("res://scripts/review/mining_family.gd")

var _observer := Witness.new()
var _images: Dictionary = {}
var _ink_palettes: Dictionary = {}
var _surfaces: Dictionary = {}
var _checked_surface_pixels: Dictionary = {}

func configure_surfaces(surfaces: Array[Dictionary]) -> bool:
	var decoded: Dictionary = {}
	for surface: Dictionary in surfaces:
		if not Witness._surface_valid(surface) or decoded.has(surface.source):
			return false
		if FileAccess.get_sha256(surface.source) != surface.source_sha256:
			return false
		decoded[surface.source] = surface.duplicate(true)
	_surfaces = decoded
	_images.clear()
	_ink_palettes.clear()
	_checked_surface_pixels.clear()
	_observer = Witness.new()
	return true

func evaluate(pose: Dictionary, head: Dictionary, geometry: Dictionary, actor_y: float, resolver: Callable) -> Dictionary:
	if not pose.get("valid",false) or head.is_empty() or not _surface_pixels_match(geometry,resolver):
		return {}
	var path: String=geometry.source
	var target_y: float = geometry.sort_position.y
	var partition := Renderer.world_partition(pose.commands, actor_y, target_y)
	var target_after_actor: bool = target_y > actor_y and not partition.split
	return _observer.evaluate(pose.commands, geometry, _image.bind(resolver), head.definition,
		_surfaces[geometry.source], pose.working_edge, head.expected_depth, target_after_actor, pose.get("contact_bounds", Rect2()))

func surface_points(geometry: Dictionary, bounds: Rect2, resolver: Callable) -> PackedVector2Array:
	var points := PackedVector2Array()
	if not _surface_pixels_match(geometry, resolver):
		return points
	var source: String = geometry.source
	var stone := _image(source, resolver)
	if stone == null:
		return points
	var rect: Rect2 = geometry.draw_rect
	var pixels: Dictionary = _observer._surface_mask(rect, _surfaces[source], stone)
	for pixel: Vector2i in pixels:
		var point := rect.position + Vector2(pixel) + Vector2(0.5, 0.5)
		if bounds.has_point(point):
			points.append(point)
	return points

## Return 1 for positive-area overlap, 0 for a clear silhouette, and -1
## when a signed surface or the registered prepared commands cannot be read.
func visible_preparation_overlap(pose: Dictionary, geometry: Dictionary, resolver: Callable) -> int:
	if not pose.get("valid",false) or not _surface_pixels_match(geometry,resolver):
		return -1
	var stone := _image(geometry.source,resolver)
	if stone==null:
		return -1
	var surface := _observer._surface_mask(geometry.draw_rect,_surfaces[geometry.source],stone)
	var stone_origin := Vector2i(geometry.draw_rect.position)
	var target_y: float=geometry.sort_position.y
	var partition := Renderer.world_partition(pose.commands,pose.feet.y,target_y)
	var read_image := _image.bind(resolver)
	var found_tool := false
	for tool: Dictionary in pose.commands:
		if tool.kind!="equipment":
			continue
		found_tool=true
		if target_y>pose.feet.y and not (partition.split and tool.depth>0):
			continue
		var image := _image(tool.path,resolver)
		if image==null:
			return -1
		var shape := {"head_region":tool.source,"metal_rgba32":_ink_palette(tool.path,tool.source,image),
			"rotation":tool.rotation,"factor":tool.factor,"command_source":tool.source,
			"command_destination":tool.destination,"source":tool.path}
		for local: Vector2i in _observer._head_mask(tool,shape,image):
			var pixel := local+Vector2i(tool.origin)
			if not surface.has(pixel-stone_origin):
				continue
			var status := _observer._head_visible(pixel,pose.commands,tool,read_image)
			if not status.get("valid",false):
				return -1
			if status.get("visible",false):
				return 1
	return 0 if found_tool else -1

func _surface_pixels_match(geometry: Dictionary, resolver: Callable) -> bool:
	var path: String=geometry.get("source","")
	if not geometry.get("valid",false) or not _surfaces.has(path):
		return false
	if not _checked_surface_pixels.has(path):
		var digest := Family.canonical_texture_hash(resolver.call(path))
		_checked_surface_pixels[path]=digest.get("sha256","")
	var signed: String=_checked_surface_pixels[path]
	return not signed.is_empty() and signed==geometry.get("source_pixel_sha256")



func clear_preparation(pose: Dictionary, geometry: Dictionary, resolver: Callable) -> bool:
	if not pose.get("valid",false) or not _surfaces.has(geometry.get("source")) or geometry.sort_position.y > pose.feet.y:
		return false
	var equipment: Array = pose.commands.filter(func(row: Dictionary) -> bool: return row.kind == "equipment")
	if equipment.size() != 1 or equipment[0].depth != -10:
		return false
	var tool: Dictionary = equipment[0]
	var image := _image(tool.path,resolver)
	var stone := _image(geometry.source,resolver)
	if image == null or stone == null:
		return false
	var mask: Dictionary = _observer._surface_mask(geometry.draw_rect,_surfaces[geometry.source],stone)
	var palette := _ink_palette(tool.path,tool.source,image)
	var shape := {"head_region":tool.source,"metal_rgba32":palette,"rotation":tool.rotation,
		"factor":tool.factor,"command_source":tool.source,"command_destination":tool.destination,"source":tool.path}
	var visible := 0
	var stone_origin := Vector2i(geometry.draw_rect.position)
	for local: Vector2i in _observer._head_mask(tool,shape,image):
		var pixel := local + Vector2i(tool.origin)
		var status: Dictionary = _observer._head_visible(pixel,pose.commands,tool,_image.bind(resolver))
		if not status.get("valid",false):
			return false
		if not status.get("visible",false):
			continue
		visible += 1
		for dx: int in [-1,0,1]:
			for dy: int in [-1,0,1]:
				if mask.has(pixel - stone_origin + Vector2i(dx,dy)):
					return false
	return visible >= 18

func _ink_palette(path: String, region: Rect2, image: Image) -> Array:
	var key := path + str(region)
	if not _ink_palettes.has(key):
		var colors := {}
		for x: int in range(int(region.position.x),int(region.end.x)):
			for y: int in range(int(region.position.y),int(region.end.y)):
				var pixel := image.get_pixel(x,y)
				if pixel.a > 0:
					colors[int(pixel.to_rgba32())] = true
		_ink_palettes[key] = colors.keys()
	return _ink_palettes[key]

func _image(path: String, resolver: Callable) -> Image:
	if not _images.has(path):
		var source: Variant = resolver.call(path)
		if source is Texture2D:
			_images[path] = source.get_image()
	return _images.get(path)

static func decode_head(raw: Variant, texture_sources: Dictionary) -> Dictionary:
	if not raw is Dictionary or not raw.get("head") is Dictionary:
		return {}
	var depth: Variant = raw.get("expected_depth")
	if not Renderer._number(depth) or absf(float(depth)) != 10.0:
		return {}
	var head: Dictionary = raw.head.duplicate(true)
	for name: String in ["command_source", "command_destination", "head_region"]:
		var coordinates: Variant = head.get(name)
		if not coordinates is Array or coordinates.size() != 4 or not coordinates.all(Renderer._number):
			return {}
		head[name] = Rect2(coordinates[0], coordinates[1], coordinates[2], coordinates[3])
	var palette: Variant = head.get("metal_rgba32")
	if not palette is Array:
		return {}
	for index: int in range(palette.size()):
		var color: Variant = palette[index]
		if not Renderer._number(color) or color < 0 or color > 4294967295 or color != floorf(float(color)):
			return {}
		palette[index] = int(color)
	if not Witness._head_valid(head) or not texture_sources.has(head.source):
		return {}
	if texture_sources[head.source].get("sha256") != head.source_sha256:
		return {}
	return {"expected_depth":int(raw.expected_depth), "definition":head}
