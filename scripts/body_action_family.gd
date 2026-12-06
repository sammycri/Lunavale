extends RefCounted
const ToolResidency = preload("res://scripts/tool_sheet_residency.gd")
var _signatures: Dictionary = {}

## Production data-only body/loose-prop presenter; publication is a separate atomic gate.
## Owns strong textures; no Game, input, terrain, inventory, gear or target fit.
const Renderer=preload("res://scripts/semantic_renderer.gd")
const DIRECTIONS=["down","down_right","right","up_right","up","up_left","left","down_left"]
const BOUNDARY_ROUNDOFF: float=0.00000000000001
var clips: Dictionary={}
var textures: Dictionary={}
var error: String="unconfigured"

static func number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))

static func vector(value: Variant) -> Vector2:
	if not value is Array or value.size()!=2:return Vector2.INF
	if not number(value[0]) or not number(value[1]):return Vector2.INF
	return Vector2(float(value[0]),float(value[1]))

static func rectangle(value: Variant) -> Rect2:
	if not value is Array or value.size()!=4:return Rect2()
	for component: Variant in value:
		if not number(component):return Rect2()
	return Rect2(float(value[0]),float(value[1]),float(value[2]),float(value[3]))

static func source_hash_valid(value: String) -> bool:
	if value.length()!=64:return false
	for character: String in value:
		if character not in "0123456789abcdef":return false
	return true

static func source_descriptor_result(path: String,expected: String,size: Vector2) -> Dictionary:
	if not path.begins_with("res://") or not path.ends_with(".png") or ".." in path or "\\" in path:return {"success":false,"reason_code":"invalid_image_path","path":path,"texture":null}
	if not source_hash_valid(expected):return {"success":false,"reason_code":"invalid_source_hash","path":path,"texture":null}
	if not size.is_finite() or size.x<=0 or size.y<=0 or size!=size.round():return {"success":false,"reason_code":"invalid_source_size","path":path,"texture":null}
	return {"success":true,"reason_code":"","path":path,"texture":null}

static func imported_texture_result(path: String,expected: String,size: Vector2) -> Dictionary:
	# This helper is also exercised directly with unsaved Resource cache fixtures.
	# Only texture_result chooses the real runtime feature branch; no override flag.
	var metadata: Dictionary=source_descriptor_result(path,expected,size)
	if not metadata.success:return metadata
	if not ResourceLoader.exists(path,"Texture2D"):return {"success":false,"reason_code":"missing_imported_texture","path":path,"texture":null}
	var resource: Resource=ResourceLoader.load(path,"Texture2D")
	if not resource is Texture2D:return {"success":false,"reason_code":"invalid_imported_texture","path":path,"texture":null}
	var texture: Texture2D=resource as Texture2D
	if texture.get_size()!=size:return {"success":false,"reason_code":"imported_size_mismatch","path":path,"texture":null}
	return {"success":true,"reason_code":"","path":path,"texture":texture}

static func development_texture_result(path: String,expected: String,size: Vector2,resolver: Callable) -> Dictionary:
	var metadata: Dictionary=source_descriptor_result(path,expected,size)
	if not metadata.success:return metadata
	if not FileAccess.file_exists(path):return {"success":false,"reason_code":"missing_original_png","path":path,"texture":null}
	if FileAccess.get_sha256(path)!=expected:return {"success":false,"reason_code":"original_hash_mismatch","path":path,"texture":null}
	var image: Image=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return {"success":false,"reason_code":"original_png_decode","path":path,"texture":null}
	if Vector2(image.get_size())!=size:return {"success":false,"reason_code":"original_size_mismatch","path":path,"texture":null}
	if not resolver.is_valid():return {"success":false,"reason_code":"invalid_resolver","path":path,"texture":null}
	var texture: Variant=resolver.call(path)
	if not texture is Texture2D:return {"success":false,"reason_code":"invalid_resolved_texture","path":path,"texture":null}
	if texture.get_size()!=size:return {"success":false,"reason_code":"resolved_size_mismatch","path":path,"texture":null}
	return {"success":true,"reason_code":"","path":path,"texture":texture}

static func texture_result(path: String,expected: String,size: Vector2,resolver: Callable) -> Dictionary:
	if OS.has_feature("template"):
		# Original PNG may be absent in PCK; profile/pointer hashes protect metadata.
		# Do not hash CTEX/readback bytes as if they were the original source PNG.
		return imported_texture_result(path,expected,size)
	# Development is strict even when an imported/cached resource is available.
	return development_texture_result(path,expected,size,resolver)

func refuse(reason: String) -> bool:
	clips.clear();textures.clear();error=reason
	return false

