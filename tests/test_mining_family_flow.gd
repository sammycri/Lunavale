extends SceneTree
## Main review matrix. Logical synthetic default; --capture requires real art.
const Family=preload("res://scripts/review/mining_family.gd")
const Fixture=preload("res://tests/mining_family_fixture.gd")
const Source=preload("res://tests/mining_family_review_source.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Work=preload("res://scripts/work_intent.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const Catalog=preload("res://scripts/production_kit_catalog.gd")
const Publication=preload("res://scripts/mining_family_catalog.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Actions=preload("res://scripts/action_definitions.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const ORE_CELL:=Vector2i(25,21)
const ARENA_REGION:="forest"
var main: Node
var game: Node
var driver: RefCounted
var directory: String
var profile_path:=""
var tile_resource_profile_path:=""
var tile_resource_definition: Dictionary={}
var mineral_kind:="stone" # Normal approved kit by default; registered review supplies its own kind.
var mineral_kind_explicit:=false
var mineral_selection: Dictionary={}
var normal_alpha_bounds:=Rect2i()
var normal_mineral_definition: Dictionary={}
var output_root:="res://test-results/mining_family_flow"
var profile: Dictionary={}
var capture:=false
var directions: Array=Family.DIRECTIONS.duplicate()
var tiers: Array=Family.TIERS.duplicate()
var rates: Array=[30,60,144]
var conditions: Array=["empty","ore","ore_minus4"]
var checks:=0
var failures: Array[String]=[]
var cases: Array[Dictionary]=[]
var frames: Array[Dictionary]=[]
var contacts: Array[Dictionary]=[]
var not_applicable: Array[Dictionary]=[]
var body_regions: Dictionary={}
var branch_counts: Dictionary={"split":0,"nosplit":0}
var png_tasks: Array[Dictionary]=[]
func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)
func _xy(value: Vector2) -> Array: return [value.x,value.y]
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/review/mining_family.gd","res://scripts/review/mining_east_pilot.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/action_definitions.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd",Catalog.PATH,"res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://tests/mining_family_fixture.gd","res://tests/mining_family_review_source.gd","res://tests/test_mining_family_flow.gd","res://project.godot"]: result[path]=FileAccess.get_sha256(path)
	for path: String in profile.get("source_hashes",{}): result[path]=FileAccess.get_sha256(path)
	if not profile_path.is_empty(): result[profile_path]=FileAccess.get_sha256(profile_path)
	result["res://scripts/tile_resource_geometry.gd"]=FileAccess.get_sha256("res://scripts/tile_resource_geometry.gd")
	result["res://scripts/resource_cell_feedback.gd"]=FileAccess.get_sha256("res://scripts/resource_cell_feedback.gd")
	if not tile_resource_profile_path.is_empty():
		result[tile_resource_profile_path]=FileAccess.get_sha256(tile_resource_profile_path)
		result[str(tile_resource_definition.path)]=FileAccess.get_sha256(str(tile_resource_definition.path))
	result["res://scripts/mining_family_catalog.gd"]=FileAccess.get_sha256("res://scripts/mining_family_catalog.gd")
	result[Publication.PATH]=FileAccess.get_sha256(Publication.PATH)
	var stone:=Catalog.mineral_result(mineral_kind)
	if stone.success:
		result[str(stone.path)]=FileAccess.get_sha256(str(stone.path));result[str(stone.definition.path)]=FileAccess.get_sha256(str(stone.definition.path))
	elif mineral_selection.get("mode")=="normal_catalog": _check(false,"Normal catalog cannot silently omit source hashes:"+JSON.stringify(stone))
	return result
func _run() -> void:
	var args: PackedStringArray=OS.get_cmdline_user_args()
	capture="--capture" in args
	var kind_options:=0
	var tile_options:=0
	for argument: String in args:
		if argument.begins_with("--family-profile="): profile_path=argument.trim_prefix("--family-profile=")
		if argument=="--mineral-kind" or argument.begins_with("--mineral-kind="):
			kind_options+=1;mineral_kind_explicit=true
			mineral_kind=argument.trim_prefix("--mineral-kind=") if argument.begins_with("--mineral-kind=") else ""
		if argument=="--tile-resource-profile" or argument.begins_with("--tile-resource-profile="):
			tile_options+=1
			tile_resource_profile_path=argument.trim_prefix("--tile-resource-profile=") if argument.begins_with("--tile-resource-profile=") else ""
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		if argument.begins_with("--directions="): directions=Array(argument.trim_prefix("--directions=").split(",",false))
		if argument.begins_with("--tiers="): tiers=Array(argument.trim_prefix("--tiers=").split(",",false))
		if argument.begins_with("--rates="):
			rates=[]
			for value: String in argument.trim_prefix("--rates=").split(",",false): rates.append(int(value) if value.is_valid_int() else -1)
		if argument.begins_with("--conditions="): conditions=Array(argument.trim_prefix("--conditions=").split(",",false))
	# Presence is distinct from a nonempty value: even two equivalent/empty
	# selectors cannot silently choose one mode or shadow a previous option.
	if kind_options>1 or tile_options>1: push_error("Duplicate mineral-kind/tile-resource-profile selectors are refused");quit(1);return
	if kind_options>0 and tile_options>0: push_error("Explicit --mineral-kind conflicts with --tile-resource-profile, even when empty or the same kind");quit(1);return
	if mineral_kind_explicit and mineral_kind not in Catalog.MINERAL_IDS: push_error("--mineral-kind must be exactly stone, copper, iron or crystal");quit(1);return
	if tile_options>0 and tile_resource_profile_path.is_empty(): push_error("Explicit --tile-resource-profile requires a nonempty path");quit(1);return
	if not _valid_subset(): push_error("Invalid/empty family matrix subset");quit(1);return
	if capture and DisplayServer.get_name()=="headless": push_error("Actual family PNGs require a renderer");quit(1);return
	profile=Fixture.build()
	if not profile_path.is_empty():
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(profile_path))
		if not parsed is Dictionary: push_error("Family JSON unavailable");quit(1);return
		profile=parsed
	if capture:
		var read:=Source.read(profile_path)
		if not read.valid: push_error("Real family capture refused:"+str(read.reason_code));quit(1);return
		profile=read.profile;body_regions=read.body_regions
	if not tile_resource_profile_path.is_empty():
		var definition: Variant=JSON.parse_string(FileAccess.get_file_as_string(tile_resource_profile_path))
		if not definition is Dictionary or definition.get("kind") not in ["stone","copper","iron","crystal"]: push_error("Matrix mineral review requires a supported declared mineral");quit(1);return
		var size: Variant=definition.get("tile_size")
		if not size is Array or size.size()!=2: push_error("Family arena requires explicit1x1 variant");quit(1);return
		for component: Variant in size:
			if typeof(component) not in [TYPE_FLOAT,TYPE_INT] or float(component)!=1.0: push_error("Family arena cannot stand in for larger-footprint proof");quit(1);return
		mineral_kind=str(definition.kind)
		if capture and definition.get("fixture",true)!=false: push_error("Synthetic tile-resource art cannot be captured as real");quit(1);return
		tile_resource_definition=definition
		mineral_selection={"mode":"registered_review","kind":mineral_kind,"explicit_kind_option":false,"profile_path":tile_resource_profile_path,"profile_sha256":FileAccess.get_sha256(tile_resource_profile_path),"variant_id":definition.get("variant_id",""),"source":definition.get("path",""),"source_sha256":definition.get("source_sha256",""),"review_status":definition.get("review_status","")}
	elif not _normal_catalog_selection(): quit(1);return
	var before:=_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://mining_family_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Start family review through isolated real title input")
	_check(await driver.activate_button("Abrir a porta"),"Finish prologue through keyboard input")
	main.music.set_volume(0)
	_check(main.mining_family_review_snapshot().is_empty() and main.active_mining_family==null,"Normal startup does not enable the family")
	var configured: Dictionary=main.configure_mining_family_review(profile)
	_check(configured.valid,"Explicitly configure complete8x4 family:"+str(configured.reason_code))
	if not tile_resource_definition.is_empty():
		var tile_configured: Dictionary=main.configure_tile_resource_review([tile_resource_definition])
		_check(tile_configured.valid,"Explicit opt-in tile mineral registration:"+str(tile_configured.get("reason_code","")))
	if configured.valid:
		if capture: DisplayServer.window_move_to_foreground();await driver.settle(8)
		for direction: String in directions:
			for tier: String in tiers:
				for rate: int in rates:
					for condition: String in conditions:
						if condition in ["ore_minus4","ore_plus4","ore_plus8"] and direction not in ["right","left"]:
							not_applicable.append({"direction":direction,"tier":tier,"rate":rate,"condition":condition,"reason":"Natural cardinal/diagonal north/south approach fixes the target sort relation. A counterfactual plane is not created by moving the actor or target."});continue
						await _case(direction,tier,rate,condition)
		if not capture:
			await _guard_cases()
			await _literal_boundaries()
	while not png_tasks.is_empty(): _finish_png()
	for failure: String in driver.failures: _check(false,"Input driver:"+failure)
	_check(Actions.duration("pickaxe")==0.42 and Actions.contact_time("pickaxe")==0.21,"Actions fallback420/210 remains unchanged")
	if directions.size()==8 and tiers.size()==4 and rates.size()==3 and conditions==["empty","ore","ore_minus4"]:
		_check(cases.size()==216 and not_applicable.size()==72,"Full plan executes216 cases and explicitly records72 impossible counterfactual planes")
		_check(int(branch_counts.split)>0 and int(branch_counts.nosplit)>0,"Full matrix measures real split and nosplit during ore gestures")
	var after:=_hashes();_check(before==after,"Family matrix preserves code/profile/pixels/configuration")
	var report: Dictionary={"schema_version":1,"counterplane_policy":"Normal approved kit_v1 and registered-review variants retain their actual different sort anchors. In normal kit_v1 ordinary E/W is measured nosplit and ore_minus4 split; registered ordinary E/W may be split. Labels never prove a branch. Opt-in ore_plus4 or ore_plus8 declares fixed initial pixel offsets and checks the resulting relation, without claiming +4 works universally. Every frame records the real Main partition; neither actor nor target moves after walking.","family_id":profile.family_id,"profile_path":profile_path,"mineral_kind":mineral_kind,"mineral_selection":mineral_selection.duplicate(true),"tile_resource_profile_path":tile_resource_profile_path,"tile_resource_review":main.tile_resource_review_snapshot(),"capture":capture,"arena_region":ARENA_REGION,"production_pointer":main.mining_family_production_snapshot(),"subset":{"directions":directions,"tiers":tiers,"rates":rates,"conditions":conditions},"not_applicable":not_applicable,"cases":cases,"frames":frames,"contacts":contacts,"branch_counts":branch_counts,"body_regions":body_regions,"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,
		"scope":"Explicit complete-family Main review. Full plan216 cases:32combos x3rates xempty/ore plus24 E/W opposite-plane cases;72 geometrically impossible counterfactual planes are N/A. Two cycles per executable case, declaredHP20 and capturedstrength1+tier. Literal integer-tick/rate clock oracle plus logical1us-before/exact boundaries in each direction; no shared production selector. Real InputEvents and first physical motion difference stop approach, never preview or fitted origin. No actor/facing writes after initial spawn. Each captured frame is the original whole viewport with fixed camera policy, no tracking crop/recenter/retime/dedup. PNG walltime is separate from simulation rate. Numerical grips/hidden-tool metrics do not approve art. Synthetic default is logic only; capture requires distinct real RGBA bodies. No normal publication or export."}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release family matrix scene/audio");report.teardown=teardown;report.checks=checks
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/timeline.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write family matrix report")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d family Main checks; %d cases; %d frames; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,cases.size(),frames.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)

