extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_north/projection_keyposes04/main_holds01/"
const BODIES="res://assets/art/action_v5/pickaxe_north/projection_keyposes04/layered_keyposes01/"
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const KEYS=["A_load","B_bridge_inert","C_drive"]
const CONTEXTS=["clean","ore_front","ore_behind"]
var capture:=false
var out:=HERE+"evidence/headless01/"
var checks:=0
var failures: Array[String]=[]
var rows: Array[Dictionary]=[]
var frames: Array[Dictionary]=[]
var imports: Array[Dictionary]=[]
var main: Node
var game: Node
var diagnostic: Label
var before: Dictionary={}
var source_paths: Array[String]=[]

func _initialize() -> void:_run.call_deferred()
func check(value: bool,message: String) -> void:
	checks+=1
	if not value:failures.append(message)

func collect_scripts(folder: String) -> void:
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):source_paths.append(folder+file)

func hashes(snapshot: bool=false) -> Dictionary:
	var values: Dictionary={}
	for path: String in source_paths:
		check(FileAccess.file_exists(path),"Observed source exists: "+path)
		if not FileAccess.file_exists(path):continue
		values[path]=FileAccess.get_sha256(path)
		check(str(values[path]).length()==64,"Observed source has a full SHA256: "+path)
		if snapshot:
			var dest:=out+"source_snapshot/"+path.trim_prefix("res://")
			DirAccess.make_dir_recursive_absolute(dest.get_base_dir())
			check(DirAccess.copy_absolute(path,dest)==OK,"Exact source snapshot copied: "+path)
	return values

func setup_context(key: int,context: String) -> void:
	main.static_selector=float(key)/3.0
	main.active_mining_contact.clear();main.world.resources.clear()
	if context!="clean":
		var ore_at: Vector2=main.hero+Vector2(0,6 if context=="ore_front" else -8)
		var ore: Dictionary={"id":"static_order_context","kind":"copper","pos":ore_at,"hp":4}
		main.world.resources.append(ore)
		# Synthetic declaration solely to exercise the real world-queue split;
		# there is no stroke, pending action, hit, energy spend or collision.
		main.active_mining_contact={"allowed":true,"resource_id":ore.id,"resource_position":ore.pos}
	main.queue_redraw();main.world.queue_redraw()
	diagnostic.text="N / "+KEYS[key]+" / "+context+" / STATIC HOLD / native47px / no input, stroke or continuity"

func observe(key: int,context: String) -> Dictionary:
	var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.UP,"pickaxe",float(key)/3.0,47,0,true)
	check(not pose.is_empty(),"Main static selector accepted "+KEYS[key]+" / "+context)
	if pose.is_empty():return {}
	check(pose.sample.rigid_trajectory=="" and main.active_mining_stroke.is_empty(),"No fabricated trajectory/bind for static hold")
	check(int(pose.sample.frame)==key,"Exact key selected, no interpolation")
	var prepared:=Renderer.prepare(pose.sample,pose.equipment,main.hero,47)
	check(prepared.valid,"Native Renderer accepts "+KEYS[key])
	if not prepared.valid:return {"key":KEYS[key],"reason":prepared.reason_code}
	var commands:=Renderer.resolve_commands(prepared.commands,Callable(main.art,"motion_texture"))
	check(commands.size()==prepared.commands.size(),"All imported layers resolve atomically")
	check(prepared.primary_error<=2,"Primary actual grip within existing tolerance")
	var secondary_active: bool=pose.sample.sockets.secondary_active
	check(secondary_active==(key>=1),"Only B/C assert real secondary palms; A left palm remains free")
	if secondary_active:check(prepared.secondary_error<=2,"Actual secondary grip within existing tolerance")
	else:check(pose.sample.sockets.secondary_hand==pose.sample.sockets.primary_hand,"A uses declared inactive S=P, not the real free left-palm position")
	var partition: Dictionary=main.semantic_mining_layers(main.motion_snapshot())
	var expected_split: bool=false # All N tool/arms/core depths <=0; native ordering must not promote them over ore.
	check(not partition.is_empty()==expected_split,"Native N queue retains full rear tool/arms on actor plane; no foreground promotion")
	if not partition.is_empty():
		for cmd: Dictionary in partition.foreground:
			check(int(cmd.depth)>0,"Only authored foreground parts advance to ore plane")
			if cmd.kind=="body":check(str(cmd.path).ends_with("hands_front.png"),"Whole arms/body remain on actor feet plane")
	var row: Dictionary={"key":KEYS[key],"context":context,"actor":main.hero,"selected_frame":pose.sample.frame,
		"canvas":pose.sample.canvas,"pivot":pose.sample.pivot,"registration":pose.sample.registration_offset,"scale":prepared.scale,
		"tool_view":pose.sample.tool.view_id,"contact_error_reference_only":prepared.contact_error,
		"primary_error":prepared.primary_error,"secondary_active":secondary_active,
		"secondary_grip_certified":secondary_active,"secondary_error":prepared.secondary_error if secondary_active else null,
		"inactive_placeholder_note":"S=P has no second-hand meaning" if not secondary_active else "actual separate palm layer",
		"working_edge_static_only":prepared.working_edge,"split":not partition.is_empty(),"commands":[],
		"active_stroke":not main.active_mining_stroke.is_empty(),"pending_action":not main.pending_tool_action.is_empty()}
	for cmd: Dictionary in commands:
		row.commands.append({"kind":cmd.kind,"path":cmd.path,"source":cmd.source,"destination":cmd.destination,"depth":cmd.depth,
		"origin":cmd.get("origin"),"rotation":cmd.get("rotation"),"factor":cmd.get("factor")})
	return row

