class_name TileResourceGeometry
extends RefCounted
## Opt-in mineral deployment geometry. No catalog publication, Game, save, action
## clock, target selection or file access. PNG bytes are supplied by the caller.
## All authored points are ABSOLUTE native-canvas coordinates, including ground,
## support, upper face, sorting and impact. resource.pos is the reservation center.
## A single fixed, rounded destination rect maps ALL those points to the world.
const Grid := preload("res://scripts/world_grid.gd")
const Space := preload("res://scripts/visual_space.gd")
const REVISION := "tile_resource_absolute_native_raster_v1"
const EPS := 0.0001
const CENTER_EPS_NATIVE := 0.0001

static func variant_key(kind: String, tile_size: Vector2i) -> String:
	if kind.is_empty() or tile_size not in Grid.FOOTPRINT_SIZES: return ""
	return "%s/%dx%d" % [kind,tile_size.x,tile_size.y]

static func compile_variant(raw: Dictionary, png_bytes: PackedByteArray) -> Dictionary:
	if raw.get("schema_version")!="1.0.0" or raw.get("profile_id")!=Space.PROFILE_ID: return _error("unsupported_schema_or_scale")
	for key: String in ["variant_id","kind","path","source_sha256","review_status"]:
		if not raw.get(key) is String or str(raw[key]).is_empty(): return _error("missing_"+key)
	if raw.review_status not in ["pending","approved"] or not raw.get("fixture") is bool: return _error("invalid_review_state")
	if raw.fixture and raw.review_status=="approved": return _error("fixture_cannot_be_approved")
	var path: String=raw.path
	if not path.begins_with("res://") or not path.ends_with(".png") or ".." in path or "\\" in path: return _error("invalid_source_path")
	if not _sha256_text(raw.source_sha256) or png_bytes.is_empty() or _hash(png_bytes)!=str(raw.source_sha256).to_lower(): return _error("source_hash_mismatch")
	var size_native: Vector2=_point(raw.get("native_canvas"))
	if not size_native.is_finite() or size_native.x<=0 or size_native.y<=0 or size_native!=size_native.round(): return _error("invalid_native_canvas")
	var tiles: Vector2=_point(raw.get("tile_size"))
	if not tiles.is_finite() or tiles.x not in [1.0,2.0] or tiles.y not in [1.0,2.0]: return _error("invalid_tile_size")
	var image:=Image.new()
	if image.load_png_from_buffer(png_bytes)!=OK or Vector2(image.get_size())!=size_native: return _error("source_canvas_mismatch")
	image.convert(Image.FORMAT_RGBA8)
	var alpha_bounds: Rect2i=_alpha_bounds(image)
	if not alpha_bounds.has_area(): return _error("empty_source_alpha")
	# A caller's claimed alpha bounds never replace measurement of every alpha>0
	# pixel; even a faint halo outside the reservation must be refused.
	var ground: Vector2=_point(raw.get("ground_anchor_native"))
	var sort_anchor: Vector2=_point(raw.get("sort_anchor_native"))
	var impact: Vector2=_point(raw.get("impact_anchor_native"))
	var canvas_rect:=Rect2(Vector2.ZERO,size_native)
	for point: Vector2 in [ground,sort_anchor,impact]:
		if not point.is_finite() or not _contains_point(canvas_rect,point): return _error("invalid_native_anchor")
	var support: PackedVector2Array=_polygon(raw.get("support_polygon_native"),canvas_rect)
	var face: PackedVector2Array=_polygon(raw.get("face_polygon_native"),canvas_rect)
	if support.is_empty() or face.is_empty(): return _error("invalid_native_polygon")
	if _centroid(support).distance_to(ground)>CENTER_EPS_NATIVE: return _error("support_not_centered_on_ground_anchor")
	if not Geometry2D.is_point_in_polygon(sort_anchor,support): return _error("sort_anchor_outside_support")
	if not Geometry2D.is_point_in_polygon(impact,face): return _error("impact_anchor_outside_face")
	if not _number(raw.get("face_height_world")) or float(raw.face_height_world)<=0: return _error("invalid_face_height")
	var draw_size: Vector2=(size_native*Space.WORLD_SCALE).round()
	if draw_size.x<=0 or draw_size.y<=0: return _error("empty_raster_canvas")
	var tile_size:=Vector2i(tiles)
	var reservation_size:=Vector2(tile_size)*Grid.SIZE
	if draw_size.x<reservation_size.x or draw_size.y<reservation_size.y: return _error("native_canvas_smaller_than_reservation")
	var raster_scale: Vector2=draw_size/size_native
	var alpha_extent: Vector2=Vector2(alpha_bounds.size)*raster_scale
	if (tile_size.x==2 and alpha_extent.x<=Grid.SIZE+EPS) or (tile_size.y==2 and alpha_extent.y<=Grid.SIZE+EPS): return _error("opaque_extent_does_not_span_multiple_tiles")
	var projected:=PackedVector2Array()
	for point: Vector2 in face: projected.append(point+Vector2(0,float(raw.face_height_world)/raster_scale.y))
	for outside: PackedVector2Array in Geometry2D.clip_polygons(projected,support):
		if absf(_area_twice(outside))>EPS: return _error("face_projection_outside_support")
	var ideal_alpha:=Rect2((Vector2(alpha_bounds.position)-ground)*raster_scale,Vector2(alpha_bounds.size)*raster_scale)
	# Grid centers are integral. Non-tie rounding has one offset; exact half ties
	# can round either way across positive/negative map coordinates. Prove both.
	for dx: float in _rounding_offsets(ground.x*raster_scale.x):
		for dy: float in _rounding_offsets(ground.y*raster_scale.y):
			if not _encloses(Rect2(-reservation_size/2,reservation_size),Rect2(ideal_alpha.position+Vector2(dx,dy),ideal_alpha.size)): return _error("source_alpha_outside_reservation")
	var profile: Dictionary={"compiled_by":REVISION,"variant_id":str(raw.variant_id),"kind":str(raw.kind),
		"variant_key":variant_key(raw.kind,tile_size),"tile_size":tile_size,"source":path,"source_sha256":str(raw.source_sha256).to_lower(),
		"source_pixel_sha256":_hash(_canonical_rgba(image)),"native_canvas":Vector2i(size_native),"alpha_bounds_native":alpha_bounds,
		"ground_anchor_native":ground,"support_native":support,"face_native":face,"sort_anchor_native":sort_anchor,"impact_anchor_native":impact,
		"face_height_world":float(raw.face_height_world),"draw_size":draw_size,"raster_scale":raster_scale,
		"fixture":bool(raw.fixture),"art_approved":raw.review_status=="approved","review_status":str(raw.review_status)}
	return {"valid":true,"reason_code":"","profile":profile}

