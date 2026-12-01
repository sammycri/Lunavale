extends RefCounted
## Own SE source presenter only. No Game, input, equipment, target lookup or Core
## catalog injection. All textures are strongly cached once at configure.
const Renderer=preload("res://scripts/semantic_renderer.gd")
const FIXTURE="res://assets/art/action_v6/seed_southeast_pose01/rig_cycle01/fixture.json"
const FIXTURE_SHA="740905a94ca54dc0f4b5ee18fd2b707a3e942b9699902d8d90c88345a0f7f7e4"
const GRAIN="res://assets/art/action_v6/seed_south_pose01/grain01/full.png"
const BASE="res://assets/art/action_v6/seed_southeast_pose01/rig_cycle01/body_base.png"
const HEADING=Vector2(0.7071067811865476,0.7071067811865476)
const RELEASE_SOCKET=Vector2(50,43)
const CONTACT_NATIVE=Vector2(53.062755184280135,81.06275518428014)
const REGISTRATION=Vector2.ZERO
const ARC_HEIGHT=4.0
const DURATION_MS=[20,30,30,40,40,30,30,30,30,20,20]
const START_MS=[0,20,50,80,120,160,190,220,250,280,300]
var plane_order: Array[Dictionary]=[]
var clip: Dictionary={}
var textures: Dictionary={}
var error: String="unconfigured"
var configure_calls: int=0
var texture_requests: int=0
func refuse(reason: String) -> bool:error=reason;clip={};textures={};plane_order.clear();return false
static func number(v: Variant) -> bool:return (v is int or v is float) and is_finite(float(v))
static func v2(v: Variant) -> Vector2:
	if not v is Array or v.size()!=2:return Vector2.INF
	for n: Variant in v:
		if not number(n):return Vector2.INF
	return Vector2(float(v[0]),float(v[1]))
static func rect(v: Variant) -> Rect2:
	if not v is Array or v.size()!=4:return Rect2()
	for n: Variant in v:
		if not number(n):return Rect2()
	return Rect2(float(v[0]),float(v[1]),float(v[2]),float(v[3]))
