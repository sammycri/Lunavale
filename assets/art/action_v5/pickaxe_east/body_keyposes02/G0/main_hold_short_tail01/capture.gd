extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_east/body_keyposes02/G0/main_hold_short_tail01/"
const SOURCE="res://assets/art/action_v5/pickaxe_east/body_keyposes02/G0/revision01/"
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Profile=preload("res://assets/art/action_v5/pickaxe_east/body_keyposes02/trajectory_proposal02/profile.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const CONTEXTS=["clean","ore_front","ore_behind"]
const FEET=Vector2(700.25,696.25)
var capture:=false
var out:=HERE+"evidence/headless01/"
var checks:=0
var failures: Array[String]=[]
var rows: Array[Dictionary]=[]
var frames: Array[Dictionary]=[]
var imports: Array[Dictionary]=[]
var paths: Array[String]=[]
var before: Dictionary={}
var main: Node
var game: Node
var diagnostic: Label
var old_manifest: Dictionary={}
var old_loaded:=false
var old_save_override:=""
var slot:=""

func _initialize() -> void:_run.call_deferred()
func check(value: bool,message: String) -> void:
	checks+=1
	if not value:failures.append(message)

func hashes(snapshot: bool=false) -> Dictionary:
	var result: Dictionary={}
	for path: String in paths:
		check(FileAccess.file_exists(path),"Observed source exists: "+path)
		if not FileAccess.file_exists(path):continue
		result[path]=FileAccess.get_sha256(path)
		if snapshot:
			var destination:=out+"source_snapshot/"+path.trim_prefix("res://")
			DirAccess.make_dir_recursive_absolute(destination.get_base_dir())
			check(DirAccess.copy_absolute(path,destination)==OK,"Snapshot copied: "+path)
			check(FileAccess.get_sha256(destination)==result[path],"Snapshot bytes match source: "+path)
	return result

func collect_sources() -> void:
	for name: String in DirAccess.get_files_at("res://scripts/"):
		if name.ends_with(".gd"):paths.append("res://scripts/"+name)
	paths.append_array([HERE+"capture.gd",HERE+"probe_main.gd",HERE+"prepare_harness.py",HERE+"prepare_fixture.py",HERE+"fixture.json",HERE+"README.md",HERE+"ledger.json","res://tests/scene_shutdown.gd","res://project.godot",Profile.FIXTURE,"res://assets/art/action_v5/pickaxe_east/body_keyposes02/trajectory_proposal02/profile.gd",SOURCE+"handoff_index.json",Semantic.MANIFEST_PATH,"res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json",str(main.ProductionKitScript.PATH)])
	var frozen: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"handoff_index.json"))
	for entry: Dictionary in frozen.files:paths.append(SOURCE+str(entry.path))
	for path: String in Semantic.paths("hero"):paths.append(path)
	for path: String in main.art.textures:
		if path.begins_with("res://") and FileAccess.file_exists(path):paths.append(path)
	for kind: String in ["stone","copper","iron","crystal"]:
		var mineral: Dictionary=main.ProductionKitScript.mineral_result(kind)
		check(mineral.success,"Production mineral reference exists: "+kind)
		if mineral.success:paths.append(str(mineral.path))
		var profile: Dictionary=main.ResourceGeometry.render_profile(kind)
		if not profile.is_empty():paths.append(str(profile.source))
	for entry: Dictionary in imports:
		paths.append(str(entry.import_metadata));paths.append(str(entry.imported_resource))
	paths.append_array(["res://assets/art/action_v5/equipment/pickaxe_short_tail01/provenance.json","res://assets/art/action_v5/pickaxe_tail_revision01/index.json","res://assets/art/action_v5/pickaxe_tail_independent01/index.json"])
	var unique: Dictionary={}
	for path: String in paths:unique[path]=true
	paths.assign(unique.keys());paths.sort()