func record_frame(key: int,context: String,index: int) -> void:
	main.queue_redraw();main.world.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	check(DisplayServer.window_is_focused(),"Focused static capture "+str(index))
	var image:=root.get_texture().get_image()
	var point: Vector2=root.get_canvas_transform()*main.hero
	var crop:=Rect2i(Vector2i(point.round())-Vector2i(56,82),Vector2i(112,112))
	check(Rect2i(Vector2i.ZERO,image.get_size()).encloses(crop),"Fixed whole-pose crop inside viewport")
	image.save_png(out+"frames/%04d.png"%index)
	frames.append({"frame":index,"key":KEYS[key],"context":context,"hero_screen":point,"crop_rect":crop,"held_static_selector":main.static_selector})
	if index%15==0:image.get_region(crop).save_png(out+"stills/"+KEYS[key]+"_"+context+"_1x.png")

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture":capture=true
		if arg.begins_with("--evidence-root="):out=arg.trim_prefix("--evidence-root=").trim_suffix("/")+"/"
	if FileAccess.file_exists(out+"result.json"):push_error("Preserve historical capture; choose new evidence-root");quit(1);return
	DirAccess.make_dir_recursive_absolute(out+"frames");DirAccess.make_dir_recursive_absolute(out+"stills")
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	check(not capture or DisplayServer.get_name()!="headless","Real GPU required for capture")
	var old_manifest:=Semantic._manifest.duplicate(true);var old_loaded:=Semantic._loaded
	Semantic._manifest=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"));Semantic._loaded=true
	for path: String in Semantic.paths("hero"):
		var exists:=ResourceLoader.exists(path,"Texture2D");var texture: Texture2D=load(path) if exists else null
		check(exists and texture!=null,"Candidate loads by native Texture2D import, no injected cache: "+path)
		if texture!=null:imports.append({"path":path,"native_path":texture.resource_path,"size":texture.get_size()})
	if not failures.is_empty():
		var f:=FileAccess.open(out+"preflight_failure.json",FileAccess.WRITE);f.store_string(JSON.stringify({"checks":checks,"failures":failures,"imports":imports},"\t"));f.close();Semantic._manifest=old_manifest;Semantic._loaded=old_loaded;quit(1);return
	game=root.get_node("Game")
	var old_save_override: String=game.save_override
	var slot: String="user://qa_pickaxe_N_keyposes_static_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(slot);game.save_override=slot+"/state.json"
	main=load(HERE+"probe_main.gd").new();main.semantic_motion_preview=true;root.add_child(main)
	main.set_process(false);main.set_process_input(false);main.set_process_unhandled_input(false)
	main.new_game();main.ui.close();main.ui.hud.hide();main.music.set_volume(0)
	main.tool=3 # pickaxe selected; no unrelated hoe-cell preview in static shot
	main.set_region("farm",Vector2(700.25,696.25),false)
	for field: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(field).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.npc_states.clear();game.pet=false
	main.update_camera(0,true);main.world.queue_redraw()
	var layer:=CanvasLayer.new();layer.layer=30;root.add_child(layer)
	diagnostic=Label.new();diagnostic.position=Vector2(15,12);diagnostic.add_theme_font_size_override("font_size",14);layer.add_child(diagnostic)
	collect_scripts("res://scripts/")
	source_paths.append_array([HERE+"fixture.json",HERE+"prepare_fixture.py",HERE+"prepare_capture.py",HERE+"probe_main.gd",HERE+"capture.gd","res://tests/scene_shutdown.gd","res://project.godot","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json",str(main.ProductionKitScript.PATH)])
	for path: String in Semantic.paths("hero"):
		source_paths.append(path)
		if FileAccess.file_exists(path+".import"):source_paths.append(path+".import")
	for path: String in main.art.textures:
		if path.begins_with("res://") and FileAccess.file_exists(path) and path not in source_paths:source_paths.append(path)
	for kind: String in ["stone","copper","iron","crystal"]:
		var entry: Dictionary=main.ProductionKitScript.mineral_result(kind)
		check(entry.success,"Actual ProductionKit reference loads for "+kind)
		if entry.success and str(entry.path) not in source_paths:source_paths.append(str(entry.path))
		var profile: Dictionary=main.ResourceGeometry.render_profile(kind)
		if not profile.is_empty() and str(profile.source) not in source_paths:source_paths.append(str(profile.source))
	var unique: Dictionary={}
	for path: String in source_paths:unique[path]=true
	source_paths.assign(unique.keys());source_paths.sort()
	check(FileAccess.get_sha256("res://project.godot")=="5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06","User project.godot preserved")
	before=hashes(capture)
	# The invalid gpu01 listed a nonexistent catalog and continued after one
	# failed copy. Never waste another capture or certify a partial snapshot:
	# any source/snapshot refusal stops BEFORE foreground/fixed image frames.
	if not failures.is_empty():
		Semantic._manifest=old_manifest;Semantic._loaded=old_loaded
		var early_teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
		layer.queue_free();await process_frame;game.save_override=old_save_override
		var early:=FileAccess.open(out+"source_preflight_failure.json",FileAccess.WRITE)
		early.store_string(JSON.stringify({"scope":"Stopped before graphical capture because source/snapshot preflight refused","checks":checks,"failures":failures,"sources":before,"teardown":early_teardown},"\t")+"\n");early.close();quit(1);return
	var position: Vector2=main.hero;var hp: float=game.hp;var energy: float=game.energy
	var index:=0
	if capture:DisplayServer.window_move_to_foreground();await process_frame
	for key: int in range(3):
		for context: String in CONTEXTS:
			setup_context(key,context)
			rows.append(observe(key,context))
			if capture:
				for hold: int in range(15):await record_frame(key,context,index);index+=1
			check(main.hero==position and game.hp==hp and game.energy==energy,"Static fixture makes no gameplay effect or movement")
			check(main.pending_tool_action.is_empty() and main.active_mining_stroke.is_empty(),"No action/trajectory fabricated during holds")
	var after:=hashes();check(before==after,"All observed source hashes stable")
	check(main.semantic_render_errors.is_empty(),"No Main semantic draw fallback or unavailable-pose error")
	if capture:check(main.render_calls>0 and main.world_layer_calls>0,"Actual inherited Main draw and native world partition executed")
	var draw_calls: int=main.render_calls;var world_calls: int=main.world_layer_calls
	main.active_mining_contact.clear();Semantic._manifest=old_manifest;Semantic._loaded=old_loaded
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null;check(teardown.released,"Clean actual Main teardown")
	layer.queue_free();await process_frame;game.save_override=old_save_override
	var result: Dictionary={"scope":"Three N static Main._draw holds only. motion_snapshot overridden only as declared selector; no input/animation/continuity/contact/trajectory/profile evidence. Ordering contexts synthetic, not hit claims.",
		"checks":checks,"failures":failures,"okay":failures.is_empty(),"frames":frames,"observations":rows,"imports":imports,
		"sources_before":before,"sources_after":after,"sources_stable":before==after,"draw_calls":draw_calls,"world_layer_calls":world_calls,
		"teardown":teardown,"personal_save_accessed":false,"save_slot":slot,"included_cost":0,"usd":0,
		"native_height":47,"density":47.0/56,"static_holds_only":true,"capture_fps_encoding":30}
	var f:=FileAccess.open(out+"result.json",FileAccess.WRITE);f.store_string(JSON.stringify(result,"\t")+"\n");f.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": "+str(checks)+" checks, "+str(index)+" actual Main static frames, "+str(source_paths.size())+" stable sources")
	quit(0 if failures.is_empty() else 1)
