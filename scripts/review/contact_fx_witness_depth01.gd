extends RefCounted
## Presentation-only closed unit-pixel contact. Never permits/denies a logical hit.
## Definitions and immutable source PNG Images are owned/pinned by the caller.
## Resolver returns CPU Image, never a viewport/Texture2D GPU readback.
const Base=preload("res://scripts/semantic_renderer.gd")
const SCHEMA:="contact_fx_closed_source_pixels_depth_review1"
var _images: Dictionary={}
var _masks: Dictionary={}
var raster_builds:=0
var cache_hits:=0

func evaluate(commands: Array,geometry: Dictionary,resolver: Callable,head: Dictionary,surface: Dictionary,landmark: Vector2,expected_depth: int=10,target_after_actor: bool=false, contact_bounds: Rect2=Rect2()) -> Dictionary:
	if expected_depth not in [-10,10]:return _refused("unreviewed_head_depth")
	if not resolver.is_valid() or not landmark.is_finite():return _refused("invalid_context")
	if not _head_valid(head) or not _surface_valid(surface):return _refused("invalid_source_definition")
	if not geometry.get("valid") is bool or not geometry.valid:return _refused("invalid_surface")
	for key: String in ["source","source_sha256","variant_id"]:
		if not geometry.get(key) is String or geometry[key]!=surface[key]:return _refused("foreign_surface")
	if not geometry.get("draw_rect") is Rect2:return _refused("invalid_surface_transform")
	var draw: Rect2=geometry.draw_rect
	if not _integer_rect(draw) or draw.size.x>256 or draw.size.y>256:return _refused("unsupported_surface_raster")
	var selected: Dictionary={}
	for raw: Variant in commands:
		if not raw is Dictionary:return _refused("invalid_command")
		if not raw.get("kind") is String or raw.kind not in ["body","equipment"] or not raw.get("path") is String or not raw.get("source") is Rect2 or not raw.get("destination") is Rect2 or not raw.get("depth") is int:return _refused("invalid_command")
		if raw.kind=="equipment" and raw.path==head.source and raw.source==head.command_source and raw.depth==expected_depth:
			if not selected.is_empty():return _refused("ambiguous_head_command")
			selected=raw
	if selected.is_empty():return _refused("head_command_missing")
	if not Base._vector(selected.get("origin")) or selected.origin!=selected.origin.round() or not Base._number(selected.get("rotation")) or not Base._number(selected.get("factor")) or float(selected.rotation)!=float(head.rotation) or float(selected.factor)!=float(head.factor) or selected.get("destination")!=head.command_destination:return _refused("foreign_head_transform")
	var tool_image: Image=_image(str(head.source),resolver)
	var stone_image: Image=_image(str(surface.source),resolver)
	if tool_image==null or stone_image==null:return _refused("source_unavailable")
	if not Rect2(Vector2.ZERO,Vector2(tool_image.get_size())).encloses(head.command_source) or Vector2(stone_image.get_size())!=surface.native_canvas:return _refused("source_bounds_mismatch")
	var hm: Dictionary=_head_mask(selected,head,tool_image)
	var sm: Dictionary=_surface_mask(draw,surface,stone_image)
	var head_origin:=Vector2i(selected.origin)
	var stone_origin:=Vector2i(draw.position)
	var contacts: Dictionary={"overlap":[],"edge":[],"vertex":[]}
	var visible_heads:=0
	var target_hidden:=0
	for local: Vector2i in hm:
		var hp:=local+head_origin
		var visibility:=_head_visible(hp,commands,selected,resolver)
		if not visibility.valid:return _refused(str(visibility.reason_code))
		if not visibility.visible:continue
		if target_after_actor and sm.has(hp-stone_origin):target_hidden+=1;continue
		visible_heads+=1
		if sm.has(hp-stone_origin):
			contacts.overlap.append(_contact("overlap",Vector2(hp)+Vector2(.5,.5),hp,hp,hm[local],sm[hp-stone_origin]))
		for delta: Vector2i in [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]:
			var rp:=hp+delta
			if sm.has(rp-stone_origin):contacts.edge.append(_contact("edge",Vector2(hp)+Vector2(.5,.5)+Vector2(delta)*.5,hp,rp,hm[local],sm[rp-stone_origin]))
		for delta: Vector2i in [Vector2i(-1,-1),Vector2i(-1,1),Vector2i(1,-1),Vector2i(1,1)]:
			var rp:=hp+delta
			if sm.has(rp-stone_origin):contacts.vertex.append(_contact("vertex",Vector2(hp)+Vector2(.5,.5)+Vector2(delta)*.5,hp,rp,hm[local],sm[rp-stone_origin]))
	var kind:=""
	for candidate: String in ["overlap","edge","vertex"]:
		if contact_bounds.has_area():
			contacts[candidate] = contacts[candidate].filter(func(row: Dictionary) -> bool: return contact_bounds.has_point(row.point))
		if kind.is_empty() and not contacts[candidate].is_empty():
			kind = candidate
	if kind.is_empty():
		var refused:=_refused("PresentationRefused:no_closed_pixel_contact")
		refused.merge({"head_pixels":hm.size(),"visible_head_pixels":visible_heads,"target_hidden_head_pixels":target_hidden,"actual_head_depth":expected_depth,"surface_pixels":sm.size(),"cache":cache_snapshot()},true)
		return refused
	var values: Array=contacts[kind]
	values.sort_custom(func(a: Dictionary,b: Dictionary):
		var da: float=Vector2(a.point).distance_squared_to(landmark)
		var db: float=Vector2(b.point).distance_squared_to(landmark)
		if da!=db:return da<db
		if a.point.y!=b.point.y:return a.point.y<b.point.y
		return a.point.x<b.point.x)
	var chosen: Dictionary=values[0].duplicate(true)
	chosen.merge({"valid":true,"witness":true,"reason_code":"","schema":SCHEMA,"is_gate":false,"publication":false,"logical_hit_authority":false,"source":head.source,"surface_source":surface.source,"variant_id":surface.variant_id,"landmark":landmark,"positive_area":kind=="overlap","contact_counts":{"overlap":contacts.overlap.size(),"edge":contacts.edge.size(),"vertex":contacts.vertex.size()},"head_pixels":hm.size(),"visible_head_pixels":visible_heads,"target_hidden_head_pixels":target_hidden,"actual_head_depth":expected_depth,"surface_pixels":sm.size(),"cache":cache_snapshot(),"shadow_policy":surface.shadow_policy,"occlusion_scope":"Only later body/equipment commands of this authored actor; no general NPC/world visibility claim."},true)
	return chosen

