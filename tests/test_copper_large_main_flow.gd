extends SceneTree
## Opt-in copper2x2 take02 in a generated V2 floor through normal Main.
## Explicit copper1x1+2x2 art review is reinstalled on every scene creation.
## No resource/entity/HP/actor writes and no enemy override/clear are permitted.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Grid = preload("res://scripts/world_grid.gd")
const Intent = preload("res://scripts/work_intent.gd")
const Dispatch = preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const PUBLISHED_FAMILY := "Lunavale_family_review03"
const PUBLISHED_PROFILE := "res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json"
const PUBLISHED_SHA := "fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae"
const SMALL_VARIANT := "res://assets/art/tile_resources_v1/small_family02/copper/take01/variant_pending01.json"
const LARGE_VARIANT := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/variant_pending02.json"
const SMALL_SOURCE := "res://assets/art/tile_resources_v1/small_family02/copper/take01/source.png"
const LARGE_SOURCE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const INPUT_PINS := {
	SMALL_VARIANT:"a8821ebc1c515afc7fce7e67af221641fc1860c08c2053367e3bebb13c472e89",
	LARGE_VARIANT:"4f26ffd9f47b958a83fcf859d4c3a31885448234ad598ef973eca73d310069c5",
	SMALL_SOURCE:"08a10229373f9d9c94dd103dcbda6834c536ac7a162ffc0a7cc66f06e75f53c2",
	LARGE_SOURCE:"23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
}
const CAPABILITIES := ["copper/1x1", "copper/2x2"]
const SIZES := [Vector2i.ONE, Vector2i(2, 2)]
const STEPS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
var main: Node
var game: Node
var driver: RefCounted
var output_root := ""
var owned_root := ""
var old_override := ""
var owns_override := false
var checks := 0
var failures: Array[String] = []
var source_before: Dictionary = {}
var stages: Array[Dictionary] = []
var strike_rows: Array[Dictionary] = []
var driver_sessions: Array[Dictionary] = []
var teardown_rows: Array[Dictionary] = []
var canonical: Dictionary = {}
var ore_id := ""
var ore_origin := Vector2i.ZERO
var first_cell := Grid.INVALID_CELL
var namespace_id := ""
var normal_publication: Dictionary = {}
var neighbors_before: Dictionary = {}
var review_pack: Dictionary = {}
var review_installs: Array[Dictionary] = []
var pose_rows: Array[Dictionary] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		failures.append(label)
		if driver != null: driver.mark("assertion_failed", {"message":label})
	return condition

