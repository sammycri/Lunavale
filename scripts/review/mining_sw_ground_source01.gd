extends RefCounted
## Frozen source03 contact still. Strong CPU/GPU references, no Game/target logic.
const Authored=preload("res://scripts/review/authored_sw_ground_contact_pose01.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const FIXTURE="res://assets/art/action_v6/mining_southwest_ground01/fixture_pending03.json"
const FIXTURE_SHA="2c13f0602aec8eb280d292126d4783cc01efc019a7cbfd435dbc05a47d6f6c6a"
var valid:=false
var error:=""
var raw: Dictionary={}
var sample: Dictionary={}
var equipment: Dictionary={}
var images: Dictionary={}
var textures: Dictionary={}
var authority: Dictionary={}
var loads:=0

func _init() -> void:
	loads+=1
	# Pin BEFORE decoding: this exact complete fixture already passed source QA.
	if FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:error="fixture_pin";return
	var decoded: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not decoded is Dictionary:error="fixture_dictionary";return
	raw=decoded
	if raw.get("schema","")!="lv_authored_SW_ground_contact_source03" or not raw.get("sample") is Dictionary or not raw.get("equipment") is Dictionary or not raw.get("contract") is Dictionary or not raw.get("source_authority") is Dictionary or not raw.get("source_pins") is Dictionary:error="fixture_schema";return
	for path: String in raw.source_pins:
		if FileAccess.get_sha256(path)!=str(raw.source_pins[path]):error="dependency_pin:"+path;return
	authority=raw.source_authority.duplicate(true)
	for path: String in authority:
		if FileAccess.get_sha256(path)!=str(authority[path].sha256):error="PNG_pin:"+path;return
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:error="PNG_decode:"+path;return
		image.convert(Image.FORMAT_RGBA8)
		if Vector2(image.get_size())!=Motion._v2(authority[path].size):error="PNG_bounds:"+path;return
		images[path]=image;textures[path]=ImageTexture.create_from_image(image)
	sample=_sample(raw.sample)
	equipment=_names(Motion.decode_equipment(raw.equipment))
	if sample.is_empty() or equipment.is_empty():error="textual_key_collision";return
	var checked: Dictionary=Authored.prepare(sample,equipment,Vector2.ZERO,raw.contract,authority,47)
	if not checked.get("valid",false):error="source_prepare:"+str(checked.get("reason_code",""));return
	valid=true

func _names(value: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for key: Variant in value:
		if (not key is String and not key is StringName) or result.has(str(key)):return {}
		result[str(key)]=value[key]
	return result

func _sample(value: Dictionary) -> Dictionary:
	var result: Dictionary=value.duplicate(true)
	for field: String in ["canvas","pivot","registration_offset","contact_native"]:result[field]=Motion._v2(value[field])
	result["scale_height"]=float(value.scale_height);result["key_index"]=int(value.key_index)
	var layers: Array[Dictionary]=[]
	for layer: Dictionary in value.layers:layers.append({"path":str(layer.path),"rect":Motion._rect(layer.rect),"depth":int(layer.depth)})
	result["layers"]=layers
	result["sockets"]={"primary_hand":Motion._v2(value.sockets.primary_hand),"secondary_hand":Motion._v2(value.sockets.secondary_hand),"secondary_active":bool(value.sockets.secondary_active)}
	result["tool"]={"origin":Motion._v2(value.tool.origin),"rotation":float(value.tool.rotation),"depth":int(value.tool.depth),"visible":bool(value.tool.visible)}
	return _names(result)

func pose(feet: Vector2) -> Dictionary:
	if not valid or not error.is_empty():return {"valid":false,"reason_code":error}
	return Authored.prepare(sample,equipment,feet,raw.contract,authority,47)
func texture(path: String) -> Texture2D:return textures.get(path)
func source_image(path: String) -> Image:return images.get(path)
func snapshot() -> Dictionary:return {"valid":valid and error.is_empty(),"error":error,"loads":loads,"fixture_sha256":FIXTURE_SHA,"still_only":true,"cycle_accepted":false,"images":images.size(),"textures":textures.size(),"publication":false}
