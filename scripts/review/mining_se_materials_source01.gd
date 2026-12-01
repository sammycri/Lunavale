extends RefCounted
## Metadata-only extension of accepted SE five-key cycle. Own published PNGs are loaded
## literally; body, sockets, tool origin/angle and source clock are shared.
const Authored=preload("res://scripts/review/authored_se_cycle_pose02.gd")
const Accepted=preload("res://scripts/review/mining_se_cycle_source01.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const PROFILE="res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json"
const PROFILE_SHA="fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae"
const MATERIALS=["starter","copper","iron","lunar"]
const VIEWS=["se_load","se_advance","se_contact","se_settle","se_recover"]
const GEOMETRY=["rect","grip_primary","grip_secondary","working_edge","working_polygon","scale_height","segments"]
const METALS=[
	[0x242a2aff,0x788c8fff,0x49585dff,0xb9c8bdff],
	[0x242a2aff,0xa4542eff,0xc36a36ff,0xe9934eff,0xffd48aff],
	[0x242a2aff,0x46575fff,0x566873ff,0x8095a2ff,0xc2cfd4ff,0xf0eee0ff],
	[0x242a2aff,0x414968ff,0x63dcd3ff,0x8d96c6ff,0xd6dcf1ff]]
var base: RefCounted
var valid:=false
var error:=""
var profile_loads:=0
var prepare_calls:=0
var equipment: Array=[] # Four independently typed Array[Dictionary] rows.
var textures: Dictionary={}
var images: Dictionary={}
var authority: Dictionary={}
var pins: Dictionary={}
var heads: Array[Dictionary]=[]

func _init(accepted_source: RefCounted) -> void:
	base=accepted_source
	_load_once()

func _refuse(reason: String) -> bool:error=reason;return false

func _sha(bytes: PackedByteArray) -> String:
	var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(bytes)
	return hash.finish().hex_encode()

func _alpha_equal(a: Image,b: Image) -> bool:
	if a.get_size()!=b.get_size():return false
	var aa: PackedByteArray=a.get_data();var bb: PackedByteArray=b.get_data()
	for offset: int in range(3,aa.size(),4):
		if aa[offset]!=bb[offset]:return false
	return true

func _load_once() -> bool:
	profile_loads+=1
	if profile_loads!=1 or not base.valid:return _refuse("base_source_or_load_count")
	if FileAccess.get_sha256(PROFILE)!=PROFILE_SHA:return _refuse("published_profile_changed")
	var profile: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	authority=base.authority.duplicate(true);pins=base.pins.duplicate(true);pins[PROFILE]=PROFILE_SHA
	var starter_image: Image=null
	for tier: int in range(4):
		var rows: Array[Dictionary]=[]
		var material: String=MATERIALS[tier]
		for index: int in range(5):
			var view: String=VIEWS[index]
			var original: Dictionary=profile.equipment[material][view]
			var starter: Dictionary=profile.equipment.starter[view]
			for key: String in GEOMETRY:
				if original.get(key)!=starter.get(key):return _refuse("material_geometry_changed:"+str([material,view,key]))
			var path: String=str(original.path)
			if not images.has(path):
				var expected: String=str(profile.source_hashes[path])
				if FileAccess.get_sha256(path)!=expected:return _refuse("literal_tool_file_changed:"+material)
				var image:=Image.new()
				if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return _refuse("tool_png_decode:"+material)
				image.convert(Image.FORMAT_RGBA8)
				if image.get_size()!=Vector2i(200,56) or _sha(image.get_data())!=str(profile.source_pixel_hashes[path]):return _refuse("literal_RGBA_or_size_changed:"+material)
				if tier==0:starter_image=image
				elif not _alpha_equal(starter_image,image):return _refuse("tier_alpha_changed:"+material)
				images[path]=image
				if not base.textures.has(path):textures[path]=ImageTexture.create_from_image(image)
				authority[path]={"sha256":expected,"size":[200,56]};pins[path]=expected
			var gear: Dictionary=base._names(Motion.decode_equipment(original))
			for key: String in GEOMETRY:
				if gear.get(key)!=base.equipment[index].get(key):return _refuse("accepted_cycle_geometry_changed:"+str([material,view,key]))
			# Identity adapter only. All geometric fields remain literal profile.
			gear["dataset_id"]=str(base.samples[index].dataset_id)
			var prepared: Dictionary=Authored.prepare(base.samples[index],gear,Vector2(120.25,230.375),base.contract,authority,47)
			if not prepared.get("valid",false):return _refuse("material_composition:"+str([tier,index,prepared.get("reason_code")]))
			rows.append(gear)
		equipment.append(rows)
		var contact: Dictionary=profile.equipment[material].se_contact
		var head: Dictionary={"source":str(contact.path),"source_sha256":str(profile.source_hashes[str(contact.path)]),"command_source":Rect2(80,0,40,33),"command_destination":Rect2(-14,-32,40,33),"rotation":2.2655346029916,"factor":47.0/56.0,"head_region":Rect2(88,10,13,9),"metal_rgba32":METALS[tier].duplicate()}
		var image: Image=images[str(contact.path)]
		# Every declared metallic color occurs in this literal own head; wood
		# never enters the witness palette. Palettes do not recolor any image.
		for color: int in METALS[tier]:
			var found:=false
			for y: int in range(10,19):
				for x: int in range(88,101):
					if int(image.get_pixel(x,y).to_rgba32())==color:found=true
			if not found:return _refuse("missing_own_metal_palette:"+str([material,color]))
		for y: int in range(10,19):
			for x: int in range(88,101):
				var original_metal: bool=int(starter_image.get_pixel(x,y).to_rgba32()) in METALS[0]
				var material_metal: bool=int(image.get_pixel(x,y).to_rgba32()) in METALS[tier]
				if original_metal!=material_metal:return _refuse("material_head_metal_mask_changed:"+material)
		heads.append(head)
	valid=true
	return true

func pose(index: int,feet: Vector2,tier: int) -> Dictionary:
	if not valid or tier<0 or tier>=4 or index<0 or index>=5:return {"valid":false,"reason_code":error if not error.is_empty() else "material_or_key_out_of_domain"}
	prepare_calls+=1
	return Authored.prepare(base.samples[index],equipment[tier][index],feet,base.contract,authority,47)

func texture(path: String) -> Texture2D:return textures.get(path) if textures.has(path) else base.texture(path)
func source_image(path: String) -> Image:return images.get(path)
func head(tier: int) -> Dictionary:return heads[tier].duplicate(true) if valid and tier>=0 and tier<4 else {}
func snapshot() -> Dictionary:
	return {"valid":valid,"error":error,"loads":base.loads,"profile_loads":profile_loads,"verified_images":authority.size(),"cached_textures":base.textures.size()+textures.size(),"parsed_keys":base.samples.size(),"materials":equipment.size(),"prepare_calls":prepare_calls,"pins":pins.duplicate(true),"profile_sha256":PROFILE_SHA,"fixture_sha256":Accepted.FIXTURE_SHA,"helper_sha256":Accepted.HELPER_SHA,"literal_alpha_and_geometry_checked":true,"metal_mask_shared":true,"body_shared":true,"publication":false}