func cache_snapshot() -> Dictionary:
	return {"raster_builds":raster_builds,"cache_hits":cache_hits,"masks":_masks.size(),"images":_images.size()}

func _image(path: String,resolver: Callable) -> Image:
	var source: Variant=resolver.call(path)
	if not source is Image or source.is_empty():return null
	var identity: String=path+"#"+str(source.get_instance_id())
	if not _images.has(identity):
		var image: Image=source.duplicate()
		image.convert(Image.FORMAT_RGBA8)
		_images[identity]=image
	return _images[identity]

func _head_mask(command: Dictionary,definition: Dictionary,image: Image) -> Dictionary:
	var key: String="H|"+str(definition)+"|"+str(image.get_instance_id())
	if _masks.has(key):cache_hits+=1;return _masks[key]
	var destination: Rect2=command.destination
	var region: Rect2=definition.head_region
	var source: Rect2=command.source
	var local_region:=Rect2(destination.position+(region.position-source.position)*destination.size/source.size,region.size*destination.size/source.size)
	var corners: Array[Vector2]=[]
	for p: Vector2 in [local_region.position,local_region.position+Vector2(local_region.size.x,0),local_region.end,local_region.position+Vector2(0,local_region.size.y)]:corners.append(p.rotated(float(command.rotation))*float(command.factor))
	var minimum: Vector2=corners[0]
	var maximum: Vector2=corners[0]
	for point: Vector2 in corners:minimum=minimum.min(point);maximum=maximum.max(point)
	var result: Dictionary={}
	for y: int in range(int(floorf(minimum.y)),int(ceilf(maximum.y))):
		for x: int in range(int(floorf(minimum.x)),int(ceilf(maximum.x))):
			var pixel:=Vector2i(x,y)
			var local: Vector2=(Vector2(pixel)+Vector2(.5,.5)).rotated(-float(command.rotation))/float(command.factor)
			if not destination.has_point(local):continue
			var native: Vector2=source.position+(local-destination.position)*source.size/destination.size
			var sample:=Vector2i(native.floor())
			if not region.has_point(Vector2(sample)+Vector2(.5,.5)):continue
			var color: Color=image.get_pixelv(sample)
			if color.a>0 and int(color.to_rgba32()) in definition.metal_rgba32:result[pixel]=sample
	_masks[key]=result;raster_builds+=1
	return result

func _surface_mask(draw: Rect2,definition: Dictionary,image: Image) -> Dictionary:
	var key: String="S|"+str(definition)+"|"+str(draw.size)+"|"+str(image.get_instance_id())
	if _masks.has(key):cache_hits+=1;return _masks[key]
	var result: Dictionary={}
	for y: int in range(int(draw.size.y)):
		for x: int in range(int(draw.size.x)):
			var sample:=Vector2i(((Vector2(x,y)+Vector2(.5,.5))*definition.native_canvas/draw.size).floor())
			if image.get_pixelv(sample).a<=0:continue
			var excluded:=false
			for shadow: Rect2 in definition.excluded_native_rects:
				if shadow.has_point(Vector2(sample)+Vector2(.5,.5)):excluded=true;break
			if not excluded:result[Vector2i(x,y)]=sample
	_masks[key]=result;raster_builds+=1
	return result