func _run() -> void:
	var token := "%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():
			output_root = argument.trim_prefix("--evidence-root=")
		else:
			push_error("Only one --evidence-root is supported; this harness makes no art capture")
			quit(2); return
	if output_root.is_empty(): output_root="res://test-results/copper_large_main_"+token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a fresh bounded project test-results directory")
		quit(2); return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:
		push_error("Cannot create evidence directory")
		quit(2); return
	game=root.get_node_or_null("Game")
	if not _check(game!=null,"Actual Game autoload exists"):
		await _finish(); return
	old_override=str(game.save_override)
	if not _check(old_override.is_empty(),"No other session owns the save override"):
		await _finish(); return
	owned_root="user://copper_large_main_"+token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Create exclusively owned progress directory"):
		await _finish(); return
	game.save_override=owned_root+"/state.json";owns_override=true
	source_before=_hashes()
	for path: String in INPUT_PINS:
		if not _check(FileAccess.get_sha256(path)==INPUT_PINS[path],"Exact source/variant input:"+path):
			await _finish(); return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if not await _create_main():
		await _finish(); return
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		await _finish(); return
	if not _check(main.started and not main.ui.modal and game.world_seed==81427 and game.day==1 and game.equipment==0,"Real title/prologue starts normal seed/day/starter"):
		await _finish(); return
	if not _check(game.has_method("select_dungeon_generation"),"Production Game exposes explicit generation selection before first floor"):
		await _finish(); return
	var selected: Dictionary=game.select_dungeon_generation(2,CAPABILITIES,SIZES,false)
	if not _check(bool(selected.get("valid",false)),"Explicit opt-in V2 selection accepts exact capacities/sizes:"+str(selected.get("reason_code",""))):
		await _finish(); return
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	if not _check(canonical.valid,"Independent canonical V2 reference generates for actual world seed/day"):
		await _finish(); return
	# Controlled entry uses the public production transition and its true spawn.
	# This fixture does not claim portal access/unlock or human discoverability.
	main.set_region("mine",Vector2.ZERO,false,1,false)
	if not _check(_in_floor() and main.world.configuration_error.is_empty(),"Normal Main/World first entry builds V2 floor without configuration error"):
		await _finish(); return
	if not _check(main.world.data==canonical.data,"World retains the literal canonical V2 layout without adding V1 cell fields"):
		await _finish(); return
	_check(main.hero==Grid.center(main.world.data.spawn),"Entry retains the generator's true spawn; no actor placement fixture")
	_check(main.enemies.size()==canonical.data.enemies.size(),"Normal Main instantiates every canonical enemy without clearing or a combat override")
	_check(main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Normal World consumes complete canonical ore and chest rosters")
	_check(main.mining_family_review_snapshot().is_empty(),"Published mining family has no review injection")
	if not _check_review_coverage():
		await _finish(); return
	normal_publication=main.mining_family_production_snapshot().duplicate(true)
	namespace_id=str(game.current_dungeon_namespace())
	_check(namespace_id.begins_with("g2:"),"Active ordinal namespace explicitly belongs to generator2")
	var large: Dictionary=_choose_large()
	if not _check(not large.is_empty(),"Unmodified generated roster contains a reachable real copper2x2"):
		await _finish(); return
	ore_id=str(large.id);ore_origin=large.tile_origin
	neighbors_before=_neighbors()
	_check(int(large.hp)==2 and game.get_resource_hp(ore_id,2)==2,"Generated shared initial HP is2")
	_check(_footprint_count(ore_id)==4,"One generated ID owns exactly four cells")
	for cell: Vector2i in _cells():
		_check(main.world.navigation.is_point_solid(cell) and not main.world.walkable(Grid.center(cell)),"AStar and real body collision reserve cell "+str(cell))
	_stage("generated_before_hit")
	var options: Array[Dictionary]=_approaches(ore_origin,Grid.INVALID_CELL)
	if not _check(not options.is_empty(),"First generated footprint has a navigable exterior approach"):
		await _finish(); return
	first_cell=options[0].cell
	if not await _approach(options[0]) or not await _strike(first_cell,2,1,0,0):
		await _finish(); return
	_check(_neighbors()==neighbors_before,"First strike leaves all other generated resources intact")
	_stage("partial_hp1")
	var saved_position: Vector2=main.hero
	var partial_inventory: Dictionary=game.inventory.duplicate(true)
	var partial_skills: Dictionary=game.skills.duplicate(true)
	if not await _save_via_pause("partial"):
		await _finish(); return
	var partial_sha:=FileAccess.get_sha256(game.save_override)
	await _destroy_main()
	if not await _create_main():
		await _finish(); return
	if not _check(main.ui.screen_id=="title" and not main.started,"Fresh normal Main opens title with existing isolated progress") or not await driver.activate_button("Continuar"):
		await _finish(); return
	if not _check(_in_floor() and not main.ui.modal,"Continue reconstructs active floor1 through normal load path"):
		await _finish(); return
	_check(bool(game.last_load_result.get("success",false)) and str(game.last_load_result.get("reason_code",""))=="loaded","Continue loads the actual primary save without backup recovery or lossy generator recovery")
	_check(FileAccess.get_sha256(game.save_override)==partial_sha,"Continue reads without rewriting the partial save file")
	_check(main.world.data==canonical.data and str(game.current_dungeon_namespace())==namespace_id,"Continue preserves complete canonical layout and generator namespace")
	_check(main.enemies.size()==canonical.data.enemies.size(),"Continue reconstructs the complete enemy roster without a V1-only cell assumption")
	_check(main.hero.distance_to(saved_position)<0.01,"Continue restores the naturally reached saved position")
	_check(_number_maps_equal(game.inventory,partial_inventory) and _number_maps_equal(game.skills,partial_skills),"Continue preserves inventory and skill values exactly in the JSON numeric domain")
	_check(game.get_resource_hp(ore_id,2)==1 and int(_resource(ore_id).get("hp",-1))==1,"Continue loads shared HP1 in Game ledger and rebuilt World resource")
	_check(main.mining_family_production_snapshot()==normal_publication and main.mining_family_review_snapshot().is_empty(),"Continue uses the same published normal mining family")
	_check(_neighbors()==neighbors_before,"Continue preserves every unrelated generated resource")
	if not _check_review_coverage():
		await _finish(); return
	_stage("continued_hp1")
	options=_approaches(ore_origin,first_cell)
	if not _check(not options.is_empty(),"A different occupied cell has an accessible real exterior approach"):
		await _finish(); return
	var second_cell: Vector2i=options[0].cell
	if not await _approach(options[0]) or not await _strike(second_cell,1,0,1,8):
		await _finish(); return
	_check(second_cell!=first_cell and bool(game.removed.get(ore_id,false)),"Second occupied cell depletes the same shared ID exactly once")
	_check(_neighbors()==neighbors_before,"Depletion never damages/removes unrelated resources")
	_check(_footprint_count(ore_id)==0,"Removed ID no longer owns any cell")
	for cell: Vector2i in _cells():
		_check(not main.world.navigation.is_point_solid(cell) and main.world.walkable(Grid.center(cell)),"Depletion releases AStar and real collision together for "+str(cell))
	if not await _strike(second_cell,0,0,0,0):
		await _finish(); return
	_stage("depleted_and_empty_gesture")
	for cell: Vector2i in _cells():
		if not _check(await driver.walk_to(Grid.center(cell),2.0),"Normal input walks through released footprint cell "+str(cell)):
			await _finish(); return
		if not _check(_in_floor(),"Walking released footprint remains in the same live floor"):
			await _finish(); return
	_check(main.world.data==canonical.data,"Strikes/removal/traversal never rewrite canonical layout")
	if not await _save_via_pause("removed"):
		await _finish(); return
	_stage("removed_saved")
	var removed_sha:=FileAccess.get_sha256(game.save_override)
	var removed_position: Vector2=main.hero
	var removed_inventory: Dictionary=game.inventory.duplicate(true)
	var removed_skills: Dictionary=game.skills.duplicate(true)
	await _destroy_main()
	if not await _create_main():
		await _finish(); return
	if not _check(main.ui.screen_id=="title" and not main.started,"Third normal Main opens title for removed save") or not await driver.activate_button("Continuar"):
		await _finish(); return
	if not _check(_in_floor() and not main.ui.modal,"Continue reconstructs removed floor through normal load path"):
		await _finish(); return
	_check(bool(game.last_load_result.get("success",false)) and str(game.last_load_result.get("reason_code",""))=="loaded","Removed Continue loads primary without recovery")
	_check(FileAccess.get_sha256(game.save_override)==removed_sha,"Removed Continue does not rewrite saved bytes")
	_check(main.world.data==canonical.data and str(game.current_dungeon_namespace())==namespace_id,"Removed Continue preserves canonical layout and V2 namespace")
	_check(main.enemies.size()==canonical.data.enemies.size(),"Removed Continue rebuilds full unchanged enemy roster")
	_check(main.hero.distance_to(removed_position)<0.01,"Removed Continue restores naturally reached position")
	_check(bool(game.removed.get(ore_id,false)) and game.get_resource_hp(ore_id,2)==0,"Removed ledger and shared HP0 survive Continue")
	_check(_number_maps_equal(game.inventory,removed_inventory) and _number_maps_equal(game.skills,removed_skills),"Removed Continue never reapplies copper or mining XP")
	_check(_neighbors()==neighbors_before,"Removed Continue preserves all unrelated resources")
	_check(_footprint_count(ore_id)==0,"Removed Continue does not restore footprint ownership")
	_check(main.mining_family_production_snapshot()==normal_publication and main.mining_family_review_snapshot().is_empty(),"Third scene retains unchanged published mining family")
	if not _check_review_coverage():
		await _finish(); return
	for cell: Vector2i in _cells():
		_check(not main.world.navigation.is_point_solid(cell) and main.world.walkable(Grid.center(cell)),"Removed Continue releases collision and navigation:"+str(cell))
		if not _check(await driver.walk_to(Grid.center(cell),2.0),"Normal input traverses removed footprint after Continue:"+str(cell)):
			await _finish(); return
		if not _check(_in_floor() and not main.ui.modal,"Ambient enemies remain live during removed traversal"):
			await _finish(); return
	# The last traversal ends at bottom-right. Aim left into bottom-left, now empty.
	var empty_cell: Vector2i=ore_origin+Vector2i.DOWN
	driver.steer(Vector2.LEFT);driver.step();driver.release_all();driver.step()
	if not _check(main.work_intent("pickaxe").get("cell")==empty_cell,"Real facing selects freed cell after removed Continue") or not await _strike(empty_cell,0,0,0,0):
		await _finish(); return
	_check(_neighbors()==neighbors_before and main.world.data==canonical.data,"Post-load empty gesture changes no resource or canonical layout")
	_stage("removed_continued_empty_gesture")
	await _finish()

func _create_main() -> bool:
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main);main.set_process(false)
	driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	if not _check(not main.mineral_profile_fixture,"Normal Main installs actual production mineral kit, never legacy fixture"):
		return false
	var publication: Dictionary=main.mining_family_production_snapshot()
	if not _check(publication.get("enabled",false)==true and publication.get("valid",false)==true and publication.get("family_id","")==PUBLISHED_FAMILY and publication.get("profile_path","")==PUBLISHED_PROFILE and publication.get("profile_sha256","")==PUBLISHED_SHA and FileAccess.get_sha256(PUBLISHED_PROFILE)==PUBLISHED_SHA,"Each normal Main loads exact enabled valid approved mining publication"):
		return false
	var definitions: Array=[]
	for path: String in [SMALL_VARIANT,LARGE_VARIANT]:
		var value: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
		if not _check(value is Dictionary,"Read exact pending copper definition:"+path):return false
		definitions.append(value)
	var installed: Dictionary=main.configure_tile_resource_review(definitions)
	if not _check(bool(installed.get("valid",false)),"Explicit copper art pack compiles on scene creation:"+str(installed.get("reason_code",""))):return false
	var snapshot: Dictionary=main.tile_resource_review_snapshot()
	if not _check(snapshot.size()==2 and snapshot.has("copper/1x1") and snapshot.has("copper/2x2"),"Art review covers both canonical copper capacities without fallback"):return false
	if review_pack.is_empty():review_pack=snapshot.duplicate(true)
	elif not _check(snapshot==review_pack,"Each fresh scene reinstalls the exact same explicit review pack"):return false
	review_installs.append({"scene":review_installs.size()+1,"variants":snapshot,"published_mining":main.mining_family_production_snapshot().duplicate(true),"mining_review_empty":main.mining_family_review_snapshot().is_empty(),"mineral_profile_fixture":main.mineral_profile_fixture})
	return true

