class_name ResourceGeometry
extends RefCounted
## Pure value-only mineral geometry. Does not read files or
## Game, check LOS, mutate HP, choose another resource, or scale art per frame.
## Alpha proves occupancy, NOT physical height. The base/upper-face segmentation
## and 12px surface elevation are explicit manual authoring decisions.
## Native profiles are published atomically; the legacy three-lobe rock remains
## an explicit prototype fixture until the complete reviewed mineral kit exists.

const REVISION := "legacy_rock_33x30_geometry_v1"
const KINDS: Array[String] = ["stone","copper","iron","crystal"]
const SOURCE := "res://assets/art/rock.png"
const SOURCE_SHA256 := "dceb550d21dd99be8536dbdf49a07119f4f0f3ddfabd369be623af29419204a5"
const SOURCE_SIZE := Vector2i(1254,1254)
const ALPHA_THRESHOLD := 128
const ALPHA_BOUNDS := Rect2i(113,124,1035,1013)
const DRAW_SIZE := Vector2(33,30)
const DRAW_PIVOT := Vector2(16.5,30)
const SORT_OFFSET := Vector2(1,-3)
const BODY_HALF := Vector2(9,5)
const FACE_ID := "upper_main"
const FACE_HEIGHT := 12.0
const REACH := 25.0
const HEAD_HALF_ALONG := 2.0
const HEAD_HALF_ACROSS := 3.0
const EPSILON := 0.0001
const ORIGIN_TOLERANCE := 0.01 # logical pixels; same physical snapshot contract as WorkIntent
const Space := preload("res://scripts/visual_space.gd")
static var _native_profiles: Dictionary = {}
static var _legacy_profiles: Dictionary = {}
static var _allow_legacy := true # explicit prototype mode until the reviewed kit is published

# Local coordinates relative to resource.pos (existing sprite canvas bottom),
# not its bounding-box center. Every quarter-pixel sample is alpha>=128; the
# upper silhouette is excluded so actors can pass behind the visible crown.
const FOOTPRINT_POINTS := [Vector2(-12,-14),Vector2(12,-14),Vector2(11,-11),Vector2(8,-9),Vector2(5,-9),Vector2(4,-5),Vector2(2,-3.5),Vector2(-1,-4),Vector2(-4,-6),Vector2(-6,-8),Vector2(-8,-9),Vector2(-11,-12)]
const FOOTPRINT_BOUNDS := Rect2(-12,-14,24,10.5)
# Conservative surface on the largest upper lobe, not its front wall or bottom.
# Projecting this surface down12px remains inside the authored base footprint.
const FACE_POINTS := [Vector2(-10,-23),Vector2(-5,-26),Vector2(0,-25),Vector2(2,-23),Vector2(1,-21),Vector2(-1,-18),Vector2(-6,-20),Vector2(-8,-22)]

static func supports(kind: String) -> bool:
	return kind in KINDS

static func profile(kind: String) -> Dictionary:
	return _lookup(kind).duplicate(true)

static func render_profile(kind: String) -> Dictionary:
	# Drawing does not need the native recipe or polygon copies. Return only
	# immutable values so callers cannot mutate the central collision profile.
	var data:=_lookup(kind)
	if data.is_empty(): return {}
	return {"source":data.source,"draw_pivot":data.draw_pivot,"draw_size":data.draw_size,"native":data.has("native_metadata")}

static func revision(kind: String) -> String:
	return str(_lookup(kind).get("revision",""))

static func configure_profiles(profiles: Dictionary, allow_legacy_for_others: bool = false) -> Dictionary:
	# Atomic publication: invalid metadata never changes the current profile set.
	# Partial authoring sets must explicitly allow the known provisional profiles;
	# a complete production set requires every supported kind, with no fallback.
	var next: Dictionary={}
	var errors: Array[String]=[]
	for kind: Variant in profiles:
		if not kind is String or not profiles[kind] is Dictionary:
			errors.append("invalid_profile_entry")
			continue
		var result:=compile_native_profile(kind,profiles[kind])
		if not result.valid: errors.append(str(kind)+":"+str(result.reason_code))
		else: next[kind]=result.profile
	if not allow_legacy_for_others:
		for kind: String in KINDS:
			if not next.has(kind): errors.append("missing_kind:"+kind)
	if not errors.is_empty(): return {"valid":false,"errors":errors}
	_native_profiles=next
	_allow_legacy=allow_legacy_for_others
	return {"valid":true,"errors":[],"mode":"authoring_partial" if allow_legacy_for_others else "complete_native"}