func source_valid(source: Variant,canvas: Vector2,available: Dictionary) -> bool:
	if not source is Dictionary or not source.get("path") is String:return false
	var path: String=source.path
	if not available.has(path) or not number(source.get("depth")):return false
	if float(source.depth)!=float(int(source.depth)):return false
	var area: Rect2=rectangle(source.get("rect"))
	return area.position==area.position.round() and area.size==area.size.round() and area.size==canvas and area.position.x>=0 and area.position.y>=0 and Rect2(Vector2.ZERO,available[path].get_size()).encloses(area)

func configure(profile: Dictionary,resolver: Callable) -> bool:
	clips.clear();textures.clear();error="invalid_profile"
	if not resolver.is_valid() or profile.get("schema")!="lv_body_action_family01":return refuse("profile_schema_or_resolver")
	var hashes: Variant=profile.get("source_hashes")
	var sizes: Variant=profile.get("source_sizes")
	var directions: Variant=profile.get("directions")
	if not hashes is Dictionary or hashes.is_empty() or not directions is Dictionary or directions.is_empty():return refuse("empty_family_or_sources")
	if not sizes is Dictionary or sizes.size()!=hashes.size():return refuse("source_sizes_metadata")
	for source_path: Variant in sizes:
		if not source_path is String or not hashes.has(source_path):return refuse("source_sizes_metadata")
	var loaded: Dictionary={}
	for path: Variant in hashes:
		if not path is String or not path.begins_with("res://") or ".." in path or not hashes[path] is String:return refuse("unsafe_source")
		var source: Dictionary=texture_result(path,hashes[path],vector(sizes[path]),resolver)
		if not source.success:return refuse(str(source.reason_code)+":"+path)
		loaded[path]=source.texture
	var accepted: Dictionary={}
	for direction: Variant in directions:
		if direction not in DIRECTIONS or not directions[direction] is Dictionary:return refuse("unknown_direction")
		var item: Dictionary=directions[direction]
		var clip: Variant=item.get("clip")
		var flight: Variant=item.get("flight")
		if not clip is Dictionary or clip.get("equipment_mode")!="none" or not flight is Dictionary:return refuse("body_only_contract")
		for field: String in ["duration_ms","contact_ms","scale_height"]:
			if not number(clip.get(field)) or float(clip[field])<=0:return refuse("clip_number:"+field)
		if float(clip.contact_ms)>float(clip.duration_ms):return refuse("contact_after_duration")
		var canvas: Vector2=vector(clip.get("canvas"))
		if not canvas.is_finite() or canvas.x<=0 or canvas.y<=0 or not vector(clip.get("pivot")).is_finite() or not vector(clip.get("registration_offset")).is_finite():return refuse("clip_geometry")
		if not clip.get("frames") is Array or clip.frames.is_empty():return refuse("missing_frames")
		var last_start: float=-1
		for frame: Variant in clip.frames:
			if not frame is Dictionary or not number(frame.get("start_phase")) or not number(frame.get("start_ms")):return refuse("frame_clock")
			var start: float=float(frame.start_phase)
			if start<0 or start>=1 or start<=last_start or absf(start-float(frame.start_ms)/float(clip.duration_ms))>BOUNDARY_ROUNDOFF:return refuse("non_monotonic_frames")
			if last_start<0 and start!=0:return refuse("missing_initial_frame")
			last_start=start
			if not frame.get("layers") is Array or frame.layers.is_empty():return refuse("empty_layers")
			for layer: Variant in frame.layers:
				if not source_valid(layer,canvas,loaded):return refuse("body_source")
			if not source_valid(frame.get("held_grain_layer"),canvas,loaded) or not frame.get("held_grain_visible") is bool:return refuse("held_prop_source")
			if not vector(frame.get("primary_hand")).is_finite():return refuse("primary_hand")
		if not flight.get("path") is String or not loaded.has(flight.path):return refuse("flight_source")
		var area: Rect2=rectangle(flight.get("rect"))
		if area.position!=area.position.round() or area.size!=area.size.round() or area.size.x<=0 or area.size.y<=0 or not Rect2(Vector2.ZERO,loaded[flight.path].get_size()).encloses(area):return refuse("flight_rect")
		for field: String in ["release_ms","landing_ms","arc_height","depth","ground_distance","reference_height"]:
			if not number(flight.get(field)):return refuse("flight_number:"+field)
		if float(flight.release_ms)<0 or float(flight.landing_ms)<=float(flight.release_ms) or float(flight.landing_ms)>float(clip.duration_ms) or float(flight.ground_distance)<=0 or float(flight.reference_height)<=0:return refuse("flight_interval_or_scale")
		if float(flight.depth)!=float(int(flight.depth)):return refuse("flight_depth")
		for field: String in ["release_socket","heading","sprite_anchor"]:
			if not vector(flight.get(field)).is_finite():return refuse("flight_vector:"+field)
		if absf(vector(flight.heading).length_squared()-1.0)>.000001:return refuse("flight_heading")
		accepted[direction]=item.duplicate(true)
	clips=accepted;textures=loaded;error=""
	_signatures = hashes.duplicate()
	return true

