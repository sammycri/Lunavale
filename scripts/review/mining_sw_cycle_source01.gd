extends RefCounted
## Opt-in immutable source shelf. All disk parsing/image verification happens
## once at construction, before Main can draw. No gameplay dependency or writes.
const Authored=preload("res://scripts/review/authored_sw_cycle_pose01.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const FIXTURE="res://assets/art/action_v6/mining_southwest_cycle01/fixture_pending01.json"
const FIXTURE_SHA="fde135aadf6ba2a913d0eb8a44e9bf0d04531d71e93aff4dfe5c02576de899b2"
const HELPER="res://scripts/review/authored_sw_cycle_pose01.gd"
const HELPER_SHA="f2aa547a4cb5574f213f0165a7fc57d71bfd31f17ef4f89dda7b292be4411e8c"
const ACCEPTANCE="res://docs/evidence/e1_mining_sw_cycle_20261030/independent_source_cycle01/review01.json"
const ACCEPTANCE_SHA="f39270cd7ff482119b9e815d8a8234f94477467e532f8400ccbc98b510e910b3"
var valid:=false
var error:=""
var loads:=0
var verified_images:=0
var prepare_calls:=0
var contract: Dictionary={}
var authority: Dictionary={}
var samples: Array[Dictionary]=[]
var equipment: Array[Dictionary]=[]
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

func _decode_sample(raw: Dictionary) -> Dictionary:
	if not Authored._exact_keys(raw,Authored.SAMPLE_KEYS):_refuse("raw_sample_not_exact13");return {}
	var sample: Dictionary=raw.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:sample[key]=Motion._v2(raw[key])
	sample["scale_height"]=float(raw.scale_height);sample["key_index"]=int(raw.key_index)
	var layers: Array[Dictionary]=[]
	for layer: Dictionary in raw.layers:layers.append({"path":str(layer.path),"rect":Motion._rect(layer.rect),"depth":int(layer.depth)})
	sample["layers"]=layers
	sample["sockets"]={"primary_hand":Motion._v2(raw.sockets.primary_hand),"secondary_hand":Motion._v2(raw.sockets.secondary_hand),"secondary_active":bool(raw.sockets.secondary_active)}
	sample["tool"]={"origin":Motion._v2(raw.tool.origin),"rotation":float(raw.tool.rotation),"depth":int(raw.tool.depth),"visible":bool(raw.tool.visible)}
	return _names(sample)

func _load_once() -> bool:
	loads+=1
	if loads!=1:return _refuse("source_must_load_once")
	if FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA or FileAccess.get_sha256(HELPER)!=HELPER_SHA or FileAccess.get_sha256(ACCEPTANCE)!=ACCEPTANCE_SHA:return _refuse("fixture_or_helper_pin")
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not raw is Dictionary:return _refuse("fixture_not_dictionary")
	pins[FIXTURE]=FIXTURE_SHA;pins[HELPER]=HELPER_SHA;pins[ACCEPTANCE]=ACCEPTANCE_SHA
	for path: String in raw.source_pins:
		if FileAccess.get_sha256(path)!=str(raw.source_pins[path]):return _refuse("source_pin:"+path)
		pins[path]=str(raw.source_pins[path])
	for path: String in raw.source_authority:
		var declared: Dictionary=raw.source_authority[path]
		if FileAccess.get_sha256(path)!=str(declared.sha256):return _refuse("image_hash:"+path)
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return _refuse("image_decode:"+path)
		if image.get_size()!=Vector2i(int(declared["size"][0]),int(declared["size"][1])):return _refuse("image_dimensions:"+path)
		images[path]=image;textures[path]=ImageTexture.create_from_image(image);verified_images+=1;pins[path]=str(declared.sha256)
	contract=raw.contract.duplicate(true);authority=raw.source_authority.duplicate(true)
	var keys: Array=raw["keys"]
	if keys.size()!=5:return _refuse("five_keys_required")
	for index: int in range(5):
		var key: Dictionary=keys[index]
		var sample: Dictionary=_decode_sample(key.sample)
		# The verified source02 adapter preserves all names/values. In particular
		# decode_equipment's StringName segments becomes String, never stripped.
		var gear: Dictionary=_names(Motion.decode_equipment(raw.equipment[str(key.equipment_view)]))
		if not error.is_empty():return false
		if int(sample.key_index)!=index:return _refuse("source_key_order")
		var prepared: Dictionary=Authored.prepare(sample,gear,Vector2(120.25,230.375),contract,authority,47)
		if not prepared.get("valid",false):return _refuse("startup_geometry:"+str(prepared.get("reason_code")))
		samples.append(sample);equipment.append(gear)
	valid=true
	return true

func pose(index: int,feet: Vector2) -> Dictionary:
	if not valid or index<0 or index>=5:return {"valid":false,"reason_code":error if not error.is_empty() else "invalid_source_key"}
	prepare_calls+=1
	return Authored.prepare(samples[index],equipment[index],feet,contract,authority,47)

func texture(path: String) -> Texture2D:return textures.get(path)
func source_image(path: String) -> Image:return images.get(path)

func snapshot() -> Dictionary:
	return {"valid":valid,"error":error,"loads":loads,"verified_images":verified_images,"parsed_keys":samples.size(),"cached_textures":textures.size(),"prepare_calls":prepare_calls,"pins":pins.duplicate(true),"fixture_sha256":FIXTURE_SHA,"helper_sha256":HELPER_SHA,"publication":false}