static func use_legacy_fixture() -> void:
	_native_profiles.clear()
	_allow_legacy=true

static func compile_native_profile(kind: String, raw: Dictionary) -> Dictionary:
	if not supports(kind) or str(raw.get("id",""))!=kind: return _profile_error("invalid_kind")
	if raw.get("schema_version")!="1.0.0" or raw.get("profile_id")!=Space.PROFILE_ID: return _profile_error("unsupported_profile")
	if raw.get("geometry_units")!="native_pixels_relative_to_pivot": return _profile_error("unsupported_units")
	if not raw.get("geometry_revision") is String or str(raw.geometry_revision).is_empty(): return _profile_error("missing_revision")
	var source:=str(raw.get("path",""))
	var source_hash:=str(raw.get("source_sha256",""))
	if not source.begins_with("res://") or not source.ends_with(".png") or ".." in source or source_hash.length()!=64: return _profile_error("invalid_source")
	for character: String in source_hash:
		if character.to_lower() not in "0123456789abcdef": return _profile_error("invalid_source_hash")
	var canvas:=_native_vector(raw.get("native_canvas"))
	var pivot:=_native_vector(raw.get("pivot_native"))
	var sort_offset:=_native_vector(raw.get("sort_offset_native"))
	if not canvas.is_finite() or canvas.x<=0 or canvas.y<=0 or canvas!=canvas.round(): return _profile_error("invalid_canvas")
	if not pivot.is_finite() or not Rect2(Vector2.ZERO,canvas).grow(EPSILON).has_point(pivot) or not sort_offset.is_finite(): return _profile_error("invalid_anchor")
	var alpha: Variant=raw.get("alpha_bbox")
	if not alpha is Array or alpha.size()!=4: return _profile_error("invalid_alpha_bounds")
	for value: Variant in alpha:
		if not _finite_number(value) or float(value)!=roundf(float(value)): return _profile_error("invalid_alpha_bounds")
	var alpha_bounds:=Rect2(float(alpha[0]),float(alpha[1]),float(alpha[2]),float(alpha[3]))
	if not alpha_bounds.has_area() or alpha_bounds.position.x<0 or alpha_bounds.position.y<0 or alpha_bounds.end.x>canvas.x or alpha_bounds.end.y>canvas.y: return _profile_error("invalid_alpha_bounds")
	if not _finite_number(raw.get("face_height_world")) or absf(float(raw.face_height_world)-FACE_HEIGHT)>EPSILON: return _profile_error("incompatible_work_plane")
	if not raw.get("face_id") is String or str(raw.face_id).is_empty(): return _profile_error("invalid_face_id")
	var base:=_native_polygon(raw.get("footprint_polygon_native"),pivot,canvas)
	var face:=_native_polygon(raw.get("face_polygon_native"),pivot,canvas)
	if base.is_empty() or face.is_empty(): return _profile_error("invalid_polygon")
	var projected:=_translate(face,Vector2(0,FACE_HEIGHT/Space.WORLD_SCALE))
	for outside: PackedVector2Array in Geometry2D.clip_polygons(projected,base):
		if absf(_signed_area(outside))>EPSILON: return _profile_error("face_projects_outside_base")
	var base_world:=PackedVector2Array()
	var face_world:=PackedVector2Array()
	for point: Vector2 in base: base_world.append(point*Space.WORLD_SCALE)
	for point: Vector2 in face: face_world.append(point*Space.WORLD_SCALE)
	var approved: bool=raw.get("review_status","")=="approved"
	var compiled: Dictionary={"revision":str(raw.geometry_revision),"kind":kind,"art_approved":approved,"provisional":not approved,
		"source":source,"source_sha256":source_hash,"source_size":Vector2i(canvas),"alpha_threshold":ALPHA_THRESHOLD,"alpha_bounds":Rect2i(alpha_bounds),
		"draw_size":canvas*Space.WORLD_SCALE,"draw_pivot":pivot*Space.WORLD_SCALE,"sort_offset":sort_offset*Space.WORLD_SCALE,
		"footprint":base_world,"footprint_bounds":_polygon_bounds(base_world),"face_id":str(raw.face_id),"face":face_world,"face_height":FACE_HEIGHT,
		"reach":REACH,"head_half_along":HEAD_HALF_ALONG,"head_half_across":HEAD_HALF_ACROSS,"segmentation":str(raw.get("segmentation","")),
		"native_metadata":raw.duplicate(true)}
	return {"valid":true,"reason_code":"","profile":compiled}