func context(name: String) -> void:
	main.cancel_tool_action();main.world.resources.clear()
	if name!="clean":
		main.world.resources.append({"id":"G0_static_context_"+name,"kind":"copper","pos":FEET+Vector2(20,6 if name=="ore_front" else -8),"hp":4})
	main.facing=Vector2.RIGHT;main.tool=3;game.equipment=0
	var sequence: int=main.work_sequence
	var energy: float=game.energy
	check(main.begin_free_tool_action(3),"Actual transactional Main free action starts: "+name)
	check(main.work_sequence==sequence+1 and main.tool_action=="hero_pickaxe","Action/sequence came from actual begin")
	check(main.active_mining_visual!=null,"Main committed a real MiningVisual holder")
	if main.active_mining_visual==null:return
	var committed: Dictionary=main.active_mining_visual.stroke_snapshot()
	check(main.active_mining_stroke==committed and main.pending_tool_action.get("stroke")==committed,"Visual, active stroke and pending effect share the bound snapshot values")
	check(committed.origin==FEET and committed.heading==Vector2.RIGHT,"Stroke origin/facing captured without moving actor")
	check(committed.tool.path=="res://assets/art/action_v5/equipment/pickaxe_short_tail01/east.png","Tier0 binds the curated short-tail east PNG")
	check(committed.get("profile_tool_path")==Profile.profile().directions["0"].tool.path,"Literal profile representative path is provenance only, not the captured tool source")
	check(committed.revision==Profile.profile().revision and committed.keys==Profile.profile().directions["0"].keys,"E proposal02 physical keys are literal, not a new G0 physical path")
	check(main.action_equipment_tier==0 and main.active_work_intent.tier==0,"Actual captured tier is exactly starter")
	check(game.energy==energy,"Beginning and selecting a static hold do not spend energy")
	diagnostic.text="E / G0 / "+name+" / STATIC ENDPOINT phase=.433\nReal Main capture / canonical endpoint / no clock or contact proof"
	main.queue_redraw();main.world.queue_redraw()

func observe(name: String) -> void:
	if main.active_mining_visual==null:return
	var motion: Dictionary=main.motion_snapshot()
	var original: Dictionary=main.original_motion_snapshot.duplicate(true)
	var original_other:=original.duplicate(true);original_other.erase("phase")
	var selected_other:=motion.duplicate(true);selected_other.erase("phase")
	check(selected_other==original_other,"Static probe changes only phase of super.motion_snapshot")
	check(float(motion.phase)==.433,"Probe explicitly selects G0 .433, not timer/cadence")
	check(motion.equipment_kind=="pickaxe" and motion.direction=="right" and int(motion.equipment_tier)==0,"Nonphase motion fields remain the real Main action")
	var pose: Dictionary=main.semantic_action_pose("hero",FEET,Vector2.RIGHT,"pickaxe",.433,47,0,true)
	check(not pose.is_empty(),"Actual Main resolves G0 through committed MiningVisual")
	if pose.is_empty():return
	check(pose.get("source_mode")=="canonical_stroke","Selected endpoint uses canonical active transform")
	check(pose.sample.sockets.primary_hand==Vector2(29,39) and pose.sample.sockets.secondary_hand==Vector2(36,37) and pose.sample.sockets.secondary_active,"Only real measured G0 skin pixels certify the palms")
	check(pose.sample.registration_offset==Vector2.ZERO,"Literal E registration remains0,0")
	var expected: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json")).actors.hero.families.pickaxe.directions.right.frames[3]
	check(pose.sample.tool.origin==Vector2(expected.tool.origin[0],expected.tool.origin[1]),"Native origin is the one fixed bindZERO value, not a feet-dependent authoring adjustment")
	check(pose.sample.tool.origin!=pose.sample.sockets.primary_hand,"Canonical tool origin is not falsely promoted to the measured palm")
	check(pose.sample.tool.view_id=="canonical_east","G0 resolves the canonical split of the literal E PNG")
	check(pose.equipment.path=="res://assets/art/action_v5/equipment/pickaxe_short_tail01/east.png","Canonical view is the captured curated short-tail source")
	check(Vector2(expected.tool.origin[0],expected.tool.origin[1])==Vector2(28.765583038330078,38.648582458496094),"G0 native authored origin remains the accepted fixed bindZERO value")
	var prepared:=Renderer.prepare(pose.sample,pose.equipment,FEET,47)
	check(prepared.valid,"Existing compositor accepts selected static G0")
	if not prepared.valid:return
	check(prepared.primary_error<=2 and prepared.secondary_error<=2,"Both actual palms satisfy the unchanged2px guard")
	var commands:=Renderer.resolve_commands(prepared.commands,Callable(main.art,"motion_texture"))
	check(commands.size()==prepared.commands.size(),"Native imported Texture2D sources resolve atomically")
	var depths: Array=[]
	for command: Dictionary in commands:
		depths.append(int(command.depth))
		if command.kind=="body" and int(command.depth)>0:check(command.path==SOURCE+"hands_front.png","Only the exact cuff/palm subset has foreground body depth")
	check(depths==[-10,-1,0,10,20],"Tail/core/arms/front-tool/palms preserve the authored hierarchy")
	var partition: Dictionary=main.semantic_mining_layers(motion)
	# Record native preview/world partition only; never inject a contact receipt.
	var resource_rows: Array=[]
	for resource: Dictionary in main.world.resources:
		var sort_y: float=main.ResourceGeometry.sort_position(resource).y
		check((sort_y>FEET.y)==(name=="ore_front"),"Actual resource sort plane matches context")
		resource_rows.append({"id":resource.id,"position":[float(resource.pos.x),float(resource.pos.y)],"sort_y":sort_y,"hp":resource.hp})
	rows.append({"key":"G0","context":name,"original_Main_motion_phase":main.original_motion_phase,"selected_static_phase":motion.phase,
		"original_motion_snapshot":original,"only_phase_replaced":selected_other==original_other,"source_mode":pose.source_mode,"hero":[float(FEET.x),float(FEET.y)],
		"canvas":pose.sample.canvas,"pivot":pose.sample.pivot,"registration":pose.sample.registration_offset,
		"primary_real":[29,39],"secondary_real":[36,37],"secondary_active":true,"primary_error":prepared.primary_error,"secondary_error":prepared.secondary_error,
		"view":pose.sample.tool.view_id,"fixed_native_tool_origin":[float(pose.sample.tool.origin.x),float(pose.sample.tool.origin.y)],"tool_rotation":pose.sample.tool.rotation,
		"visual_edge_diagnostic_only":[float(pose.visual_edge.x),float(pose.visual_edge.y)],"world_split":not partition.is_empty(),"commands":prepared.commands,
		"native_preview_from_Main":main.active_mining_contact.duplicate(true),"synthetic_contact_injected":false,"resources":resource_rows,
		"pending_kind":main.pending_tool_action.get("kind"),"sequence":main.work_sequence,"captured_stroke":main.active_mining_stroke.duplicate(true)})

