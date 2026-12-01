extends SceneTree
## Watering E derivative of accepted hoe current-controller energy/input oracles.
## Canonical03 body + E4 material01, normal transactions, real hoe+seed preparation and illustrative flow subclass.
## No artistic approval or normal publication.
## Root runs this script. The candidate is installed only in SemanticMotion memory.
const Motion=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Actions=preload("res://scripts/action_definitions.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Work=preload("res://scripts/work_intent.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const PROFILE="res://assets/art/action_v6/watering_east_pose01/family_e01/profile_pending01.json"
const FREEZE="res://docs/evidence/e1_watering_e_Main_20261030/source_freeze05.json"
const VECTORS={"right":Vector2.RIGHT}
const VIEWS={"right":"east_can02"}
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
var directions: Array=["right"]
var tiers: Array=[0,1,2,3]
var rates: Array=[30,60,144]
var conditions: Array=["valid","empty","incompatible"]
var capture=false
var capture_focus_lost=false
var capture_rates: Array=[30,60,144]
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
var arena_origin_offset:=Vector2(0.375,0.4375)
var production_before: Dictionary={}
var normal_cache_initializations: Array[Dictionary]=[]
var new_story_transitions: Array[Dictionary]=[]
var dependent_guard_chain_blocked:=false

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
	for path: String in [PROFILE,FREEZE,Motion.MANIFEST_PATH,"res://tests/test_watering_east_current05.gd","res://tests/review_main_watering_east02.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://scripts/main.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/action_definitions.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	result[profile_path]=FileAccess.get_sha256(profile_path)
	for path: String in profile.get("source_hashes",{}): result[path]=FileAccess.get_sha256(path)
	var old: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if old is Dictionary:
		for row: Dictionary in old.get("sources",[]): result[str(row.path)]=FileAccess.get_sha256(str(row.path))
	return result
func _reload_verified_normal(stage: String) -> Dictionary:
	# A preloaded Script also exposes Resource.reload(). Do not assume this call
	# already populated the class cache; initialize through its PUBLIC lazy reader.
	Motion.reload()
	var keys_before_public_read: Array=Motion._manifest.keys()
	var probe: bool=Motion.has_clip("hero","watering","right")
	var loaded: Dictionary=Motion._manifest.duplicate(true)
	var disk: Variant=JSON.parse_string(FileAccess.get_file_as_string(Motion.MANIFEST_PATH))
	var shape: bool=disk is Dictionary and disk.get("schema_version")==1 and disk.get("actors") is Dictionary and disk.get("equipment") is Dictionary
	var equal: bool=shape and _same_saved_value(disk,loaded)
	var row: Dictionary={"stage":stage,"keys_after_reload_before_public_read":keys_before_public_read,"public_has_clip_result":probe,"keys_after_public_read":loaded.keys(),"disk_manifest_sha256":FileAccess.get_sha256(Motion.MANIFEST_PATH),"disk_shape_valid":shape,"cache_exactly_matches_disk":equal,"cache_snapshot":loaded.duplicate(true),"native_reload_resolution_claim":"Only recorded keys/public-read/disk equality; separate root probe determines native method collision cause"}
	normal_cache_initializations.append(row)
	_check(shape and equal,"Public SemanticMotion lazy reader initializes exact normal disk manifest: "+stage)
	if not shape or not equal:
		_save(output_root+"/normal_manifest_initialization_failure.json",{"diagnostics":normal_cache_initializations,"checks":checks,"failures":failures,"Main_instantiated":main!=null,"scope":"Stop before candidate merge when normal disk/cache contract fails; no silent defaults"})
		return {}
	return loaded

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
	if not (_valid_subset(directions,["right"]) and _valid_subset(tiers,[0,1,2,3]) and _valid_subset(rates,[30,60,144]) and _valid_subset(conditions,["valid","empty","incompatible"]) and _valid_subset(capture_rates,[30,60,144])):
		push_error("Invalid watering transfer matrix subset");quit(1);return
	if capture and DisplayServer.get_name()=="headless": push_error("Original viewport captures require graphical backend");quit(1);return
	if output_root.is_empty(): output_root="res://test-results/watering-e4-main-20261030/retry_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		push_error("Use a new project-local output folder; historical watering results must not be overwritten");quit(1);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:push_error("Cannot create fresh own evidence root");quit(2);return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	if not parsed is Dictionary: push_error("Own watering support profile unavailable");quit(1);return
	profile=parsed
	production_before=_reload_verified_normal("before_candidate_merge")
	if production_before.is_empty():quit(2);return
	var merged: Dictionary=production_before.duplicate(true)
	if not merged.actors.has("hero"):merged.actors["hero"]={"families":{}}
	merged.actors.hero.families["watering"]=profile.actors.hero.families.watering.duplicate(true)
	merged.equipment["watering"]=profile.equipment.watering.duplicate(true)
	Motion._manifest=merged;Motion._loaded=true
	var before=_hashes()
	for path: String in profile.get("source_hashes",{}):
		_check(FileAccess.get_sha256(path)==str(profile.source_hashes[path]),"Exact candidate source hash: "+path)
		var decoded=Image.new()
		_check(decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK and decoded.get_width()>0,"Decode actual own RGBA source: "+path)
	var old: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	for row: Dictionary in old.get("sources",[]): _check(FileAccess.get_sha256(str(row.path))==str(row.sha256),"Historical source freeze: "+str(row.path))
	_check(Actions.duration("watering")==DURATION and Actions.contact_time("watering")==CONTACT,"Independent literal watering duration420ms/contact210ms")
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	if not str(game.save_override).is_empty():push_error("Competing save override owner; refuse personal progress access");_reload_verified_normal("restore_after_save_owner_refusal");quit(2);return
	directory="user://watering_east_four_tiers05_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();main.set_script(load("res://tests/review_main_watering_east02.gd"));main.semantic_motion_preview=true
	root.add_child(main);main.set_process(false);driver=Driver.new(main,1.0/60.0)
	_check(await driver.activate_button("Nova história"),"Actual isolated title new-game input")
	_check(await driver.activate_button("Abrir a porta"),"Actual prologue exit input")
	main.music.set_volume(0)
	_check(main.started and main.semantic_motion_preview,"Only explicit semantic preview selects pending watering")
	_check(not main.mineral_profile_fixture,"Normal mineral startup path retained")
	_check(main.mining_family_review_snapshot().is_empty(),"No mining review injected by watering source")
	if capture:
		root.focus_exited.connect(func():capture_focus_lost=true)
		DisplayServer.window_move_to_foreground();await driver.settle(8)
	await _source_endpoints()
	for direction: String in directions:
		for tier: int in tiers:
			for rate: int in rates:
				for condition: String in conditions: await _case(direction,tier,rate,condition)
	for guard_tier: int in [0,1,2,3]:
		await _guard_fractional_origins(guard_tier)
		await _guard_frozen(guard_tier)
		await _guard_pause(guard_tier)
		await _guard_pause_flow(guard_tier)
		await _guard_cancel_map(guard_tier)
		await _guard_no_energy(guard_tier)
		await _guard_boundaries(guard_tier)
		await _guard_save_reload(guard_tier)
		await _guard_cancel_title(guard_tier)
		if guard_tier<3:
			if not await _restart_private_story(guard_tier):
				dependent_guard_chain_blocked=true
				break # Failed navigation is already a failed gate; do not run dependent gameplay against a confirmation modal.
	for failure: String in driver.failures: _check(false,"InputDriver: "+failure)
	_check(main.semantic_render_errors.is_empty(),"Main selected no invalid pose or fallback through the gate")
	var after=_hashes();_check(before==after,"Candidate/source/code/catalog hashes frozen for entire run")
	var production_after: Dictionary=_reload_verified_normal("after_candidate_session")
	_check(_same_saved_value(production_after,production_before),"Restore production SemanticMotion manifest exactly after memory-only preview")
	if directions.size()==1 and tiers.size()==4 and rates.size()==3 and conditions.size()==3: _check(cases.size()==36,"E four-tier gate36cases:4tiers x3rates x3conditions")
	_check(guards.size()==36,"All nine guard groups run on all four actual mechanical tiers")
	var report: Dictionary={"schema_version":1,"profile":profile_path,"profile_sha256":before.get(profile_path),"capture":capture,"matrix":{"directions":directions,"tiers":tiers,"rates":rates,"conditions":conditions,"capture_rates":capture_rates},"cases":cases,"guards":guards,"frames":frames,"contacts":contacts,"decoded_endpoints":decoded_endpoints,"source_poses":source_poses,"energy_steps":energy_steps,"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"capture_focus_lost":capture_focus_lost,"private_progress_root":directory,"production_manifest_restored":_same_saved_value(production_after,production_before),"normal_cache_initializations":normal_cache_initializations,"personal_save_accessed":false,"new_story_transitions":new_story_transitions,"dependent_guard_chain_blocked":dependent_guard_chain_blocked,"required_guard_groups":36,"scope":"E watering four actual mechanical tiers0..3, canonical03 body/material01 in SemanticMotion MEMORY plus explicit Main presentation subclass. Default36cases4tiers x3rates x valid/empty/incompatible,2water cycles each. Actual Game.equipment is set before real hoe/seed/water input, captured tier and resolved material path/id checked every action sample. Nine guard groups repeat across all four tiers; six fractional origins per tier. Successor05 handles existing PRIVATE save confirmation through real new-story buttons; it never deletes saves or calls Main.new_game directly. Failed navigation stops dependent guards and leaves the gate failed/incomplete, never filtering failures. Valid target prepared by actual hoe+seed input, not direct plot mutation/Game.water. Cleared declared control arenas; real title/prologue/60Hzwalk and key events. Literal420/210, cost3 only first compatible effect; repeat/empty/incompatible cost0. Independent tick-by-tick energy/rest/regen ledger inherited from accepted hoe successor, adapted soil field towatered. Subclass overrides only presentation; real soil/cost remains Main/Game. Real rigid can spout elevated; procedural stream210..290 to canonicalQ25, independent of tile-center feedback/effect authority. Pause, slot/tier/facing/spam, zeroenergy, literalboundaries, private save/load and title cancellation guards plus6declared fractional origins with sparse original normalidle/bookend captures. Main matrix GPU captures original960x540viewports at every selected simulation update; added fractional guards capture only named normalidle/K0/K11/endpoint observations. Not measured realtimeFPS/humanplaytest. Source counts/coordinates do not approve artwork,8views orpublication."}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Scene/audio released");report.teardown=teardown;report.checks=checks
	_save(output_root+("/capture_result.json" if capture else "/logic_result.json"),report)
	game.save_override=""
	# Private progress is retained for reproducibility; never read personal save.
	print("%s: %d watering current checks; %d cases; %d guards; %d frames; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,cases.size(),guards.size(),frames.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)

func _private_menu_snapshot() -> Dictionary:
	var labels: Array[String]=[]
	var buttons: Array[String]=[]
	if is_instance_valid(main.ui.panel):
		for node: Node in main.ui.panel.find_children("*","Label",true,false):
			if node.is_visible_in_tree():labels.append(str(node.text))
		for node: Node in main.ui.panel.find_children("*","Button",true,false):
			if node.is_visible_in_tree() and not node.disabled:buttons.append(str(node.text))
	return {"screen_id":main.ui.screen_id,"modal":main.ui.modal,"started":main.started,"visible_labels":labels,"enabled_buttons":buttons}

func _restart_private_story(completed_tier: int) -> bool:
	# Consent to replace progress is confined to the save file owned by THIS run.
	# Validate that boundary before even asking has_save(), which otherwise reads
	# the player's normal progress. Confirmation always uses real keyboard input.
	var private_path: String=directory+"/state.json"
	var owned: bool=directory.begins_with("user://watering_east_four_tiers05_") and not ".." in directory and not "\\" in directory and str(game.save_override)==private_path
	var row: Dictionary={"completed_tier":completed_tier,"next_tier":completed_tier+1,"owned_private_namespace":owned,"private_path":private_path,"before":_private_menu_snapshot(),"passed":false}
	new_story_transitions.append(row)
	_check(owned,"New-story confirmation confined to this run's exact private save override")
	if not owned:row["failure_stage"]="private_namespace";return false
	var expected_save: bool=game.has_save()
	row["has_private_save_before_new_story"]=expected_save
	var title_ready: bool=not main.started and main.ui.modal and str(main.ui.screen_id)=="title"
	_check(title_ready,"Actual title is ready after prior tier cancellation")
	if not title_ready:row["failure_stage"]="title_precondition";return false
	var opened: bool=await driver.activate_button("Nova história")
	_check(opened,"Restart actual title after previous tier cancellation")
	if not opened:row["failure_stage"]="new_story_input";row["after"]=_private_menu_snapshot();return false
	row["after_new_story"]=_private_menu_snapshot()
	if expected_save:
		var confirmation: Dictionary=_private_menu_snapshot()
		var expected_confirmation: bool=not main.started and main.ui.modal and str(main.ui.screen_id)=="generic" and "Um novo começo" in confirmation.visible_labels and "Iniciar nova jornada" in confirmation.enabled_buttons
		_check(expected_confirmation,"Existing private save shows actual Um novo começo confirmation before prologue")
		if not expected_confirmation:row["failure_stage"]="confirmation_precondition";return false
		var confirmed: bool=await driver.activate_button("Iniciar nova jornada")
		_check(confirmed,"Confirm replacement only through actual private-save Iniciar nova jornada input")
		if not confirmed:row["failure_stage"]="confirmation_input";row["after"]=_private_menu_snapshot();return false
		row["private_replacement_confirmation_activated"]=true
	else:
		_check(not "Iniciar nova jornada" in _private_menu_snapshot().enabled_buttons,"No replacement confirmation is activated without an existing private save")
		row["private_replacement_confirmation_activated"]=false
	var prologue: Dictionary=_private_menu_snapshot()
	var prologue_ready: bool=main.started and main.ui.modal and str(main.ui.screen_id)=="generic" and "Abrir a porta para o amanhã" in prologue.enabled_buttons
	_check(prologue_ready,"Actual prologue appears after private new-story flow")
	if not prologue_ready:row["failure_stage"]="prologue_precondition";row["after"]=prologue;return false
	var exited: bool=await driver.activate_button("Abrir a porta")
	_check(exited,"Restart actual prologue before next tier guards")
	if not exited:row["failure_stage"]="prologue_input";row["after"]=_private_menu_snapshot();return false
	var resumed: bool=main.started and not main.ui.modal and str(game.save_override)==private_path
	_check(resumed,"Next tier guard starts active, with exact private progress owner retained")
	row["after"]=_private_menu_snapshot();row["passed"]=resumed
	if not resumed:row["failure_stage"]="active_game_postcondition"
	return resumed

func _source_endpoints() -> void:
	var endpoint_layer: CanvasLayer
	var endpoint_card: EndpointCard
	if capture:
		endpoint_layer=CanvasLayer.new();endpoint_layer.layer=100;root.add_child(endpoint_layer)
		endpoint_card=EndpointCard.new();endpoint_card.resolver=Callable(main.art,"motion_texture");endpoint_layer.add_child(endpoint_card)
	for direction: String in ["right"]:
		_check(Motion.has_clip("hero","watering",direction),"Candidate direction present: "+direction)
		for tier: int in [0,1,2,3]:
			var first=Motion.sample("hero","watering",direction,0.0)
			var last=Motion.sample("hero","watering",direction,1.0)
			var beyond=Motion.sample("hero","watering",direction,1.1)
			_check(int(first.get("frame",-1))==0 and int(last.get("frame",-1))==11 and last==beyond,"Decoder endpoint1 remains final11 and never wraps: "+direction)
			for key: int in range(12):
				var clip: Dictionary=profile.actors.hero.families.watering.directions[direction]
				var sample=Motion.sample("hero","watering",direction,float(clip.frames[key].start_phase))
				var equipment=Motion.equipment("watering",tier,str(sample.tool.view_id))
				var pose=Renderer.prepare(sample,equipment,Vector2(624.375,656.4375))
				_check(pose.valid,"Every declared own key/variant prepares: %s/%d/%d:%s"%[direction,tier,key,str(pose.get("reason_code",""))])
				source_poses.append({"direction":direction,"tier":tier,"key":key,"feet":[624.375,656.4375],"valid":pose.valid,"reason_code":pose.get("reason_code",""),"tool_visible":sample.tool.visible,"secondary_active":sample.sockets.secondary_active,"primary_checked":sample.tool.visible,"secondary_checked":sample.tool.visible and sample.sockets.secondary_active,"grip_tolerance":2.0,"primary_error":pose.get("primary_error"),"secondary_error":pose.get("secondary_error")})
			var endpoint: Dictionary={"direction":direction,"tier":tier,"final_frame":last.get("frame"),"final_start_phase":profile.actors.hero.families.watering.directions[direction].frames[11].start_phase,"tool_visible":last.tool.visible,"secondary_active":last.sockets.secondary_active,"source_endpoint_only":true,"scope":"Separate static final-key decoder/Renderer card; never an extra active gameplay frame, no retiming."}
			if capture:
				endpoint_card.sample=last;endpoint_card.equipment=Motion.equipment("watering",tier,str(last.tool.view_id));endpoint_card.queue_redraw()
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
	for direction: String in ["up_right","down","up","left","up_left","down_right","down_left"]: _check(not Motion.has_clip("hero","watering",direction),"Missing direction stays absent, no mirroring: "+direction)
	_check(Motion.equipment("watering",4,"east_can02").is_empty(),"Out-of-range watering tier stays absent; four real tiers only")

func _prepare_real_action(slot_key: int,family: String,target: Vector2i,label: String) -> Dictionary:
	var energy_before: float=game.energy;var seeds_before: int=game.count("seed")
	await driver.tap_key(slot_key);await driver.tap_key(KEY_SPACE)
	var captured: Dictionary=main.active_work_intent.duplicate(true)
	_check(captured.get("family","")==family and captured.get("cell")==target,"Real fixture action selected same walked target: "+family)
	var count:=0
	while main.tool_action_timer>0 and count<100:driver.step();count+=1
	_check(count<100 and main.pending_tool_action.is_empty(),"Preparation completes normal action controller: "+family)
	return {"case":label,"kind":family,"slot_key":slot_key,"intent":captured,"simulation_ticks":count,"energy_before":energy_before,"energy_after":game.energy,"seeds_before":seeds_before,"seeds_after":game.count("seed"),"plot_after":game.plot_status(target).duplicate(true),"input_only":true}

func _arena(direction: String,tier: int,rate: int,condition: String,label: String,prewatered: bool=false,energy: float=100.0) -> Dictionary:
	driver.release_all();main.ui.close();game.new_game();game.equipment=tier;game.energy=100;game.action_rest=30;game.minutes=480
	driver.dt=1.0/60.0
	_check(game.equipment==tier and tier in [0,1,2,3],"Control fixture selects actual normal mechanical tier before real preparation: "+label)
	var valid: bool=condition=="valid"
	var farm: bool=condition!="incompatible"
	var target:=Vector2i(20,21) if farm else Vector2i(20,15)
	var heading: Vector2=Vector2.RIGHT;var step:=Vector2i.RIGHT
	var offset: Vector2=arena_origin_offset
	var spawn: Vector2=Grid.center(target-step*2)+offset
	main.set_region("farm" if farm else "forest",spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear()
	var resource: Dictionary={}
	if condition=="incompatible":
		resource={"id":"test:watering_incompatible:"+label,"kind":"stone","pos":Grid.center(target),"tile_origin":target,"tile_size":Vector2i.ONE,"hp":20}
		main.world.resources.append(resource)
	main.world.refresh_resource_navigation()
	_check(main.hero==spawn,"Declared initial control-arena spawn: "+label)
	_check(await driver.walk_to(Grid.center(target-step)+offset),"Actual60Hz input walks from spawn to work origin: "+label)
	driver.steer(heading);driver.step();driver.release_all();await driver.advance(.1)
	var feet: Vector2=main.hero
	_check(Grid.target_cell(feet,Work.heading(main.facing))==target and main.world.walkable(feet),"Real walked origin chooses E neighboring tile: "+label)
	_check(not game.plot_status(target).tilled and not game.plot_status(target).planted and not game.plot_status(target).watered,"Initial plot is genuinely untouched")
	var preparations: Array[Dictionary]=[]
	if valid:
		preparations.append(await _prepare_real_action(KEY_1,"hoe",target,label))
		_check(game.plot_status(target).tilled and not game.plot_status(target).planted and game.energy==97,"Actual hoe input prepares soil and costs3")
		preparations.append(await _prepare_real_action(KEY_2,"seed",target,label))
		_check(game.plot_status(target).tilled and game.plot_status(target).planted and not game.plot_status(target).watered and game.count("seed")==11 and game.energy==94,"Actual seed input plants own turnip, consumes one seed and costs3")
	if energy!=100.0:
		game.energy=energy;game.action_rest=30 # Explicit no-energy adversary AFTER real cultivation; not a watering transaction.
	await driver.tap_key(KEY_3)
	driver.dt=1.0/float(rate)
	var state: Dictionary={"case":label,"direction":direction,"tier":tier,"rate":rate,"navigation_rate":60,"condition":condition,"target":target,"origin":feet,"facing":main.facing,"resource":resource,"spawn":spawn,"region":main.world.region,"sequence":0,"cycle":-1,"action_ticks":0,"action_seconds":0.0,"tokens":0,"effects":0,"capture":capture and condition=="valid" and rate in capture_rates,"folder":output_root+"/frames/"+label,"case_start":driver.simulated_seconds,"preparations":preparations,"fixture":{"initial_inventory":{"seed":12,"herb":5,"stew":3},"mechanical_tier":tier,"tier_set_before_real_preparation":true,"cleared_control_arena":true,"target_soil_created_by":"real hoe+seed input" if valid else "unprepared","post_preparation_energy_adversary":energy if energy!=100.0 else null}}
	state.energy_oracle={"energy":float(game.energy),"rest":float(game.action_rest),"hunger":float(game.hunger),"buff":float(game.food_buff),"house":int(game.house_level),"watered":false,"pending":false,"action_elapsed":0.0,"total_cost":0.0,"observed_total_cost":0.0,"total_regen":0.0,"steps":0}
	_check(not prewatered,"This harness never directly constructs prewatered plots; repeat checks use actual prior input")
	_check(not game.plot_status(target).watered,"Independent water ledger begins dry after real preparation")
	return state

func _begin(state: Dictionary) -> Dictionary:
	await driver.tap_key(KEY_3)
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	_check(main.tool_action_timer==DURATION and main.tool_timeline_contact()==CONTACT,"Space begins literal420/210ms free watering: "+str(state.case))
	_check(not intent.is_empty() and intent.get("family")=="watering" and intent.get("cell")==state.target and intent.get("tier")==state.tier,"Capture correct family/tile/material: "+str(state.case))
	_check(intent.get("origin")==state.origin and intent.get("heading")==VECTORS[state.direction],"Input alone establishes captured feet/facing: "+str(state.case))
	state.intent=intent;state.action_ticks=0;state.action_seconds=0.0
	state.energy_before=float(game.energy);state.watered_before=bool(game.plot_status(state.target).watered)
	state.energy_oracle.pending=true;state.energy_oracle.action_elapsed=0.0
	state.cycle_cost_before=float(state.energy_oracle.total_cost);state.cycle_observed_cost_before=float(state.energy_oracle.observed_total_cost)
	state.cycle_regen_before=float(state.energy_oracle.total_regen)
	state.inventory_before=game.inventory.duplicate(true)
	await _frame(state,"action")
	return intent

func _normal_idle_raster(feet: Vector2) -> Dictionary:
	var sample: Dictionary=main.art.motion_sample("hero","idle","right",0.0)
	if sample.is_empty():return {}
	var factor: float=47.0/float(sample.scale_height)
	var source: Rect2=sample.rect
	return {"pipeline":"normal_idle_recipe_read_only","feet":_xy(feet),"source_path":sample.path,"canvas":_xy(source.size),"pivot":_xy(sample.pivot),"registration_offset":_xy(sample.get("registration_offset",Vector2.ZERO)),"body_origin":_xy((feet-Vector2(sample.pivot)*factor+Vector2(sample.get("registration_offset",Vector2.ZERO))*factor).round()),"body_size":_xy((source.size*factor).round()),"factor":factor}

func _frame(state: Dictionary,stage: String) -> Dictionary:
	var motion: Dictionary=main.motion_snapshot()
	var row: Dictionary={"case":state.case,"sequence_index":state.sequence,"cycle":state.cycle,"stage":stage,"rate":state.rate,"action_step_index":state.action_ticks,"nominal_action_seconds":state.action_seconds,"simulation_seconds":driver.simulated_seconds-float(state.case_start),"state":motion.state,"direction":motion.direction,"phase":motion.phase,"tier":motion.equipment_tier,"family":motion.equipment_kind,"key":-1,"timer":main.tool_action_timer,"pending":not main.pending_tool_action.is_empty(),"actual_feet":_xy(main.hero),"target_cell":_cell(state.target),"energy":game.energy,"watered":game.plot_status(state.target).watered,"modal":main.ui.modal,"focused":DisplayServer.window_is_focused(),"tool_visible":null,"secondary_active":null,"secondary_hand_active":null,"primary_grip_checked":false,"secondary_grip_checked":false,"grip_tolerance":2.0,"expected_energy":state.energy_oracle.energy,"expected_action_rest":state.energy_oracle.rest,"energy_ledger_step":state.energy_oracle.steps}
	row.pose_valid=null;row.primary_error=null;row.secondary_error=null;row.contact_error=null
	row.watering_presentation=main.watering_review_snapshot()
	row.reference_normal_idle=_normal_idle_raster(main.hero)
	if main.tool_action_timer<=0:
		_check(not row.watering_presentation.enabled and not row.watering_presentation.flow,"No watering tool or stream survives settled idle")
	if main.tool_action_timer<=0:
		var normal: Dictionary=main.art.motion_sample("hero",str(motion.state),str(motion.direction),float(motion.phase))
		if not normal.is_empty():
			var factor: float=47.0/float(normal.scale_height)
			var source: Rect2=normal.rect
			row.raster={"pipeline":"normal_locomotion_recipe_readback_metadata","feet":_xy(main.hero),"source_path":normal.path,"source_rect":[source.position.x,source.position.y,source.size.x,source.size.y],"canvas":_xy(source.size),"pivot":_xy(normal.pivot),"registration_offset":_xy(normal.get("registration_offset",Vector2.ZERO)),"body_origin":_xy((main.hero-Vector2(normal.pivot)*factor+Vector2(normal.get("registration_offset",Vector2.ZERO))*factor).round()),"body_size":_xy((source.size*factor).round()),"factor":factor,"scope":"Read-only metadata matching unchanged normal draw recipe; image remains authority for optical seam"}
	row.reference_ground_origin=_xy(state.origin)
	row.captured_ground_origin=null if main.active_work_intent.is_empty() else _xy(main.active_work_intent.origin)
	if main.tool_action_timer>0:
		var authored: Dictionary=main.semantic_action_pose("hero",main.hero,motion.vector,"watering",float(motion.phase),47,int(motion.equipment_tier),true)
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
				for command: Dictionary in pose.commands:
					if command.kind=="body" and int(command.depth)==0:
						var destination: Rect2=command.destination
						row.raster={"pipeline":"actual_semantic_prepare_commands","feet":_xy(main.hero),"source_path":command.path,"canvas":_xy(authored.sample.canvas),"pivot":_xy(authored.sample.pivot),"registration_offset":_xy(authored.sample.registration_offset),"body_origin":_xy(destination.position),"body_size":_xy(destination.size),"factor":pose.scale}
						break
		if row.key==0 or row.key==11:
			_check(not row.reference_normal_idle.is_empty(),"Canonical normal idle recipe available at bookend")
			_check(row.raster.canvas==row.reference_normal_idle.canvas and row.raster.pivot==row.reference_normal_idle.pivot and row.raster.registration_offset==row.reference_normal_idle.registration_offset,"Fixed64canvas/pivot32,60/reg0 match normal idle without per-frame offsets")
			_check(row.raster.body_origin==row.reference_normal_idle.body_origin and row.raster.body_size==row.reference_normal_idle.body_size,"Actual prepared bookend rectangle matches normal idle grid at this origin")
		_check(motion.equipment_kind=="watering" and motion.direction==state.direction and motion.equipment_tier==state.tier,"Captured action keeps family/direction/tier: "+str(state.case))
		_check(main.active_work_intent==state.intent,"Full captured work intent remains immutable: "+str(state.case))
		var shown: Dictionary=row.watering_presentation
		_check(shown.enabled and shown.valid and shown.captured_tier==state.tier and shown.sample.dataset_id==profile.actors.hero.families.watering.directions.right.dataset_id,"Same captured E body/actual mechanical material persists under current slot/tier changes")
		var expected_equipment: Dictionary=profile.equipment.watering[Motion.TIERS[int(state.tier)]].east_can02
		_check(str(shown.equipment.path)==str(expected_equipment.path) and str(shown.equipment.id)==str(expected_equipment.id),"Real captured mechanical tier resolves its own declared material PNG/id, independent of current Game.equipment")
		row.resolved_equipment_path=shown.equipment.path;row.resolved_equipment_id=shown.equipment.id
		_check(shown.flow==(float(state.action_seconds)>=.210-0.000000000001 and float(state.action_seconds)<.290-0.000000000001),"Flow is bounded to210..290ms, independent of soil validity")
		_check(Vector2(shown.landing).distance_to(Vector2(state.intent.work_point))<.001 and Vector2(shown.spout).distance_to(Vector2(shown.landing))>5.0,"Real rigid spout remains elevated, fluid lands at frozen Q25 rather than tile center")
		_check(shown.last_error.is_empty(),"No review presentation error")
	var capture_this_frame: bool=bool(state.capture) and (not state.get("seam_capture_only",false) or stage in ["idle_before","idle_after","endpoint_idle"] or int(row.key) in [0,11])
	if capture_this_frame:
		var draws_before: int=main.watering_review_draws
		var flow_draws_before: int=main.watering_review_flow_draws
		main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		row.actual_draws_before=draws_before;row.actual_draws_after=main.watering_review_draws
		row.actual_flow_draws_before=flow_draws_before;row.actual_flow_draws_after=main.watering_review_flow_draws
		if row.watering_presentation.enabled:
			_check(main.watering_review_draws>draws_before,"Actual viewport invokes normal body renderer plus review presentation")
			if row.watering_presentation.flow:_check(main.watering_review_flow_draws>flow_draws_before,"Actual graphics emits stream on flowing phase")
			else:_check(main.watering_review_flow_draws==flow_draws_before,"Actual graphics emits no stream in preparation or recovery")
		else:_check(main.watering_review_flow_draws==flow_draws_before,"Actual idle graphics has no residual water")
		_check(DisplayServer.window_is_focused() and not main._app_interrupted and not capture_focus_lost,"Capture window focus is valid, no hidden pause recovery")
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
			expected_effect=state.condition=="valid" and not bool(oracle.watered) and predicted_energy>=3.0
			if expected_effect:
				expected_cost=3.0
				predicted_energy-=3.0;predicted_rest=0.700;oracle.watered=true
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
	_check(bool(game.plot_status(state.target).watered)==bool(oracle.watered),"Per-step soil effect matches independent compatibility/previous-effect oracle: "+str(state.case))
	var row: Dictionary={"case":state.case,"cycle":state.cycle,"stage":stage,"step_index":oracle.steps,"next_frame_sequence_index":state.sequence,"dt":dt,"active":active,"simulation_seconds_before":simulation_before,"simulation_seconds_after":driver.simulated_seconds-float(state.case_start),"reference_action_seconds":oracle.action_elapsed,
		"observed_energy_before":energy_before,"observed_rest_before":rest_before,"credited_regeneration":credited_regen,"regeneration_rate":regen_rate,"expected_energy_before_contact":energy_before_contact,"expected_contact":expected_contact,"expected_effect":expected_effect,"expected_cost":expected_cost,"observed_cost":observed_cost,"expected_energy_after":predicted_energy,"observed_energy_after":game.energy,"expected_rest_after":predicted_rest,"observed_rest_after":game.action_rest,"expected_watered":oracle.watered,"observed_watered":game.plot_status(state.target).watered,"expected_total_cost":oracle.total_cost,"observed_total_cost":oracle.observed_total_cost}
	energy_steps.append(row);state.last_energy_step=row
	return row

func _action_step(state: Dictionary) -> void:
	var pending=not main.pending_tool_action.is_empty()
	var active=main.started and not main.ui.modal
	var ledger: Dictionary=_energy_step(state,"action")
	if active: state.action_ticks+=1;state.action_seconds+=driver.dt
	if pending and main.pending_tool_action.is_empty():
		state.tokens+=1
		var success=bool(game.plot_status(state.target).watered)!=bool(state.watered_before)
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
	var token_expected: int=1 if not main.pending_tool_action.is_empty() else 0
	while main.tool_action_timer>0 and int(state.action_ticks)<200:
		if frozen and int(state.action_ticks)==3:
			await driver.tap_key(KEY_4);game.equipment=(int(state.tier)+1)%4
			driver.steer(-Vector2(VECTORS[state.direction]));await driver.tap_key(KEY_SPACE)
		if frozen and float(state.action_seconds)>0.34: driver.release_all()
		await _action_step(state)
	_check(main.tool_action_timer==0 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"420ms recovery releases captured action: "+str(state.case))
	_check(float(state.action_seconds)>=DURATION-0.000000001 and float(state.action_seconds)<DURATION+driver.dt+0.000000001,"420ms endpoint finishes within one sampling quantum: "+str(state.case))
	_check(int(state.tokens)==token_before+token_expected,"Consume pending token once, never replay a previously consumed contact during recovery: "+str(state.case))
	_check(game.inventory==state.inventory_before,"Watering creates no resource/inventory reward: "+str(state.case))
	if not state.resource.is_empty(): _check(int(state.resource.hp)==20,"Incompatible stone is not affected by watering: "+str(state.case))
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
		_check(bool(game.plot_status(state.target).watered)==(condition=="valid"),"Only compatible declared cell is prepared: "+label)
		await _idle(state,0.1 if cycle==0 else 0.2)
	_check(int(state.tokens)==2 and int(state.effects)==(1 if condition=="valid" else 0),"Two swings have two tokens and exact compatible effects: "+label)
	cases.append({"id":label,"direction":direction,"tier":tier,"rate":rate,"condition":condition,"preparations":state.preparations,"fixture":state.fixture,"navigation_rate":60,"arena_region":state.region,"declared_spawn":_xy(state.spawn),"actual_feet":_xy(state.origin),"captured_cell":_cell(state.target),"cycles":2,"contact_tokens":state.tokens,"soil_effects":state.effects,"energy_after":game.energy,"expected_energy_after":state.energy_oracle.energy,"expected_total_cost":state.energy_oracle.total_cost,"observed_total_cost":state.energy_oracle.observed_total_cost,"credited_regeneration":state.energy_oracle.total_regen,"energy_ledger_steps":state.energy_oracle.steps,"capture":state.capture,"frames":state.sequence,"passed":failures.size()==failures_before})

func _guard_fractional_origins(tier: int) -> void:
	var before: int=failures.size()
	var original_offset: Vector2=arena_origin_offset
	var results: Array[Dictionary]=[]
	for offset: Vector2 in [Vector2.ZERO,Vector2(.125,.25),Vector2(.375,.4375),Vector2(.5,.5),Vector2(.875,.75),Vector2(-.125,-.25)]:
		arena_origin_offset=offset
		var label: String="guard_fraction_%s_%d"%[Motion.TIERS[tier],results.size()]
		var state: Dictionary=await _arena("right",tier,60,"valid",label)
		state.capture=capture;state.seam_capture_only=true
		await _idle(state,.1)
		var first_frame: int=frames.size()
		var idle_before: Dictionary=await _frame(state,"idle_before")
		await _begin(state);await _finish(state)
		var idle_after: Dictionary=await _frame(state,"idle_after")
		_check(state.effects==1 and state.tokens==1 and state.origin==main.hero,"Fractional fixture never changes actor origin during normalized body cycle")
		_check(idle_before.raster.body_origin==idle_after.raster.body_origin and idle_before.raster.body_size==idle_after.raster.body_size,"Same normal idle body rectangle before/after action at declared fraction")
		results.append({"id":label,"declared_initial_offset":_xy(offset),"actual_feet":_xy(state.origin),"first_observation":first_frame,"last_observation":frames.size()-1,"idle_before":idle_before,"idle_after":idle_after,"one_water_effect":state.effects,"scope":"Declared initial arena offset, then60Hzrealwalk. Sparse original before/K0/K11/after capture, no source/art/actor offset or resampling by phase."})
	arena_origin_offset=original_offset
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"six_fractional_origins_normal_idle_bookends","origins":results,"passed":before==failures.size()})

func _guard_frozen(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("right",tier,60,"valid","guard_frozen_"+Motion.TIERS[tier])
	state.capture=false;await _begin(state);var intent: Dictionary=main.active_work_intent.duplicate(true)
	await _finish(state,true)
	_check(int(state.effects)==1 and is_equal_approx(game.energy,91.0),"Slot/tier/facing/spam preserve committed effect and cost")
	_check(game.equipment==(tier+1)%4 and main.tool==3,"Post-capture slot/tier input affects next action only")
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"frozen_slot_tier_facing_repeat_press","captured_intent":intent,"passed":before==failures.size()})

func _guard_pause(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("right",tier,60,"valid","guard_pause_"+Motion.TIERS[tier])
	state.capture=false;await _begin(state)
	for tick: int in range(5): await _action_step(state)
	await driver.tap_key(KEY_ESCAPE)
	var timer: float=main.tool_action_timer;var phase: float=main.motion_snapshot().phase
	for tick: int in range(20): _energy_step(state,"paused")
	_check(main.ui.modal and main.tool_action_timer==timer and main.motion_snapshot().phase==phase,"Pause freezes body/tool clock and pending effect")
	_check(not game.plot_status(state.target).watered and is_equal_approx(game.energy,94.0),"Paused windup cannot affect soil or charge energy")
	_check(await driver.activate_button("Continuar"),"Resume through actual pause-menu input")
	await _finish(state);_check(int(state.effects)==1,"Resumed action has one effect")
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"pause_freezes_then_resumes","timer":timer,"phase":phase,"passed":before==failures.size()})

