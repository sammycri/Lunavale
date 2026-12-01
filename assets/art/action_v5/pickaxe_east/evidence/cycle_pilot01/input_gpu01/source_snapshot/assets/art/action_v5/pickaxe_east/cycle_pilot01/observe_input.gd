extends SceneTree
# Actual Main._draw inherited; no alternate draw/phase/body socket assignment.
const HERE="res://assets/art/action_v5/pickaxe_east/cycle_pilot01/"
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Proposal=preload("res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd")
const METADATA={"stone":"res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot02/geometry_candidates/stone_01.json","copper":"res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/candidate_geometry.json","iron":"res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot03b/geometry_candidate/candidate_geometry.json","crystal":"res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot04b/geometry_candidate/candidate_geometry.json"}
var main: Node
var game: Node
var driver: RefCounted
var capture:=false
var out:=HERE+"evidence/input_headless01/"
var checks:=0
var failures: Array=[]
var observations: Array=[]
var frames: Array=[]
var imports: Array=[]
var routes: Array=[]
var sources_before: Dictionary={}
var raw_profiles: Dictionary={}
var slot: String
var case_label:=""
var frame_index:=0
var diagnostic: Label

func _initialize() -> void:_run.call_deferred()
func check(value: bool,message: String) -> void:
	checks+=1
	if not value:failures.append(message)

func source_hashes(snapshot: bool) -> Dictionary:
	var paths: Array=JSON.parse_string(FileAccess.get_file_as_string(HERE+"observed_paths.json"))
	paths.append_array([HERE+"observe_input.gd",HERE+"probe_main.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://scripts/game_state.gd","res://scripts/world.gd","res://scripts/action_definitions.gd","res://scripts/tool_action_rules.gd","res://scripts/visual_space.gd"])
	for kind: String in METADATA:paths.append(METADATA[kind]);paths.append(str(raw_profiles[kind].path))
	var result: Dictionary={}
	for path: String in paths:
		check(FileAccess.file_exists(path),"Observed source exists: "+path)
		result[path]=FileAccess.get_sha256(path)
		if snapshot:
			var dest:=out+"source_snapshot/"+path.trim_prefix("res://")
			DirAccess.make_dir_recursive_absolute(dest.get_base_dir());DirAccess.copy_absolute(path,dest)
	return result

func advance(seconds: float,record: bool=false) -> void:
	for i: int in ceili(seconds/driver.dt):
		var before: Vector2=main.hero;driver.step()
		if main.hero!=before:routes.append({"case":case_label,"step":driver.frame_count,"from":before,"to":main.hero,"held":driver.held.keys()})
		if record and i%2==1:await record_frame()
		elif i%60==0:await process_frame

func motion_record() -> Dictionary:
	var motion: Dictionary=main.motion_snapshot();var row: Dictionary={"case":case_label,"update":driver.frame_count,"simulated_seconds":driver.simulated_seconds,"position":main.hero,"motion":motion,"timer":main.tool_action_timer,"contact_elapsed":main.mining_stroke_contact_elapsed,"effects":main.effect_records.size(),"energy":game.energy,"pending":not main.pending_tool_action.is_empty(),"stroke_active":not main.active_mining_stroke.is_empty()}
	if motion.equipment_kind=="pickaxe" and not main.active_mining_stroke.is_empty():
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.RIGHT,"pickaxe",float(motion.phase),47,0,true)
		check(not pose.is_empty(),"Real snapshot binds body during "+case_label)
		if not pose.is_empty():
			var prepared: Dictionary=main.SemanticRendererScript.prepare(pose.sample,pose.equipment,main.hero,47)
			check(prepared.valid,"Real snapshot Renderer accepts "+case_label)
			row.body_frame=pose.sample.frame;row.secondary_active=pose.sample.sockets.secondary_active
			if prepared.valid:row.primary_error=prepared.primary_error;row.secondary_error=prepared.secondary_error;row.working_edge=prepared.working_edge
	return row

