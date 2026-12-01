extends SceneTree
## BL00704 revision02: central contact versus tangent contact and user re-aim.
## No computed hit origins, actor/facing writes, stroke override or source copies.
## Natural01 falsely required EVERY first-touch heading to select the ore. Its
## JSON/log and sourceSHA b453f51f... remain historical, not a runtime defect fix.
const Grid=preload("res://scripts/world_grid.gd")
const Intent=preload("res://scripts/work_intent.gd")
const Actions=preload("res://scripts/action_definitions.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const Catalog=preload("res://scripts/production_kit_catalog.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const NormalClock=preload("res://tests/normal_mining_test_contract.gd")
const ORE_CELL:=Vector2i(25,21)
const POSITION_FRACTIONS:=[0.25,0.75]
const LATERAL_OFFSETS:=[-4.0,4.0]
const TEST_REVISION:="natural-approach-2-central-tangent"
const PREVIOUS_SOURCE_SHA256:="b453f51f5d1f1e9dff15290c3481e0e1930579e1c36a59afabb585a8e0505954"
const MOTION_ROUNDING_GUARD:=0.001 # world float32 addition, not targeting tolerance
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var materials: Array[Dictionary]=[]
var captures: Array[String]=[]
var capture:=false
var output_root:="res://test-results/mining_natural_approach_revision02"
var natural_cases:=0
var first_touches:=0
var successful_hits:=0
var central_cases:=0
var tangent_cases:=0
var large_delta_cases:=0
var empty_tangent_strikes:=0
var reoriented_hits:=0

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)

func _xy(point: Vector2) -> Array: return [point.x,point.y]
func _cell(cell: Vector2i) -> Array: return [cell.x,cell.y]

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/world.gd","res://scripts/world_grid.gd","res://scripts/work_intent.gd","res://scripts/action_definitions.gd","res://scripts/game_state.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd","res://scripts/art_library.gd",Catalog.PATH,"res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://tests/normal_mining_test_contract.gd","res://tests/test_mining_natural_approach.gd","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		if entry.success:
			result[str(entry.path)]=FileAccess.get_sha256(str(entry.path))
			result[str(entry.definition.path)]=FileAccess.get_sha256(str(entry.definition.path))
	return result