func _normal_catalog_selection() -> bool:
	# Observe the same complete approved kit consumed by Main._ready. This
	# harness never replaces it with ResourceGeometry.use_legacy_fixture.
	var complete: Dictionary=Catalog.mineral_profiles_result()
	if not complete.get("success",false): push_error("Normal mineral catalog refused before Main:"+JSON.stringify(complete));return false
	var selected: Dictionary=Catalog.mineral_result(mineral_kind)
	if not selected.get("success",false): push_error("Normal mineral selection refused before Main:"+JSON.stringify(selected));return false
	var definition: Dictionary=selected.definition
	if selected.get("catalog_review")!="approved" or definition.get("review_status")!="approved": push_error("Normal mineral must be native and approved:"+mineral_kind);return false
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(str(definition.path)))!=OK: push_error("Normal mineral PNG cannot decode:"+str(definition.path));return false
	normal_alpha_bounds=image.get_used_rect()
	if not normal_alpha_bounds.has_area(): push_error("Normal mineral PNG has no alpha coverage:"+str(definition.path));return false
	normal_mineral_definition=definition.duplicate(true)
	mineral_selection={"mode":"normal_catalog","kind":mineral_kind,"explicit_kind_option":mineral_kind_explicit,"catalog_path":Catalog.PATH,"catalog_sha256":FileAccess.get_sha256(Catalog.PATH),"catalog_review":selected.catalog_review,"geometry_revision":definition.geometry_revision,"geometry_path":selected.path,"geometry_sha256":selected.geometry_sha256,"source":definition.path,"source_sha256":definition.source_sha256,"review_status":definition.review_status,"native_canvas":definition.native_canvas,"alpha_bounds_native_nonzero":[normal_alpha_bounds.position.x,normal_alpha_bounds.position.y,normal_alpha_bounds.size.x,normal_alpha_bounds.size.y]}
	return true

