extends RefCounted
## Seven source entries, one unique12PNG cache. All geometry dispatches accepted GROUND composers.
const Authored=preload("res://scripts/review/mining_sw7_clock01.gd")
const Legacy=preload("res://scripts/review/authored_sw_cycle_pose01.gd")
const Bridge=preload("res://scripts/review/authored_sw_bridge_stills_pose01.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const FIXTURE="res://assets/art/action_v6/mining_southwest_cycle7_01/profile_pending01.json"
const FIXTURE_SHA="c4058575b44eb70b98db398000a348e7e1253970de45b13d55c71f0b6be62169"
var valid:=false
var error:=""
var loads:=0
var verified_images:=0
var prepare_calls:=0
var raw: Dictionary={}
var authority: Dictionary={}
var samples: Array[Dictionary]=[]
var equipment: Array[Dictionary]=[]
var contracts: Dictionary={}
var kinds: Array[String]=[]
var logical_ids: Array[String]=[]
var textures: Dictionary={}
var images: Dictionary={}
var pins: Dictionary={}
func _init() -> void:_load_once()
func _refuse(reason: String) -> bool:error=reason;return false
func _names(value: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for key: Variant in value:
		if not (key is String or key is StringName):_refuse("non_text_adapter_key");return {}
		var name: String=str(key)
		if result.has(name):_refuse("ambiguous_adapter_key");return {}
		result[name]=value[key]
	return result
func _sample(value: Dictionary,kind: String,logical_id: String) -> Dictionary:
	var sample: Dictionary=value.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:sample[key]=Motion._v2(value[key])
	sample["scale_height"]=float(value.scale_height)
	if kind=="legacy":sample["key_index"]=int(value.key_index)
	else:sample["still_id"]=logical_id
	var layers: Array[Dictionary]=[]
	for layer: Dictionary in value.layers:layers.append({"path":str(layer.path),"rect":Motion._rect(layer.rect),"depth":int(layer.depth)})
	sample["layers"]=layers
	sample["sockets"]={"primary_hand":Motion._v2(value.sockets.primary_hand),"secondary_hand":Motion._v2(value.sockets.secondary_hand),"secondary_active":bool(value.sockets.secondary_active)}
	sample["tool"]={"origin":Motion._v2(value.tool.origin),"rotation":float(value.tool.rotation),"depth":int(value.tool.depth),"visible":bool(value.tool.visible)}
	return _names(sample)
func _gear(value: Dictionary,kind: String) -> Dictionary:
	if kind=="legacy":return _names(Motion.decode_equipment(value))
	# Literal accepted bridge decoder, retains its raw metadata/working_polygon.
	var gear: Dictionary=value.duplicate(true)
	gear["scale_height"]=float(value.scale_height);gear["rect"]=Motion._rect(value.rect)
	for key: String in ["grip_primary","grip_secondary","working_edge"]:gear[key]=Motion._v2(value[key])
	var segments: Array[Dictionary]=[]
	for segment: Dictionary in value.segments:segments.append({"rect":Motion._rect(segment.rect),"depth_offset":int(segment.depth_offset)})
	gear["segments"]=segments
	return _names(gear)
func _load_once() -> bool:
	loads+=1
	if loads!=1:return _refuse("load_once")
	if FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:return _refuse("profile_hash")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not parsed is Dictionary:return _refuse("profile_dictionary")
	raw=parsed;pins[FIXTURE]=FIXTURE_SHA
	if raw.get("schema")!="lv_SW7_presentation_candidate01" or raw.get("publication")!=false:return _refuse("profile_schema")
	if raw.get("family")!="pickaxe" or raw.get("direction")!="down_left" or not Legacy._integer(raw.get("tier")) or int(raw.tier)!=0:return _refuse("profile_scope")
	if not Legacy._integer(raw.get("duration_ms")) or int(raw.duration_ms)!=475 or not Legacy._integer(raw.get("contact_ms")) or int(raw.contact_ms)!=190:return _refuse("native_clock_metadata")
	if not raw.get("visual_starts_ms") is Array or raw.visual_starts_ms.size()!=7 or not raw.get("keys") is Array or raw["keys"].size()!=7:return _refuse("seven_entries")
	for path: String in raw.source_pins:
		if FileAccess.get_sha256(path)!=str(raw.source_pins[path]):return _refuse("component_hash:"+path)
		pins[path]=str(raw.source_pins[path])
	if not Legacy._authority_valid(raw.source_authority) or raw.source_authority.size()!=12:return _refuse("source_authority")
	authority=raw.source_authority.duplicate(true)
	for path: String in authority:
		var declared: Dictionary=authority[path]
		if FileAccess.get_sha256(path)!=str(declared.sha256):return _refuse("image_hash:"+path)
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return _refuse("image_decode:"+path)
		if image.get_size()!=Vector2i(int(declared["size"][0]),int(declared["size"][1])):return _refuse("image_dimensions:"+path)
		images[path]=image;textures[path]=ImageTexture.create_from_image(image);verified_images+=1;pins[path]=str(declared.sha256)
	contracts=raw.contracts.duplicate(true)
	for index: int in range(7):
		var row: Dictionary=raw["keys"][index]
		if not Legacy._integer(raw.visual_starts_ms[index]) or int(raw.visual_starts_ms[index])!=Authored.STARTS_MS[index] or not Legacy._integer(row.cycle_index) or int(row.cycle_index)!=index or not Legacy._integer(row.start_ms) or int(row.start_ms)!=Authored.STARTS_MS[index]:return _refuse("visual_key_order")
		var end_ms: int=Authored.STARTS_MS[index+1] if index<6 else 475
		if not Legacy._integer(row.duration_ms) or int(row.duration_ms)!=end_ms-Authored.STARTS_MS[index]:return _refuse("visual_duration")
		var kind: String=str(row.source_kind)
		if kind not in ["legacy","bridge"]:return _refuse("unknown_source_kind")
		var sample: Dictionary=_sample(row.sample,kind,str(row.logical_id))
		var gear: Dictionary=_gear(row.equipment,kind)
		if not error.is_empty():return false
		var prepared: Dictionary=Legacy.prepare(sample,gear,Vector2(120.25,230.375),contracts.legacy,authority,47) if kind=="legacy" else Bridge.prepare(sample,gear,Vector2(120.25,230.375),contracts.bridge,authority,47)
		if not prepared.get("valid",false):return _refuse("startup_geometry:"+str(prepared.get("reason_code")))
		samples.append(sample);equipment.append(gear);kinds.append(kind);logical_ids.append(str(row.logical_id))
	valid=true;return true
func pose(index: int,feet: Vector2) -> Dictionary:
	if not valid or index<0 or index>=7:return {"valid":false,"reason_code":error if not valid else "invalid_source_key"}
	prepare_calls+=1
	if kinds[index]=="legacy":return Legacy.prepare(samples[index],equipment[index],feet,contracts.legacy,authority,47)
	return Bridge.prepare(samples[index],equipment[index],feet,contracts.bridge,authority,47)
func texture(path: String) -> Texture2D:return textures.get(path)
func source_image(path: String) -> Image:return images.get(path)
func snapshot() -> Dictionary:
	return {"valid":valid,"error":error,"loads":loads,"verified_images":verified_images,"parsed_keys":samples.size(),"cached_textures":textures.size(),"prepare_calls":prepare_calls,"pins":pins.duplicate(true),"fixture_sha256":FIXTURE_SHA,"publication":false,"logical_ids":logical_ids.duplicate(),"geometry_modes":["accepted_legacy_ground5","accepted_bridge_ground2"],"actual_Main_temporal_accepted":false}
