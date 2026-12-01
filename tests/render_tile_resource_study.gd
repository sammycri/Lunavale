extends SceneTree
## Same Main/terrain/camera, initial arena fixtures only. Not an input playtest.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Overlay=preload("res://tests/tile_resource_grid_overlay.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const PROFILE="res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json"
var output_root:="res://docs/evidence/e1_tile_alignment_20261022/study01"
var main: Node
var driver: RefCounted
var game: Node
var failures: Array[String]=[]
var rows: Array[Dictionary]=[]
var directory: String
func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, message: String) -> void:
	if not ok: failures.append(message);push_error(message)
func _hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [PROFILE,str(raw.path),"res://scripts/main.gd","res://scripts/world.gd","res://scripts/world_grid.gd","res://scripts/tile_resource_geometry.gd","res://scripts/resource_geometry.gd","res://assets/art/kit_v1/manifest.json","res://project.godot","res://tests/render_tile_resource_study.gd","res://tests/tile_resource_grid_overlay.gd"]:
		result[path]=FileAccess.get_sha256(path)
	return result
func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("Study needs real renderer");quit(1);return
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
	if DirAccess.dir_exists_absolute(output_root): push_error("Refuse overwriting study");quit(1);return
	DirAccess.make_dir_recursive_absolute(output_root)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	var before:=_hashes(raw)
	game=root.get_node("Game")
	directory="user://tile_resource_study_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Study starts isolated title")
	_check(await driver.activate_button("Abrir a porta"),"Study closes prologue")
	main.music.set_volume(0)
	game.minutes=600.0 # declared daytime visibility fixture, not progress
	for region: String in ["forest","mine"]:
		var cell:=Vector2i(25,21)
		main.set_region(region,Vector2(816,688),false,1,false)
		if region=="mine":
			var found:=false
			for y: int in range(3,int(main.world.data.height)-3):
				for x: int in range(3,int(main.world.data.width)-3):
					var clear:=true
					for dy: int in range(-2,3):
						for dx: int in range(-2,3):
							if int(main.world.data.tiles[y+dy][x+dx])==0: clear=false
					if clear: cell=Vector2i(x,y);found=true;break
				if found: break
			_check(found,"Mine has actual open floor for comparison")
		for key: String in ["props","obstacles","resources","bugs","interactions","exits","portals"]: main.world.get(key).clear()
		main.enemies.clear();main.world.water_polygon=PackedVector2Array()
		var resource: Dictionary={"id":"study:stone","kind":"stone","pos":Grid.center(cell),"tile_origin":cell,"tile_size":Vector2i.ONE,"hp":20}
		main.world.resources.append(resource)
		main.hero=Grid.center(cell)-Vector2(32,0);main.facing=Vector2.RIGHT;game.player_pos=main.hero
		main.camera.position=main.hero;main.tool=3
		var overlay:=Overlay.new();overlay.cell=cell;overlay.z_index=20;main.add_child(overlay)
		for version: String in ["previous","candidate"]:
			if version=="candidate":
				var checked: Dictionary=main.configure_tile_resource_review([raw])
				_check(checked.valid,"Candidate registry compiles:"+str(checked.get("reason_code","")))
			else: _check(main.clear_tile_resource_review().valid,"Previous catalog selected explicitly")
			var pose: Dictionary=main.tile_resource_pose(resource)
			overlay.pose=pose;overlay.queue_redraw()
			for diagnostics: bool in [false,true]:
				overlay.visible=diagnostics
				await driver.settle(6);main.queue_redraw();main.world.queue_redraw()
				await process_frame;await RenderingServer.frame_post_draw
				var file:=output_root+"/"+region+"_"+version+("_grid" if diagnostics else "_clean")+".png"
				var pixels: Image=root.get_texture().get_image()
				_check(not pixels.is_empty() and pixels.save_png(file)==OK,"Capture full original viewport")
				rows.append({"region":region,"version":version,"diagnostic_overlay":diagnostics,"path":file,"sha256":FileAccess.get_sha256(file),"cell":[cell.x,cell.y],"resource_position":[resource.pos.x,resource.pos.y],"hero_initial_fixture":[main.hero.x,main.hero.y],"normal_selection":str(main.mining_target_cell_snapshot()),"registered_pose":pose,"legacy_geometry":Geometry.profile("stone") if version=="previous" else {}})
		main.clear_tile_resource_review();overlay.queue_free();await process_frame
	var after:=_hashes(raw)
	_check(before==after,"Study source bytes remain unchanged")
	_check(main.tile_resource_last_error.is_empty(),"No review placement error")
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Study releases scene/audio")
	var report: Dictionary={"scope":"Initial comparison fixtures, actual Main.draw_mineral and normal terrain renderer; clean/diagnostic separately. No input/collision/animation approval. One stone1x1pilot only, no normal catalog publication.","profile":PROFILE,"captures":rows,"failures":failures,"sources_before":before,"sources_after":after,"source_hashes_stable":before==after,"teardown":teardown}
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
	game.save_override=""
	for name: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+name)
	DirAccess.remove_absolute(directory)
	print("%s: %d actual Main placement study captures; %d failures"%["PASS" if failures.is_empty() else "FAIL",rows.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)