func _normal_mineral_presentation(resource: Dictionary) -> Dictionary:
	var data: Dictionary=Geometry.profile(str(resource.kind))
	var draw: Dictionary=Geometry.render_profile(str(resource.kind))
	var native: bool=mineral_selection.get("mode")=="normal_catalog" and not normal_mineral_definition.is_empty() and not data.is_empty() and data.has("native_metadata") and data.get("art_approved",false) and not data.get("provisional",true) and not draw.is_empty() and draw.get("native",false)
	_check(native,"Normal material remains the approved native ResourceGeometry profile")
	if not native: return {"schema":"normal_catalog.v1","mode":"normal_catalog","presentation_mode":"normal_catalog","valid":false}
	var matches: bool=data.native_metadata==normal_mineral_definition and data.source==mineral_selection.get("source") and data.revision==mineral_selection.get("geometry_revision")
	_check(matches,"Main's installed normal geometry matches the frozen catalog selection")
	var drawable: bool=main.art.motion_texture(str(draw.source))!=null
	_check(drawable,"Main has the actual normal mineral texture; no silent missing draw")
	if not matches or not drawable: return {"schema":"normal_catalog.v1","mode":"normal_catalog","presentation_mode":"normal_catalog","valid":false,"reason_code":"normal_catalog_presentation_mismatch"}
	# EXACT Main.draw_mineral destination. Runtime geometry intentionally keeps
	# its own unrounded profile transform; do not replace it with this raster.
	var destination:=Rect2((Vector2(resource.pos)-Vector2(draw.draw_pivot)).round(),Vector2(draw.draw_size).round())
	var raster_scale: Vector2=destination.size/Vector2(data.source_size)
	var alpha_world:=Rect2(destination.position+Vector2(normal_alpha_bounds.position)*raster_scale,Vector2(normal_alpha_bounds.size)*raster_scale)
	var occupied: Rect2i=Grid.footprint(resource)
	var reservation:=Rect2(Vector2(occupied.position)*float(Grid.SIZE),Vector2(occupied.size)*float(Grid.SIZE))
	var face: PackedVector2Array=Geometry.surface(resource)
	var support: PackedVector2Array=Geometry.footprint(resource)
	var face_values: Array=[];var support_values: Array=[]
	for point: Vector2 in face: face_values.append(_xy(point))
	for point: Vector2 in support: support_values.append(_xy(point))
	var preview: Dictionary=main.mining_preview()
	var impact: Variant=null
	if preview.get("resource_id")==resource.id and preview.get("impact_point") is Vector2: impact=_xy(preview.impact_point)
	return {"schema":"normal_catalog.v1","mode":"normal_catalog","presentation_mode":"normal_catalog","valid":true,"kind":str(resource.kind),"revision":data.revision,"source":draw.source,"source_sha256":data.source_sha256,"geometry_path":mineral_selection.geometry_path,"geometry_sha256":mineral_selection.geometry_sha256,"catalog_path":Catalog.PATH,"catalog_sha256":mineral_selection.catalog_sha256,"native":true,"art_approved":data.art_approved,"draw_rect":[destination.position.x,destination.position.y,destination.size.x,destination.size.y],"reservation_world":[reservation.position.x,reservation.position.y,reservation.size.x,reservation.size.y],"alpha_bounds_world":[alpha_world.position.x,alpha_world.position.y,alpha_world.size.x,alpha_world.size.y],"alpha_bounds_native_nonzero":[normal_alpha_bounds.position.x,normal_alpha_bounds.position.y,normal_alpha_bounds.size.x,normal_alpha_bounds.size.y],"alpha_rule":"Original PNG nonzero alpha mapped through exact rounded draw destination; not inferred support or height","raster_scale":_xy(raster_scale),"runtime_geometry_transform":"ResourceGeometry native profile scale/position, unrounded and unchanged","support":support_values,"face":face_values,"face_height_world":data.face_height,"sort_position":_xy(main.mineral_sort_position(resource)),"impact_point":impact}