static func _lookup(kind: String) -> Dictionary:
	if _native_profiles.has(kind): return _native_profiles[kind]
	if not _allow_legacy: return {}
	if not _legacy_profiles.has(kind): _legacy_profiles[kind]=_legacy_profile(kind)
	return _legacy_profiles[kind]

static func _legacy_profile(kind: String) -> Dictionary:
	if not supports(kind): return {}
	return {"revision":REVISION,"kind":kind,"art_approved":false,"provisional":true,
		"source":SOURCE,"source_sha256":SOURCE_SHA256,"source_size":SOURCE_SIZE,
		"alpha_threshold":ALPHA_THRESHOLD,"alpha_bounds":ALPHA_BOUNDS,
		"draw_size":DRAW_SIZE,"draw_pivot":DRAW_PIVOT,"sort_offset":SORT_OFFSET,
		"footprint":PackedVector2Array(FOOTPRINT_POINTS),"footprint_bounds":FOOTPRINT_BOUNDS,"face_id":FACE_ID,
		"face":PackedVector2Array(FACE_POINTS),"face_height":FACE_HEIGHT,
		"reach":REACH,"head_half_along":HEAD_HALF_ALONG,"head_half_across":HEAD_HALF_ACROSS,
		"segmentation":"Manual conservative base and upper main lobe; alpha validates occupancy only. Height is a provisional semantic plane, not a measured3D property."}

static func footprint(resource: Dictionary) -> PackedVector2Array:
	if not _valid_resource(resource): return PackedVector2Array()
	return _translate(_lookup(str(resource.kind)).footprint,resource.pos)

static func footprint_bounds(resource: Dictionary) -> Rect2:
	if not _valid_resource(resource): return Rect2()
	var bounds: Rect2=_lookup(str(resource.kind)).footprint_bounds
	return Rect2(Vector2(resource.pos)+bounds.position,bounds.size)

static func surface(resource: Dictionary) -> PackedVector2Array:
	if not _valid_resource(resource): return PackedVector2Array()
	return _translate(_lookup(str(resource.kind)).face,resource.pos)

static func sort_position(resource: Dictionary) -> Vector2:
	var position:=_position(resource)
	if not position.is_finite(): return Vector2.INF
	var data:=_lookup(str(resource.get("kind","")))
	return position+Vector2(data.sort_offset) if not data.is_empty() else position

static func blocks_actor(resource: Dictionary, feet: Vector2, body_half: Vector2 = BODY_HALF) -> bool:
	if not _valid_body(feet,body_half) or not _valid_resource(resource): return false
	var body:=Rect2(feet-body_half,body_half*2)
	# Frequent pathfinding samples outside the base allocate no polygons or
	# profile dictionaries. Only nearby samples need the exact concave contour.
	var bounds:=footprint_bounds(resource)
	if not bounds.intersects(body,true): return false
	var polygon:=footprint(resource)
	var corners:=PackedVector2Array([body.position,Vector2(body.end.x,body.position.y),body.end,Vector2(body.position.x,body.end.y)])
	for corner: Vector2 in corners:
		if Geometry2D.is_point_in_polygon(corner,polygon): return true
	for index: int in range(polygon.size()):
		if body.grow(EPSILON).has_point(polygon[index]): return true
		for side: int in range(4):
			if Geometry2D.segment_intersects_segment(polygon[index],polygon[(index+1)%polygon.size()],corners[side],corners[(side+1)%4])!=null: return true
	return false

static func head_volume(origin: Vector2, heading: Vector2) -> PackedVector2Array:
	if not origin.is_finite() or not _valid_heading(heading): return PackedVector2Array()
	var center:=origin+heading*REACH-Vector2(0,FACE_HEIGHT)
	var along:=heading*HEAD_HALF_ALONG
	var across:=Vector2(-heading.y,heading.x)*HEAD_HALF_ACROSS
	return PackedVector2Array([center-along-across,center+along-across,center+along+across,center-along+across])