func _guard_pause_flow(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("right",tier,60,"valid","guard_pause_flow_"+Motion.TIERS[tier])
	state.capture=false;await _begin(state)
	for tick: int in range(14):await _action_step(state)
	var flowing: Dictionary=main.watering_review_snapshot()
	_check(flowing.flow and state.effects==1,"Pause-in-flow starts after one real water contact")
	await driver.tap_key(KEY_ESCAPE)
	var timer: float=main.tool_action_timer
	for tick: int in range(20):_energy_step(state,"paused_flow")
	var frozen: Dictionary=main.watering_review_snapshot()
	_check(main.ui.modal and main.tool_action_timer==timer and frozen.flow and flowing.segments==frozen.segments,"Pause freezes droplet pattern, body phase, captured spout and landing")
	_check(await driver.activate_button("Continuar"),"Actual pause menu resumes flowing recovery")
	await _finish(state)
	_check(state.effects==1 and state.tokens==1 and is_equal_approx(float(state.energy_oracle.total_cost),3.0),"Resuming flow never duplicates soil event or charge")
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"pause_during_flow_freezes_pattern","before":flowing,"after":frozen,"passed":before==failures.size()})

func _guard_cancel_map(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("right",tier,60,"valid","guard_map_cancel_"+Motion.TIERS[tier])
	state.capture=false;await _begin(state)
	for tick: int in range(5):await _action_step(state)
	var untouched: Dictionary=game.plots.duplicate(true)
	main.set_region("forest",Grid.center(Vector2i(18,15)),false)
	_check(main.tool_action_timer==0 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"Normal region API cancels pending watering state")
	_check(not main.watering_review_snapshot().enabled and not main.watering_review_snapshot().flow,"Map cancellation clears all water presentation immediately")
	state.energy_oracle.pending=false # Independent expectation from explicit cancellation, not from a runtime damage helper.
	driver.dt=1.0/60.0
	for tick: int in range(30):_energy_step(state,"map_cancelled")
	_check(game.plots==untouched and float(state.energy_oracle.total_cost)==0 and is_equal_approx(float(game.energy),float(state.energy_oracle.energy)),"Map cancellation before210ms never charges or commits delayed water; normal regen is independently credited")
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"normal_map_API_cancels_before_contact","scope":"API cancellation guard, not physical portal discoverability", "passed":before==failures.size()})