func _valid_subset() -> bool:
	for pair: Array in [[directions,Family.DIRECTIONS],[tiers,Family.TIERS],[rates,[30,60,144]],[conditions,["empty","ore","ore_minus4","ore_plus4","ore_plus8"]]]:
		if pair[0].is_empty(): return false
		var seen: Dictionary={}
		for value: Variant in pair[0]:
			if value not in pair[1] or seen.has(value): return false
			seen[value]=true
	return true
func _oracle(direction: String, elapsed: float) -> Dictionary:
	var southern: bool=direction in ["down_right","down","down_left"]
	var first: float=0.150 if southern else 0.100
	var contact: float=0.190 if southern else 0.140
	var third: float=0.230 if southern else 0.180
	return {"active":elapsed<0.475,"contact":contact,"contacted":elapsed>=contact,"key":-1 if elapsed>=0.475 else 0 if elapsed<first else 1 if elapsed<contact else 2 if elapsed<third else 3 if elapsed<0.400 else 4}
func _arena(direction: String, tier: String, rate: int, condition: String, label: String) -> Dictionary:
	driver.release_all();main.ui.close();game.new_game();game.equipment=Family.TIERS.find(tier);driver.dt=1.0/float(rate)
	var index: int=Family.DIRECTIONS.find(direction)
	var step: Vector2i=Grid.CELL_STEPS[index]
	var offset: float=-4.0 if condition=="ore_minus4" else 4.0 if condition=="ore_plus4" else 8.0 if condition=="ore_plus8" else 0.25 if rate==30 else 0.47 if rate==60 else 0.75
	var spawn:=Grid.center(ORE_CELL-step*2)+Vector2(offset,offset)
	# Neutral world region avoids stone's hardcoded discovery sign passing in
	# front of the actor. Only the region changes; declared spawn, cell and real
	# approach stay identical, with no actor/camera relocation after walking.
	main.set_region(ARENA_REGION,spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();game.energy=100;game.action_rest=30
	_check(main.hero==spawn and main.started and not main.ui.modal,"Declared initial spawn is not relocated:"+label)
	var resource: Dictionary={"id":"test:family:"+label,"kind":mineral_kind,"pos":Grid.center(ORE_CELL),"tile_origin":ORE_CELL,"tile_size":Vector2i.ONE,"hp":20}
	if condition!="empty": main.world.resources.append(resource)
	main.world.refresh_resource_navigation()
	await driver.tap_key(KEY_4)
	var heading: Vector2=Work.DIRECTIONS[index]
	driver.steer(heading)
	var touched:=false
	for tick: int in range(180 if condition!="empty" else 1):
		var previous: Vector2=main.hero
		driver.step()
		var actual: Vector2=main.hero-previous
		var expected: Vector2=heading*float(main.WALK_SPEED)*float(driver.dt)
		if actual.distance_to(expected)>0.001: touched=true;break
	driver.release_all();driver.step()
	if condition!="empty": _check(touched,"Natural input reaches first physical mineral touch:"+label)
	_check(Work.heading(main.facing)==heading,"Approach keeps the actual user heading:"+label)
	var settled_feet: Vector2=main.hero;var settled_facing: Vector2=main.facing
	await driver.advance(0.6)
	_check(main.hero==settled_feet and main.facing==settled_facing,"Released normal ticks settle camera without moving actor/heading:"+label)
	_check(main.world.region==ARENA_REGION,"Review arena uses declared neutral region:"+label)
	var presentation: Dictionary={}
	var resolved: Dictionary=main.tile_resource_pose(resource)
	if resolved.get("enabled",false):
		_check(resolved.get("valid",false),"Declared mineral resolves its actual raster geometry:"+label)
		if resolved.get("valid",false):
			for name: String in ["draw_rect","reservation_world","alpha_bounds_world"]:
				var rect: Rect2=resolved[name]
				presentation[name]=[rect.position.x,rect.position.y,rect.size.x,rect.size.y]
			presentation.variant_id=resolved.variant_id;presentation.kind=resolved.kind
			presentation.source=resolved.source;presentation.source_sha256=resolved.source_sha256
			presentation.impact_point=_xy(resolved.impact_point);presentation.sort_position=_xy(resolved.sort_position)
			presentation.schema="registered_review.v1";presentation.mode="registered_review";presentation.presentation_mode="registered_review";presentation.valid=true
	else:
		presentation=_normal_mineral_presentation(resource)
	presentation.drawn=condition!="empty"
	return {"resource":resource,"spawn":_xy(spawn),"initial_offset_pixels":[offset,offset],"heading":heading,"arena_region":ARENA_REGION,"camera_settle_seconds":0.6,"mineral_presentation":presentation}
func _case(direction: String, tier: String, rate: int, condition: String) -> void:
	var label: String="%s_%s_%d_%s"%[direction,tier,rate,condition]
	var failures_before: int=failures.size()
	var setup: Dictionary=await _arena(direction,tier,rate,condition,label)
	var resource: Dictionary=setup.resource
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	var selected: Vector2i=Grid.cell_at(feet)+Grid.CELL_STEPS[Family.DIRECTIONS.find(direction)]
	var ore: bool=condition!="empty"
	if condition in ["ore_plus4","ore_plus8"]:
		_check(main.hero.y>main.mineral_sort_position(resource).y,"Counterplane natural E/W approach actually settles south of this material's measured sort anchor:"+label)
	elif condition=="ore" and not tile_resource_definition.is_empty() and direction in ["right","left"]:
		_check(main.hero.y<main.mineral_sort_position(resource).y,"Ordinary E/W approach actually settles north of the registered sort anchor:"+label)
	if mineral_selection.get("mode")=="normal_catalog" and direction in ["right","left"]:
		if condition=="ore": _check(main.hero.y>main.mineral_sort_position(resource).y,"Normal kit ordinary approach measures target before actor; do not inherit registered split assumptions:"+label)
		elif condition=="ore_minus4": _check(main.hero.y<main.mineral_sort_position(resource).y,"Normal kit minus4 approach measures target after actor without relocation:"+label)
	_check((selected==ORE_CELL)==ore,"Signed-neighbour cell matches actual arena occupancy:"+label)
	var folder: String=output_root+"/"+label
	if capture: DirAccess.make_dir_recursive_absolute(folder)
	var start_time: float=driver.simulated_seconds
	var state: Dictionary={"case":label,"direction":direction,"tier":tier,"tier_index":Family.TIERS.find(tier),"rate":rate,"condition":condition,"ore":ore,"resource":resource,"feet":feet,"facing":facing,"folder":folder,"case_start":start_time,"sequence":0,"cycle":-1,"action_tick":-1,"strength":1+Family.TIERS.find(tier),"hp_before_cycle":20,"energy_before_cycle":100.0,"branch_counts":{"split":0,"nosplit":0},"tokens":0,"hits":0}
	await _idle(state,"idle_before",0.2)
	for cycle: int in range(2):
		state.cycle=cycle;state.hp_before_cycle=int(resource.hp);state.energy_before_cycle=float(game.energy)
		await driver.tap_key(KEY_SPACE)
		_check(main.active_mining_family!=null and main.tool_action_timer==0.475 and main.tool_timeline_contact()==float(_oracle(direction,0).contact),"Normal Space captures correct directional family clock:"+label)
		_check(main.active_work_intent.get("cell")==selected and main.active_work_intent.get("origin")==feet and int(main.pending_tool_action.get("strength",-1))==int(state.strength),"Capture exact cell/origin/tier strength before contact:"+label)
		if main.active_mining_family==null: break
		state.capture_snapshot=main.active_mining_family.snapshot()
		state.action_tick=0
		var initial_frame: Dictionary=await _frame(state,"action")
		var seen: Array[int]=[];var events:=0
		if int(initial_frame.key)>=0: seen.append(int(initial_frame.key))
		for tick: int in range(1,100):
			var pending: bool=not main.pending_tool_action.is_empty()
			driver.step();state.action_tick=tick
			var nominal: float=float(tick)/float(rate)
			if pending and main.pending_tool_action.is_empty():
				events+=1;state.tokens+=1
				var hit: bool=int(resource.hp)<int(state.hp_before_cycle)
				if hit: state.hits+=1
				contacts.append({"case":label,"cycle":cycle,"nominal_contact_seconds":_oracle(direction,0).contact,"observed_update_seconds":nominal,"selected_cell":[selected.x,selected.y],"hp_before":state.hp_before_cycle,"hp_after":resource.hp,"energy_before":state.energy_before_cycle,"energy_after":game.energy,"hit":hit,"frame_sequence_index":state.sequence})
			_check(main.hero==feet and main.facing==facing,"Action never moves/retargets the user:"+label)
			if main.tool_action_timer<=0:
				_check(nominal>=0.475 and nominal<0.475+1.0/float(rate)+0.000000001,"475ms endpoint completes within its sampling quantum:"+label);break
			var record: Dictionary=await _frame(state,"action")
			if int(record.key)>=0 and int(record.key) not in seen: seen.append(int(record.key))
		_check(events==1 and main.active_mining_family==null and main.attack_timer==0,"Each gesture consumes one token and fully releases its lock:"+label)
		_check(seen==[0,1,2,3,4],"All five actual keys appear in order:"+label)
		_check(int(resource.hp)==20-(cycle+1)*int(state.strength) if ore else int(resource.hp)==20,"Whole-cell hit applies captured tier strength once:"+label)
		_check(float(game.energy)==100.0-4.0*float(cycle+1) if ore else float(game.energy)==100.0,"Whole-cell/empty contact applies exactly the proper energy cost:"+label)
		_check(game.count(mineral_kind)==0 and not game.removed.has(resource.id),"DeclaredHP20 remains unbroken and grants no reward:"+label)
		await _idle(state,"idle_between" if cycle==0 else "idle_after",0.1 if cycle==0 else 0.2)
	_check(main.motion_snapshot().state=="idle","Two cycles return to actual idle:"+label)
	cases.append({"id":label,"direction":direction,"tier":tier,"tier_index":state.tier_index,"rate":rate,"condition":condition,"mineral_kind":mineral_kind,"mineral_selection":mineral_selection.duplicate(true),"mineral_presentation":setup.mineral_presentation,"target_sort_position":_xy(main.mineral_sort_position(resource)),"target_y_greater_than_hero":main.mineral_sort_position(resource).y>feet.y,"arena_region":setup.arena_region,"camera_settle_seconds":setup.camera_settle_seconds,"spawn":setup.spawn,"initial_offset_pixels":setup.initial_offset_pixels,"actual_feet":_xy(feet),"captured_cell":[selected.x,selected.y],"declared_hp":20,"captured_strength":state.strength,"frame_directory":folder if capture else "","frame_count":state.sequence,"cycles":2,"token_events":state.tokens,"hit_events":state.hits,"branch_counts":state.branch_counts.duplicate(),"hp_after":resource.hp,"energy_after":game.energy,"passed":failures_before==failures.size()})
func _idle(state: Dictionary, stage: String, seconds: float) -> void:
	state.action_tick=-1
	for tick: int in range(ceili(seconds*float(state.rate))): await _frame(state,stage);driver.step()
func _frame(state: Dictionary, stage: String) -> Dictionary:
	var update_started: int=Time.get_ticks_usec()
	main._process(0.0)
	var update_finished: int=Time.get_ticks_usec()
	if capture:
		# World is static after declared arena setup and owns its invalidation on
		# region changes, as in normal play. Rebuilding all terrain per screenshot
		# is unnecessary; actor/resource feedback remains in Main's own redraw.
		main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		_check(DisplayServer.window_is_focused(),"Actual family viewport retains focus")
	var render_finished: int=Time.get_ticks_usec()
	var snapshot: Dictionary=main.motion_snapshot()
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var nominal: float=float(state.action_tick)/float(state.rate) if int(state.action_tick)>=0 else -1.0
	var row: Dictionary={"case":state.case,"sequence_index":state.sequence,"stage":stage,"cycle":state.cycle,"rate":state.rate,"simulation_seconds":driver.simulated_seconds-float(state.case_start),"wall_tick_usec":Time.get_ticks_usec(),"action_step_index":state.action_tick,"nominal_action_seconds":nominal,"key":-1,"state":snapshot.state,"raw_phase":snapshot.phase,"actual_feet":_xy(main.hero),"camera_position":_xy(main.camera.position),"canvas_transform":[transform.x.x,transform.x.y,transform.y.x,transform.y.y,transform.origin.x,transform.origin.y],"screen_feet":_xy(transform*Vector2(main.hero)),"hp":state.resource.hp,"energy":game.energy,"pending":not main.pending_tool_action.is_empty()}
	var partition: Dictionary=main.semantic_mining_layers(snapshot)
	row.world_partition_split=bool(partition.get("split",false));row.partition_available=not partition.is_empty()
	row.partition_behind_count=partition.get("behind",[]).size();row.partition_foreground_count=partition.get("foreground",[]).size()
	row.mineral_kind=str(state.resource.kind);row.mineral_presentation_mode="registered_review" if main.tile_resource_pose(state.resource).get("enabled",false) else "normal_catalog"
	var target_y: float=main.mineral_sort_position(state.resource).y
	row.target_sort_y=target_y if state.ore else null
	row.target_y_greater_than_hero=target_y>float(main.hero.y) if state.ore else null
	if main.active_mining_family!=null:
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Work.DIRECTIONS[Family.DIRECTIONS.find(state.direction)],"pickaxe",float(snapshot.phase),47,int(snapshot.equipment_tier),true)
		row.pose_valid=bool(pose.get("valid",false))
		row.pose_error=""
		if not row.pose_valid:
			var direct: Dictionary=main.active_mining_family.resolve(float(snapshot.phase),main.hero,47,str(state.direction),int(snapshot.equipment_tier),str(main.world.region))
			row.pose_error=str(direct.get("reason_code","unknown_pose_failure"))
			row.pose_diagnostic=_pose_diagnostic(state.capture_snapshot,float(snapshot.phase),main.hero)
		_check(pose.get("valid",false),"Captured actual Main body/equipment is complete:"+str(state.case))
		var expected:=_oracle(state.direction,nominal)
		row.expected_key=int(expected.key)
		if pose.get("valid",false):
			row.key=int(pose.sample.frame);row.expected_key=int(expected.key)
			row.primary_error=pose.prepared.primary_error;row.secondary_error=pose.prepared.secondary_error
			row.secondary_hand_active=pose.sample.sockets.secondary_active;row.tool_visible=pose.sample.tool.visible;row.tool_depth=pose.sample.tool.depth
			row.visibility_reason=state.capture_snapshot.clip.frames[int(row.key)].tool.get("visibility_reason","")
			row.captured_tier=int(snapshot.equipment_tier)
			row.command_bounds_screen=_command_bounds(pose.prepared.commands,transform)
			row.equipment_path=pose.equipment.path;row.body_destinations=[]
			for command: Dictionary in pose.prepared.commands:
				if command.kind=="body":
					var destination: Rect2=command.destination
					row.body_destinations.append({"path":command.path,"depth":command.depth,"rectangle":[destination.position.x,destination.position.y,destination.size.x,destination.size.y]})
			_check(int(row.key)==int(expected.key),"Independent tick/rate key matches actual Main:"+str(state.case))
		_check(main.pending_tool_action.is_empty()==bool(expected.contacted),"Independent directional contact timestamp matches token state:"+str(state.case))
		var expected_hp: int=int(state.hp_before_cycle)-(int(state.strength) if state.ore and expected.contacted else 0)
		var expected_energy: float=float(state.energy_before_cycle)-(4.0 if state.ore and expected.contacted else 0.0)
		_check(int(state.resource.hp)==expected_hp and float(game.energy)==expected_energy,"No early/duplicate HP or cost:"+str(state.case))
		if state.ore:
			var branch: String="split" if row.world_partition_split else "nosplit"
			branch_counts[branch]+=1;state.branch_counts[branch]+=1
	if capture:
		var path: String=str(state.folder)+"/frame_%05d.png"%int(state.sequence)
		var read_started: int=Time.get_ticks_usec()
		var image: Image=root.get_texture().get_image()
		var read_finished: int=Time.get_ticks_usec()
		_check(not image.is_empty(),"Read original full-viewport family frame")
		var pixel_hash:=HashingContext.new()
		pixel_hash.start(HashingContext.HASH_SHA256);pixel_hash.update(image.get_data())
		row.readback_pixel_sha256=pixel_hash.finish().hex_encode()
		row.readback_format=int(image.get_format())
		row.capture_wall_usec={"main_update":update_finished-update_started,"render_wait":render_finished-update_finished,"image_readback":read_finished-read_started}
		# Each immutable readback has its own Image/result. Only PNG encoding and
		# writing run in workers; rendering, input, clocks and frame order stay on
		# the main thread. Bound memory to eight screenshots and join before report.
		var result: Dictionary={}
		var task: int=WorkerThreadPool.add_task(func() -> void:
			var started: int=Time.get_ticks_usec()
			result.error=image.save_png(path)
			result.elapsed=Time.get_ticks_usec()-started
		)
		png_tasks.append({"task":task,"result":result,"row":row})
		if png_tasks.size()>=8: _finish_png()
		row.path=path
	frames.append(row);state.sequence+=1
	if not capture and driver.frame_count%120==0: await process_frame
	return row