func _run() -> void:
	capture="--capture" in OS.get_cmdline_user_args()
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
	if capture and DisplayServer.get_name()=="headless":
		push_error("Natural approach stills require a renderer");quit(1);return
	# A clean process must publish the real kit through normal Main startup.
	# This resets a profile; it does not install any candidate or replacement.
	Geometry.use_legacy_fixture();Catalog.reload()
	var before:=_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://mining_natural_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	_check(not main.mineral_profile_fixture,"Normal Main startup keeps mineral authoring fixture disabled")
	root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Start isolated story through title input")
	_check(await driver.activate_button("Abrir a porta"),"Finish prologue through keyboard input")
	main.music.set_volume(0)
	_check(Actions.contact_time("pickaxe")==0.21 and Actions.duration("pickaxe")==0.42,"Actions preserves420/210 fallback; each actual Main capture verifies its selected normal contract separately")
	var real_materials:=_verify_materials()
	if capture:
		DisplayServer.window_move_to_foreground()
		await driver.settle(8)
	if real_materials:
		for kind: String in Catalog.MINERAL_IDS:
			for rate: int in [30,60,144]:
				for fraction_index: int in POSITION_FRACTIONS.size():
					for direction_index: int in Intent.DIRECTIONS.size():
						await _case(kind,rate,fraction_index,direction_index,false,false)
		# Preserve the192 original tangent spawns, but require the exact signed
		# neighbour selected by input, not automatic correction toward the ore.
		for kind: String in Catalog.MINERAL_IDS:
			for rate: int in [30,60,144]:
				for fraction_index: int in POSITION_FRACTIONS.size():
					for direction_index: int in Intent.DIRECTIONS.size():
						await _case(kind,rate,fraction_index,direction_index,false,true)
		# Same natural 60Hz approach, followed by a single .5s action update.
		# Each material is then depleted and walked through with ordinary input.
		for kind: String in Catalog.MINERAL_IDS:
			await _case(kind,60,0,0,true,false)
		_check(central_cases==192 and tangent_cases==192 and large_delta_cases==4 and natural_cases==388,"Exercise192 central,192 preserved tangent and4 large-delta/release cases")
		_check(first_touches==natural_cases,"Every case reaches a first physical touch without preview-based stopping")
		_check(successful_hits+reoriented_hits==natural_cases,"Every case hits once either on its selected first cell or after explicit user reorientation")
		_check(empty_tangent_strikes==reoriented_hits,"Every confirmed empty tangent strike is followed by a successful cardinal-input correction")
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	var after:=_hashes()
	_check(before==after,"Observed runtime, tests, real metadata and PNGs remain unchanged")
	_check(captures.size()<=3,"Capture at most three endpoint stills, not an animation sequence")
	var report: Dictionary={"test_revision":TEST_REVISION,"requirement_correction":{"previous_source_sha256":PREVIOUS_SOURCE_SHA256,"previous_invalid_assumption":"Any physical tangent touch must select the ore under the unchanged diagonal heading","new_contract":"Exact cell=feetCell+SIGN(inputHeading); empty tangent stays empty until a real cardinal key changes the user heading","runtime_fixed_by_this_test":false},"contract":Intent.REVISION,"checks":checks,"failures":failures,"natural_cases":natural_cases,"central_cases":central_cases,"tangent_cases":tangent_cases,"large_delta_cases":large_delta_cases,"first_touches":first_touches,"successful_first_hits":successful_hits,"empty_tangent_strikes":empty_tangent_strikes,"reoriented_hits":reoriented_hits,"input_events":driver.event_count,"simulation_steps":driver.frame_count,"materials":materials,"cases":observations,"captures":captures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,
		"scope":"Normal ProductionKit/Main and four literal reviewed PNGs,1x1 arena HP3. A:192 central paths,4materials x8headings x30/60/144Hz x two subpixel initial fractions(.25/.75), lateral0; first Space must hit ore. B:192 original tangent paths with correlated lateral offsets(-4/+4); first physical touch observes only motion, then Space must respect the exact signed-neighbour cell. Ore receives one hit/cost4; another empty cell receives0HP/cost0, then one actual cardinal movement key against the physical edge reorients the user for another Space. This input correction is recorded separately, never automatic aim or a moved origin. Four delta cases preserve their original lateral-4 spawn, cross contact in one .5s action update, deplete and walk through freed ground. No actor/facing writes after initial spawn, no input_candidate or stroke override. Arenas omit combat/portals/scenery; no campaign, animation,2x2 generation, human/device or mouse-raster approval. At most three pre-use stills, central paths only.",
		"first_touch_rule":{"motion_difference_guard":MOTION_ROUNDING_GUARD,"preview_not_used_in_walking":true,"axis_sliding_allowed":true,"both_axes_stalled_not_required":true}}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release scene/audio after natural approach matrix")
	report.teardown=teardown;report.checks=checks
	DirAccess.make_dir_recursive_absolute(output_root)
	var output:=FileAccess.open(output_root+("/gpu.json" if capture else "/headless.json"),FileAccess.WRITE)
	if output:
		output.store_string(JSON.stringify(report,"\t"));output.close()
	else: _check(false,"Write natural approach report")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d natural mining checks; %d cases; %d first touches; %d successful hits; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,natural_cases,first_touches,successful_hits,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _verify_materials() -> bool:
	var valid:=true
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		_check(entry.success,"Normal catalog resolves real material: "+kind)
		if not entry.success: valid=false;continue
		var active:=Geometry.profile(kind)
		var definition: Dictionary=entry.definition
		var exact: bool=active.get("source","")==definition.path and active.get("revision","")==definition.geometry_revision and bool(active.get("art_approved",false)) and not bool(active.get("provisional",true))
		_check(exact,"Normal startup published exact approved material, without test injection: "+kind)
		var hashed: bool=FileAccess.get_sha256(str(definition.path))==str(definition.source_sha256)
		_check(hashed,"Real source PNG retains catalog hash: "+kind)
		_check(main.art.textures.has(str(definition.path)),"Main preloads real material texture: "+kind)
		materials.append({"id":kind,"source":str(definition.path),"source_sha256":str(definition.source_sha256),"metadata":str(entry.path),"metadata_sha256":str(entry.geometry_sha256),"revision":str(definition.geometry_revision),"approved":bool(active.get("art_approved",false))})
		valid=valid and exact and hashed
	return valid