func _guard_no_energy(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("right",tier,60,"valid","guard_no_energy_"+Motion.TIERS[tier],false,0)
	state.capture=false;await _begin(state);await _finish(state)
	_check(int(state.effects)==0 and not game.plot_status(state.target).watered and game.energy==0,"Free gesture with no energy has no effect or negative charge")
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"no_energy_free_gesture","passed":before==failures.size()})

func _guard_boundaries(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("right",tier,60,"valid","guard_literal_boundaries_"+Motion.TIERS[tier])
	state.capture=false;await _begin(state)
	driver.dt=0.209999;await _action_step(state)
	_check(not main.pending_tool_action.is_empty() and not game.plot_status(state.target).watered,"Literal209999us is before contact")
	driver.dt=0.000001;await _action_step(state)
	_check(main.pending_tool_action.is_empty() and game.plot_status(state.target).watered,"Literal210000us commits contact once")
	driver.dt=0.079999;await _action_step(state)
	_check(main.watering_review_snapshot().flow,"Literal289999us still emits water from rigid spout")
	driver.dt=0.000001;await _action_step(state)
	_check(not main.watering_review_snapshot().flow,"Literal290000us stops presentation without replaying soil effect")
	driver.dt=0.129999;await _action_step(state)
	_check(main.tool_action_timer>0,"Literal419999us remains active")
	driver.dt=0.000001;await _action_step(state)
	_check(main.tool_action_timer==0 and main.motion_snapshot().equipment_kind=="","Literal420000us releases to ordinary idle selection")
	_check(int(state.tokens)==1 and int(state.effects)==1 and game.energy==91,"Literal boundaries do not duplicate pending token/effect/cost")
	driver.dt=1.0/60.0
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"literal210ms420ms_and_no_wrap","passed":before==failures.size()})