static func contact_candidate(resource: Dictionary, origin: Vector2, heading: Vector2, body_half: Vector2 = BODY_HALF) -> Dictionary:
	# This validates geometry ONLY. Caller must also validate world membership,
	# removal/HP, tool, energy/capacity and LOS, ignoring this resource in its LOS
	# query. Walking collision and LOS to the target cannot share an unfiltered
	# walkable() query, because the target's own base would block that ray.
	if not _valid_resource(resource): return _refusal("unsupported_resource")
	if not resource.get("id") is String or str(resource.id).is_empty(): return _refusal("missing_resource_id")
	if not _valid_body(origin,body_half): return _refusal("invalid_actor")
	if not _valid_heading(heading): return _refusal("heading_not_eight_way")
	if blocks_actor(resource,origin,body_half): return _refusal("actor_overlaps_resource")
	var base:=footprint(resource)
	if (_centroid(base)-origin).dot(heading)<=EPSILON: return _refusal("resource_behind")
	var face:=surface(resource)
	var head:=head_volume(origin,heading)
	var overlaps:=Geometry2D.intersect_polygons(head,face)
	var largest:=PackedVector2Array()
	var largest_area:=0.0
	for polygon: PackedVector2Array in overlaps:
		var area:=absf(_signed_area(polygon))
		if area>largest_area:
			largest=polygon
			largest_area=area
	if largest_area<=EPSILON: return _refusal("surface_out_of_reach")
	var impact:=_centroid(largest)
	var data:=_lookup(str(resource.kind))
	return {"allowed":true,"reason_code":"","geometry_only":true,"revision":str(data.revision),
		"resource_id":str(resource.id),"resource_kind":str(resource.kind),"resource_position":Vector2(resource.pos),
		"origin":origin,"heading":heading,"body_half":body_half,"face_id":str(data.face_id),"face_height":FACE_HEIGHT,
		"ground_work_point":origin+heading*REACH,"head_center":origin+heading*REACH-Vector2(0,FACE_HEIGHT),
		"head_volume":head,"surface":face,"intersection":largest,"impact_point":impact,
		"requires_line_of_sight":true,"los_from":origin,"los_to":impact+Vector2(0,FACE_HEIGHT),
		"los_ignore_resource_id":str(resource.id)}

static func revalidate_contact(resource: Dictionary, captured: Dictionary, current_origin: Vector2) -> Dictionary:
	# There is deliberately no list of resources or nearest-target search here.
	var data:=_lookup(str(captured.get("resource_kind","")))
	if data.is_empty() or not bool(captured.get("allowed",false)) or str(captured.get("revision",""))!=str(data.revision) or str(captured.get("face_id",""))!=str(data.face_id): return _refusal("invalid_capture")
	for key: String in ["resource_position","origin","heading","body_half"]:
		if not captured.get(key) is Vector2 or not (captured[key] as Vector2).is_finite(): return _refusal("invalid_capture")
	if not _valid_resource(resource) or str(resource.get("id",""))!=str(captured.get("resource_id","")) or str(resource.get("kind",""))!=str(captured.get("resource_kind","")): return _refusal("target_changed")
	if Vector2(resource.pos).distance_squared_to(captured.resource_position)>EPSILON*EPSILON: return _refusal("target_moved")
	if not current_origin.is_finite() or current_origin.distance_squared_to(captured.origin)>ORIGIN_TOLERANCE*ORIGIN_TOLERANCE: return _refusal("actor_moved")
	return contact_candidate(resource,captured.origin,captured.heading,captured.body_half)