func _arena(kind: String, rate: int, fraction_index: int, direction_index: int, lateral_offset: float, label: String) -> Dictionary:
	driver.release_all();main.ui.close();game.new_game()
	driver.dt=1.0/float(rate)
	var step: Vector2i=Grid.CELL_STEPS[direction_index]
	var lateral:=Vector2(-step.y,step.x)*lateral_offset
	var fraction: float=POSITION_FRACTIONS[fraction_index]
	var spawn:=Grid.center(ORE_CELL-step*2)+lateral+Vector2(fraction,fraction)
	main.set_region("stone",spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear()
	main.cancel_tool_action();main.attack_timer=0
	game.energy=100;game.action_rest=30;driver.nav_key=""
	# set_region is the declared initial spawn. No subsequent hero/facing writes.
	_check(main.hero==spawn,"Declared initial spawn is not relocated by generated scenery: "+label)
	_check(main.started and not main.ui.modal,"Arena remains in normal started gameplay: "+label)
	_check(main.mining_stroke_review_profile.is_empty() and main.active_mining_visual==null,"Natural approach uses normal tile contract, without authoring override: "+label)
	if main.hero!=spawn: return {}
	var resource: Dictionary={"id":"test:natural:"+label,"kind":kind,"pos":Grid.center(ORE_CELL),"tile_origin":ORE_CELL,"tile_size":Vector2i.ONE,"hp":3}
	main.world.resources.append(resource);main.world.refresh_resource_navigation()
	_check(main.world.walkable(main.hero) and not main.world.walkable(resource.pos),"Spawn is walkable and mineral cell is solid: "+label)
	await driver.tap_key(KEY_4)
	return resource

func _press_until_first_touch(heading: Vector2) -> Dictionary:
	# This loop observes only physical motion. It never consults the target cell,
	# mining_preview or an origin planner to choose when to release the keys.
	var spawn: Vector2=main.hero
	var expected: Vector2=heading*float(main.WALK_SPEED)*driver.dt
	var limit:=ceili(160.0/(float(main.WALK_SPEED)*driver.dt))+8
	var result: Dictionary={"touched":false,"spawn":_xy(spawn),"steps":0}
	driver.steer(heading)
	for index: int in range(limit):
		var previous: Vector2=main.hero
		driver.step()
		var actual: Vector2=main.hero-previous
		if actual.distance_squared_to(expected)>MOTION_ROUNDING_GUARD*MOTION_ROUNDING_GUARD:
			result={"touched":true,"spawn":_xy(spawn),"steps":index+1,"previous":_xy(previous),"actual_feet":_xy(main.hero),"expected_step":_xy(expected),"actual_step":_xy(actual),"walking_facing":_xy(main.facing),"simulation_rate":1.0/driver.dt}
			break
		if driver.frame_count%120==0: await process_frame
	driver.release_all()
	return result

func _signed_target(feet: Vector2, heading: Vector2) -> Vector2i:
	# Independent expectation from the actual walked heading, not from preview.
	return Grid.cell_at(feet)+Vector2i(int(signf(heading.x)),int(signf(heading.y)))

func _case(kind: String, rate: int, fraction_index: int, direction_index: int, large_delta: bool, tangent: bool) -> void:
	natural_cases+=1
	if large_delta: large_delta_cases+=1
	elif tangent: tangent_cases+=1
	else: central_cases+=1
	var mode: String="delta05_release" if large_delta else ("tangent" if tangent else "central")
	var lateral_offset: float=LATERAL_OFFSETS[fraction_index] if tangent or large_delta else 0.0
	var label: String="%s_%s_%d_f%d_d%d"%[mode,kind,rate,fraction_index,direction_index]
	var failures_before:=failures.size()
	var resource: Dictionary=await _arena(kind,rate,fraction_index,direction_index,lateral_offset,label)
	if resource.is_empty():
		observations.append({"case":label,"setup_valid":false,"passed":false});return
	var heading: Vector2=Intent.DIRECTIONS[direction_index]
	var touch: Dictionary=await _press_until_first_touch(heading)
	_check(touch.touched,"Reach first physical footprint touch through movement input: "+label)
	if touch.touched: first_touches+=1
	var feet: Vector2=main.hero
	var walking_facing: Vector2=main.facing
	driver.step() # release has no movement; keep the facing established by walking
	_check(main.hero==feet and main.facing==walking_facing,"Releasing movement preserves actual feet and walking direction: "+label)
	var intent:=Intent.preview(feet,walking_facing)
	var signed_cell:=_signed_target(feet,walking_facing)
	var preview: Dictionary=main.mining_preview()
	var occupancy:=Grid.resource_at(main.world.resources,intent.cell,game.removed)
	var body:=Rect2(feet-Vector2(main.world.BODY_HALF),Vector2(main.world.BODY_HALF)*2.0)
	_check(main.world.walkable(feet) and not Grid.rect(ORE_CELL).intersects(body,true),"Feet stop outside the complete mineral footprint: "+label)
	_check(Intent.heading(walking_facing)==heading,"Physical approach preserves its input heading without auto-turn: "+label)
	_check(intent.cell==signed_cell and main.work_intent("pickaxe").cell==signed_cell,"Preview and live pickaxe intent select exactly feetCell+SIGN(walked heading): "+label)
	var first_selects_ore: bool=signed_cell==ORE_CELL
	if not tangent:
		_check(first_selects_ore,"Central/delta first physical touch selects the intended ore cell: "+label)
	if first_selects_ore:
		_check(occupancy.valid and occupancy.status=="found" and occupancy.resource.id==resource.id,"Selected ore cell has the intended entity: "+label)
		_check(preview.get("resource_id","")==resource.id and preview.get("cell")==signed_cell and preview.get("tile_contract","")==Intent.REVISION,"Normal ore preview agrees with exact selected cell: "+label)
	else:
		_check(tangent and occupancy.valid and occupancy.status=="empty","A tangent aimed past the ore selects an actually empty neighbouring cell: "+label)
		_check(preview.is_empty(),"Empty tangent cell has no mineral preview or hidden autoaim: "+label)
	var entry: Dictionary={"case":label,"mode":mode,"material":kind,"rate":rate,"initial_fraction":POSITION_FRACTIONS[fraction_index],"lateral_offset":lateral_offset,"direction_index":direction_index,"large_action_delta":large_delta,"first_touch":touch,"feet_before_gesture":_xy(feet),"heading_before_gesture":_xy(walking_facing),"intent_cell_before_contact":_cell(intent.cell),"signed_cell_before_contact":_cell(signed_cell),"first_cell_selects_ore":first_selects_ore,"preview_resource_id_before_contact":str(preview.get("resource_id","")),"expected_resource_id":str(resource.id),"actor_walkable":main.world.walkable(feet),"hp_before":resource.hp}
	if capture and not tangent and not large_delta and kind=="stone" and rate==60 and fraction_index==0 and direction_index in [0,1,6]: await _picture(label)
	var expects_first_hit: bool=first_selects_ore or not tangent
	var first:=await _space_gesture(resource,signed_cell,expects_first_hit,large_delta,label+": first Space")
	entry.first_gesture=first
	entry.hp_after_first_contact=first.get("hp_after_contact",resource.hp)
	entry.energy_after_first_contact=first.get("energy_after_contact",game.energy)
	if first.get("passed",false):
		if expects_first_hit:
			successful_hits+=1
		elif tangent:
			empty_tangent_strikes+=1
			var reorientation:=_cardinal_reorientation(feet,resource,label)
			entry.user_reorientation=reorientation
			if reorientation.get("valid",false):
				var corrected:=await _space_gesture(resource,ORE_CELL,true,false,label+": reoriented Space")
				entry.reoriented_gesture=corrected
				if corrected.get("passed",false): reoriented_hits+=1
	if large_delta and first.get("passed",false): await _deplete_and_walk(resource,heading,feet,label)
	entry.hp_after=resource.hp;entry.energy_after=game.energy
	entry.feet_after=_xy(main.hero);entry.heading_after=_xy(main.facing)
	entry.passed=failures.size()==failures_before
	observations.append(entry)

func _space_gesture(resource: Dictionary, selected_cell: Vector2i, expects_hit: bool, large_delta: bool, label: String) -> Dictionary:
	var failures_before:=failures.size()
	var feet: Vector2=main.hero
	var facing: Vector2=main.facing
	var hp_before: int=resource.hp
	var energy_before: float=game.energy
	var count_before: int=game.count(str(resource.kind))
	var expected_hp: int=hp_before-(1 if expects_hit else 0)
	var expected_energy: float=energy_before-(4.0 if expects_hit else 0.0)
	var result: Dictionary={"selected_cell":_cell(selected_cell),"expects_hit":expects_hit,"feet":_xy(feet),"heading":_xy(facing),"hp_before":hp_before,"energy_before":energy_before,"passed":false}
	await driver.tap_key(KEY_SPACE)
	var began: bool=main.tool_action_timer>0
	var captured_intent: Dictionary=main.active_work_intent.duplicate(true)
	var normal_clock:=NormalClock.expected(main,Intent.heading(facing))
	_check(NormalClock.capture_matches(main,normal_clock),"Normal capture follows independent literal475/140|190 or420/210 contract: "+label)
	result.normal_clock=normal_clock
	result.raw_facing=_xy(facing)
	result.canonical_heading=_xy(Intent.heading(facing))
	result.captured_heading=_xy(captured_intent.heading) if captured_intent.get("heading") is Vector2 else []
	_check(began and captured_intent.get("cell")==selected_cell and captured_intent.get("origin")==feet and captured_intent.get("heading")==Intent.heading(facing),"Space captures actual feet/canonical heading/exact cell through the normal gesture: "+label)
	_check(main.hero==feet and main.facing==facing and resource.hp==hp_before and game.energy==energy_before,"Starting a gesture neither snaps/turns nor applies an early hit/cost: "+label)
	result.began=began
	if captured_intent.get("cell") is Vector2i: result.captured_cell=_cell(captured_intent.cell)
	if began:
		if large_delta:
			driver.dt=0.5;driver.step()
		else:
			await driver.advance(0.1)
			_check(resource.hp==hp_before and game.energy==energy_before and main.active_work_intent==captured_intent,"Windup keeps HP/cost and captured intent unchanged: "+label)
			await driver.advance(0.13)
		_check(resource.hp==expected_hp and game.energy==expected_energy and main.pending_tool_action.is_empty(),("Selected ore cell applies one hit/cost4: " if expects_hit else "Selected empty cell applies zero HP/cost and no autoaim: ")+label)
		_check(game.get_resource_hp(str(resource.id),hp_before)==expected_hp,"Persistent HP agrees with the exact selected cell result: "+label)
		_check(game.count(str(resource.kind))==count_before,"Non-depleting or empty contact grants no reward: "+label)
		_check(main.hero==feet and main.facing==facing,"Contact does not snap or auto-turn the actor: "+label)
		result.hp_after_contact=resource.hp;result.energy_after_contact=game.energy
		if large_delta: driver.dt=1.0/60.0
		await driver.advance(0.25)
		_check(resource.hp==expected_hp and game.energy==expected_energy and game.count(str(resource.kind))==count_before and main.pending_tool_action.is_empty() and main.tool_action_timer<=0,"Recovery cannot produce another hit, reward or cost: "+label)
		_check(main.hero==feet and main.facing==facing,"Recovery is physically inert: "+label)
	result.hp_after_recovery=resource.hp;result.energy_after_recovery=game.energy
	result.passed=failures.size()==failures_before
	return result

func _cardinal_reorientation(feet: Vector2, resource: Dictionary, label: String) -> Dictionary:
	# A user can see the empty indicator and press one cardinal movement key.
	# Only its heading changes against the already touched solid edge. This is
	# not runtime autoaim, and never computes a new position that would hit.
	var delta: Vector2i=ORE_CELL-Grid.cell_at(feet)
	var cardinal: bool=absi(delta.x)+absi(delta.y)==1
	_check(cardinal,"Empty tangent origin has a cardinal ore neighbour for a user key: "+label)
	if not cardinal: return {"valid":false,"delta_cells":_cell(delta),"reason":"No cardinal correction; do not move or invent a hit origin"}
	var heading:=Vector2(delta)
	var key_by_step: Dictionary={Vector2i.RIGHT:KEY_D,Vector2i.LEFT:KEY_A,Vector2i.UP:KEY_W,Vector2i.DOWN:KEY_S}
	var key: int=key_by_step[delta]
	var previous_heading: Vector2=main.facing
	driver.press_key(key);driver.step();driver.release_key(key);driver.step()
	var blocked: bool=main.hero==feet and main.world.walkable(main.hero)
	_check(blocked,"Cardinal user key reorients against physical collision without moving the feet: "+label)
	_check(main.facing==heading and main.facing!=previous_heading,"Only explicit cardinal keyboard input changes the tangent heading: "+label)
	var intent:=Intent.preview(main.hero,main.facing)
	var preview: Dictionary=main.mining_preview()
	var selects: bool=intent.cell==ORE_CELL and _signed_target(main.hero,main.facing)==ORE_CELL and preview.get("resource_id","")==resource.id and preview.get("cell")==ORE_CELL
	_check(selects,"User-reoriented preview now selects the actual adjacent mineral: "+label)
	return {"valid":blocked and main.facing==heading and selects,"input":"one cardinal movement key at the touched solid edge","key_code":key,"delta_cells":_cell(delta),"feet_before":_xy(feet),"feet_after":_xy(main.hero),"heading_before":_xy(previous_heading),"heading_after":_xy(main.facing),"selected_cell":_cell(intent.cell),"automatic_aim":false}

func _deplete_and_walk(resource: Dictionary, heading: Vector2, feet: Vector2, label: String) -> void:
	# Continue at the same natural feet/facing; never plan or reposition for a hit.
	driver.dt=1.0/60.0
	for hit: int in range(2):
		var hp_before: int=resource.hp
		var energy_before: float=game.energy
		await driver.tap_key(KEY_SPACE);await driver.advance(0.5)
		_check(resource.hp==hp_before-1 and game.energy==energy_before-4 and main.hero==feet,"Further natural strikes deplete once each without actor correction: "+label)
	_check(game.removed.get(resource.id,false) and resource.hp==0,"Natural sequence depletes and removes the same entity: "+label)
	_check(main.world.walkable(Grid.center(ORE_CELL)),"Depletion releases the occupied ground cell: "+label)
	var walk_start: Vector2=main.hero
	var clear_steps:=0
	driver.steer(heading)
	for index: int in range(48):
		var previous: Vector2=main.hero
		driver.step()
		var expected: Vector2=heading*float(main.WALK_SPEED)*driver.dt
		if (main.hero-previous).distance_to(expected)<=MOTION_ROUNDING_GUARD: clear_steps+=1
	driver.release_all()
	_check(clear_steps==48 and main.hero.distance_to(walk_start)>80 and Grid.cell_at(main.hero)!=ORE_CELL and main.world.walkable(main.hero),"Ordinary walking resumes and crosses the freed mineral cell: "+label)

func _picture(label: String) -> void:
	main.queue_redraw();main.world.queue_redraw()
	await driver.settle(3);await RenderingServer.frame_post_draw
	_check(DisplayServer.window_is_focused(),"Natural approach still retains renderer focus")
	DirAccess.make_dir_recursive_absolute(output_root+"/stills")
	var path:=output_root+"/stills/"+label+".png"
	_check(root.get_texture().get_image().save_png(path)==OK,"Save actual pre-use tile indicator: "+label)
	captures.append(path)