func _check_review_coverage() -> bool:
	var initial_failures:=failures.size()
	for resource: Dictionary in main.world.resources:
		if str(resource.kind)!="copper":continue
		var pose: Dictionary=main.tile_resource_pose(resource)
		_check(bool(pose.get("enabled",false)) and bool(pose.get("valid",false)),"Every live generated copper resolves its actual art:"+str(resource.id))
		if not pose.get("valid",false):continue
		var expected: String=LARGE_SOURCE if Grid.footprint(resource).size==Vector2i(2,2) else SMALL_SOURCE
		_check(pose.source==expected and not pose.fixture,"Actual footprint selects original native source without fixture or small enlargement:"+str(resource.id))
		pose_rows.append({"scene":review_installs.size(),"id":resource.id,"pose":pose})
	_check(main.tile_resource_review_snapshot()==review_pack and main.tile_resource_last_error.is_empty(),"Review pack stays exact without missing-variant errors")
	return failures.size()==initial_failures

func _destroy_main() -> void:
	if driver!=null:
		driver.release_all()
		for message: String in driver.failures:_check(false,"Input driver:"+message)
		driver_sessions.append({"trace":driver.trace.duplicate(true),"events":driver.event_count,"frames":driver.frame_count,"simulated_seconds":driver.simulated_seconds})
		driver.main=null;driver.tree=null;driver=null
	if is_instance_valid(main):
		var result: Dictionary=await Shutdown.shutdown(self,main)
		teardown_rows.append(result)
		_check(bool(result.get("released",false)),"Normal Main/audio releases during scene destruction")
		main=null