static func compile_variants(definitions: Array, png_sources: Dictionary) -> Dictionary:
	# Partial authoring sets are allowed here, never silently completed. A caller
	# requesting another footprint gets missing_variant, not a resized small rock.
	var variants: Dictionary={}
	var ids: Dictionary={}
	var source_owners: Dictionary={}
	var errors: Array[Dictionary]=[]
	for value: Variant in definitions:
		if not value is Dictionary:
			errors.append({"reason_code":"invalid_definition"}); continue
		var raw: Dictionary=value
		var source: Variant=png_sources.get(raw.get("path",""))
		if not source is PackedByteArray:
			errors.append({"variant_id":raw.get("variant_id",""),"reason_code":"missing_source_bytes"}); continue
		var compiled: Dictionary=compile_variant(raw,source)
		if not compiled.valid:
			errors.append({"variant_id":raw.get("variant_id",""),"reason_code":compiled.reason_code}); continue
		var profile: Dictionary=compiled.profile
		var key: String=profile.variant_key
		if variants.has(key) or ids.has(profile.variant_id):
			errors.append({"variant_id":profile.variant_id,"reason_code":"duplicate_variant"}); continue
		var pixels: String=str(profile.native_canvas)+":"+str(profile.source_pixel_sha256)
		if source_owners.has(pixels) and source_owners[pixels]!=profile.tile_size:
			errors.append({"variant_id":profile.variant_id,"reason_code":"same_art_reused_for_another_size"}); continue
		source_owners[pixels]=profile.tile_size
		ids[profile.variant_id]=true
		variants[key]=profile
	if definitions.is_empty(): errors.append({"reason_code":"empty_variant_set"})
	if not errors.is_empty(): return {"valid":false,"reason_code":"invalid_variant_set","errors":errors,"variants":{}}
	return {"valid":true,"reason_code":"","errors":[],"variants":variants}

static func publication_gate(variants: Dictionary, required_keys: Array[String]) -> Dictionary:
	# The future production catalog declares its complete supported set. This
	# helper never promotes pending data or invents another footprint/material.
	var errors: Array[Dictionary]=[]
	var required: Dictionary={}
	for key: String in required_keys:
		if key.is_empty() or required.has(key): errors.append({"variant_key":key,"reason_code":"invalid_required_variant"})
		required[key]=true
	if required.is_empty(): errors.append({"reason_code":"empty_required_set"})
	for key: Variant in variants:
		if not key is String or not required.has(key): errors.append({"variant_key":str(key),"reason_code":"unexpected_variant"})
	for key: String in required:
		var value: Variant=variants.get(key)
		if not value is Dictionary:
			errors.append({"variant_key":key,"reason_code":"missing_variant"}); continue
		var profile: Dictionary=value
		if not _compiled_shape(profile,key):
			errors.append({"variant_key":key,"reason_code":"invalid_compiled_variant"}); continue
		if profile.get("fixture")!=false or profile.get("art_approved")!=true or profile.get("review_status")!="approved": errors.append({"variant_key":key,"reason_code":"unapproved_or_fixture_variant"})
	return {"valid":errors.is_empty(),"reason_code":"" if errors.is_empty() else "publication_gate_failed","errors":errors}

