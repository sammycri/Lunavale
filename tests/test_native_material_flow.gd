extends "res://tests/test_native_resource_flow.gd"
## New tile-contract input retest with the FOUR real material files via the
## production catalog; never metadata clones or renamed generated ore.
const Catalog=preload("res://scripts/production_kit_catalog.gd")
var definitions: Dictionary={}

func _report_name() -> String: return "native_material_flow"

func _scope() -> String:
	return "New work-intent-2-tile retest, not a continuation/approval of historical physical-face/Q25 proofs. Four actual kit_v1 source PNGs and metadata loaded through ProductionKitCatalog.mineral_result and installed atomically by this explicit test fixture before Main/world construction; exact review states recorded per source. No geometry clones; normal startup without profile injection is checked separately by test_native_kit_startup. All four material IDs/rewards exercised by normal input in tile-aligned isolated arenas, plus eight stone headings at30/60/144Hz and12 real generated floors through normal walking and Space with actual-origin cell previews. Arena centring/final approach use144Hz normal movement; action rates are recorded separately. Occupancy/full-tile mineral collision and cell-centre LOS authorize the action, never the reviewed art face. Generated ore IDs/distribution/HP/rewards remain original. Combat/portals omitted, energy replenished before strikes; no actor/facing assignments during routes, campaign/survival/human or mobile-device claim. Artistic review is separate."

func _floor_scope() -> String:
	return "New tile-contract route retest: independent floor spawn through set_region; no position assignments afterward. Four actual material files loaded from the catalog, no cloned geometry metadata; original generated tile metadata/material IDs/rewards/distribution retained. Full-cell collision and neighbouring-cell selection replace face contact eligibility."

func _hashes() -> Dictionary:
	var result:=super._hashes()
	for path: String in [Catalog.PATH,"res://scripts/production_kit_catalog.gd","res://tests/test_native_material_flow.gd"]: result[path]=FileAccess.get_sha256(path)
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		if not entry.success: continue
		result[str(entry.path)]=FileAccess.get_sha256(str(entry.path))
		result[str(entry.definition.path)]=FileAccess.get_sha256(str(entry.definition.path))
	return result

func _configure_profiles(_for_floors: bool) -> Dictionary:
	definitions.clear()
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		_check(entry.success,"Real catalog resolves material "+kind)
		if not entry.success: return {"valid":false,"reason":entry.reason_code}
		var data: Dictionary=entry.definition
		_check(data.id==kind,"Real material metadata preserves ID "+kind)
		_check(FileAccess.get_sha256(str(data.path))==str(data.source_sha256),"Material PNG hash matches real source: "+kind)
		var image:=Image.new()
		_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(str(data.path)))==OK and image.get_size()==Vector2i(40,40),"Real material source decodes at authored40px: "+kind)
		_check(not str(data.geometry_revision).begins_with("test_geometry_only_"),"Real authored material revision replaces geometry-only clone: "+kind)
		definitions[kind]=data
	var stone_image:=Image.new()
	stone_image.load_png_from_buffer(FileAccess.get_file_as_bytes(str(definitions.stone.path)))
	for kind: String in Catalog.MINERAL_IDS:
		var data: Dictionary=definitions[kind]
		_check(data.pivot_native==definitions.stone.pivot_native and data.footprint_polygon_native==definitions.stone.footprint_polygon_native and data.face_polygon_native==definitions.stone.face_polygon_native,"Material preserves reviewed art pivot/base/face (not gameplay eligibility): "+kind)
		var image:=Image.new()
		image.load_png_from_buffer(FileAccess.get_file_as_bytes(str(data.path)))
		var changed_alpha:=0
		for y: int in 40:
			for x: int in 40:
				if image.get_pixel(x,y).a!=stone_image.get_pixel(x,y).a: changed_alpha+=1
		_check(changed_alpha==0,"Real material alpha is byte-equivalent to stone: "+kind)
		observations.append({"kind":"actual_material_source","material":kind,"source":str(data.path),"source_sha256":str(data.source_sha256),"metadata":str(Catalog.mineral_result(kind).path),"revision":str(data.geometry_revision),"review":str(data.review_status),"changed_alpha":changed_alpha})
	return Geometry.configure_profiles(definitions)

func _eight_way_input() -> void:
	await super._eight_way_input()
	driver.dt=1.0/60.0
	for kind: String in Catalog.MINERAL_IDS:
		if not await _prepare_tile_arena(): return
		var origin: Vector2=main.hero
		var resource:=_tile_resource("test:actual_material_"+kind,kind,origin,Vector2.RIGHT,2)
		main.world.resources.assign([resource])
		main.world.refresh_resource_navigation()
		driver.nav_key=""
		_check(main.world.walkable(origin) and not main.world.walkable(resource.pos),"Real material fixture occupies a whole solid neighbouring cell: "+kind)
		var approach:=Approach.input_candidate(main,driver,resource)
		_check(not approach.is_empty(),"Real material has a connected cell approach through the shared planner: "+kind)
		if approach.is_empty(): return
		_check(await _mine(resource,approach),"Real material is mined through input and rewards its own ID: "+kind)

func _mine(resource: Dictionary, approach: Dictionary) -> bool:
	var kind:=str(resource.kind)
	var original_id:=str(resource.id)
	var original_position: Vector2=resource.pos
	var original_tile:=Grid.footprint(resource)
	var inventory: Dictionary={}
	for material: String in Catalog.MINERAL_IDS: inventory[material]=game.count(material)
	var before_xp: int=game.skills.mining
	var profile:=Geometry.profile(kind)
	_check(profile.source==definitions[kind].path and profile.revision==definitions[kind].geometry_revision,"Active draw profile names exact real material source: "+kind)
	var success:=await super._mine(resource,approach)
	if not success: return false
	_check(resource.id==original_id and resource.kind==kind and resource.pos==original_position and Grid.footprint(resource)==original_tile,"Mining preserves original generator ID/kind/position/tile footprint")
	for material: String in Catalog.MINERAL_IDS:
		var expected: int=int(inventory[material])+((2 if kind=="stone" else 1) if kind==material else 0)
		_check(game.count(material)==expected,"Depletion grants only original material reward: "+kind+" inventory:"+material)
	_check(game.skills.mining==before_xp+8,"Depletion grants mining XP once")
	observations.append({"kind":"actual_material_reward","contract":Intent.REVISION,"resource_id":original_id,"material":kind,"source":str(profile.source),"footprint":str(original_tile),"before":inventory,"after_count":game.count(kind),"xp_delta":game.skills.mining-before_xp,"generated":original_id.begins_with("ore:")})
	return true