func _finish_png() -> void:
	var pending: Dictionary=png_tasks.pop_front()
	WorkerThreadPool.wait_for_task_completion(int(pending.task))
	_check(int(pending.result.get("error",ERR_BUG))==OK,"Save original full-viewport family frame")
	pending.row.capture_wall_usec.png_encode_write=int(pending.result.get("elapsed",0))

func _pose_diagnostic(captured: Dictionary, phase: float, feet: Vector2) -> Dictionary:
	# Measurement only, outside production. Recreate the renderer's actual
	# rounded rectangles/Vector2 arithmetic without changing any authored value.
	var sample:=Semantic.decode_sample("hero","pickaxe",str(captured.direction),phase,captured.clip)
	if sample.is_empty(): return {"diagnostic_error":"unavailable_sample"}
	var equipment: Dictionary=captured.views.get(str(sample.tool.view_id),{})
	if equipment.is_empty(): return {"diagnostic_error":"unavailable_equipment"}
	var factor:=47.0/56.0
	var registered: Vector2=feet+Vector2(sample.registration_offset)*factor
	var body_origin: Vector2=(registered-Vector2(sample.pivot)*factor).round()
	var body_size: Vector2=(Vector2(sample.canvas)*factor).round()
	var tool_origin: Vector2=(registered+(Vector2(sample.tool.origin)-Vector2(sample.pivot))*factor).round()
	var primary: Vector2=body_origin+Vector2(sample.sockets.primary_hand)*body_size/Vector2(sample.canvas)
	var secondary: Vector2=body_origin+Vector2(sample.sockets.secondary_hand)*body_size/Vector2(sample.canvas)
	var secondary_grip: Vector2=tool_origin+(Vector2(equipment.grip_secondary)-Vector2(equipment.grip_primary)).rotated(float(sample.tool.rotation))*factor
	var prepared:=Renderer.prepare(sample,equipment,feet,47)
	return {"scope":"Non-production diagnostic only; no correction, tolerance change, fallback or moved origin",
		"logical_key":sample.frame,"direction":captured.direction,"tier":captured.intent.tier,"dataset_id":sample.dataset_id,
		"actual_feet":_xy(feet),"captured_origin":_xy(captured.intent.origin),"body_origin":_xy(body_origin),"body_size":_xy(body_size),"tool_origin":_xy(tool_origin),
		"native_primary":_xy(sample.sockets.primary_hand),"native_secondary":_xy(sample.sockets.secondary_hand),"native_tool_origin":_xy(sample.tool.origin),"tool_rotation":sample.tool.rotation,
		"primary_world":_xy(primary),"secondary_world":_xy(secondary),"secondary_grip_world":_xy(secondary_grip),
		"primary_error":primary.distance_to(tool_origin),"secondary_error":secondary.distance_to(secondary_grip),"secondary_hand_active":sample.sockets.secondary_active,"tool_visible":sample.tool.visible,
		"grip_tolerance":Renderer.GRIP_TOLERANCE,"renderer_reason":prepared.reason_code}