static func resolve(resource: Dictionary, variants: Dictionary) -> Dictionary:
	if not resource.get("id") is String or str(resource.id).is_empty() or not resource.get("kind") is String: return _error("invalid_resource_identity")
	# Unlike WorldGrid's legacy query fallback, deployment requires explicit size.
	if not resource.get("tile_origin") is Vector2i or not resource.get("tile_size") is Vector2i: return _error("explicit_footprint_required")
	var occupied: Rect2i=Grid.footprint(resource)
	if not occupied.has_area(): return _error("invalid_resource_footprint")
	var reservation:=Rect2(Vector2(occupied.position)*Grid.SIZE,Vector2(occupied.size)*Grid.SIZE)
	var center: Vector2=reservation.get_center()
	if not resource.get("pos") is Vector2 or not Vector2(resource.pos).is_finite() or Vector2(resource.pos)!=center: return _error("resource_position_not_reservation_center")
	var key: String=variant_key(resource.kind,occupied.size)
	var value: Variant=variants.get(key)
	if not value is Dictionary: return _error("missing_variant")
	var profile: Dictionary=value
	if not _compiled_shape(profile,key) or profile.tile_size!=occupied.size or profile.kind!=resource.kind: return _error("invalid_compiled_variant")
	var scale: Vector2=profile.raster_scale
	var origin: Vector2=(center-Vector2(profile.ground_anchor_native)*scale).round()
	var draw_rect:=Rect2(origin,Vector2(profile.draw_size))
	var alpha: Rect2i=profile.alpha_bounds_native
	var alpha_world:=Rect2(origin+Vector2(alpha.position)*scale,Vector2(alpha.size)*scale)
	if not _encloses(reservation,alpha_world): return _error("resolved_alpha_outside_reservation")
	var support: PackedVector2Array=_mapped_polygon(profile.support_native,origin,scale)
	var face: PackedVector2Array=_mapped_polygon(profile.face_native,origin,scale)
	var ground: Vector2=origin+Vector2(profile.ground_anchor_native)*scale
	return {"valid":true,"reason_code":"","variant_id":profile.variant_id,"variant_key":key,"resource_id":str(resource.id),"kind":str(resource.kind),
		"source":profile.source,"source_sha256":profile.source_sha256,"source_pixel_sha256":profile.source_pixel_sha256,
		"tile_size":occupied.size,"footprint":occupied,"reservation_world":reservation,"logical_ground_center":center,
		"ground_anchor_world":ground,"anchor_rounding_offset":ground-center,"draw_rect":draw_rect,"raster_scale":scale,
		"native_canvas":profile.native_canvas,"alpha_bounds_native":alpha,"alpha_bounds_world":alpha_world,
		"support":support,"support_centroid":_centroid(support),"face":face,"face_height_world":profile.face_height_world,
		"sort_position":origin+Vector2(profile.sort_anchor_native)*scale,"impact_point":origin+Vector2(profile.impact_anchor_native)*scale,
		"fixture":profile.fixture,"art_approved":profile.art_approved,"review_status":profile.review_status}

static func _compiled_shape(profile: Dictionary, key: String) -> bool:
	if profile.get("compiled_by")!=REVISION or profile.get("variant_key")!=key or not profile.get("tile_size") is Vector2i or not profile.get("kind") is String: return false
	if variant_key(profile.kind,profile.tile_size)!=key: return false
	if not profile.get("native_canvas") is Vector2i or not profile.get("alpha_bounds_native") is Rect2i: return false
	var canvas:=Vector2(profile.native_canvas)
	if canvas.x<=0 or canvas.y<=0 or not profile.alpha_bounds_native.has_area(): return false
	if not Rect2i(Vector2i.ZERO,profile.native_canvas).encloses(profile.alpha_bounds_native): return false
	if not profile.get("draw_size") is Vector2 or not profile.get("raster_scale") is Vector2: return false
	if profile.draw_size!=(canvas*Space.WORLD_SCALE).round() or profile.raster_scale!=profile.draw_size/canvas: return false
	for name: String in ["ground_anchor_native","sort_anchor_native","impact_anchor_native"]:
		if not profile.get(name) is Vector2 or not Vector2(profile[name]).is_finite(): return false
	for name: String in ["support_native","face_native"]:
		if not profile.get(name) is PackedVector2Array or profile[name].size()<3: return false
		for point: Vector2 in profile[name]:
			if not point.is_finite(): return false
		if absf(_area_twice(profile[name]))<=EPS: return false
	if not _number(profile.get("face_height_world")) or float(profile.face_height_world)<=0: return false
	for name: String in ["source","source_sha256","source_pixel_sha256","variant_id","review_status"]:
		if not profile.get(name) is String or str(profile[name]).is_empty(): return false
	if not _sha256_text(profile.source_sha256) or not _sha256_text(profile.source_pixel_sha256): return false
	if not profile.get("fixture") is bool or not profile.get("art_approved") is bool or profile.review_status not in ["pending","approved"]: return false
	if profile.art_approved!=(profile.review_status=="approved") or (profile.fixture and profile.art_approved): return false
	return true

