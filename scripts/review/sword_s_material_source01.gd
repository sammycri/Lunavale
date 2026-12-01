extends "res://scripts/review/sword_south_cycle_source01.gd"
## Source-only Sfour materials; complete accepted body/rig/clock remains inherited.
const MATERIAL_FIXTURE="res://assets/art/action_v6/sword_s_materials01/fixture01.json"
const MATERIAL_SHA="64cac3babed85af454478d8f74642539a8413f2ccf0d197fbe0113e3bd0ad0f5"
const TIERS=["starter","copper","iron","lunar"]
const VIEWS=["prepare","impact","draw","brake","recover"]
const KEY_VIEWS=["prepare","draw","prepare","prepare","impact","impact","brake","recover","prepare"]
var material_valid: bool=false
var material_loads: int=0
var material_data: Dictionary={}
var material_images: Dictionary={}
func _init() -> void:
	super() # Explicit accepted base initialization; never rely on implicit custom _init.
	if not valid:return
	_load_material_once()
func _load_material_once() -> bool:
	material_loads+=1
	if material_loads!=1:return _fail("material_load_once")
	if FileAccess.get_sha256(MATERIAL_FIXTURE)!=MATERIAL_SHA:return _fail("material_fixture_pin")
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(MATERIAL_FIXTURE))
	if not raw is Dictionary or raw.get("schema")!="lv_sword_S_material_source01":return _fail("material_schema")
	for pair: Array in [["tiers",TIERS],["projections",VIEWS],["key_views",KEY_VIEWS]]:
		var values: Variant=raw.get(pair[0]);var expected: Array=pair[1]
		if not values is Array or values.size()!=expected.size():return _fail("material_lists")
		for i: int in range(expected.size()):
			if not values[i] is String or values[i]!=expected[i]:return _fail("material_list_value")
	if not raw.get("base_fixture") is Dictionary or raw.base_fixture.get("path")!=FIXTURE or raw.base_fixture.get("sha256")!=FIXTURE_SHA or not raw.get("base_reader") is Dictionary or raw.base_reader.get("path")!="res://scripts/review/sword_south_cycle_source01.gd" or FileAccess.get_sha256(raw.base_reader.path)!=str(raw.base_reader.get("sha256","")):return _fail("material_base")
	if not integer(raw.get("duration_ms")) or int(raw.duration_ms)!=340 or not integer(raw.get("contact_ms")) or int(raw.contact_ms)!=120 or raw.get("new_body_sources")!=0 or raw.get("body_and_grip_alpha_geometry_unchanged")!=true:return _fail("material_scope")
	if not raw.get("starter_paths") is Dictionary or raw.starter_paths.size()!=5 or not raw.get("gear_paths") is Dictionary or raw.gear_paths.size()!=3 or not raw.get("sources") is Dictionary or raw.sources.size()!=15:return _fail("material_cardinality")
	if not raw.get("base_palette") is Dictionary or raw.base_palette.size()!=11 or not raw.get("styles") is Dictionary or raw.styles.size()!=3:return _fail("material_palette_metadata")
	for i: int in range(9):
		var path: Variant=raw.starter_paths.get(KEY_VIEWS[i])
		if not path is String or path!=rows[i].pose.gear_path or not textures.has(path):return _fail("starter_projection_binding")
	var used: Dictionary={}
	for tier: String in ["copper","iron","lunar"]:
		if not raw.gear_paths.get(tier) is Dictionary or raw.gear_paths[tier].size()!=5 or not raw.styles.get(tier) is Dictionary or raw.styles[tier].size()!=10:return _fail("material_projection_set")
		for view: String in VIEWS:
			var path: Variant=raw.gear_paths[tier].get(view)
			if not path is String or not path.begins_with("res://assets/art/action_v6/sword_s_materials01/native01/") or ".." in path or not path.ends_with(".png") or used.has(path) or not raw.sources.has(path):return _fail("material_projection_path")
			used[path]=true
	for path: Variant in raw.sources:
		var declared: Variant=raw.sources[path]
		if not path is String or not used.has(path) or not declared is Dictionary or not declared.get("sha256") is String or v(declared.get("size"))!=Vector2(40,40) or FileAccess.get_sha256(path)!=declared.sha256:return _fail("material_source_pin")
		var source_texture: Texture2D=ResourceLoader.load(path) as Texture2D
		if source_texture==null or source_texture.get_size()!=Vector2(40,40):return _fail("material_texture40")
		var image: Image=source_texture.get_image()
		if image==null:return _fail("material_image")
		image.convert(Image.FORMAT_RGBA8);textures[path]=source_texture;material_images[path]=image
	if textures.size()!=46 or material_images.size()!=15:return _fail("finite_material_cache")
	material_data=raw;material_valid=true;return true
func _with_material(prepared: Dictionary,tier: int) -> Dictionary:
	if not prepared.get("valid",false) or tier==0:return prepared
	var key: int=int(prepared.frame);var view: String=KEY_VIEWS[key];var old_path: String=material_data.starter_paths[view];var new_path: String=material_data.gear_paths[TIERS[tier]][view]
	if not textures.has(new_path):return {"valid":false,"reason_code":"selected_material_unavailable"}
	# Complete accepted preparation/F32 math remains intact; replace only texture path.
	prepared.commands=prepared.commands.duplicate(true)
	var changed: int=0
	for command: Dictionary in prepared.commands:
		if command.kind=="equipment":
			if command.path!=old_path:return {"valid":false,"reason_code":"material_binding_mismatch"}
			command.path=new_path;changed+=1
	if changed!=(0 if key in [0,8] else 1):return {"valid":false,"reason_code":"material_command_count"}
	return prepared
func prepare_key_tier(index: Variant,feet: Vector2,tier: Variant,height: float=47.0) -> Dictionary:
	if not valid or not material_valid:return {"valid":false,"reason_code":"selected_material_family_unavailable"}
	if not integer(tier) or int(tier)<0 or int(tier)>3:return {"valid":false,"reason_code":"material_tier"}
	return _with_material(super.prepare_key(index,feet,height),int(tier))
func prepare_tier(elapsed: float,feet: Vector2,tier: Variant,height: float=47.0) -> Dictionary:
	if not valid or not material_valid:return {"valid":false,"reason_code":"selected_material_family_unavailable"}
	if not integer(tier) or int(tier)<0 or int(tier)>3:return {"valid":false,"reason_code":"material_tier"}
	return _with_material(super.prepare(elapsed,feet,height),int(tier))