func _command_bounds(commands: Array, transform: Transform2D) -> Array:
	var bounds:=Rect2();var first:=true
	for command: Dictionary in commands:
		var rect: Rect2=command.destination
		for point: Vector2 in [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]:
			var world_point: Vector2=Vector2(command.origin)+point.rotated(float(command.rotation))*float(command.factor) if command.kind=="equipment" else point
			var screen_point: Vector2=transform*world_point
			if first: bounds=Rect2(screen_point,Vector2.ZERO);first=false
			else: bounds=bounds.expand(screen_point)
	return [] if first else [bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y]

func _guard_cases() -> void:
	for direction: String in ["right","down"]:
		for tier: String in ["starter","lunar"]:
			var setup: Dictionary=await _arena(direction,tier,60,"ore","guards_"+direction+tier)
			var resource: Dictionary=setup.resource
			await driver.tap_key(KEY_SPACE);await driver.advance(0.05)
			if main.active_mining_family==null: _check(false,"Begin family guard gesture");continue
			var saved: Dictionary=main.active_mining_family.snapshot();var remaining: float=main.tool_action_timer
			await driver.tap_key(KEY_ESCAPE);await driver.advance(0.5)
			_check(main.ui.modal and main.tool_action_timer==remaining and resource.hp==20 and game.energy==100,"Pause freezes family clock/contact")
			await driver.tap_key(KEY_ESCAPE)
			main.clear_mining_family_review();game.equipment=(Family.TIERS.find(tier)+1)%4
			await driver.tap_key(KEY_1);await driver.tap_key(KEY_SPACE)
			_check(main.active_mining_family.snapshot()==saved,"Profile clear/slot/tier/repeated-use cannot replace an active immutable capture")
			await driver.advance(0.5)
			_check(resource.hp==20-1-Family.TIERS.find(tier) and game.energy==96,"Captured strength survives next-profile/slot/tier changes")
			await driver.tap_key(KEY_4);await driver.tap_key(KEY_SPACE)
			var published: Dictionary=main.mining_family_production_snapshot()
			var normal_family: bool=published.get("valid",false) and published.get("enabled",false)
			_check((main.active_mining_family!=null)==normal_family and main.tool_action_timer==(0.475 if normal_family else 0.42),"Clear review selects actual approved normal family or420ms fallback according to catalog")
			main.cancel_tool_action()
			_check(main.configure_mining_family_review(profile).valid,"Restore explicit complete family after clear")
			setup=await _arena(direction,tier,60,"ore","cancel_"+direction+tier);resource=setup.resource
			await driver.tap_key(KEY_SPACE);await driver.advance(0.05)
			main.set_region("town",Vector2(800,800),false);await driver.advance(0.5)
			_check(main.active_mining_family==null and main.pending_tool_action.is_empty() and resource.hp==20 and game.energy==100,"Region cancellation cannot replay a pending family event")
			setup=await _arena(direction,tier,60,"ore","chunk_"+direction+tier);resource=setup.resource
			await driver.tap_key(KEY_SPACE);driver.dt=0.5;driver.step()
			_check(main.active_mining_family==null and resource.hp==20-1-Family.TIERS.find(tier) and game.energy==96,"Single500ms chunk crosses one contact and completes once")
	# The effect resolves the CURRENT occupant of the frozen whole cell, not the
	# original visible resource. Neither variant moves/re-aims the actor.
	var setup: Dictionary=await _arena("right","starter",60,"ore","occupant_swap")
	var original: Dictionary=setup.resource
	await driver.tap_key(KEY_SPACE)
	var replacement: Dictionary=original.duplicate(true);replacement.id="test:family:replacement"
	main.world.resources.clear();main.world.resources.append(replacement);main.world.refresh_resource_navigation()
	await driver.advance(0.5)
	_check(original.hp==20 and replacement.hp==19 and game.energy==96,"Family event affects current frozen-cell occupant, not original target ID")
	setup=await _arena("right","starter",60,"ore","vacated_cell");original=setup.resource
	await driver.tap_key(KEY_SPACE)
	original.tile_origin=ORE_CELL+Vector2i.RIGHT;original.pos=Grid.center(original.tile_origin);main.world.refresh_resource_navigation()
	await driver.advance(0.5)
	_check(original.hp==20 and game.energy==100,"Vacated selected cell stays empty; family never redirects to a nearby mineral")