func _guard_cancel_title(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("right",tier,60,"valid","guard_title_cancel_"+Motion.TIERS[tier])
	state.capture=false;await _begin(state)
	for tick: int in range(5): await _action_step(state)
	await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Menu principal"),"Cancel via actual pause-to-title input")
	for tick: int in range(ceili(0.6/driver.dt)): _energy_step(state,"title_cancelled")
	await driver.settle(2)
	_check(not main.started and main.tool_action_timer==0 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"Title cancels pending watering and clears captured state")
	_check(not game.plot_status(state.target).watered and game.energy==94,"Cancelled before210ms never affects soil or charges later")
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"pause_to_title_cancel","passed":before==failures.size()})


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

func _guard_save_reload(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("right",tier,60,"valid","guard_save_reload_"+Motion.TIERS[tier])
	state.capture=false;await _begin(state);await _finish(state)
	_check(state.effects==1 and game.plot_status(state.target).watered and game.energy==91,"Save guard starts after exactly one real watering effect/cost")
	var expected_inventory: Dictionary=game.inventory.duplicate(true)
	var expected_plots: Dictionary=game.plots.duplicate(true)
	var expected_energy: float=game.energy
	var expected_tier: int=game.equipment
	var expected_region: String=game.region
	var expected_position: Vector2=game.player_pos
	_check(not game.save_override.is_empty() and game.save_override.begins_with(directory+"/"),"Save guard is confined to this run's private progress directory")
	_check(game.save_game(),"Normal save boundary writes the own isolated watering effect")
	_check(FileAccess.file_exists(game.save_override),"Private progress exists after successful save")
	var saved_sha: String=FileAccess.get_sha256(game.save_override)
	game.new_game()
	_check(game.load_game(),"Normal load boundary restores the own isolated watering effect")
	_check(_same_saved_value(expected_inventory,game.inventory),"Roundtrip preserves every inventory key and exact numeric count")
	_check(_same_saved_value(expected_plots,game.plots),"Roundtrip preserves every soil key/field/type and exact numeric age")
	_check(game.energy==expected_energy and game.equipment==expected_tier,"Roundtrip preserves exact energy and equipment tier after actual captured E material effect")
	var restored_types: Dictionary={"inventory_before":_saved_types(expected_inventory),"inventory_after":_saved_types(game.inventory),"plots_before":_saved_types(expected_plots),"plots_after":_saved_types(game.plots)}
	_check(game.region==expected_region and game.player_pos==expected_position,"Roundtrip preserves the recorded world position and region")
	_check(main.tool_action_timer==0 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"Settled watering has no active action to replay after progress reload")
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"private_save_load_after_real_effect","save_sha256":saved_sha,"saved_energy":expected_energy,"saved_tier":expected_tier,"storage_types":restored_types,"passed":before==failures.size()})