static func swept_head_contact(resource: Dictionary, origin: Vector2, heading: Vector2, head_from: Vector2, head_to: Vector2, body_half: Vector2 = BODY_HALF) -> Dictionary:
	# BL-007.04 authoring primitive, not a new target/aim policy. The caller supplies
	# a straight segment of the ACTUAL working tip's authored trajectory. The head
	# keeps the existing small rectangle. Continuous SAT handles each triangle,
	# never filling recesses or taking a hull across an entire curved stroke.
	if not _valid_resource(resource): return _refusal("unsupported_resource")
	if not resource.get("id") is String or str(resource.id).is_empty(): return _refusal("missing_resource_id")
	if not _valid_body(origin,body_half): return _refusal("invalid_actor")
	if not _valid_heading(heading): return _refusal("heading_not_eight_way")
	if not head_from.is_finite() or not head_to.is_finite(): return _refusal("invalid_head_segment")
	if blocks_actor(resource,origin,body_half): return _refusal("actor_overlaps_resource")
	if (_centroid(footprint(resource))-origin).dot(heading)<=EPSILON: return _refusal("resource_behind")
	var face:=surface(resource)
	var triangles:=Geometry2D.triangulate_polygon(face)
	var first:=INF
	for index: int in range(0,triangles.size(),3):
		var triangle:=PackedVector2Array([face[triangles[index]],face[triangles[index+1]],face[triangles[index+2]]])
		var interval:=_triangle_head_interval(triangle,head_from,head_to,heading)
		if interval.is_finite(): first=minf(first,interval.x)
	if not is_finite(first): return _refusal("surface_out_of_reach")
	var center:=head_from.lerp(head_to,first)
	var head:=_head_at(center,heading)
	var overlap:=_largest_intersection(head,face)
	# Closed physical volumes include their boundaries. SAT returns their first
	# touch, which may be an edge/point with no polygon area. Never accumulate
	# area from an earlier shallow region or discard a later real intersection.
	var impact:=_centroid(overlap) if not overlap.is_empty() else _boundary_contact(head,face)
	if not impact.is_finite(): return _refusal("unstable_surface_intersection")
	if overlap.is_empty(): overlap=PackedVector2Array([impact])
	var data:=_lookup(str(resource.kind))
	return {"allowed":true,"reason_code":"","geometry_only":true,"revision":str(data.revision),
		"resource_id":str(resource.id),"resource_kind":str(resource.kind),"resource_position":Vector2(resource.pos),
		"origin":origin,"heading":heading,"body_half":body_half,"face_id":str(data.face_id),"face_height":FACE_HEIGHT,
		"ground_work_point":center+Vector2(0,FACE_HEIGHT),"head_center":center,"sweep_fraction":first,
		"head_volume":head,"surface":face,"intersection":overlap,"impact_point":impact,
		"requires_line_of_sight":true,"los_from":origin,"los_to":impact+Vector2(0,FACE_HEIGHT),
		"los_ignore_resource_id":str(resource.id)}

static func _head_at(center: Vector2, heading: Vector2) -> PackedVector2Array:
	var along:=heading*HEAD_HALF_ALONG
	var across:=Vector2(-heading.y,heading.x)*HEAD_HALF_ACROSS
	return PackedVector2Array([center-along-across,center+along-across,center+along+across,center-along+across])

static func _triangle_head_interval(triangle: PackedVector2Array, start: Vector2, finish: Vector2, heading: Vector2) -> Vector2:
	# Continuous separating-axis test, with all projections relative to start.
	# This avoids subtracting large world-coordinate products. A concave face is
	# a union of its triangles; no convex hull fills its recesses.
	var across:=Vector2(-heading.y,heading.x)
	var axes: Array[Vector2]=[heading,across]
	for index: int in range(3):
		var edge: Vector2=triangle[(index+1)%3]-triangle[index]
		# Normalization is unnecessary for SAT and loses precision at tangencies.
		if edge.length_squared()>0.0000000001: axes.append(Vector2(-edge.y,edge.x))
	var entry:=0.0
	var exit:=1.0
	for axis: Vector2 in axes:
		var low:=INF
		var high:=-INF
		for vertex: Vector2 in triangle:
			var projection:=_relative_projection(vertex,start,axis)
			low=minf(low,projection);high=maxf(high,projection)
		# GDScript scalars are double precision; Vector2.dot is float precision in
		# standard Godot builds. Avoid rounding entry past a closed segment's end.
		var radius:=absf(_relative_projection(heading,Vector2.ZERO,axis))*HEAD_HALF_ALONG+absf(_relative_projection(across,Vector2.ZERO,axis))*HEAD_HALF_ACROSS
		var speed:=_relative_projection(finish,start,axis)
		if absf(speed)<0.000000001:
			if low>radius or high< -radius: return Vector2.INF
			continue
		var a: float=(low-radius)/speed
		var b: float=(high+radius)/speed
		entry=maxf(entry,minf(a,b));exit=minf(exit,maxf(a,b))
		if entry>exit: return Vector2.INF
	return Vector2(entry,exit)

static func _relative_projection(point: Vector2, origin: Vector2, axis: Vector2) -> float:
	return (float(point.x)-float(origin.x))*float(axis.x)+(float(point.y)-float(origin.y))*float(axis.y)

static func _boundary_contact(head: PackedVector2Array, face: PackedVector2Array) -> Vector2:
	var best:=INF
	var contact:=Vector2.INF
	for index: int in range(head.size()):
		for side: int in range(face.size()):
			var crossing: Variant=Geometry2D.segment_intersects_segment(head[index],head[(index+1)%head.size()],face[side],face[(side+1)%face.size()])
			if crossing is Vector2: return crossing
			var on_face:=Geometry2D.get_closest_point_to_segment(head[index],face[side],face[(side+1)%face.size()])
			var distance:=head[index].distance_squared_to(on_face)
			if distance<best: best=distance;contact=on_face
			var on_head:=Geometry2D.get_closest_point_to_segment(face[side],head[index],head[(index+1)%head.size()])
			distance=face[side].distance_squared_to(on_head)
			if distance<best: best=distance;contact=face[side]
	# Numerical tolerance only; does not grow the swept volume or search later.
	return contact if best<=0.000001 else Vector2.INF

