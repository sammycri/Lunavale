class_name VisualPropGeometry
extends RefCounted
## Pure geometry shared by drawing, ground contact and visibility policy.
## All manifest coordinates are native pixels. Rectangles are [x, y, width, height].
## alpha_bbox/door_native/passage_native are canvas-relative; footprints_native
## are pivot-relative. Only the caller's global profile supplies the scale.
## This is a conservative alpha BOUND, not a pixel mask or a collision silhouette.
## feet and actor height/width are world units; actor dimensions are already scaled.

static func validate(entry: Dictionary) -> Dictionary:
	var errors: Array[String] = []
	for key: String in ["scale", "scale_x", "scale_y", "world_scale", "world_units_per_source_pixel"]:
		if entry.has(key): errors.append(key + ": per-object scale is not part of prop geometry")
	if entry.has("geometry_units") and entry.geometry_units != "native_pixels":
		errors.append("geometry_units: expected native_pixels")
	var canvas_ok := _numbers(entry.get("native_canvas"), 2)
	if canvas_ok:
		for value: Variant in entry.native_canvas:
			if value <= 0 or floor(float(value)) != float(value): canvas_ok = false
		canvas_ok = canvas_ok and _point(entry.native_canvas).is_finite()
	if not canvas_ok: errors.append("native_canvas: expected two positive integer pixel dimensions")
	var alpha_ok := _rect_shape(entry.get("alpha_bbox"))
	if alpha_ok:
		for value: Variant in entry.alpha_bbox:
			if floor(float(value)) != float(value): alpha_ok = false
	if not alpha_ok: errors.append("alpha_bbox: expected a positive integer pixel rectangle")
	var pivot_ok := _numbers(entry.get("pivot_native"), 2)
	if pivot_ok: pivot_ok = _point(entry.pivot_native).is_finite()
	if not pivot_ok: errors.append("pivot_native: expected two finite native coordinates")
	if not _number(entry.get("sort_offset_native")):
		errors.append("sort_offset_native: expected a finite native offset")
	var canvas := Rect2()
	var alpha := Rect2()
	var pivot := Vector2.ZERO
	if canvas_ok: canvas = Rect2(Vector2.ZERO, _point(entry.native_canvas))
	if alpha_ok:
		alpha = _rect(entry.alpha_bbox)
		if canvas_ok and not canvas.encloses(alpha):
			errors.append("alpha_bbox: outside native_canvas")
	if pivot_ok:
		pivot = _point(entry.pivot_native)
		if canvas_ok and (pivot.x < 0 or pivot.y < 0 or pivot.x > canvas.end.x or pivot.y > canvas.end.y):
			errors.append("pivot_native: outside native_canvas")
	var openings: Dictionary = {}
	for key: String in ["door_native", "passage_native"]:
		if not entry.has(key): continue
		if not _rect_shape(entry[key]):
			errors.append(key + ": expected a positive native rectangle")
			continue
		var opening := _rect(entry[key])
		openings[key] = opening
		if canvas_ok and not canvas.encloses(opening): errors.append(key + ": outside native_canvas")
		if alpha_ok and not alpha.encloses(opening): errors.append(key + ": outside alpha_bbox")
	var shapes: Variant = entry.get("footprints_native")
	if not shapes is Array or shapes.is_empty():
		errors.append("footprints_native: expected at least one authored ground rectangle")
	else:
		for index in shapes.size():
			var prefix := "footprints_native[%d]" % index
			if not _rect_shape(shapes[index]):
				errors.append(prefix + ": expected a positive pivot-relative rectangle")
				continue
			if not pivot_ok: continue
			var contact := _rect(shapes[index])
			contact.position += pivot
			if canvas_ok and not canvas.encloses(contact): errors.append(prefix + ": outside native_canvas")
			if alpha_ok and not alpha.encloses(contact): errors.append(prefix + ": outside alpha_bbox")
			if openings.has("passage_native") and contact.intersects(openings.passage_native):
				errors.append(prefix + ": blocks declared passage_native")
	return {"valid": errors.is_empty(), "errors": errors}


static func footprints(entry: Dictionary, feet: Vector2, global_scale: float) -> Array[Rect2]:
	var result: Array[Rect2] = []
	if not _context_valid(entry, feet, global_scale): return result
	for box: Array in entry.footprints_native:
		var native := _rect(box)
		var world := Rect2(feet + native.position * global_scale, native.size * global_scale)
		if not _finite_rect(world): return []
		result.append(world)
	return result


