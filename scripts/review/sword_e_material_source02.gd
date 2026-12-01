extends "res://scripts/review/sword_east_cycle_source01.gd"
## Private E four-material source compositor. Body/clock/grips unchanged.
const MATERIAL_FIXTURE := "res://assets/art/action_v6/sword_e_materials01/fixture01.json"
const TIERS := ["starter", "copper", "iron", "lunar"]
var material_data: Dictionary = {}
var material_valid := false
var material_loads := 0
func _init() -> void:
    super()
    if not valid: return
    material_loads += 1
    var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(MATERIAL_FIXTURE))
    if not parsed is Dictionary or parsed.get("schema")!="lv_sword_E_material_source01": _fail("material_schema");valid=false;return
    material_data=parsed
    if material_data.tiers!=TIERS or FileAccess.get_sha256(FIXTURE)!=str(material_data.base_fixture.sha256): _fail("material_base");valid=false;return
    if material_data.sources.size()!=12: _fail("twelve_material_sources");valid=false;return
    for path: String in material_data.sources:
        var declared: Dictionary=material_data.sources[path]
        if FileAccess.get_sha256(path)!=str(declared.sha256): _fail("material_hash:"+path);valid=false;return
        var image:=Image.new()
        if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK or image.get_size()!=Vector2i(40,40): _fail("material_native40");valid=false;return
        images[path]=image;textures[path]=ImageTexture.create_from_image(image)
    material_valid=true
func prepare_key_tier(index: int,feet: Vector2,tier: int,height: float=47.0) -> Dictionary:
    if not valid or not material_valid: return {"valid":false,"reason_code":error}
    if tier<0 or tier>=TIERS.size():return {"valid":false,"reason_code":"material_tier"}
    if index<0 or index>=samples.size():return {"valid":false,"reason_code":"key_index"}
    if tier==0:return prepare_key(index,feet,height)
    var gear: Dictionary=gears[index].duplicate(true)
    var view: String=str(raw.rows[index].pose.gear_view)
    var path: String=str(material_data.gear_paths[TIERS[tier]].get(view,""))
    if not textures.has(path):return {"valid":false,"reason_code":"unapproved_material_projection"}
    gear.path=path
    var prepared: Dictionary=Render.prepare(samples[index],gear,feet,height)
    if prepared.get("valid",false):prepared.frame=index;prepared.key=str(raw.rows[index].pose.key)
    return prepared
func prepare_tier(elapsed: float,feet: Vector2,tier: int,height: float=47.0) -> Dictionary:
    var prepared:=prepare_key_tier(index_for_elapsed(elapsed),feet,tier,height)
    if prepared.get("valid",false):prepared.elapsed=clampf(elapsed,0.0,DURATION);prepared.phase=phase_for_elapsed(elapsed)
    return prepared