func record_frame() -> void:
	var row:=motion_record();row.frame=frame_index
	if capture:
		diagnostic.text="E h3 / "+case_label+" / input60Hzâ†’30fps / 39 poses / chÃ£o atual de fazenda (contexto)"
		main.queue_redraw();main.world.queue_redraw()
		await process_frame;await RenderingServer.frame_post_draw
		check(DisplayServer.window_is_focused(),"GPU focused frame "+str(frame_index))
		var image:=root.get_texture().get_image();var point: Vector2=root.get_canvas_transform()*main.hero
		row.hero_screen=point;row.crop_rect=Rect2i(Vector2i(point.round())-Vector2i(48,70),Vector2i(96,96))
		image.save_png(out+"frames/%04d.png"%frame_index)
	frames.append(row);frame_index+=1

func setup_fixture(label: String) -> Dictionary:
	driver.release_all();main.ui.close();game.new_game();case_label=label
	# Exactly one declared remote spawn per case. No assignment after this.
	main.set_region("farm",Vector2(700.25,696),false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.npc_states.clear();main.world.bounds=Vector2(1280,960)
	# Current farm terrain remains the actual World renderer; no replacementfloor.
	main.mining_stroke_review_profile=Proposal.profile();main.effect_records.clear();main.semantic_motion_preview=true
	var ore: Dictionary={"id":"E h3_cycle02_"+label,"kind":"copper","pos":Vector2(800,700),"hp":4}
	main.world.resources.append(ore);main.art.prepare_actors(["hero"]);main.update_camera(0,true)
	observations.append({"event":"calibration","case":label,"spawn":main.hero,"ore":ore.duplicate(true),"terrain":"Current normal farm terrain; isolated objects fixture, no new floorart or dungeonacceptance."})
	return ore

func natural_approach() -> void:
	driver.press_key(KEY_D);var still:=0
	for i: int in range(220):
		var before: Vector2=main.hero;driver.step()
		routes.append({"case":case_label,"step":driver.frame_count,"from":before,"to":main.hero,"held":driver.held.keys()})
		still=still+1 if main.hero==before else 0
		if still>=16:break
	driver.release_all();await advance(.1)
	check(still>=16,"Natural keyboard approach stops on honest base")
	check(main.facing==Vector2.RIGHT and main.world.walkable(main.hero),"Natural position/facing valid")

func strike(ore: Dictionary,expected_hit: bool,label: String) -> void:
	case_label=label;var before_hp: int=ore.hp;var before_energy: float=game.energy;var before_effects: int=main.effect_records.size();var origin: Vector2=main.hero
	await record_frame()
	driver.press_key(KEY_SPACE);await process_frame
	check(main.tool_action_timer>0 and main.pending_tool_action.has("stroke"),"Space captures actual E h3 action: "+label)
	check(not main.pending_tool_action.has("resource_id"),"Free stroke no target binding: "+label)
	await record_frame();driver.release_key(KEY_SPACE)
	await advance(1.0,true)
	check(main.hero==origin,"Actor fixed during action: "+label)
	check(ore.hp==before_hp-(1 if expected_hit else 0),"Observed HP agrees: "+label)
	check(main.effect_records.size()==before_effects+(1 if expected_hit else 0),"Observed callbacks agree: "+label)
	if expected_hit and main.effect_records.size()==before_effects+1:
		var receipt: Dictionary=main.effect_records[-1]
		check(receipt.pending_consumed and receipt.success,"Consumed before successful callback: "+label)
		check(absf(float(receipt.energy_before_callback)-float(receipt.energy_after_callback)-4.0)<.0001,"Actual callback spends4energy: "+label)
	check(main.tool_action_timer<=0 and main.active_mining_stroke.is_empty() and main.pending_tool_action.is_empty(),"Actual return reaches idle and clears action: "+label)
	check(main.motion_snapshot().equipment_kind.is_empty(),"Snapshot idle after return: "+label)
	observations.append({"event":"strike","case":label,"origin":origin,"hp_before":before_hp,"hp_after":ore.hp,"energy_before":before_energy,"energy_after":game.energy,"effects":main.effect_records.slice(before_effects),"expected_hit":expected_hit})

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture":capture=true
		if arg.begins_with("--evidence-root="):out=arg.trim_prefix("--evidence-root=").trim_suffix("/")+"/"
	if FileAccess.file_exists(out+"result.json"):push_error("Historical output exists; choose new evidence-root");quit(1);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires real GPUwindow");quit(1);return
	DirAccess.make_dir_recursive_absolute(out+"frames")
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	for kind: String in METADATA:raw_profiles[kind]=JSON.parse_string(FileAccess.get_file_as_string(METADATA[kind]))
	var installed:=Geometry.configure_profiles(raw_profiles);check(installed.valid,"Four exact candidate profiles compile in memory")
	var old_semantic:=Semantic._manifest.duplicate(true);var old_loaded:=Semantic._loaded
	Semantic._manifest=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"));Semantic._loaded=true
	# Native imported Texture2D only. No Image.load or injected ArtLibrary cache.
	for path: String in Semantic.paths("hero"):
		var exists:=ResourceLoader.exists(path,"Texture2D");var texture: Texture2D=load(path) if exists else null
		check(exists and texture!=null,"Imported native source loads: "+path)
		if texture!=null:
			var expected:=Vector2(40,56) if path.ends_with("pickaxe_starter_east.png") else Vector2(64,64)
			check(texture.get_size()==expected,"Native imported canvas: "+path)
			imports.append({"path":path,"resource_path":texture.resource_path,"size":texture.get_size()})
	if not failures.is_empty():
		var early:=FileAccess.open(out+"native_preflight_failed.json",FileAccess.WRITE);early.store_string(JSON.stringify({"checks":checks,"failures":failures,"imports":imports},"\t"));early.close();Semantic._manifest=old_semantic;Semantic._loaded=old_loaded;quit(1);return
	sources_before=source_hashes(capture)
	game=root.get_node("Game");slot="user://qa_east_cycle01_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()];DirAccess.make_dir_recursive_absolute(slot);game.save_override=slot+"/state.json"
	main=load(HERE+"probe_main.gd").new();main.mineral_profile_fixture=true;main.semantic_motion_preview=true;root.add_child(main);main.set_process(false)
	driver=Driver.new(main,1.0/60.0);main.new_game();main.ui.close();main.music.set_volume(0)
	var layer:=CanvasLayer.new();layer.layer=100;root.add_child(layer);diagnostic=Label.new();diagnostic.position=Vector2(15,512);diagnostic.add_theme_font_size_override("font_size",13);layer.add_child(diagnostic)
	if capture:DisplayServer.window_move_to_foreground();await process_frame
	var ore:=setup_fixture("natural");await driver.tap_key(KEY_4);check(main.tool==3,"Keyboard4 selects pickaxe")
	await natural_approach();await strike(ore,true,"natural_hit01");await strike(ore,true,"natural_hit02_after_idle")
	ore=setup_fixture("empty");await driver.tap_key(KEY_4);driver.press_key(KEY_D);await advance(.2);driver.release_all();await advance(.1)
	check(main.facing==Vector2.RIGHT,"Empty case obtains E facing through real keyboard walk")
	await strike(ore,false,"empty_full_prefix")
	check(main.semantic_render_errors.is_empty(),"Actual Main.draw_character reports no semantic rendering errors")
	for message: String in driver.failures:check(false,"Driver: "+message)
	var after:=source_hashes(false);check(sources_before==after,"Normal and candidate sources stable")
	var trace: Array=driver.trace.duplicate(true);var events: int=driver.event_count;var updates: int=driver.frame_count
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null;check(teardown.released,"Main/audio released")
	layer.queue_free();Semantic._manifest=old_semantic;Semantic._loaded=old_loaded;game.save_override=""
	for path: String in DirAccess.get_files_at(slot):DirAccess.remove_absolute(slot+"/"+path)
	DirAccess.remove_absolute(slot)
	var file:=FileAccess.open(out+"result.json",FileAccess.WRITE);file.store_string(JSON.stringify({"scope":"Actual Main inherited draw/normal keyboard input, complete39bodycell E h3 optin in memory, naturalcopper03b twohits plus oneemptyfullprefix. Native importedPNG ArtLibrary real, no injectedPNGcache. Not fullartapproval or dungeoncomposition.","checks":checks,"failures":failures,"capture":capture,"updates60Hz":updates,"inputevents":events,"frames":frames,"observations":observations,"routes":routes,"drivertrace":trace,"native_imports":imports,"sources_before":sources_before,"sources_after":after,"sources_stable":sources_before==after,"teardown":teardown,"personal_save_accessed":false,"included":0,"usd":0},"\t")+"\n");file.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": E h3 actual input "+str(checks)+"checks "+str(frame_index)+"frames; artreview pending")
	quit(0 if failures.is_empty() else 1)