func _in_floor() -> bool:
	return is_instance_valid(main) and main.started and str(main.world.region)=="mine" and int(main.world.floor_index)==1 and not main.world.endless and game.day==1

func _resource(id: String) -> Dictionary:
	for item: Dictionary in main.world.resources:
		if str(item.id)==id:return item
	return {}

func _number_maps_equal(left: Dictionary,right: Dictionary) -> bool:
	if left.size()!=right.size(): return false
	for key: Variant in left:
		if not right.has(key): return false
		if typeof(left[key]) not in [TYPE_INT,TYPE_FLOAT] or typeof(right[key]) not in [TYPE_INT,TYPE_FLOAT]: return false
		if not is_finite(float(left[key])) or not is_finite(float(right[key])): return false
		if float(left[key])!=floorf(float(left[key])) or float(right[key])!=floorf(float(right[key])): return false
		if float(left[key])!=float(right[key]): return false
	return true

func _choose_large() -> Dictionary:
	var candidates: Array[Dictionary]=[]
	for item: Dictionary in main.world.resources:
		if str(item.get("kind",""))=="copper" and Grid.footprint(item).size==Vector2i(2,2):
			var approaches: Array[Dictionary]=_approaches(item.tile_origin,Grid.INVALID_CELL)
			if not approaches.is_empty(): candidates.append({"resource":item,"distance":float(approaches[0].distance)})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return float(a.distance)<float(b.distance))
	return candidates[0].resource if not candidates.is_empty() else {}