func archive_diagonal_sheets(cache: Dictionary) -> int:
	var by_view := {}
	for view: String in clips:
		var sources := {}
		sources[clips[view].flight.path] = true
		for frame: Dictionary in clips[view].clip.frames:
			ToolResidency.add_layers(sources, frame.layers)
			sources[frame.held_grain_layer.path] = true
		by_view[view] = sources
	return ToolResidency.archive(textures, by_view, _signatures, cache)

func texture(path: String) -> Texture2D:
	return ToolResidency.fetch(textures, path)


func prepare(direction: String,phase: float,feet: Vector2,height: float=47.0,prop_available: bool=false,landing_target: Vector2=Vector2.INF) -> Dictionary:
	if not clips.has(direction) or not is_finite(phase) or not feet.is_finite() or not is_finite(height) or height<=0:return {"valid":false,"reason":"invalid_body_request"}
	var item: Dictionary=clips[direction]
	var clip: Dictionary=item.clip
	var p: float=clampf(phase,0,1)
	var key: int=0
	for index: int in range(1,clip.frames.size()):
		if p+BOUNDARY_ROUNDOFF>=float(clip.frames[index].start_phase):key=index
		else:break
	var row: Dictionary=clip.frames[key]
	var canvas: Vector2=vector(clip.canvas)
	var factor: float=height/float(clip.scale_height)
	var size: Vector2=(canvas*factor).round()
	var origin: Vector2=(feet-vector(clip.pivot)*factor+vector(clip.registration_offset)*factor).round()
	var commands: Array[Dictionary]=[]
	for layer: Dictionary in row.layers:
		commands.append({"kind":"body","path":str(layer.path),"source":rectangle(layer.rect),"destination":Rect2(origin,size),"depth":int(layer.depth)})
	var held_visible: bool=prop_available and bool(row.held_grain_visible)
	if held_visible:
		var held: Dictionary=row.held_grain_layer
		commands.append({"kind":"body","path":str(held.path),"source":rectangle(held.rect),"destination":Rect2(origin,size),"depth":int(held.depth)})
	var flight: Dictionary=item.flight
	var grain: Dictionary={"visible":false}
	var ms: float=p*float(clip.duration_ms)
	if prop_available and ms>=float(flight.release_ms) and ms<float(flight.landing_ms):
		var t: float=clampf((ms-float(flight.release_ms))/(float(flight.landing_ms)-float(flight.release_ms)),0,1)
		var hand: Vector2=origin+vector(flight.release_socket)*size/canvas
		var landing: Vector2=feet+vector(flight.heading)*float(flight.ground_distance)*height/float(flight.reference_height)
		if landing_target.is_finite():
			landing = landing_target
		var at: Vector2=hand.lerp(landing,t)+Vector2(0,-float(flight.arc_height)*sin(t*PI)*height/float(flight.reference_height))
		grain={"visible":true,"progress":t,"from":hand,"landing":landing,"at":at}
		var area: Rect2=rectangle(flight.rect)
		commands.append({"kind":"body","path":str(flight.path),"source":area,"destination":Rect2((at-vector(flight.sprite_anchor)*factor).round(),(area.size*factor).round()),"depth":int(flight.depth)})
	commands.sort_custom(func(a: Dictionary,b: Dictionary):return int(a.depth)<int(b.depth))
	return {"valid":true,"equipment_mode":"none","frame":key,"phase":p,"body_origin":origin,"body_size":size,"primary_hand":origin+vector(row.primary_hand)*size/canvas,"commands":commands,"grain":grain,"grains_available":prop_available,"held_grain_visible":held_visible}

func draw(canvas: CanvasItem,direction: String,phase: float,feet: Vector2,height: float,tint: Color,prop_available: bool=false,landing_target: Vector2=Vector2.INF) -> bool:
	if canvas==null or not is_instance_valid(canvas):return false
	var pose: Dictionary=prepare(direction,phase,feet,height,prop_available,landing_target)
	if not pose.get("valid",false):return false
	return Renderer.draw_commands(canvas,Renderer.resolve_commands(pose.commands,Callable(self,"texture")),tint)