func configure(resolver: Callable) -> bool:
	configure_calls+=1;clip={};textures={};plane_order.clear();error="invalid_source"
	if not resolver.is_valid() or FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:return refuse("fixture_pin_or_resolver")
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not raw is Dictionary or raw.has("equipment") or raw.get("normal_publication")!=false:return refuse("body_only_root")
	var cursor: Variant=raw
	for key: String in ["actors","hero","families","seed","directions","down_right"]:
		if not cursor is Dictionary or not cursor.has(key):return refuse("clip_hierarchy:"+key)
		cursor=cursor[key]
	if not cursor is Dictionary:return refuse("clip_type")
	var value: Dictionary=cursor
	if value.get("equipment_mode")!="none" or value.get("dataset_id")!="hero_seed_SE_cycle01_bodyonly":return refuse("clip_identity")
	for key: String in ["duration_ms","contact_ms","contact_frame","contact_phase","scale_height"]:
		if not number(value.get(key)):return refuse("clip_number:"+key)
	if int(value.duration_ms)!=320 or int(value.contact_ms)!=160 or int(value.contact_frame)!=5 or float(value.contact_phase)!=.5 or float(value.scale_height)!=56.0:return refuse("clip_clock_density")
	if v2(value.get("canvas"))!=Vector2(64,64) or v2(value.get("pivot"))!=Vector2(32,60) or v2(value.get("registration_offset"))!=REGISTRATION:return refuse("normal_southeast_geometry")
	if v2(value.get("contact_native")).distance_squared_to(CONTACT_NATIVE)>0.000001 or v2(value.get("release_socket"))!=RELEASE_SOCKET:return refuse("fixed_ground_release")
	if not value.get("frames") is Array or value.frames.size()!=11:return refuse("eleven_keys_required")
	var fluid: Variant=raw.get("seed_vfx")
	if not fluid is Dictionary or fluid.get("path")!=GRAIN or fluid.get("grains_require_captured_availability")!=true or fluid.get("flight_depth")!=30 or fluid.get("plane")!="front_body_below_head" or fluid.get("commands_sorted_before_drawing")!=true:return refuse("grain_plane_contract")
	var flight_clock: Variant=fluid.get("flight_ms")
	if not flight_clock is Array or flight_clock.size()!=2:return refuse("grain_clock_contract")
	if not number(flight_clock[0]) or not number(flight_clock[1]) or float(flight_clock[0])!=160.0 or float(flight_clock[1])!=250.0:return refuse("grain_clock_contract")
	var specs: Variant=value.get("body_plane_order")
	if not specs is Array or specs.is_empty():return refuse("declared_body_planes_required")
	var ids: Dictionary={};var depths: Dictionary={};var previous: int=-1000
	for spec: Variant in specs:
		if not spec is Dictionary or not spec.get("id") is String or str(spec.id).is_empty() or not number(spec.get("depth")):return refuse("invalid_body_plane_schema")
		if float(spec.depth)!=floorf(float(spec.depth)) or int(spec.depth)<=previous or int(spec.depth)==30 or ids.has(str(spec.id)) or depths.has(int(spec.depth)):return refuse("ambiguous_body_plane")
		ids[str(spec.id)]=true;depths[int(spec.depth)]=true;previous=int(spec.depth);plane_order.append(spec.duplicate(true))
	if not raw.get("source_hashes") is Dictionary or raw.source_hashes.size()!=plane_order.size()+3:return refuse("source_pins")
	for path: Variant in raw.source_hashes:
		if not path is String or not raw.source_hashes[path] is String or not path.begins_with("res://") or ".." in path:return refuse("source_path")
		if FileAccess.get_sha256(path)!=str(raw.source_hashes[path]):return refuse("source_pin:"+path)
		texture_requests+=1
		var texture: Variant=resolver.call(path)
		if not texture is Texture2D:return refuse("source_texture:"+path)
		textures[path]=texture # Own strong reference, never a transient RID.
	if not textures.has(GRAIN) or textures[GRAIN].get_size()!=Vector2(8,8):return refuse("shared_grain8")
	for i: int in range(11):
		var row: Variant=value.frames[i]
		if not row is Dictionary or not number(row.get("start_ms")) or not number(row.get("start_phase")) or int(row.start_ms)!=START_MS[i] or absf(float(row.start_phase)-START_MS[i]/320.0)>1e-14:return refuse("source_key_clock")
		if not number(row.get("duration_ms")) or float(row.duration_ms)!=float(DURATION_MS[i]):return refuse("source_key_duration")
		if v2(row.get("shoulder"))!=Vector2(41,29) or not v2(row.get("secondary_hand")).is_finite() or row.get("secondary_active")!=false:return refuse("own_anatomy_schema")
		if i in [0,10]:
			if row.get("elbow")!=null:return refuse("literal_idle_no_articulated_elbow")
		elif not v2(row.get("elbow")).is_finite():return refuse("own_elbow_schema")
		if not row.get("layers") is Array or row.layers.size()!=plane_order.size():return refuse("all_declared_body_planes")
		for index: int in range(plane_order.size()):
			var layer: Variant=row.layers[index]
			if not layer is Dictionary or layer.get("id")!=str(plane_order[index].id) or layer.get("depth")!=plane_order[index].depth or not source_layer(layer,i):return refuse("body_plane_source")
		if not row.get("held_grain_visible") is bool or bool(row.held_grain_visible)!=(i in [3,4]):return refuse("held_grain_keys")
		if row.get("hand_plane") not in ["front_body_below_head","front_pouch"]:return refuse("hand_plane")
		var held: Variant=row.get("held_grain_layer")
		var held_depth: int=30
		if not held is Dictionary or held.get("depth")!=held_depth or not source_layer(held,i):return refuse("held_grain_source_plane")
		if not v2(row.get("primary_hand")).is_finite() or v2(row.get("release_socket"))!=RELEASE_SOCKET:return refuse("authored_hand_socket")
	clip=value.duplicate(true);error="";return true
func source_layer(layer: Dictionary,index: int) -> bool:
	if not layer.get("path") is String or not str(layer.path).begins_with("res://assets/art/action_v6/seed_southeast_pose01/rig_cycle01/") or not textures.has(str(layer.path)):return false
	return rect(layer.get("rect"))==Rect2(64*index,0,64,64) and textures[str(layer.path)].get_size()==Vector2(704,64)