## Test the same pixel centers as the nearest-neighbour renderer. The mask is
## shared among all trees drawn from the same art, including snow recolours.
static func texture_covers_body(mask: BitMap, pixels_to_world: Transform2D, body: Rect2) -> bool:
	var size := Vector2(mask.get_size())
	var overlap := body.intersection(pixels_to_world * Rect2(Vector2.ZERO, size))
	if not overlap.has_area():
		return false
	var inverse := pixels_to_world.affine_inverse()
	var first := Vector2i((overlap.position - Vector2(0.5, 0.5)).ceil())
	var end := Vector2i((overlap.end - Vector2(0.5, 0.5)).ceil())
	for y in range(first.y, end.y):
		var pixel := inverse * Vector2(first.x + 0.5, y + 0.5)
		for x in range(first.x, end.x):
			if pixel.x >= 0 and pixel.y >= 0 and pixel.x < size.x and pixel.y < size.y and mask.get_bit(int(pixel.x), int(pixel.y)):
				return true
			pixel += inverse.x
	return false

static func alpha_bounds(entry: Dictionary, feet: Vector2, global_scale: float) -> Rect2:
	if not _context_valid(entry, feet, global_scale): return Rect2()
	return _canvas_rect(entry.alpha_bbox, entry.pivot_native, feet, global_scale)


## Invalid input returns null. The caller must discard invalid props before sorting.
static func sort_y(entry: Dictionary, feet: Vector2, global_scale: float) -> Variant:
	if not _context_valid(entry, feet, global_scale): return null
	var value := feet.y + float(entry.sort_offset_native) * global_scale
	return value if is_finite(value) else null


## Visual body from the top of the head to the feet; this is NOT the ground collider.
static func actor_rect(feet: Vector2, height: float, width: float) -> Rect2:
	if not feet.is_finite() or not is_finite(height) or not is_finite(width) or height <= 0 or width <= 0:
		return Rect2()
	var body := Rect2(feet - Vector2(width * 0.5, height), Vector2(width, height))
	return body if _finite_rect(body) and body.has_area() else Rect2()


static func should_occlude(entry: Dictionary, feet: Vector2, global_scale: float, actor_feet: Vector2, height: float, width: float) -> bool:
	if not _context_valid(entry, feet, global_scale): return false
	var body := actor_rect(actor_feet, height, width)
	if not body.has_area(): return false
	var depth := feet.y + float(entry.sort_offset_native) * global_scale
	if not is_finite(depth) or actor_feet.y >= depth: return false
	var visible := _canvas_rect(entry.alpha_bbox, entry.pivot_native, feet, global_scale)
	if not visible.has_area() or not visible.intersects(body): return false
	# An explicit open passage is transparent. A door is not implicitly open.
	# Partial overlap with lintel/pillars still needs the visibility treatment.
	if entry.has("passage_native"):
		var opening := _canvas_rect(entry.passage_native, entry.pivot_native, feet, global_scale)
		if opening.has_area() and opening.encloses(body): return false
	return true


static func _context_valid(entry: Dictionary, feet: Vector2, global_scale: float) -> bool:
	if not feet.is_finite() or not is_finite(global_scale) or global_scale <= 0 or not validate(entry).valid:
		return false
	# A finite scalar can still overflow/underflow Vector2's component precision.
	# All queries reject the same unrepresentable transform, including depth-only ones.
	var canvas := Rect2(feet - _point(entry.pivot_native) * global_scale, _point(entry.native_canvas) * global_scale)
	return _finite_rect(canvas) and canvas.has_area()


static func _number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))


static func _numbers(value: Variant, count: int) -> bool:
	if not value is Array or value.size() != count: return false
	for component: Variant in value:
		if not _number(component): return false
	return true


static func _point(value: Array) -> Vector2:
	return Vector2(value[0], value[1])


static func _rect(value: Array) -> Rect2:
	return Rect2(value[0], value[1], value[2], value[3])


static func _rect_shape(value: Variant) -> bool:
	return _numbers(value, 4) and value[2] > 0 and value[3] > 0 and _finite_rect(_rect(value)) and _rect(value).has_area()


static func _finite_rect(value: Rect2) -> bool:
	return value.position.is_finite() and value.size.is_finite() and value.end.is_finite()


static func _canvas_rect(box: Array, pivot: Array, feet: Vector2, global_scale: float) -> Rect2:
	var native := _rect(box)
	var world := Rect2(feet + (native.position - _point(pivot)) * global_scale, native.size * global_scale)
	return world if _finite_rect(world) else Rect2()