func frame(name: String,index: int) -> void:
	main.queue_redraw();main.world.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	check(DisplayServer.window_is_focused(),"Foreground capture has focus")
	var image:=root.get_texture().get_image()
	var point: Vector2=root.get_canvas_transform()*FEET
	var crop:=Rect2i(Vector2i(point.round())-Vector2i(56,82),Vector2i(112,112))
	check(Rect2i(Vector2i.ZERO,image.get_size()).encloses(crop),"Fixed pose/context crop fits viewport")
	check(image.save_png(out+"frames/%04d.png"%index)==OK,"Static frame saved")
	if index%15==0:check(image.get_region(crop).save_png(out+"stills/G0_"+name+"_1x.png")==OK,"Context still saved")
	frames.append({"frame":index,"key":"G0","context":name,"selected_phase":main.motion_snapshot().phase,"original_clock_phase":main.original_motion_phase,"hero_screen":point,"crop_rect":crop})

func finish() -> void:
	var after:=hashes()
	check(before==after,"All observed source bytes stable")
	check(main.semantic_render_errors.is_empty(),"No semantic rendering fallback/error")
	if capture:check(main.render_calls>0 and main.world_layer_calls>0,"Actual inherited Main draw and world ordering executed")
	var render_count: int=main.render_calls
	var world_count: int=main.world_layer_calls
	main.cancel_tool_action()
	check(main.active_mining_visual==null,"Explicit cancel clears the static action's capture")
	Semantic._manifest=old_manifest;Semantic._loaded=old_loaded
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	check(teardown.released,"Main teardown releases scene/audio")
	game.save_override=old_save_override
	for name: String in DirAccess.get_files_at(slot):DirAccess.remove_absolute(slot+"/"+name)
	DirAccess.remove_absolute(slot)
	var result:=FileAccess.open(out+"result.json",FileAccess.WRITE)
	result.store_string(JSON.stringify({"scope":"G0 canonical static .433 short-tail selector only through actual Main transaction/native compositor/world ordering. C1 sentinel0 and exact bridge.39/.40 are capture-only. No clock/input/contact/transition/animation/interval/cycle/publication proof.","checks":checks,"failures":failures,"okay":failures.is_empty(),"observations":rows,"frames":frames,"imports":imports,"sources_before":before,"sources_after":after,"sources_stable":before==after,"source_count":paths.size(),"draw_calls":render_count,"world_layer_calls":world_count,"teardown":teardown,"save_slot":slot,"personal_save_accessed":false,"included":0,"usd":0,"static_holds_only":true,"encoding_fps":30},"\t",true,true));result.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d G0 canonical static checks; %d Main static frames; %d sources"%[checks,frames.size(),paths.size()])
	quit(0 if failures.is_empty() else 1)

