extends RefCounted
## Pure supplied-pose optical diagnostic. Never calls Game/World/input/damage/FX.
## N/NW/NE have negative head depth: no hardcoded foreground10 assumption.
const Raster=preload("res://scripts/review/contact_fx_witness.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const HEADS="res://docs/evidence/e1_mining_r2_8views_20261030/plan01/head_definitions01.json"
const COHORT="res://docs/evidence/e1_mining_r2_8views_20261030/plan01/cohort_proposal01.json"
const HEADS_SHA="c231af7f269702c2724ec4cd168a6b43dfe170b45df964f2b70d5f5dce3d48d6"
const COHORT_SHA="877ba56bcfd7f9396351f88cf3d3f24bc56caaa6f17fcd466d85a2250a9c4de6"
const ROCK="res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const ROCK_SHA="23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
var valid:=false
var error:=""
var heads: Dictionary={}
var pins: Dictionary={}
var images: Dictionary={}
var raster=Raster.new()
var readings: Dictionary={}
var calls:=0
var observation_cache_hits:=0
var surface: Dictionary={"source":ROCK,"source_sha256":ROCK_SHA,"variant_id":"copper_2x2_large01_take02","native_canvas":Vector2(80,80),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}

func _init() -> void:
	if FileAccess.get_sha256(HEADS)!=HEADS_SHA or FileAccess.get_sha256(COHORT)!=COHORT_SHA:error="metadata_or_cohort_pin";return
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(HEADS))
	var closed: Variant=JSON.parse_string(FileAccess.get_file_as_string(COHORT))
	if not raw is Dictionary or not raw.get("directions") is Dictionary or not closed is Dictionary or not closed.get("pins") is Dictionary:error="metadata_schema";return
	pins=closed.pins.duplicate(true)
	for direction: String in ["down","down_right","right","up_right","up","up_left","left","down_left"]:
		if not raw.directions.get(direction) is Dictionary:error="missing_direction:"+direction;return
		var value: Dictionary=raw.directions[direction].duplicate(true)
		for field: String in ["command_source","command_destination","head_region"]:value[field]=Motion._rect(value.get(field))
		var colors: Array=[]
		for color: Variant in value.get("metal_rgba32",[]):colors.append(int(color))
		value["metal_rgba32"]=colors
		if not Raster._head_valid(value) or pins.get(value.source,"")!=value.source_sha256:error="invalid_head:"+direction;return
		heads[direction]=value
	if pins.get(ROCK,"")!=ROCK_SHA:error="surface_pin";return
	valid=true

func source_image(path: String) -> Image:
	if images.has(path):return images[path]
	if not pins.has(path) or not path.ends_with(".png") or FileAccess.get_sha256(path)!=str(pins[path]):error="unclosed_or_changed_image:"+path;return null
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:error="PNG_decode:"+path;return null
	image.convert(Image.FORMAT_RGBA8);images[path]=image
	return image

func snapshot() -> Dictionary:
	return {"valid":valid and error.is_empty(),"error":error,"heads":heads.size(),"calls":calls,"observation_cache_hits":observation_cache_hits,"images":images.size(),"readings":readings.size(),"raster":raster.cache_snapshot(),"logical_authority":false,"publication":false}

func observe(direction: String,prepared: Dictionary,geometry: Dictionary,applied: Dictionary,actor_y: float) -> Dictionary:
	calls+=1
	if not valid or not error.is_empty():return _refuse(error)
	if not heads.has(direction) or not prepared.get("valid",false) or not prepared.get("commands") is Array or not prepared.get("working_edge") is Vector2:return _refuse("invalid_prepared_pose")
	if not geometry.get("valid",false) or geometry.get("source","")!=ROCK or geometry.get("source_sha256","")!=ROCK_SHA or geometry.get("variant_id","")!=surface.variant_id or not geometry.get("draw_rect") is Rect2:return _refuse("invalid_actual_surface")
	var draw: Rect2=geometry.draw_rect
	if not Raster._integer_rect(draw) or draw.size.x>256 or draw.size.y>256:return _refuse("unsupported_surface_raster")
	var commands: Array=prepared.commands
	var head: Dictionary=heads[direction]
	var selected: Dictionary={}
	for item: Variant in commands:
		if not item is Dictionary:return _refuse("invalid_command")
		if item.get("kind","")=="equipment" and item.get("path","")==head.source and item.get("source")==head.command_source:
			if not selected.is_empty():return _refuse("ambiguous_head_command")
			selected=item
	if selected.is_empty():return _refuse("head_command_missing")
	if not selected.get("origin") is Vector2 or selected.origin!=selected.origin.round() or selected.get("destination")!=head.command_destination or float(selected.get("rotation",INF))!=float(head.rotation) or float(selected.get("factor",0))!=float(head.factor) or not selected.get("depth") is int:return _refuse("foreign_head_transform")
	var signature: String=var_to_str([direction,commands,geometry.draw_rect,geometry.sort_position,not applied.is_empty(),actor_y])
	if readings.has(signature):observation_cache_hits+=1;return readings[signature].duplicate(true)
	var tool: Image=raster._image(str(head.source),Callable(self,"source_image"))
	var rock: Image=raster._image(ROCK,Callable(self,"source_image"))
	if tool==null or rock==null or not Rect2(Vector2.ZERO,Vector2(tool.get_size())).encloses(head.command_source) or Vector2(rock.get_size())!=surface.native_canvas:return _refuse("source_unavailable_or_bounds")
	var hm: Dictionary=raster._head_mask(selected,head,tool)
	var sm: Dictionary=raster._surface_mask(draw,surface,rock)
	var fill: Dictionary=head.duplicate(true)
	var fill_colors: Array=[]
	for color: int in head.metal_rgba32:
		if color!=0x242a2aff:fill_colors.append(color)
	fill["metal_rgba32"]=fill_colors
	var fm: Dictionary=raster._head_mask(selected,fill,tool)
	var after: bool=applied.is_empty() and float(geometry.sort_position.y)>actor_y
	var all_measure: Dictionary=_measure(hm,sm,selected,commands,draw,prepared.working_edge,after)
	if not all_measure.get("valid",false):return _refuse(str(all_measure.get("reason_code","visibility")))
	var fill_measure: Dictionary=_measure(fm,sm,selected,commands,draw,prepared.working_edge,after)
	if not fill_measure.get("valid",false):return _refuse(str(fill_measure.get("reason_code","fill_visibility")))
	var result: Dictionary={"enabled":true,"observer_context_valid":true,"direction":direction,"pose_freshly_prepared":true,"head_depth":selected.depth,"head_definition":head.duplicate(true),"surface_definition":surface.duplicate(true),"geometry":geometry.duplicate(true),"landmark_rendered":prepared.working_edge,"contact_expected":prepared.get("contact_expected",null),"native_working_edge":prepared.get("native_working_edge",null),"metal":all_measure,"steel_fill_only_sensitivity":fill_measure,"closed_pixel_source_witness":all_measure.witness,"nearest_closed_source_pixel_gap":all_measure.nearest_gap,"applied_partition":{"split":not applied.is_empty(),"behind":applied.get("behind",[]).size(),"foreground":applied.get("foreground",[]).size(),"sort_y":applied.get("sort_y",null)},"target_drawn_after_unpartitioned_hero":after,"general_world_visibility_claim":false,"logical_or_FX_authority":false,"source_mask_warning":"Regional opaque contour is shared ink; steel-fill sensitivity is reported separately. Never diagnose artwork solely from contour/fill disagreement.","scope":"Actual K2 source head vs opaque actual copper; own actor occlusion and explicit target cover only. No retarget/hit authority. No requirement that a witness exists."}
	readings[signature]=result.duplicate(true)
	return result