static func _largest_intersection(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	var largest:=PackedVector2Array()
	var area:=EPSILON
	for polygon: PackedVector2Array in Geometry2D.intersect_polygons(a,b):
		var candidate_area:=absf(_signed_area(polygon))
		if candidate_area>area:
			largest=polygon
			area=candidate_area
	return largest

static func _valid_resource(resource: Dictionary) -> bool:
	return supports(str(resource.get("kind",""))) and _position(resource).is_finite() and not _lookup(str(resource.get("kind",""))).is_empty()

static func _native_vector(value: Variant) -> Vector2:
	if not value is Array or value.size()!=2 or not _finite_number(value[0]) or not _finite_number(value[1]): return Vector2.INF
	return Vector2(float(value[0]),float(value[1]))

static func _finite_number(value: Variant) -> bool:
	return typeof(value) in [TYPE_FLOAT,TYPE_INT] and is_finite(float(value))

static func _native_polygon(value: Variant, pivot: Vector2, canvas: Vector2) -> PackedVector2Array:
	var result:=PackedVector2Array()
	if not value is Array or value.size()<3: return result
	for pair: Variant in value:
		var point:=_native_vector(pair)
		if not point.is_finite() or not Rect2(Vector2.ZERO,canvas).grow(EPSILON).has_point(point+pivot): return PackedVector2Array()
		result.append(point)
	if absf(_signed_area(result))<=EPSILON: return PackedVector2Array()
	for index: int in result.size():
		var following: int=(index+1)%result.size()
		if result[index].distance_squared_to(result[following])<=EPSILON*EPSILON: return PackedVector2Array()
		for other: int in range(index+1,result.size()):
			var other_next: int=(other+1)%result.size()
			if other==following or other_next==index: continue
			if Geometry2D.segment_intersects_segment(result[index],result[following],result[other],result[other_next])!=null: return PackedVector2Array()
	return result

static func _polygon_bounds(polygon: PackedVector2Array) -> Rect2:
	var result:=Rect2(polygon[0],Vector2.ZERO)
	for point: Vector2 in polygon: result=result.expand(point)
	return result

static func _profile_error(code: String) -> Dictionary:
	return {"valid":false,"reason_code":code,"profile":{}}

static func _position(resource: Dictionary) -> Vector2:
	return resource.pos if resource.get("pos") is Vector2 else Vector2.INF

static func _valid_body(feet: Vector2, half: Vector2) -> bool:
	return feet.is_finite() and half.is_finite() and half.x>=0 and half.y>=0

static func _valid_heading(heading: Vector2) -> bool:
	if not heading.is_finite() or absf(heading.length_squared()-1.0)>EPSILON: return false
	var step:=roundi(heading.angle()/(PI/4.0))
	return heading.distance_squared_to(Vector2.from_angle(step*PI/4.0))<=EPSILON*EPSILON

static func _translate(polygon: PackedVector2Array, offset: Vector2) -> PackedVector2Array:
	var result:=PackedVector2Array()
	for point: Vector2 in polygon: result.append(point+offset)
	return result

static func _signed_area(polygon: PackedVector2Array) -> float:
	var area:=0.0
	var reference:=polygon[0]
	for index: int in range(polygon.size()): area+=(polygon[index]-reference).cross(polygon[(index+1)%polygon.size()]-reference)
	return area*0.5

static func _centroid(polygon: PackedVector2Array) -> Vector2:
	var weighted:=Vector2.ZERO
	var cross_sum:=0.0
	# Compute moments locally: subtracting large world-coordinate products loses
	# visible precision in Godot's Vector2 floats even for a small contact patch.
	var reference:=polygon[0]
	for index: int in range(polygon.size()):
		var a:=polygon[index]-reference
		var b:=polygon[(index+1)%polygon.size()]-reference
		var cross:=a.cross(b)
		weighted+=(a+b)*cross
		cross_sum+=cross
	return reference+weighted/(3.0*cross_sum) if absf(cross_sum)>EPSILON else reference

static func _refusal(code: String) -> Dictionary:
	return {"allowed":false,"reason_code":code,"geometry_only":true,"requires_line_of_sight":true}
