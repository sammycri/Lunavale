extends RefCounted
## Source cache for the accepted SE02 CONTACT STILL. No Game/clock/target.
const Authored=preload("res://scripts/review/authored_se_ground_contact_pose.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const FIXTURE="res://assets/art/action_v6/mining_reach_pilot01/body/down_right/ground_contact02/rig_still_pending02.json"
const FIXTURE_SHA="21886b767719a9a70034f77d2f55f927f1f5bcbf7751cb5406bd5715883e1324"
const HELPER="res://scripts/review/authored_se_ground_contact_pose.gd"
const HELPER_SHA="82fc035c50ad7affb2f9f6da141111531bfff6dda7674a5be9e8b0d6177d6ce7"
const ACCEPTANCE="res://docs/evidence/e1_mining_se_contact_20261030/independent_still_review02/review01.json"
const ACCEPTANCE_SHA="623534ff19644056de90526691acce2536e19bd9b9198c056c401c8a4f24d4cd"
var valid:=false
var error:=""
var loads:=0
var prepare_calls:=0
var sample: Dictionary={}
var equipment: Dictionary={}
var contract: Dictionary={}
var authority: Dictionary={}
var textures: Dictionary={}
var images: Dictionary={}
var pins: Dictionary={}

func _init() -> void:_load_once()
func _refuse(reason: String) -> bool:error=reason;return false
func _names(raw: Dictionary) -> Dictionary:
	var value: Dictionary={}
	for key: Variant in raw:
		if not (key is String or key is StringName):_refuse("non_text_adapter_key");return {}
		var name: String=str(key)
		if value.has(name):_refuse("colliding_text_adapter_key");return {}
		value[name]=raw[key]
	return value

func _decode(raw: Dictionary) -> Dictionary:
	if not Authored._exact_keys(raw,Authored.SAMPLE_KEYS):_refuse("sample_not_exact13");return {}
	var result: Dictionary=raw.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:result[key]=Motion._v2(raw[key])
	result["scale_height"]=float(raw.scale_height);result["key_index"]=int(raw.key_index)
	var layers: Array[Dictionary]=[]
	for layer: Dictionary in raw.layers:layers.append({"path":str(layer.path),"rect":Motion._rect(layer.rect),"depth":int(layer.depth)})
	result["layers"]=layers
	result["sockets"]={"primary_hand":Motion._v2(raw.sockets.primary_hand),"secondary_hand":Motion._v2(raw.sockets.secondary_hand),"secondary_active":bool(raw.sockets.secondary_active)}
	result["tool"]={"origin":Motion._v2(raw.tool.origin),"rotation":float(raw.tool.rotation),"depth":int(raw.tool.depth),"visible":bool(raw.tool.visible)}
	return _names(result)

func _load_once() -> bool:
	loads+=1
	if loads!=1:return _refuse("load_once_only")
	for path: String in [FIXTURE,HELPER,ACCEPTANCE]:
		var expected: String=FIXTURE_SHA if path==FIXTURE else HELPER_SHA if path==HELPER else ACCEPTANCE_SHA
		if FileAccess.get_sha256(path)!=expected:return _refuse("source_or_QA_pin:"+path)
		pins[path]=expected
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	for path: String in raw.source_pins:
		if FileAccess.get_sha256(path)!=str(raw.source_pins[path]):return _refuse("source_pin:"+path)
		pins[path]=str(raw.source_pins[path])
	for path: String in raw.source_authority:
		var declared: Dictionary=raw.source_authority[path]
		if FileAccess.get_sha256(path)!=str(declared.sha256):return _refuse("PNG_hash:"+path)
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return _refuse("PNG_decode:"+path)
		if image.get_size()!=Vector2i(int(declared["size"][0]),int(declared["size"][1])):return _refuse("PNG_dimensions:"+path)
		images[path]=image;textures[path]=ImageTexture.create_from_image(image);pins[path]=str(declared.sha256)
	sample=_decode(raw.sample);equipment=_names(Motion.decode_equipment(raw.equipment));contract=raw.contract.duplicate(true);authority=raw.source_authority.duplicate(true)
	if not error.is_empty():return false
	var result: Dictionary=Authored.prepare(sample,equipment,Vector2(120.25,180.375),contract,authority,47)
	if not result.get("valid",false):return _refuse("startup_geometry:"+str(result.get("reason_code")))
	valid=true
	return true

func pose(feet: Vector2) -> Dictionary:
	if not valid:return {"valid":false,"reason_code":error}
	prepare_calls+=1
	return Authored.prepare(sample,equipment,feet,contract,authority,47)
func texture(path: String) -> Texture2D:return textures.get(path)
func source_image(path: String) -> Image:return images.get(path)
func snapshot() -> Dictionary:
	return {"valid":valid,"error":error,"loads":loads,"parsed_samples":1 if valid else 0,"cached_textures":textures.size(),"verified_images":images.size(),"prepare_calls":prepare_calls,"pins":pins.duplicate(true),"fixture_sha256":FIXTURE_SHA,"helper_sha256":HELPER_SHA,"accepted_still_QA_sha256":ACCEPTANCE_SHA,"publication":false,"cycle_accepted":false}