func _approaches(origin: Vector2i,exclude: Vector2i) -> Array[Dictionary]:
	var area:=Rect2i(origin,Vector2i(2,2))
	var result: Array[Dictionary]=[]
	var actor_cell:=Grid.cell_at(main.hero)
	for y: int in range(origin.y,origin.y+2):
		for x: int in range(origin.x,origin.x+2):
			var cell:=Vector2i(x,y)
			if cell==exclude:continue
			for step: Vector2i in STEPS:
				var outside:=cell-step
				if area.has_point(outside) or not main.world.walkable(Grid.center(outside)):continue
				if not main.world.navigation.is_in_boundsv(actor_cell) or not main.world.navigation.is_in_boundsv(outside):continue
				var path: PackedVector2Array=main.world.navigation.get_point_path(actor_cell,outside)
				if path.is_empty():continue
				result.append({"cell":cell,"outside":outside,"step":step,"distance":path.size()})
	result.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return int(a.distance)<int(b.distance))
	return result

func _approach(choice: Dictionary) -> bool:
	if not _check(await driver.walk_to(Grid.center(choice.outside),2.0),"Natural Driver path reaches a generated exterior access cell"):
		return false
	if not _check(_in_floor() and not main.ui.modal,"Ambient enemies/portals do not interrupt actual approach"):
		return false
	var heading:=Vector2(choice.step)
	driver.steer(heading);driver.step();driver.release_all();driver.step()
	var selected: Dictionary=main.work_intent("pickaxe")
	return _check(selected.get("cell")==choice.cell and Intent.heading(main.facing)==heading,"One normal facing input selects the intended adjacent occupied cell without fitting or repositioning")