func _run() -> void:
	if not "--coordination-released" in OS.get_cmdline_user_args():
		push_error("Prepared only: await static QA and coordination release before any Godot run");quit(1);return
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture":capture=true
		if argument.begins_with("--evidence-root="):out=argument.trim_prefix("--evidence-root=").trim_suffix("/")+"/"
	if FileAccess.file_exists(out+"result.json") or FileAccess.file_exists(out+"preflight_failure.json"):push_error("Preserve historical result; select a new evidence-root");quit(1);return
	DirAccess.make_dir_recursive_absolute(out+"frames");DirAccess.make_dir_recursive_absolute(out+"stills")
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	check(not capture or DisplayServer.get_name()!="headless","GPU capture requires actual window")
	Semantic.reload();old_manifest=Semantic._manifest.duplicate(true);old_loaded=Semantic._loaded
	Semantic._manifest=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"));Semantic._loaded=true
	for path: String in Semantic.paths("hero"):
		var exists:=ResourceLoader.exists(path,"Texture2D")
		var texture: Texture2D=load(path) if exists else null
		check(exists and texture!=null,"Native Texture2D source imports: "+path)
		var metadata:=path+".import"
		check(FileAccess.file_exists(metadata),"Native import metadata exists: "+path)
		var config:=ConfigFile.new()
		var imported_path:=""
		if FileAccess.file_exists(metadata) and config.load(metadata)==OK:imported_path=str(config.get_value("remap","path",""))
		check(not imported_path.is_empty() and FileAccess.file_exists(imported_path),"Native imported resource exists: "+path)
		if texture!=null:imports.append({"path":path,"native_resource":texture.resource_path,"size":texture.get_size(),"import_metadata":metadata,"import_metadata_sha256":FileAccess.get_sha256(metadata),"imported_resource":imported_path,"imported_resource_sha256":FileAccess.get_sha256(imported_path) if not imported_path.is_empty() else ""})
	if not failures.is_empty():
		Semantic._manifest=old_manifest;Semantic._loaded=old_loaded
		var early:=FileAccess.open(out+"preflight_failure.json",FileAccess.WRITE);early.store_string(JSON.stringify({"checks":checks,"failures":failures,"imports":imports},"\t"));early.close();quit(1);return
	game=root.get_node("Game");old_save_override=game.save_override
	slot="user://G0_static_endpoint_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(slot);game.save_override=slot+"/state.json"
	main=load(HERE+"probe_main.gd").new();main.semantic_motion_preview=true;root.add_child(main)
	main.set_process(false);main.set_process_input(false);main.set_process_unhandled_input(false)
	main.new_game();main.ui.close();main.ui.hud.hide();main.music.set_volume(0)
	main.set_region("farm",FEET,false)
	for field: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(field).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.npc_states.clear();game.pet=false
	main.tool=3;main.mining_stroke_review_profile=Profile.profile();main.update_camera(0,true)
	var layer:=CanvasLayer.new();layer.layer=30;root.add_child(layer)
	diagnostic=Label.new();diagnostic.position=Vector2(15,12);diagnostic.add_theme_font_size_override("font_size",14);layer.add_child(diagnostic)
	collect_sources();before=hashes(capture)
	check(FileAccess.get_sha256("res://assets/art/action_v5/equipment/pickaxe_short_tail01/east.png") == "744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215","Reviewed curated short-tail bytes remain literal")
	check(FileAccess.get_sha256(SOURCE+"handoff_index.json")=="f2f6b6498ea731c7ccdb283cd50fffb01a18458fb9c1cf2c3d8b599b42f9e291","Closed G0 source index remains literal")
	check(FileAccess.get_sha256("res://project.godot")=="5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06","User project.godot preserved")
	if not failures.is_empty():await finish();return
	var index:=0
	if capture:DisplayServer.window_move_to_foreground();await process_frame
	for name: String in CONTEXTS:
		context(name)
		if not failures.is_empty():break
		observe(name)
		if not failures.is_empty():break
		var energy: float=game.energy
		var holder: RefCounted=main.active_mining_visual
		var pending: Dictionary=main.pending_tool_action.duplicate(true)
		if capture:
			for hold: int in range(15):await frame(name,index);index+=1
		check(main.hero==FEET and game.energy==energy,"Static endpoint does not move actor or spend energy")
		check(main.active_mining_visual==holder and main.pending_tool_action==pending,"Frozen capture and pending effect remain unchanged; no physical step ran")
		for resource: Dictionary in main.world.resources:check(int(resource.hp)==4,"Static context resource receives no hit")
	await finish()