static func _alpha_bounds(image: Image) -> Rect2i:
	var low:=Vector2i(image.get_width(),image.get_height())
	var high:=Vector2i(-1,-1)
	for y: int in range(image.get_height()):
		for x: int in range(image.get_width()):
			if image.get_pixel(x,y).a<=0: continue
			low=Vector2i(mini(low.x,x),mini(low.y,y))
			high=Vector2i(maxi(high.x,x),maxi(high.y,y))
	return Rect2i(low,high-low+Vector2i.ONE) if high.x>=0 else Rect2i()

static func _canonical_rgba(image: Image) -> PackedByteArray:
	var bytes: PackedByteArray=image.get_data()
	for offset: int in range(0,bytes.size(),4):
		if bytes[offset+3]==0:
			bytes[offset]=0; bytes[offset+1]=0; bytes[offset+2]=0
	return bytes

static func _point(value: Variant) -> Vector2:
	if not value is Array or value.size()!=2 or not _number(value[0]) or not _number(value[1]): return Vector2.INF
	return Vector2(float(value[0]),float(value[1]))

static func _number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))

static func _polygon(value: Variant, canvas: Rect2) -> PackedVector2Array:
	var result:=PackedVector2Array()
	if not value is Array or value.size()<3: return result
	for pair: Variant in value:
		var point: Vector2=_point(pair)
		if not point.is_finite() or not _contains_point(canvas,point): return PackedVector2Array()
		result.append(point)
	if absf(_area_twice(result))<=EPS: return PackedVector2Array()
	for i: int in range(result.size()):
		var following: int=(i+1)%result.size()
		if result[i].distance_to(result[following])<=EPS: return PackedVector2Array()
		for j: int in range(i+1,result.size()):
			var end: int=(j+1)%result.size()
			if j==following or end==i: continue
			if Geometry2D.segment_intersects_segment(result[i],result[following],result[j],result[end])!=null: return PackedVector2Array()
	return result

static func _area_twice(points: PackedVector2Array) -> float:
	var area:=0.0
	if points.size()<3: return area
	var base: Vector2=points[0]
	for i: int in range(points.size()): area+=(points[i]-base).cross(points[(i+1)%points.size()]-base)
	return area

static func _centroid(points: PackedVector2Array) -> Vector2:
	var base: Vector2=points[0]
	var sum:=Vector2.ZERO
	var area:=0.0
	for i: int in range(points.size()):
		var a: Vector2=points[i]-base
		var b: Vector2=points[(i+1)%points.size()]-base
		var cross_value: float=a.cross(b)
		area+=cross_value
		sum+=(a+b)*cross_value
	return base+sum/(3*area)

static func _mapped_polygon(points: PackedVector2Array, origin: Vector2, scale: Vector2) -> PackedVector2Array:
	var mapped:=PackedVector2Array()
	for point: Vector2 in points: mapped.append(origin+point*scale)
	return mapped

static func _rounding_offsets(value: float) -> Array[float]:
	if absf((value-floorf(value))-0.5)<=EPS: return [-0.5,0.5]
	return [value-roundf(value)]

static func _contains_point(rect: Rect2, point: Vector2) -> bool:
	return point.x>=rect.position.x-EPS and point.y>=rect.position.y-EPS and point.x<=rect.end.x+EPS and point.y<=rect.end.y+EPS

static func _encloses(outer: Rect2, inner: Rect2) -> bool:
	return _contains_point(outer,inner.position) and _contains_point(outer,inner.end)

static func _sha256_text(value: String) -> bool:
	if value.length()!=64: return false
	for character: String in value.to_lower():
		if character not in "0123456789abcdef": return false
	return true

static func _hash(bytes: PackedByteArray) -> String:
	var context:=HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	return context.finish().hex_encode()

static func _error(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason,"profile":{},"variants":{}}