func _expected_energy_after_tick(dt: float) -> float:
	var next_rest: float=maxf(0,float(game.action_rest)-dt)
	var next_hunger: float=maxf(0,float(game.hunger)-dt*0.035)
	var next_buff: float=maxf(0,float(game.food_buff)-dt)
	var limit: float=100+int(game.house_level)*15+(20 if next_buff>0 else 0)
	return minf(limit,float(game.energy)+dt*(6.0 if next_hunger>=15 else 2.5)) if next_rest<=0 else float(game.energy)

func _strike(cell: Vector2i,hp_before: int,hp_after: int,expected_copper: int,expected_xp: int) -> bool:
	var initial_failures:=failures.size()
	await driver.tap_key(KEY_4)
	_check(main.tool==3 and game.equipment==0,"Real hotbar selects unchanged starter pickaxe")
	var copper_before: int=game.count("copper")
	var xp_before: int=int(game.skills.get("mining",0))
	var recorded_before: int=game.get_resource_hp(ore_id,2)
	_check(recorded_before==hp_before,"Shared HP before real Space is expected")
	await driver.tap_key(KEY_SPACE)
	var captured: Dictionary=main.active_work_intent.duplicate(true)
	_check(captured.get("cell")==cell and float(main.tool_action_timer)>0,"Space starts one real free gesture on the captured cell")
	if not _check(main.active_mining_family!=null,"Space captures published mining family as the actual active renderer/timeline"):
		return false
	var family: Dictionary=main.active_mining_family.snapshot()
	var direction: String=main.actor_direction(captured.heading)
	var contact: float=0.190 if direction in ["down_right","down","down_left"] else 0.140
	_check(family.get("family_id","")==PUBLISHED_FAMILY and family.get("direction","")==direction and family.get("intent",{})==captured and int(captured.get("tier",-1))==0,"Active family binds exact published identity, actual heading, starter tier and committed intent")
	_check(absf(main.active_mining_family.duration_seconds()-0.475)<0.000000001 and absf(main.tool_timeline_duration()-0.475)<0.000000001 and absf(main.active_mining_family.contact_seconds()-contact)<0.000000001 and absf(main.tool_timeline_contact()-contact)<0.000000001,"Active family and Main timeline use published475ms duration and directional140/190ms contact")
	var published: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PUBLISHED_PROFILE))
	var family_sources_valid: bool=family.get("source_hashes") is Dictionary and not family.source_hashes.is_empty()
	if family_sources_valid:
		for path: String in family.source_hashes:
			if published.source_hashes.get(path,"")!=family.source_hashes[path]:family_sources_valid=false
	_check(family_sources_valid,"Active body/tool source hashes are exact members of approved published profile")
	var charge_count:=0
	var charged:=0.0
	var transitions:=0
	var previous_hp:=recorded_before
	var rows: Array[Dictionary]=[]
	for tick: int in range(60):
		var energy_expected:=_expected_energy_after_tick(float(driver.dt))
		var pending: bool=not main.pending_tool_action.is_empty()
		driver.step()
		if not _check(_in_floor() and not main.ui.modal,"Ambient combat remains active without death/region interruption during gesture"):
			break
		var cost: float=energy_expected-float(game.energy)
		if absf(cost)>0.0001:
			charge_count+=1;charged+=cost
			_check(absf(cost-4.0)<0.0001,"Every actual energy debit equals exactly4 after normal regeneration")
		var current_hp: int=game.get_resource_hp(ore_id,2)
		if current_hp!=previous_hp:transitions+=1
		rows.append({"tick":tick,"hp":current_hp,"pending_before":pending,"pending_after":not main.pending_tool_action.is_empty(),"energy_expected_without_debit":energy_expected,"energy_actual":game.energy,"debit":cost,"player_hp":game.hp,"enemies":main.enemies.size()})
		previous_hp=current_hp
		if float(main.tool_action_timer)<=0:break
	_check(main.pending_tool_action.is_empty() and float(main.tool_action_timer)<=0,"Gesture returns to idle and cannot retain pending effect")
	_check(game.get_resource_hp(ore_id,2)==hp_after,"Exactly expected shared HP remains after gesture")
	_check(charge_count==(1 if hp_before>0 else 0) and absf(charged-(4.0 if hp_before>0 else 0.0))<0.0001,"Gesture debits4 once; empty repeat debits0")
	_check(transitions==(1 if hp_before>0 else 0),"One HP transition per actual hit and none on empty cell")
	_check(game.count("copper")-copper_before==expected_copper and int(game.skills.get("mining",0))-xp_before==expected_xp,"Copper/mining XP delivered exactly once at depletion, never partial/empty")
	strike_rows.append({"cell":[cell.x,cell.y],"id":ore_id,"hp_before":hp_before,"hp_after":game.get_resource_hp(ore_id,2),"copper_delta":game.count("copper")-copper_before,"mining_xp_delta":int(game.skills.get("mining",0))-xp_before,"debit_count":charge_count,"charged":charged,"captured_intent":captured,"active_family_capture":family,"ticks":rows})
	return failures.size()==initial_failures