func _literal_boundaries() -> void:
	for direction: String in Family.DIRECTIONS:
		var setup: Dictionary=await _arena(direction,"starter",60,"ore","literal_"+direction)
		var resource: Dictionary=setup.resource
		var feet: Vector2=main.hero;var facing: Vector2=main.facing
		await driver.tap_key(KEY_SPACE)
		var southern: bool=direction in ["down_right","down","down_left"]
		var times: Array=[0.149999,0.150,0.189999,0.190,0.229999,0.230,0.399999,0.400,0.474999,0.475] if southern else [0.099999,0.100,0.139999,0.140,0.179999,0.180,0.399999,0.400,0.474999,0.475]
		var previous:=0.0
		for nominal: float in times:
			driver.dt=nominal-previous;driver.step();previous=nominal
			var expected:=_oracle(direction,nominal)
			var snapshot: Dictionary=main.motion_snapshot()
			var key: int=-1
			if main.active_mining_family!=null:
				var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Work.DIRECTIONS[Family.DIRECTIONS.find(direction)],"pickaxe",float(snapshot.phase),47,0,true)
				if pose.get("valid",false): key=int(pose.sample.frame)
			_check(key==int(expected.key),"Independent literal Main boundary:"+direction+" t="+str(nominal))
			_check(main.pending_tool_action.is_empty()==bool(expected.contacted) and resource.hp==(19 if expected.contacted else 20) and game.energy==(96.0 if expected.contacted else 100.0),"Literal140/190 contact is exact and not1us early:"+direction)
			_check(main.hero==feet and main.facing==facing,"Boundary normalization preserves world origin/heading")
			if nominal==0.475: _check(main.active_mining_family==null and main.tool_action_timer==0 and main.attack_timer==0 and snapshot.state=="idle","Literal475ms endpoint clears tiny clock/lock residue")
			frames.append({"case":"literal_"+direction,"stage":"logical_boundary","nominal_action_seconds":nominal,"expected_key":expected.key,"key":key,"hp":resource.hp,"energy":game.energy,"pending":not main.pending_tool_action.is_empty()})