func texture(path: String) -> Texture2D:return textures.get(path)
func prepare(phase: float,feet: Vector2,height: float=47.0,grains_available: bool=false) -> Dictionary:
	if clip.is_empty() or not is_finite(phase) or not feet.is_finite() or not is_finite(height) or height<=0:return {"valid":false,"reason":"invalid_body_only_request"}
	var p: float=clampf(phase,0,1);var key: int=0
	for i: int in range(1,11):
		if p+1e-14>=START_MS[i]/320.0:key=i
		else:break
	var row: Dictionary=clip.frames[key];var factor: float=height/56.0
	var size: Vector2=(Vector2(64,64)*factor).round();var origin: Vector2=(feet-Vector2(32,60)*factor+REGISTRATION*factor).round()
	var commands: Array[Dictionary]=[]
	for layer: Dictionary in row.layers:commands.append({"kind":"body","path":str(layer.path),"source":rect(layer.rect),"destination":Rect2(origin,size),"depth":int(layer.depth)})
	if grains_available and bool(row.held_grain_visible):
		var held: Dictionary=row.held_grain_layer;commands.append({"kind":"body","path":str(held.path),"source":rect(held.rect),"destination":Rect2(origin,size),"depth":int(held.depth)})
	var grain: Dictionary={"visible":false};var ms: float=p*320.0
	if grains_available and ms>=160.0 and ms<250.0:
		var t: float=clampf((ms-160.0)/90.0,0,1)
		var hand: Vector2=origin+RELEASE_SOCKET*size/Vector2(64,64)
		var landing: Vector2=feet+HEADING*25*height/47.0
		var at: Vector2=hand.lerp(landing,t)+Vector2(0,-ARC_HEIGHT*sin(t*PI)*height/47.0)
		grain={"visible":true,"progress":t,"from":hand,"landing":landing,"at":at,"plane":"front_body_below_head"}
		commands.append({"kind":"body","path":GRAIN,"source":Rect2(0,0,8,8),"destination":Rect2((at-Vector2(3,2)*factor).round(),(Vector2(8,8)*factor).round()),"depth":30})
	# Renderer.draw_commands preserves array order. This actual sort is required:
	# front grain is explicitly ordered after the body and remains below head.
	commands.sort_custom(func(a: Dictionary,b: Dictionary):return int(a.depth)<int(b.depth))
	return {"valid":true,"equipment_mode":"none","frame":key,"phase":p,"body_origin":origin,"body_size":size,"primary_hand":origin+v2(row.primary_hand)*size/Vector2(64,64),"commands":commands,"grain":grain,"grains_available":grains_available,"held_grain_visible":grains_available and bool(row.held_grain_visible),"diagnostic_only":false}
func prepare_diagnostic(phase: float,feet: Vector2,height: float=47.0,grains_available: bool=false) -> Dictionary:
	var pose: Dictionary=prepare(phase,feet,height,grains_available)
	if not pose.get("valid",false):return pose
	var exposed: Array[Dictionary]=[]
	for command: Dictionary in pose.commands:
		if str(command.path)!=BASE:exposed.append(command)
	pose.commands=exposed;pose.diagnostic_only=true;pose.diagnostic_removed="body_base including head/body/opposite hand/feet"
	return pose
func draw(canvas: CanvasItem,phase: float,feet: Vector2,height: float,tint: Color,grains_available: bool=false) -> bool:
	if canvas==null or not is_instance_valid(canvas):return false
	var pose: Dictionary=prepare(phase,feet,height,grains_available)
	if not pose.get("valid",false):return false
	var commands: Array[Dictionary]=Renderer.resolve_commands(pose.commands,Callable(self,"texture"))
	if commands.size()!=pose.commands.size():return false
	return Renderer.draw_commands(canvas,commands,tint)
func snapshot() -> Dictionary:return {"configured":not clip.is_empty(),"error":error,"configure_calls":configure_calls,"texture_requests":texture_requests,"strong_texture_count":textures.size(),"fixture_sha256":FIXTURE_SHA,"publication":false}