func _save_via_pause(label: String) -> bool:
	if not _check(game.player_pos==main.hero,"Normal processing already synchronizes save position"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not _check(main.ui.screen_id=="pause","Escape opens actual pause UI") or not await driver.activate_button("Salvar"):
		return false
	if not _check(bool(game.last_save_result.get("success",false)),"Pause Save reports successful validated atomic transaction"):
		return false
	var saved: Variant=JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	if not _check(saved is Dictionary and int(saved.get("version",-1))==5,"Real pause Save writes explicit Save5 JSON"):
		return false
	var position_valid: bool=saved.get("player_pos") is Array and saved.player_pos.size()==2
	if position_valid:
		position_valid=Vector2(float(saved.player_pos[0]),float(saved.player_pos[1])).distance_to(main.hero)<0.001
	_check(saved.region=="mine" and position_valid,"Saved file stores actual naturally reached position and mine region within JSON numeric precision")
	var bytes:=FileAccess.get_file_as_bytes(game.save_override)
	var snapshot_path:=output_root+"/save_"+label+".json"
	var output:=FileAccess.open(snapshot_path,FileAccess.WRITE)
	if not _check(output!=null,"Preserve exact saved bytes as evidence:"+label):return false
	output.store_buffer(bytes);output.close()
	_check(FileAccess.get_sha256(snapshot_path)==FileAccess.get_sha256(game.save_override),"Evidence snapshot equals actual isolated save bytes:"+label)
	return true

func _neighbors() -> Dictionary:
	var result: Dictionary={}
	for item: Dictionary in main.world.resources:
		if str(item.id)==ore_id:continue
		result[str(item.id)]={"hp":game.get_resource_hp(str(item.id),int(item.get("hp",1))),"removed":bool(game.removed.get(item.id,false)),"origin":item.get("tile_origin",Vector2i.ZERO),"size":item.get("tile_size",Vector2i.ONE),"position":item.pos}
	return result

func _cells() -> Array[Vector2i]:
	return [ore_origin,ore_origin+Vector2i.RIGHT,ore_origin+Vector2i.DOWN,ore_origin+Vector2i.ONE]

func _footprint_count(id: String) -> int:
	var count:=0
	for cell: Vector2i in _cells():
		var found: Dictionary=Grid.resource_at(main.world.resources,cell,game.removed)
		if found.valid and found.status=="found" and str(found.resource.id)==id:count+=1
	return count

func _stage(label: String) -> void:
	stages.append({"label":label,"namespace":game.current_dungeon_namespace(),"layout_digest":Dispatch.layout_digest(2,main.world.data),"ore_id":ore_id,"resource_hp":game.get_resource_hp(ore_id,2),"removed":bool(game.removed.get(ore_id,false)),"player_position":[main.hero.x,main.hero.y],"player_hp":game.hp,"player_energy":game.energy,"inventory":game.inventory.duplicate(true),"skills":game.skills.duplicate(true),"enemy_roster_size":main.enemies.size(),"canonical_enemy_count":main.world.data.enemies.size(),"dungeon_state":game.dungeon_state.duplicate(true)})

func _hashes() -> Dictionary:
	var result: Dictionary={}
	result[PUBLISHED_PROFILE]=FileAccess.get_sha256(PUBLISHED_PROFILE)
	for path: String in [SMALL_VARIANT,LARGE_VARIANT,SMALL_SOURCE,LARGE_SOURCE,"res://tests/test_copper_large_main_flow.gd","res://tests/test_copper_large_geometry.gd","res://scripts/tile_resource_geometry.gd","res://scripts/resource_cell_feedback.gd","res://docs/evidence/e1_copper2x2_20261029/source_art_QA01/review02.json","res://docs/evidence/e1_copper2x2_20261029/runtime_QA01/compiled_geometry_gate02.json"]:
		result[path]=FileAccess.get_sha256(path)
	for path: String in ["res://tests/test_dungeon_save5_main_flow.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://scripts/main.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/dungeon_persistence.gd","res://scripts/generation/dungeon_generator_dispatch.gd","res://scripts/generation/dungeon_layout_codec.gd","res://scripts/generation/dungeon_floor_view.gd","res://scripts/generation/dungeon_generator_v1.gd","res://scripts/generation/dungeon_generator_v2.gd","res://scripts/resource_geometry.gd","res://scripts/world_grid.gd","res://scripts/work_intent.gd","res://scripts/tool_action_rules.gd","res://assets/art/action_v6/mining_publication.json","res://assets/art/kit_v1/manifest.json","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func _finish() -> void:
	await _destroy_main()
	if owns_override:
		game.save_override=old_override
		_check(str(game.save_override)==old_override,"Restore exclusively owned progress override")
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(after==source_before,"All source/catalog/project bytes remain stable through test")
	var owned_files: Array[Dictionary]=[]
	if not owned_root.is_empty() and DirAccess.dir_exists_absolute(owned_root):
		for name: String in DirAccess.get_files_at(owned_root):
			var path:=owned_root+"/"+name
			owned_files.append({"path":path,"sha256":FileAccess.get_sha256(path),"bytes":FileAccess.get_file_as_bytes(path).size()})
	var report: Dictionary={
		"schema":"lv_copper_large_main_flow01","checks":checks,"passed":failures.is_empty(),"failures":failures,
		"stages":stages,"strikes":strike_rows,"art_review_installs":review_installs,"live_resource_poses":pose_rows,
		"driver_sessions":driver_sessions,"teardowns":teardown_rows,"owned_root":owned_root,"retained_owned_files":owned_files,
		"save_override_restored":not owns_override or str(game.save_override)==old_override,"sources_before":source_before,"sources_after":after,
		"fixtures":["fresh owned save/preferences namespace","960x540 and manually stepped normal Main at60updates/s; actual production mineral kit, fixture flag false","explicit original copper1x1 and copper2x2 pending art review reinstalled independently on all three scenes; not persisted in Save5","public Main.set_region mine1 with ZERO to use actual generated spawn; no portal/discovery/unlock claim","explicit Game.select_dungeon_generation2 with capacities copper/1x1,copper/2x2 and sizes1x1/2x2 before first floor"],
		"enemy_policy":"All generated/live enemies remain active under unchanged Main.update_enemies/hurt. No entity clearing, freezing, HP/energy fixture, combat override or god mode.",
		"limitations":["Headless functional Main/save/layout/HP/reward/navigation test. No viewport captures or optical contact, spark, occlusion, animation/art acceptance, human playtest, platform or performance certification.","Real viewport InputEvents through normal Main. No resource/actor reposition, injected damage, cleared roster or synthetic ore.","Tile support is authored visual support; World collision reserves all four logical cells. Resolved poses establish source selection only, not visible impact.","Pending reward capacity/failure migration matrix has separate tests. This opt-in scene configuration does not publish normal mineral art or change generation defaults.","Three scenes in one engine process; Continue still calls actual Game.load_game/read JSON. Not a new OS-process boot."],
		"normal_generation_default_changed":false,"normal_art_publication":false
	}
	var output:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if output!=null:output.store_string(JSON.stringify(report,"\t",true,true));output.close()
	else:failures.append("Cannot write report")
	print("COPPER LARGE MAIN V2 FLOW | checks="+str(checks)+" | strikes="+str(strike_rows.size())+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
