extends SceneTree
## SE derivative of the accepted NW current-controller transfer gate.
## Changes: SE direction/source/profile/labels only; all NW oracles/guards and exact JSON save comparison retained.
## No artistic approval or normal publication.
## Root runs this script. The candidate is installed only in SemanticMotion memory.
const Motion=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Actions=preload("res://scripts/action_definitions.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Work=preload("res://scripts/work_intent.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const PROFILE="res://assets/art/action_v6/hoe_southeast_pose01/family_se01/profile_pending01.json"
const FREEZE="res://assets/art/action_v6/hoe_southeast_pose01/family_se01/source_freeze.json"
const VECTORS={"down_right":Vector2(0.7071067811865476,0.7071067811865476)}
const VIEWS={"down_right":"southeast_own02"}
const DURATION=0.420
const CONTACT=0.210
class EndpointCard extends Node2D:
	const EndpointRenderer=preload("res://scripts/semantic_renderer.gd")
	var sample: Dictionary={}
	var equipment: Dictionary={}
	var resolver: Callable
	var rendered=false
	func _draw() -> void:
		draw_rect(Rect2(240,100,480,340),Color("20262d"))
		rendered=EndpointRenderer.draw(self,sample,equipment,Vector2(480,320),47,Color.WHITE,resolver)
var output_root=""
var profile_path=PROFILE
var directions: Array=["down_right"]
var tiers: Array=[0,1,2,3]
var rates: Array=[30,60,144]
var conditions: Array=["valid","empty","incompatible"]
var capture=false
var capture_rates: Array=[60]
var main: Node
var game: Node
var driver: RefCounted
var directory=""
var profile: Dictionary={}
var checks=0
var failures: Array[String]=[]
var cases: Array[Dictionary]=[]
var guards: Array[Dictionary]=[]
var frames: Array[Dictionary]=[]
var contacts: Array[Dictionary]=[]
var decoded_endpoints: Array[Dictionary]=[]
var source_poses: Array[Dictionary]=[]
var energy_steps: Array[Dictionary]=[]
var production_before: Dictionary={}

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool,message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)
func _xy(value: Vector2) -> Array: return [value.x,value.y]
func _cell(value: Vector2i) -> Array: return [value.x,value.y]
func _save(path: String,value: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file=FileAccess.open(path,FileAccess.WRITE)
	_check(file!=null,"Open report "+path)
	if file: file.store_string(JSON.stringify(value,"\t"));file.close()
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [PROFILE,FREEZE,Motion.MANIFEST_PATH,"res://tests/test_hoe_southeast_current.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://scripts/main.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/action_definitions.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	result[profile_path]=FileAccess.get_sha256(profile_path)
	for path: String in profile.get("source_hashes",{}): result[path]=FileAccess.get_sha256(path)
	var old: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if old is Dictionary:
		for row: Dictionary in old.get("sources",[]): result[str(row.path)]=FileAccess.get_sha256(str(row.path))
	return result
func _valid_subset(values: Array,allowed: Array) -> bool:
	if values.is_empty(): return false
	var unique: Dictionary={}
	for value: Variant in values:
		if value not in allowed or unique.has(value): return false
		unique[value]=true
	return true
func _run() -> void:
	var args=OS.get_cmdline_user_args()
	capture="--capture" in args
	for argument: String in args:
		if argument.begins_with("--profile="): profile_path=argument.trim_prefix("--profile=")
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		if argument.begins_with("--directions="): directions=Array(argument.trim_prefix("--directions=").split(",",false))
		if argument.begins_with("--conditions="): conditions=Array(argument.trim_prefix("--conditions=").split(",",false))
		if argument.begins_with("--tiers="):
			tiers=[]
			for value: String in argument.trim_prefix("--tiers=").split(",",false): tiers.append(int(value) if value.is_valid_int() else -1)
		if argument.begins_with("--rates="):
			rates=[]
			for value: String in argument.trim_prefix("--rates=").split(",",false): rates.append(int(value) if value.is_valid_int() else -1)
		if argument.begins_with("--capture-rates="):
			capture_rates=[]
			for value: String in argument.trim_prefix("--capture-rates=").split(",",false): capture_rates.append(int(value) if value.is_valid_int() else -1)
	if not (_valid_subset(directions,["down_right"]) and _valid_subset(tiers,[0,1,2,3]) and _valid_subset(rates,[30,60,144]) and _valid_subset(conditions,["valid","empty","incompatible"]) and _valid_subset(capture_rates,[30,60,144])):
		push_error("Invalid hoe transfer matrix subset");quit(1);return
	if capture and DisplayServer.get_name()=="headless": push_error("Original viewport captures require graphical backend");quit(1);return
	if output_root.is_empty(): output_root="res://test-results/hoe-se-family-20261030/retry_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		push_error("Use a new project-local output folder; historical hoe results must not be overwritten");quit(1);return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	if not parsed is Dictionary: push_error("Own hoe support profile unavailable");quit(1);return
	profile=parsed
	Motion.reload();production_before=Motion._manifest.duplicate(true)
	Motion._manifest=profile.duplicate(true);Motion._loaded=true
	var before=_hashes()
	for path: String in profile.get("source_hashes",{}):
		_check(FileAccess.get_sha256(path)==str(profile.source_hashes[path]),"Exact candidate source hash: "+path)
		var decoded=Image.new()
		_check(decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK and decoded.get_width()>0,"Decode actual own RGBA source: "+path)
	var old: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	for row: Dictionary in old.get("sources",[]): _check(FileAccess.get_sha256(str(row.path))==str(row.sha256),"Historical source freeze: "+str(row.path))
	_check(Actions.duration("hoe")==DURATION and Actions.contact_time("hoe")==CONTACT,"Independent literal hoe duration420ms/contact210ms")
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://hoe_southeast_current_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();main.semantic_motion_preview=true
	root.add_child(main);main.set_process(false);driver=Driver.new(main,1.0/60.0)
	_check(await driver.activate_button("Nova história"),"Actual isolated title new-game input")
	_check(await driver.activate_button("Abrir a porta"),"Actual prologue exit input")
	main.music.set_volume(0)
	_check(main.started and main.semantic_motion_preview,"Only explicit semantic preview selects pending hoe")
	_check(not main.mineral_profile_fixture,"Normal mineral startup path retained")
	if capture: DisplayServer.window_move_to_foreground();await driver.settle(8)
	await _source_endpoints()
	for direction: String in directions:
		for tier: int in tiers:
			for rate: int in rates:
				for condition: String in conditions: await _case(direction,tier,rate,condition)
	await _guard_frozen()
	await _guard_pause()
	await _guard_no_energy()
	await _guard_pretilled()
	await _guard_boundaries()
	await _guard_save_reload()
	await _guard_cancel_title()
	for failure: String in driver.failures: _check(false,"InputDriver: "+failure)
	_check(main.semantic_render_errors.is_empty(),"Main selected no invalid pose or fallback through the gate")
	var after=_hashes();_check(before==after,"Candidate/source/code/catalog hashes frozen for entire run")
	Motion.reload();_check(Motion._manifest==production_before,"Restore production SemanticMotion manifest exactly after memory-only preview")
	if directions.size()==1 and tiers.size()==4 and rates.size()==3 and conditions.size()==3: _check(cases.size()==36,"Full SE gate36cases/12direction-tier-rate combinations")
	var report: Dictionary={"schema_version":1,"profile":profile_path,"profile_sha256":before.get(profile_path),"capture":capture,"matrix":{"directions":directions,"tiers":tiers,"rates":rates,"conditions":conditions,"capture_rates":capture_rates},"cases":cases,"guards":guards,"frames":frames,"contacts":contacts,"decoded_endpoints":decoded_endpoints,"source_poses":source_poses,"energy_steps":energy_steps,"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"production_manifest_restored":Motion._manifest==production_before,"personal_save_accessed":false,"scope":"Own hoe SE x4 candidate only in SemanticMotion memory plus Main semantic_motion_preview.36 default cases,12 view/tier/rate combos,valid farm vs empty/incompatible forest,2cycles each. Actual title/prologue/InputEvents. Each arena has declared initial spawn; subsequent actor/facing changes only by movement input. Fixture inventory/equipment/terrain/clock are declared before approach; post-capture equipment is a named adversary only. Contact is210ms,duration420ms,cost3 only on successful effect. Independent per-step energy ledger includes rest700ms, discrete tick regeneration6/s or2.5/s, hunger/buff/cap and paused/cancelled steps; no runtime tick/spend helper supplies expected values. Grip limit remains2px only for visible tools, and secondary grip only for an active secondary hand; all applicability flags/errors remain recorded. Tile center feedback and logical cell are independent of rigid presentation Q25. Every selected capture-rate simulation update writes an original960x540viewport PNG,no resampling/tracking/crop/retiming/deduplication. Source endpoint phase1 decoded separately; historical final key does not need to appear during every active rate. Capture timings are simulation ticks,not real-time playback. Counts/grips/hashes do not approve art or publish the family."}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Scene/audio released");report.teardown=teardown;report.checks=checks
	_save(output_root+("/capture_result.json" if capture else "/logic_result.json"),report)
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d hoe current checks; %d cases; %d guards; %d frames; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,cases.size(),guards.size(),frames.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)

func _source_endpoints() -> void:
	var endpoint_layer: CanvasLayer
	var endpoint_card: EndpointCard
	if capture:
		endpoint_layer=CanvasLayer.new();endpoint_layer.layer=100;root.add_child(endpoint_layer)
		endpoint_card=EndpointCard.new();endpoint_card.resolver=Callable(main.art,"motion_texture");endpoint_layer.add_child(endpoint_card)
	for direction: String in ["down_right"]:
		_check(Motion.has_clip("hero","hoe",direction),"Candidate direction present: "+direction)
		for tier: int in [0,1,2,3]:
			var first=Motion.sample("hero","hoe",direction,0.0)
			var last=Motion.sample("hero","hoe",direction,1.0)
			var beyond=Motion.sample("hero","hoe",direction,1.1)
			_check(int(first.get("frame",-1))==0 and int(last.get("frame",-1))==10 and last==beyond,"Decoder endpoint1 remains final10 and never wraps: "+direction)
			for key: int in range(11):
				var clip: Dictionary=profile.actors.hero.families.hoe.directions[direction]
				var sample=Motion.sample("hero","hoe",direction,float(clip.frames[key].start_phase))
				var equipment=Motion.equipment("hoe",tier,str(sample.tool.view_id))
				var pose=Renderer.prepare(sample,equipment,Vector2(624.375,656.4375))
				_check(pose.valid,"Every declared own key/variant prepares: %s/%d/%d:%s"%[direction,tier,key,str(pose.get("reason_code",""))])
				source_poses.append({"direction":direction,"tier":tier,"key":key,"feet":[624.375,656.4375],"valid":pose.valid,"reason_code":pose.get("reason_code",""),"tool_visible":sample.tool.visible,"secondary_active":sample.sockets.secondary_active,"primary_checked":sample.tool.visible,"secondary_checked":sample.tool.visible and sample.sockets.secondary_active,"grip_tolerance":2.0,"primary_error":pose.get("primary_error"),"secondary_error":pose.get("secondary_error")})
			var endpoint: Dictionary={"direction":direction,"tier":tier,"final_frame":last.get("frame"),"final_start_phase":profile.actors.hero.families.hoe.directions[direction].frames[10].start_phase,"tool_visible":last.tool.visible,"secondary_active":last.sockets.secondary_active,"source_endpoint_only":true,"scope":"Separate static final-key decoder/Renderer card; never an extra active gameplay frame, no retiming."}
			if capture:
				endpoint_card.sample=last;endpoint_card.equipment=Motion.equipment("hoe",tier,str(last.tool.view_id));endpoint_card.queue_redraw()
				await process_frame;await RenderingServer.frame_post_draw
				_check(endpoint_card.rendered,"Final-key static source card draws via real Renderer: "+direction)
				var endpoint_image=root.get_texture().get_image()
				var endpoint_path=output_root+"/endpoints/%s_%s_phase1.png"%[direction,Motion.TIERS[tier]]
				DirAccess.make_dir_recursive_absolute(endpoint_path.get_base_dir())
				_check(endpoint_image.save_png(endpoint_path)==OK,"Capture separate decoder endpoint card")
				endpoint.path=endpoint_path;endpoint.png_sha256=FileAccess.get_sha256(endpoint_path)
			decoded_endpoints.append(endpoint)
	if capture:
		endpoint_layer.queue_free();await process_frame
	for direction: String in ["right","down","up","left","up_right","up_left","down_left"]: _check(not Motion.has_clip("hero","hoe",direction),"Missing direction stays absent, no mirroring: "+direction)
	_check(Motion.equipment("hoe",4,"southeast_own02").is_empty(),"Unproduced tier outside0..3 stays absent")

func _arena(direction: String,tier: int,rate: int,condition: String,label: String,pretilled: bool=false,energy: float=100.0) -> Dictionary:
	driver.release_all();main.ui.close();game.new_game();game.equipment=tier;game.energy=energy;game.action_rest=30;game.minutes=480
	driver.dt=1.0/float(rate)
	var valid=condition=="valid"
	var target=Vector2i(20,21) if valid else Vector2i(20,15)
	var heading: Vector2=VECTORS[direction]
	var step=Vector2i(roundi(heading.x),roundi(heading.y))
	var offset=Vector2(0.375,0.4375)
	var spawn=Grid.center(target-step*2)+offset
	main.set_region("farm" if valid else "forest",spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear()
	var resource: Dictionary={}
	if condition=="incompatible":
		resource={"id":"test:hoe_incompatible:"+label,"kind":"stone","pos":Grid.center(target),"tile_origin":target,"tile_size":Vector2i.ONE,"hp":20}
		main.world.resources.append(resource)
	if pretilled: game.plots["%d,%d"%[target.x,target.y]]={"tilled":true,"planted":false,"watered":false,"age":0,"crop_id":"","regrowing":false}
	main.world.refresh_resource_navigation()
	_check(main.hero==spawn,"Declared initial arena spawn: "+label)
	_check(await driver.walk_to(Grid.center(target-step)+offset),"Real input walks from spawn to work origin: "+label)
	driver.steer(heading);driver.step();driver.release_all()
	await driver.advance(0.6)
	var feet: Vector2=main.hero
	_check(Grid.target_cell(feet,Work.heading(main.facing))==target,"Actual origin/facing choose declared neighbouring tile: "+label)
	_check(main.world.walkable(feet),"Work actor origin is walkable: "+label)
	await driver.tap_key(KEY_1)
	var state: Dictionary={"case":label,"direction":direction,"tier":tier,"rate":rate,"condition":condition,"target":target,"origin":feet,"facing":main.facing,"resource":resource,"spawn":spawn,"region":main.world.region,"sequence":0,"cycle":-1,"action_ticks":0,"action_seconds":0.0,"tokens":0,"effects":0,"capture":capture and rate in capture_rates,"folder":output_root+"/frames/"+label,"case_start":driver.simulated_seconds}
	# Initial observed counters belong to the declared fixture. Subsequent values
	# are predicted independently; neither energy nor rest is reset during swings.
	state.energy_oracle={"energy":float(game.energy),"rest":float(game.action_rest),"hunger":float(game.hunger),"buff":float(game.food_buff),"house":int(game.house_level),"tilled":pretilled,"pending":false,"action_elapsed":0.0,"total_cost":0.0,"observed_total_cost":0.0,"total_regen":0.0,"steps":0}
	_check(bool(game.plot_status(target).tilled)==pretilled,"Declared initial soil state anchors the independent ledger: "+label)
	return state

func _begin(state: Dictionary) -> Dictionary:
	await driver.tap_key(KEY_1)
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	_check(main.tool_action_timer==DURATION and main.tool_timeline_contact()==CONTACT,"Space begins literal420/210ms free hoe: "+str(state.case))
	_check(not intent.is_empty() and intent.get("family")=="hoe" and intent.get("cell")==state.target and intent.get("tier")==state.tier,"Capture correct family/tile/material: "+str(state.case))
	_check(intent.get("origin")==state.origin and intent.get("heading")==VECTORS[state.direction],"Input alone establishes captured feet/facing: "+str(state.case))
	state.intent=intent;state.action_ticks=0;state.action_seconds=0.0
	state.energy_before=float(game.energy);state.tilled_before=bool(game.plot_status(state.target).tilled)
	state.energy_oracle.pending=true;state.energy_oracle.action_elapsed=0.0
	state.cycle_cost_before=float(state.energy_oracle.total_cost);state.cycle_observed_cost_before=float(state.energy_oracle.observed_total_cost)
	state.cycle_regen_before=float(state.energy_oracle.total_regen)
	state.inventory_before=game.inventory.duplicate(true)
	await _frame(state,"action")
	return intent

func _frame(state: Dictionary,stage: String) -> Dictionary:
	var motion: Dictionary=main.motion_snapshot()
	var row: Dictionary={"case":state.case,"sequence_index":state.sequence,"cycle":state.cycle,"stage":stage,"rate":state.rate,"action_step_index":state.action_ticks,"nominal_action_seconds":state.action_seconds,"simulation_seconds":driver.simulated_seconds-float(state.case_start),"state":motion.state,"direction":motion.direction,"phase":motion.phase,"tier":motion.equipment_tier,"family":motion.equipment_kind,"key":-1,"timer":main.tool_action_timer,"pending":not main.pending_tool_action.is_empty(),"actual_feet":_xy(main.hero),"target_cell":_cell(state.target),"energy":game.energy,"tilled":game.plot_status(state.target).tilled,"modal":main.ui.modal,"focused":DisplayServer.window_is_focused(),"tool_visible":null,"secondary_active":null,"secondary_hand_active":null,"primary_grip_checked":false,"secondary_grip_checked":false,"grip_tolerance":2.0,"expected_energy":state.energy_oracle.energy,"expected_action_rest":state.energy_oracle.rest,"energy_ledger_step":state.energy_oracle.steps}
	row.pose_valid=null;row.primary_error=null;row.secondary_error=null;row.contact_error=null
	row.reference_ground_origin=_xy(state.origin)
	row.captured_ground_origin=null if main.active_work_intent.is_empty() else _xy(main.active_work_intent.origin)
	if main.tool_action_timer>0:
		var authored: Dictionary=main.semantic_action_pose("hero",main.hero,motion.vector,"hoe",float(motion.phase),47,int(motion.equipment_tier),true)
		_check(not authored.is_empty(),"Actual Main semantic selection exists: "+str(state.case))
		if not authored.is_empty():
			var tool_visible: bool=bool(authored.sample.tool.visible)
			var secondary_active: bool=bool(authored.sample.sockets.secondary_active)
			row.tool_visible=tool_visible;row.secondary_active=secondary_active;row.secondary_hand_active=secondary_active
			row.primary_grip_checked=tool_visible;row.secondary_grip_checked=tool_visible and secondary_active
			var pose=Renderer.prepare(authored.sample,authored.equipment,main.hero,47)
			row.pose_valid=bool(pose.valid)
			_check(pose.valid,"Actual decode/rigid preparation: %s:%s"%[state.case,str(pose.get("reason_code",""))])
			if pose.valid:
				_check(Renderer.GRIP_TOLERANCE==2.0 and is_equal_approx(float(pose.scale),47.0/56.0) and (not tool_visible or (float(pose.primary_error)<=2.0 and (not secondary_active or float(pose.secondary_error)<=2.0))),"Real rounded grips/density remain valid for visible tool and active hands: "+str(state.case))
				_check(not Renderer.resolve_commands(pose.commands,Callable(main.art,"motion_texture")).is_empty(),"Resolve actual texture regions through production resolver: "+str(state.case))
				row.key=authored.sample.frame;row.primary_error=pose.primary_error;row.secondary_error=pose.secondary_error;row.contact_error=pose.contact_error
		_check(motion.equipment_kind=="hoe" and motion.direction==state.direction and motion.equipment_tier==state.tier,"Captured action keeps family/direction/tier: "+str(state.case))
		_check(main.active_work_intent==state.intent,"Full captured work intent remains immutable: "+str(state.case))
	if state.capture:
		main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		_check(DisplayServer.window_is_focused() and not main._app_interrupted,"Capture window focus is valid, no hidden pause recovery")
		var image=root.get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(state.folder)
		var path: String=state.folder+"/%05d.png"%int(state.sequence)
		_check(image.get_size()==Vector2i(960,540) and image.save_png(path)==OK,"Save full original logical viewport: "+path)
		row.path=path;row.png_sha256=FileAccess.get_sha256(path);row.wall_tick_usec=Time.get_ticks_usec()
		var transform: Transform2D=main.get_global_transform_with_canvas()
		row.canvas_transform=[transform.x.x,transform.x.y,transform.y.x,transform.y.y,transform.origin.x,transform.origin.y]
	frames.append(row);state.sequence+=1
	return row

func _energy_step(state: Dictionary,stage: String) -> Dictionary:
	# Independent recurrence from the last expected state and literal contracts.
	# Runtime energy/rest are observations to verify, not the next expected input.
	# Regen credits the whole discrete tick after rest reaches zero, before the
	# contact transaction; it is not prorated to a fraction of that tick.
	var oracle: Dictionary=state.energy_oracle
	var active: bool=main.started and not main.ui.modal
	var dt: float=driver.dt
	var energy_before: float=game.energy
	var rest_before: float=game.action_rest
	_check(absf(energy_before-float(oracle.energy))<=0.00001 and absf(rest_before-float(oracle.rest))<=0.000000001,"Energy/rest before step match independent accumulated ledger: "+str(state.case))
	_check(absf(float(game.hunger)-float(oracle.hunger))<=0.000000001 and absf(float(game.food_buff)-float(oracle.buff))<=0.000000001 and int(game.house_level)==int(oracle.house),"Regeneration inputs remain the declared observed fixture: "+str(state.case))
	var predicted_energy: float=oracle.energy
	var predicted_rest: float=oracle.rest
	var predicted_hunger: float=oracle.hunger
	var predicted_buff: float=oracle.buff
	var credited_regen:=0.0
	var regen_rate:=0.0
	var expected_contact:=false
	var expected_effect:=false
	var expected_cost:=0.0
	if active:
		predicted_hunger=maxf(0,predicted_hunger-dt*0.035)
		predicted_buff=maxf(0,predicted_buff-dt)
		predicted_rest=maxf(0,predicted_rest-dt)
		if predicted_rest<=0:
			regen_rate=6.0 if predicted_hunger>=15.0 else 2.5
			var cap: float=100.0+15.0*int(oracle.house)+(20.0 if predicted_buff>0 else 0.0)
			var with_regen: float=minf(cap,predicted_energy+dt*regen_rate)
			credited_regen=with_regen-predicted_energy
			predicted_energy=with_regen
		oracle.action_elapsed=float(oracle.action_elapsed)+dt
		# A picosecond allowance only removes accumulation representation noise;
		# it cannot turn209999us into contact or419999us into the endpoint.
		expected_contact=bool(oracle.pending) and float(oracle.action_elapsed)>=0.210-0.000000000001
		if expected_contact:
			oracle.pending=false
			expected_effect=state.condition=="valid" and not bool(oracle.tilled) and predicted_energy>=3.0
			if expected_effect:
				expected_cost=3.0
				predicted_energy-=3.0;predicted_rest=0.700;oracle.tilled=true
	elif not main.started:
		oracle.pending=false # Title cancels an unconsumed gesture, never commits it.
	var energy_before_contact: float=predicted_energy+expected_cost
	var simulation_before: float=driver.simulated_seconds-float(state.case_start)
	driver.step()
	var observed_cost: float=energy_before_contact-float(game.energy)
	oracle.energy=predicted_energy;oracle.rest=predicted_rest;oracle.hunger=predicted_hunger;oracle.buff=predicted_buff
	oracle.total_cost=float(oracle.total_cost)+expected_cost
	oracle.observed_total_cost=float(oracle.observed_total_cost)+observed_cost
	oracle.total_regen=float(oracle.total_regen)+credited_regen;oracle.steps=int(oracle.steps)+1
	_check(absf(float(game.energy)-predicted_energy)<=0.00001 and absf(observed_cost-expected_cost)<=0.00001,"Every step charges only the expected effect, accounting for actual regen timing: "+str(state.case))
	_check(absf(float(game.action_rest)-predicted_rest)<=0.000000001,"Only a successful contact resets the700ms regeneration rest: "+str(state.case))
	_check(bool(game.plot_status(state.target).tilled)==bool(oracle.tilled),"Per-step soil effect matches independent compatibility/previous-effect oracle: "+str(state.case))
	var row: Dictionary={"case":state.case,"cycle":state.cycle,"stage":stage,"step_index":oracle.steps,"next_frame_sequence_index":state.sequence,"dt":dt,"active":active,"simulation_seconds_before":simulation_before,"simulation_seconds_after":driver.simulated_seconds-float(state.case_start),"reference_action_seconds":oracle.action_elapsed,
		"observed_energy_before":energy_before,"observed_rest_before":rest_before,"credited_regeneration":credited_regen,"regeneration_rate":regen_rate,"expected_energy_before_contact":energy_before_contact,"expected_contact":expected_contact,"expected_effect":expected_effect,"expected_cost":expected_cost,"observed_cost":observed_cost,"expected_energy_after":predicted_energy,"observed_energy_after":game.energy,"expected_rest_after":predicted_rest,"observed_rest_after":game.action_rest,"expected_tilled":oracle.tilled,"observed_tilled":game.plot_status(state.target).tilled,"expected_total_cost":oracle.total_cost,"observed_total_cost":oracle.observed_total_cost}
	energy_steps.append(row);state.last_energy_step=row
	return row

func _action_step(state: Dictionary) -> void:
	var pending=not main.pending_tool_action.is_empty()
	var active=main.started and not main.ui.modal
	var ledger: Dictionary=_energy_step(state,"action")
	if active: state.action_ticks+=1;state.action_seconds+=driver.dt
	if pending and main.pending_tool_action.is_empty():
		state.tokens+=1
		var success=bool(game.plot_status(state.target).tilled)!=bool(state.tilled_before)
		if success: state.effects+=1
		var row: Dictionary={"case":state.case,"cycle":state.cycle,"action_step_index":state.action_ticks,"observed_action_seconds":state.action_seconds,"expected_contact_seconds":CONTACT,"cell":_cell(state.target),"energy_before":state.energy_before,"energy_after":game.energy,"effect":success,"pose":main.motion_snapshot(),"marks":main.contact_marks.duplicate(true)}
		row.energy_ledger_step=ledger.step_index;row.energy_before_step=ledger.observed_energy_before;row.energy_before_contact=ledger.expected_energy_before_contact
		row.regeneration_this_step=ledger.credited_regeneration;row.expected_cost=ledger.expected_cost;row.observed_cost=ledger.observed_cost
		row.expected_effect=ledger.expected_effect;row.expected_contact=ledger.expected_contact;row.rest_before_step=ledger.observed_rest_before;row.rest_after_step=ledger.observed_rest_after
		contacts.append(row)
		_check(ledger.expected_contact and bool(success)==bool(ledger.expected_effect),"Observed contact/effect belongs to this literal ledger step: "+str(state.case))
		_check(float(state.action_seconds)+0.000000001>=CONTACT and float(state.action_seconds)<CONTACT+driver.dt+0.000000001,"One pending token consumed in first update crossing210ms: "+str(state.case))
		if success:
			_check(not main.contact_marks.is_empty() and Vector2(main.contact_marks.back().position).is_equal_approx(Grid.center(state.target)),"Gameplay feedback uses captured tile center, not rigid art endpoint: "+str(state.case))
	if main.tool_action_timer>0: _check(main.hero==state.origin,"Action never moves actor to align artwork: "+str(state.case))
	await _frame(state,"action" if main.tool_action_timer>0 else "endpoint_idle")

func _finish(state: Dictionary,frozen: bool=false) -> void:
	var token_before=int(state.tokens)
	while main.tool_action_timer>0 and int(state.action_ticks)<200:
		if frozen and int(state.action_ticks)==3:
			await driver.tap_key(KEY_4);game.equipment=(int(state.tier)+1)%4
			driver.steer(-Vector2(VECTORS[state.direction]));await driver.tap_key(KEY_SPACE)
		if frozen and float(state.action_seconds)>0.34: driver.release_all()
		await _action_step(state)
	_check(main.tool_action_timer==0 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"420ms recovery releases captured action: "+str(state.case))
	_check(float(state.action_seconds)>=DURATION-0.000000001 and float(state.action_seconds)<DURATION+driver.dt+0.000000001,"420ms endpoint finishes within one sampling quantum: "+str(state.case))
	_check(int(state.tokens)==token_before+1,"Exactly one contact token in each free swing: "+str(state.case))
	_check(game.inventory==state.inventory_before,"Hoe creates no resource/inventory reward: "+str(state.case))
	if not state.resource.is_empty(): _check(int(state.resource.hp)==20,"Incompatible stone is not affected by hoe: "+str(state.case))
	driver.release_all()

func _idle(state: Dictionary,seconds: float) -> void:
	for tick: int in range(ceili(seconds/driver.dt)):
		_energy_step(state,"idle");await _frame(state,"idle")
	_check(main.motion_snapshot().state=="idle","Actual settled idle after action: "+str(state.case))

func _case(direction: String,tier: int,rate: int,condition: String) -> void:
	var label="%s_%s_%d_%s"%[direction,Motion.TIERS[tier],rate,condition]
	var failures_before=failures.size()
	var state: Dictionary=await _arena(direction,tier,rate,condition,label)
	await _idle(state,0.1)
	for cycle: int in range(2):
		state.cycle=cycle
		await _begin(state)
		await _finish(state)
		var expected_cost=3.0 if condition=="valid" and cycle==0 else 0.0
		_check(float(state.energy_oracle.total_cost)-float(state.cycle_cost_before)==expected_cost and absf(float(state.energy_oracle.observed_total_cost)-float(state.cycle_observed_cost_before)-expected_cost)<=0.00001 and absf(float(game.energy)-float(state.energy_oracle.energy))<=0.00001,"Successful soil costs3 once; repeat/empty/incompatible cost0 with regeneration ledger: "+label)
		_check(bool(game.plot_status(state.target).tilled)==(condition=="valid"),"Only compatible declared cell is prepared: "+label)
		await _idle(state,0.1 if cycle==0 else 0.2)
	_check(int(state.tokens)==2 and int(state.effects)==(1 if condition=="valid" else 0),"Two swings have two tokens and exact compatible effects: "+label)
	cases.append({"id":label,"direction":direction,"tier":tier,"rate":rate,"condition":condition,"arena_region":state.region,"declared_spawn":_xy(state.spawn),"actual_feet":_xy(state.origin),"captured_cell":_cell(state.target),"cycles":2,"contact_tokens":state.tokens,"soil_effects":state.effects,"energy_after":game.energy,"expected_energy_after":state.energy_oracle.energy,"expected_total_cost":state.energy_oracle.total_cost,"observed_total_cost":state.energy_oracle.observed_total_cost,"credited_regeneration":state.energy_oracle.total_regen,"energy_ledger_steps":state.energy_oracle.steps,"capture":state.capture,"frames":state.sequence,"passed":failures.size()==failures_before})

func _guard_frozen() -> void:
	var before=failures.size();var state: Dictionary=await _arena("down_right",1,60,"valid","guard_frozen")
	state.capture=false;await _begin(state);var intent: Dictionary=main.active_work_intent.duplicate(true)
	await _finish(state,true)
	_check(int(state.effects)==1 and is_equal_approx(game.energy,97.0),"Slot/tier/facing/spam preserve committed effect and cost")
	_check(game.equipment==2 and main.tool==3,"Post-capture slot/tier input affects next action only")
	guards.append({"id":"frozen_slot_tier_facing_repeat_press","captured_intent":intent,"passed":before==failures.size()})

func _guard_pause() -> void:
	var before=failures.size();var state: Dictionary=await _arena("down_right",2,60,"valid","guard_pause")
	state.capture=false;await _begin(state)
	for tick: int in range(5): await _action_step(state)
	await driver.tap_key(KEY_ESCAPE)
	var timer: float=main.tool_action_timer;var phase: float=main.motion_snapshot().phase
	for tick: int in range(20): _energy_step(state,"paused")
	_check(main.ui.modal and main.tool_action_timer==timer and main.motion_snapshot().phase==phase,"Pause freezes body/tool clock and pending effect")
	_check(not game.plot_status(state.target).tilled and is_equal_approx(game.energy,100.0),"Paused windup cannot affect soil or charge energy")
	_check(await driver.activate_button("Continuar"),"Resume through actual pause-menu input")
	await _finish(state);_check(int(state.effects)==1,"Resumed action has one effect")
	guards.append({"id":"pause_freezes_then_resumes","timer":timer,"phase":phase,"passed":before==failures.size()})

func _guard_no_energy() -> void:
	var before=failures.size();var state: Dictionary=await _arena("down_right",3,60,"valid","guard_no_energy",false,0)
	state.capture=false;await _begin(state);await _finish(state)
	_check(int(state.effects)==0 and not game.plot_status(state.target).tilled and game.energy==0,"Free gesture with no energy has no effect or negative charge")
	guards.append({"id":"no_energy_free_gesture","passed":before==failures.size()})

func _guard_pretilled() -> void:
	var before=failures.size();var state: Dictionary=await _arena("down_right",0,60,"valid","guard_pretilled",true)
	state.capture=false;await _begin(state);await _finish(state)
	_check(int(state.effects)==0 and game.energy==100 and game.plot_status(state.target).tilled,"Prepared soil permits gesture with no repeated effect/cost")
	guards.append({"id":"initial_prepared_soil","passed":before==failures.size()})

func _guard_boundaries() -> void:
	var before=failures.size();var state: Dictionary=await _arena("down_right",0,60,"valid","guard_literal_boundaries")
	state.capture=false;await _begin(state)
	driver.dt=0.209999;await _action_step(state)
	_check(not main.pending_tool_action.is_empty() and not game.plot_status(state.target).tilled,"Literal209999us is before contact")
	driver.dt=0.000001;await _action_step(state)
	_check(main.pending_tool_action.is_empty() and game.plot_status(state.target).tilled,"Literal210000us commits contact once")
	driver.dt=0.209999;await _action_step(state)
	_check(main.tool_action_timer>0,"Literal419999us remains active")
	driver.dt=0.000001;await _action_step(state)
	_check(main.tool_action_timer==0 and main.motion_snapshot().equipment_kind=="","Literal420000us releases to ordinary idle selection")
	_check(int(state.tokens)==1 and int(state.effects)==1 and game.energy==97,"Literal boundaries do not duplicate pending token/effect/cost")
	driver.dt=1.0/60.0
	guards.append({"id":"literal210ms420ms_and_no_wrap","passed":before==failures.size()})

func _guard_cancel_title() -> void:
	var before=failures.size();var state: Dictionary=await _arena("down_right",0,60,"valid","guard_title_cancel")
	state.capture=false;await _begin(state)
	for tick: int in range(5): await _action_step(state)
	await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Menu principal"),"Cancel via actual pause-to-title input")
	for tick: int in range(ceili(0.6/driver.dt)): _energy_step(state,"title_cancelled")
	await driver.settle(2)
	_check(not main.started and main.tool_action_timer==0 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"Title cancels pending hoe and clears captured state")
	_check(not game.plot_status(state.target).tilled and game.energy==100,"Cancelled before210ms never affects soil or charges later")
	guards.append({"id":"pause_to_title_cancel","passed":before==failures.size()})


# JSON numeric storage may decode integer tokens as float. Compare exact values,
# keys and nonnumeric types; no tolerance and no discarded fields are allowed.
func _same_saved_value(expected: Variant, actual: Variant) -> bool:
	if (expected is int or expected is float) and (actual is int or actual is float):
		return is_finite(float(expected)) and is_finite(float(actual)) and float(expected)==float(actual)
	if typeof(expected)!=typeof(actual): return false
	if expected is Dictionary:
		if expected.size()!=actual.size(): return false
		for key: Variant in expected:
			if not actual.has(key) or not _same_saved_value(expected[key],actual[key]): return false
		return true
	if expected is Array:
		if expected.size()!=actual.size(): return false
		for index: int in range(expected.size()):
			if not _same_saved_value(expected[index],actual[index]): return false
		return true
	return expected==actual

func _saved_types(value: Variant) -> Variant:
	if value is Dictionary:
		var result: Dictionary={}
		for key: Variant in value: result[key]=_saved_types(value[key])
		return result
	return type_string(typeof(value))

func _guard_save_reload() -> void:
	var before=failures.size();var state: Dictionary=await _arena("down_right",3,60,"valid","guard_save_reload")
	state.capture=false;await _begin(state);await _finish(state)
	_check(state.effects==1 and game.plot_status(state.target).tilled and game.energy==97,"Save guard starts after exactly one real hoe effect/cost")
	var expected_inventory: Dictionary=game.inventory.duplicate(true)
	var expected_plots: Dictionary=game.plots.duplicate(true)
	var expected_energy: float=game.energy
	var expected_tier: int=game.equipment
	var expected_region: String=game.region
	var expected_position: Vector2=game.player_pos
	_check(not game.save_override.is_empty() and game.save_override.begins_with(directory+"/"),"Save guard is confined to this run's private progress directory")
	_check(game.save_game(),"Normal save boundary writes the own isolated hoe effect")
	_check(FileAccess.file_exists(game.save_override),"Private progress exists after successful save")
	var saved_sha: String=FileAccess.get_sha256(game.save_override)
	game.new_game()
	_check(game.load_game(),"Normal load boundary restores the own isolated hoe effect")
	_check(_same_saved_value(expected_inventory,game.inventory),"Roundtrip preserves every inventory key and exact numeric count")
	_check(_same_saved_value(expected_plots,game.plots),"Roundtrip preserves every soil key/field/type and exact numeric age")
	_check(game.energy==expected_energy and game.equipment==expected_tier,"Roundtrip preserves exact energy and equipment tier after SE lunar effect")
	var restored_types: Dictionary={"inventory_before":_saved_types(expected_inventory),"inventory_after":_saved_types(game.inventory),"plots_before":_saved_types(expected_plots),"plots_after":_saved_types(game.plots)}
	_check(game.region==expected_region and game.player_pos==expected_position,"Roundtrip preserves the recorded world position and region")
	_check(main.tool_action_timer==0 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"Settled hoe has no active action to replay after progress reload")
	guards.append({"id":"private_save_load_after_real_effect","save_sha256":saved_sha,"saved_energy":expected_energy,"saved_tier":expected_tier,"storage_types":restored_types,"passed":before==failures.size()})
