extends RefCounted
## Presentation only, after TileResourceGeometry.resolve. It cannot authorize a
## hit, choose a target, move an actor or alter the captured action trajectory.
const Grid = preload("res://scripts/world_grid.gd")

static func at_cell(pose: Dictionary, cell: Vector2i) -> Dictionary:
	if pose.get("valid")!=true or not pose.get("footprint") is Rect2i:
		return _error("unresolved_footprint")
	var footprint: Rect2i=pose.footprint
	if footprint.size not in Grid.FOOTPRINT_SIZES or not footprint.has_point(cell):
		return _error("cell_outside_footprint")
	if not pose.get("face") is PackedVector2Array or pose.face.size()<3:
		return _error("invalid_face")
	var face: PackedVector2Array=pose.face
	var twice_area:=0.0
	for index: int in range(face.size()):
		if not face[index].is_finite(): return _error("invalid_face")
		twice_area+=face[index].cross(face[(index+1)%face.size()])
	if not is_finite(twice_area) or absf(twice_area)<=0.0001: return _error("invalid_face")
	if footprint.size==Vector2i.ONE:
		if not pose.get("impact_point") is Vector2 or not Vector2(pose.impact_point).is_finite():
			return _error("invalid_authored_anchor")
		# Preserve the accepted small-resource point exactly, including rounding.
		return {"valid":true,"reason_code":"","point":pose.impact_point,"cell":cell,"policy":"authored_1x1"}
	var height: Variant=pose.get("face_height_world")
	if typeof(height) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(height)) or float(height)<=0:
		return _error("invalid_face_height")
	if not pose.get("anchor_rounding_offset") is Vector2 or not Vector2(pose.anchor_rounding_offset).is_finite():
		return _error("invalid_raster_offset")
	# The cell is logical; the face is rasterized. Carry the very same subpixel
	# rounding offset before projecting by the authored height onto that face.
	var projected: Vector2=Grid.center(cell)+Vector2(pose.anchor_rounding_offset)-Vector2(0,float(height))
	var point:=projected
	if not Geometry2D.is_point_in_polygon(projected,face):
		var distance:=INF
		for index: int in range(face.size()):
			var candidate:=Geometry2D.get_closest_point_to_segment(projected,face[index],face[(index+1)%face.size()])
			var squared:=projected.distance_squared_to(candidate)
			# Equal distances keep the first authored edge, independent of actor,
			# target order, framerate or iteration of a world dictionary.
			if squared<distance:
				distance=squared;point=candidate
	return {"valid":true,"reason_code":"","point":point,"cell":cell,
		"projected_cell_point":projected,"policy":"project_cell_then_clamp_face"}

static func _error(code: String) -> Dictionary:
	return {"valid":false,"reason_code":code}