func _head_visible(pixel: Vector2i,commands: Array,head: Dictionary,resolver: Callable) -> Dictionary:
	var center:=Vector2(pixel)+Vector2(.5,.5)
	for raw: Dictionary in commands:
		if not raw.get("depth") is int:return {"valid":false,"reason_code":"invalid_layer_depth"}
		if int(raw.depth)<=int(head.depth):continue
		if not raw.get("path") is String or not raw.get("source") is Rect2 or not raw.get("destination") is Rect2:return {"valid":false,"reason_code":"invalid_occluding_command"}
		var local:=center
		if raw.get("kind")=="equipment":
			if not Base._vector(raw.get("origin")) or not Base._number(raw.get("rotation")) or not Base._number(raw.get("factor")) or float(raw.factor)<=0:return {"valid":false,"reason_code":"invalid_occluding_transform"}
			local=(center-Vector2(raw.origin)).rotated(-float(raw.rotation))/float(raw.factor)
		elif raw.get("kind")!="body":return {"valid":false,"reason_code":"unsupported_occluding_kind"}
		var destination: Rect2=raw.destination
		if not destination.has_area() or not destination.has_point(local):continue
		var image: Image=_image(str(raw.path),resolver)
		if image==null or not Rect2(Vector2.ZERO,Vector2(image.get_size())).encloses(raw.source):return {"valid":false,"reason_code":"occluding_source_unavailable"}
		var sample:=Vector2i((raw.source.position+(local-destination.position)*raw.source.size/destination.size).floor())
		if image.get_pixelv(sample).a>0:return {"valid":true,"visible":false}
	return {"valid":true,"visible":true}

static func _contact(kind: String,point: Vector2,hp: Vector2i,rp: Vector2i,hs: Vector2i,rs: Vector2i) -> Dictionary:
	return {"kind":kind,"point":point,"head_world_pixel":hp,"rock_world_pixel":rp,"head_source_pixel":hs,"rock_source_pixel":rs}

static func _head_valid(value: Dictionary) -> bool:
	if not _keys(value,["source","source_sha256","command_source","command_destination","rotation","factor","head_region","metal_rgba32"]):return false
	if not _source_identity(value) or not _integer_rect(value.get("command_source")) or not value.get("command_destination") is Rect2 or not _integer_rect(value.get("head_region")):return false
	if not value.command_destination.position.is_finite() or not value.command_destination.size.is_finite() or value.command_destination.size!=value.command_source.size:return false
	if not value.command_source.encloses(value.head_region) or not Base._number(value.get("rotation")) or not Base._number(value.get("factor")) or float(value.factor)<=0 or float(value.factor)>4:return false
	if not value.get("metal_rgba32") is Array or value.metal_rgba32.is_empty():return false
	for color: Variant in value.metal_rgba32:
		if not color is int or color<0 or color>4294967295:return false
	return true

static func _surface_valid(value: Dictionary) -> bool:
	if not _keys(value,["source","source_sha256","variant_id","native_canvas","shadow_policy","excluded_native_rects"]):return false
	if not _source_identity(value) or not value.get("variant_id") is String or value.variant_id.is_empty() or not Base._vector(value.get("native_canvas")) or value.native_canvas!=value.native_canvas.round() or value.native_canvas.x<=0 or value.native_canvas.y<=0:return false
	if value.get("shadow_policy") not in ["authored_source_has_no_shadow_layer","explicit_native_shadow_rects"] or not value.get("excluded_native_rects") is Array:return false
	if value.shadow_policy=="authored_source_has_no_shadow_layer" and not value.excluded_native_rects.is_empty():return false
	if value.shadow_policy=="explicit_native_shadow_rects" and value.excluded_native_rects.is_empty():return false
	for shadow: Variant in value.excluded_native_rects:
		if not _integer_rect(shadow) or not Rect2(Vector2.ZERO,value.native_canvas).encloses(shadow):return false
	return true

static func _source_identity(value: Dictionary) -> bool:
	if not value.get("source") is String or not value.source.begins_with("res://") or ".." in value.source or not value.get("source_sha256") is String or value.source_sha256.length()!=64:return false
	for character: String in value.source_sha256:
		if character not in "0123456789abcdef":return false
	return true

static func _integer_rect(value: Variant) -> bool:
	return value is Rect2 and value.position.is_finite() and value.size.is_finite() and value.has_area() and value.position==value.position.round() and value.size==value.size.round()

static func _keys(value: Dictionary,keys: Array) -> bool:
	if value.size()!=keys.size():return false
	for key: Variant in value:
		if not key is String or key not in keys:return false
	return true

static func _refused(reason: String) -> Dictionary:
	return {"valid":false,"witness":false,"reason_code":reason,"point":Vector2.INF,"schema":SCHEMA,"is_gate":false,"publication":false,"logical_hit_authority":false}
