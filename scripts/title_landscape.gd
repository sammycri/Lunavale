extends RefCounted
## Draws the registered title painting into the supplied destination.
## The owning CanvasItem controls timing, clipping and optional interface tint.

const Registration := preload("res://assets/art/opening/title_layers/registration.gd")
const BACKGROUND := preload("res://assets/art/opening/title_layers/vale-fundo.png")
const ATLAS := preload("res://assets/art/opening/title_layers/vale-planos.png")
const NATIVE := Vector2(1672.0, 941.0)
var _white := PackedColorArray([Color.WHITE])
var _planes: Array[Dictionary] = []

func _init() -> void:
	for cel: Dictionary in Registration.CELS:
		var origin := Vector2(cel.x, cel.y)
		var extent := Vector2(cel.w, cel.h)
		var kind := StringName(cel.kind)
		var step := Vector2(50, 22)
		match kind:
			&"cloud":
				step = Vector2(180, 120)
			&"water", &"reflection":
				step = Vector2(65, 4)
			&"smoke":
				step = Vector2(16, 9)
			&"crown":
				step = Vector2(34, 19)
		var cols := maxi(1, ceili(extent.x / step.x))
		var rows := maxi(1, ceili(extent.y / step.y))
		var points := PackedVector2Array()
		var fractions := PackedVector2Array()
		var uvs := PackedVector2Array()
		var indices := PackedInt32Array()
		for row in range(rows + 1):
			for col in range(cols + 1):
				var fraction := Vector2(float(col) / cols, float(row) / rows)
				var inside := fraction * extent
				points.append(origin + inside)
				fractions.append(fraction)
				uvs.append((Vector2(cel.u, cel.v) + inside) / ATLAS.get_size())
				if row < rows and col < cols:
					var a := row * (cols + 1) + col
					indices.append_array(PackedInt32Array([a, a+1, a+cols+1, a+1, a+cols+2, a+cols+1]))
		_planes.append({"points": points, "fractions": fractions, "uvs": uvs, "indices": indices,
			"kind": kind, "phase": float(cel.phase), "height": extent.y, "area": Rect2(origin, extent),
			"source": Rect2(Vector2(cel.u, cel.v), extent)})

func draw(canvas: CanvasItem, destination: Rect2, clock: float, reduced_motion: bool) -> void:
	if not destination.has_area():
		return
	canvas.draw_texture_rect(BACKGROUND, destination, false)
	var scale_factor := destination.size / NATIVE
	var canvas_rid := canvas.get_canvas_item()
	for plane: Dictionary in _planes:
		var area: Rect2 = plane.area
		if reduced_motion:
			canvas.draw_texture_rect_region(ATLAS, Rect2(destination.position + area.position * scale_factor,
				area.size * scale_factor), plane.source)
			continue
		var points: PackedVector2Array = plane.points
		var fractions: PackedVector2Array = plane.fractions
		var target := PackedVector2Array()
		target.resize(points.size())
		for index in points.size():
			var local := points[index]
			var shift := _motion(plane.kind, local, fractions[index], plane.phase, plane.height, clock)
			target[index] = destination.position + (local + shift) * scale_factor
		RenderingServer.canvas_item_add_triangle_array(canvas_rid, plane.indices, target, _white,
			plane.uvs, PackedInt32Array(), PackedFloat32Array(), ATLAS.get_rid())

func _motion(kind: StringName, point: Vector2, f: Vector2, phase: float, height: float, t: float) -> Vector2:
	var tip := 1.0 - f.y
	match kind:
		&"cloud":
			# The lower, distant banks travel more slowly than the high cumulus.
			var drift := 27.0 if phase == 0.0 else 14.0
			return Vector2(drift * sin(t * (0.16 if phase == 0.0 else 0.105) + phase),
				1.5 * sin(t * 0.22 + phase + f.x))
		&"water":
			# Painted wavelets move downriver; each successive row crosses the light.
			return Vector2(2.6 * sin(point.y * 0.18 + t * 1.7) + 0.9 * sin(point.x * 0.033 - t),
				0.46 * sin(point.x * 0.04 + t * 1.2))
		&"reflection":
			return Vector2(4.7 * sin(point.y * 0.22 + t * 2.1) + 1.5 * sin(point.x * 0.048 - t),
				0.8 * sin(point.x * 0.061 + point.y * 0.16 + t * 1.45))
		&"smoke":
			# The base stays attached to its chimney while crests propagate upward.
			var drift := sin(t * 1.14 + f.y * 5.4 + phase) + 0.35 * sin(t * 1.92 + f.y * 7.0)
			return Vector2(height * 0.087 * tip * drift, height * 0.045 * tip * sin(t * 1.37 + f.y * 4.2 + phase))
		&"crown":
			var wind := sin(t * 1.08 - point.x * 0.009) + 0.34 * sin(t * 2.37 - point.x * 0.031)
			var free := 0.35 + 0.65 * f.y
			return Vector2(5.8 * free * wind, 2.5 * free * sin(t * 1.23 - point.x * 0.016))
		&"shrub":
			return Vector2(2.4 * tip * sin(t * 1.25 - point.x * 0.026 + phase),
				1.1 * tip * sin(t * 1.65 - point.x * 0.024 + phase))
		&"grass":
			var gust := sin(t * 1.6 - point.x * 0.024 + phase) + 0.37 * sin(t * 2.24 - point.x * 0.043)
			return Vector2(7.2 * tip * gust, 2.3 * tip * sin(t * 1.65 - point.x * 0.031 + phase))
	return Vector2.ZERO