func _measure(mask: Dictionary,stone: Dictionary,head: Dictionary,commands: Array,draw: Rect2,landmark: Vector2,target_after: bool) -> Dictionary:
	var visible: Array[Vector2i]=[]
	var hidden:=0
	var covers:=0
	var origin:=Vector2i(head.origin)
	var stone_origin:=Vector2i(draw.position)
	var contacts: Array[Dictionary]=[]
	for local: Vector2i in mask:
		var hp: Vector2i=local+origin
		var visibility: Dictionary=raster._head_visible(hp,commands,head,Callable(self,"source_image"))
		if not visibility.get("valid",false):return {"valid":false,"reason_code":visibility.get("reason_code","visibility")}
		if not visibility.visible:hidden+=1;continue
		visible.append(local)
		if target_after and stone.has(hp-stone_origin):covers+=1
		for delta: Vector2i in [Vector2i.ZERO,Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1),Vector2i(-1,-1),Vector2i(-1,1),Vector2i(1,-1),Vector2i(1,1)]:
			var rp: Vector2i=hp+delta
			if not stone.has(rp-stone_origin):continue
			var kind: String="overlap" if delta==Vector2i.ZERO else "edge" if delta.x==0 or delta.y==0 else "vertex"
			contacts.append({"kind":kind,"point":Vector2(hp)+Vector2(.5,.5)+Vector2(delta)*.5,"head_world_pixel":hp,"rock_world_pixel":rp,"head_source_pixel":mask[local],"rock_source_pixel":stone[rp-stone_origin]})
	var witness: Dictionary={"valid":true,"witness":false,"reason_code":"no_closed_visible_source_contact","logical_authority":false,"FX_authority":false}
	var closest: Dictionary={}
	var minimum: float=INF
	if not contacts.is_empty():
		contacts.sort_custom(func(a: Dictionary,b: Dictionary):
			var order: Dictionary={"overlap":0,"edge":1,"vertex":2}
			if order[a.kind]!=order[b.kind]:return int(order[a.kind])<int(order[b.kind])
			var da: float=Vector2(a.point).distance_squared_to(landmark)
			var db: float=Vector2(b.point).distance_squared_to(landmark)
			if da!=db:return da<db
			return a.point.y<b.point.y if a.point.y!=b.point.y else a.point.x<b.point.x)
		witness.merge(contacts[0],true);witness["witness"]=true;witness["reason_code"]=""
		minimum=0.0;closest=contacts[0].duplicate(true)
	else:
		for local: Vector2i in visible:
			var hp: Vector2i=local+origin
			for cell: Vector2i in stone:
				var rp: Vector2i=cell+stone_origin
				var dx: float=maxf(0,absf(float(hp.x-rp.x))-1.0)
				var dy: float=maxf(0,absf(float(hp.y-rp.y))-1.0)
				var distance: float=dx*dx+dy*dy
				if distance<minimum:
					minimum=distance
					closest={"head_world_pixel":hp,"rock_world_pixel":rp,"head_source_pixel":mask[local],"rock_source_pixel":stone[cell],"scope":"Nearest distance pair is NOT a contact/FX point"}
	return {"valid":true,"head_pixels":mask.size(),"visible_after_own_actor":visible.size(),"hidden_by_own_actor":hidden,"covered_by_later_target":covers,"surface_pixels":stone.size(),"witness":witness,"nearest_gap":sqrt(minimum) if is_finite(minimum) else null,"closest_pair_not_authority":closest,"general_world_visibility_claim":false}

static func _refuse(reason: String) -> Dictionary:
	return {"enabled":true,"observer_context_valid":false,"reason_code":reason,"logical_or_FX_authority":false}
