extends SceneTree
## Compact two-source composition proof, not a net gameplay or cycle test.
const Source = preload("res://scripts/review/net_south_stills_source02.gd")
const FREEZE := "res://docs/evidence/e1_net_s_stills_20261030/source_freeze02.json"
var checks := 0
var failures: Array[String]=[]
var output_root := ""
var capture := false
var focus_lost := false
var focus_armed := false
func _initialize() -> void: _run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok: failures.append(label);push_error(label)
class Still extends Node2D:
	var source: RefCounted
	var index := -1
	var body_only := false
	var okay := false
	func _draw() -> void:
		if index<0:
			var path: String=source.raw.idle_reference
			var factor: float=47.0/56.0
			draw_texture_rect_region(source.textures[path],Rect2((Vector2(44,100)-Vector2(32,60)*factor).round(),(Vector2(64,64)*factor).round()),Rect2(0,0,64,64))
			okay=true
		else: okay=source.draw_pose(self,source.prepare(index,Vector2(44,100),47),body_only)
class Board extends Node2D:
	var normal: Texture2D
	var pose: Texture2D
	var body: Texture2D
	var tool: Texture2D
	var label_text := ""
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,1000),Color("1c2e2a"))
		draw_string(ThemeDB.fallback_font,Vector2(20,30),"NET S / starter / "+label_text+" - TWO SOURCES ONLY",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color.WHITE)
		draw_string(ThemeDB.fallback_font,Vector2(20,58),"Native47 + literal nearest2x / 4x; metadata320/160, recovery360; no Main/gameplay",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
		draw_texture_rect(pose,Rect2(20,70,160,160),false)
		draw_texture_rect(normal,Rect2(200,70,160,160),false)
		draw_texture_rect(pose,Rect2(20,280,320,320),false)
		draw_texture_rect(pose,Rect2(420,150,640,640),false)
		draw_texture_rect(body,Rect2(20,650,320,320),false)
		draw_texture_rect(tool,Rect2(1100,740,160,224),false)
func _focused() -> bool:
	return root.has_focus() and not focus_lost
func _still_image(source: RefCounted,index: int,body_only: bool=false) -> Image:
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(160,160)
	viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var still:=Still.new()
	still.source=source;still.index=index;still.body_only=body_only
	viewport.add_child(still);root.add_child(viewport)
	for tick: int in range(4): await process_frame
	await RenderingServer.frame_post_draw
	check(still.okay,"Native source draw "+str(index)+" body_only="+str(body_only))
	check(_focused(),"Strict focus at source readback")
	var image: Image=viewport.get_texture().get_image()
	check(image.get_size()==Vector2i(160,160),"Native source raster160x160")
	viewport.queue_free()
	return image
func _save(image: Image,name: String,records: Array[Dictionary]) -> void:
	var path: String=output_root+"/"+name+".png"
	check(image.save_png(path)==OK,"Save native "+name)
	records.append({"path":path,"sha256":FileAccess.get_sha256(path),"size":[image.get_width(),image.get_height()]})
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture": capture=true
		elif arg.begins_with("--evidence-root="): output_root=arg.trim_prefix("--evidence-root=")
		else: quit(2);return
	if capture and DisplayServer.get_name()=="headless": quit(2);return
	if output_root.is_empty(): output_root="res://test-results/net_S_stills_%d"%OS.get_process_id()
	if not output_root.begins_with("res://test-results/") or ".." in output_root or DirAccess.dir_exists_absolute(output_root): quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK: quit(2);return
	var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary: quit(2);return
	for path: String in freeze.pins: check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Source before "+path)
	var source: RefCounted=Source.new()
	check(source.valid,"Source setup: "+str(source.error))
	var poses: Array[Dictionary]=[]
	var records: Array[Dictionary]=[]
	if not source.valid: _finish(records,poses);return
	for index: int in range(2):
		for feet: Vector2 in [Vector2.ZERO,Vector2(120.25,220.375),Vector2(17.125,31.875)]:
			var pose: Dictionary=source.prepare(index,feet,47)
			check(pose.get("valid",false),"Prepare own still "+str(index)+" / "+str(feet))
			if pose.get("valid",false):
				check(float(pose.primary_error)<=2.0,"Dominant grip remains attached")
				check(float(pose.contact_error)<=0.708,"Fixed opening marker raster rounding")
				check(pose.commands.size()==7,"Six own body layers + single rigid net")
				poses.append({"index":index,"feet":[feet.x,feet.y],"height":47,"primary_error":pose.primary_error,"opening_marker_error":pose.contact_error,"secondary_active":false})
	check(not source.prepare(-1,Vector2.ZERO).get("valid",false) and not source.prepare(2,Vector2.ZERO).get("valid",false),"Only two authored poses")
	check(not source.prepare(0,Vector2.INF).get("valid",false),"Nonfinite actor refuses")
	check(not source.prepare(0,Vector2.ZERO,0).get("valid",false),"Nonpositive height refuses")
	check(not source.draw_pose(null,source.prepare(0,Vector2.ZERO)),"Null canvas refuses")
	check(source.loads==1 and source.textures.size()==9 and source.images.size()==9,"One decode/cache setup with nine strong sources")
	check(int(source.raw.rows[1].opening_clear_pixels_in_11x11)>=80 and source.samples[1].sockets.secondary_active==false,"Woven hollow mouth; opaque mesh landmark does not create capture authority or a second grip")
	if capture and failures.is_empty():
		root.content_scale_size=Vector2i(1280,1000);root.size=Vector2i(1280,1000)
		root.title="Lunavale - net S two source poses - DEBUG"
		root.focus_exited.connect(func():
			if focus_armed: focus_lost=true)
		root.grab_focus()
		var stable:=0
		for tick: int in range(120):
			await process_frame
			stable=stable+1 if root.has_focus() else 0
			if stable>=8: break
		check(stable>=8,"Stable initial focus for eight frames")
		focus_armed=true
		var normal_image: Image=await _still_image(source,-1)
		_save(normal_image,"normal_idle47",records)
		for index: int in range(2):
			var image: Image=await _still_image(source,index)
			_save(image,["net_s_load40_47","net_s_sweep160_47"][index],records)
			var body_image: Image=await _still_image(source,index,true)
			var board:=Board.new()
			board.normal=ImageTexture.create_from_image(normal_image);board.pose=ImageTexture.create_from_image(image);board.body=ImageTexture.create_from_image(body_image)
			board.tool=source.textures[str(source.raw.rows[index].gear_path)]
			board.label_text=str(source.raw.rows[index].anchor_id)
			board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
			root.add_child(board)
			for tick: int in range(4): await process_frame
			await RenderingServer.frame_post_draw
			check(_focused(),"Strict focus at full page readback")
			var page: Image=root.get_texture().get_image()
			check(root.get_visible_rect().size==Vector2(1280,1000) and page.get_size()==Vector2i(1280,1000),"Full native1280x1000 page")
			var full:=Rect2(0,0,1280,1000)
			for panel: Rect2 in [Rect2(20,70,160,160),Rect2(200,70,160,160),Rect2(20,280,320,320),Rect2(420,150,640,640),Rect2(20,650,320,320),Rect2(1100,740,160,224)]: check(full.encloses(panel),"All literal page panels in bounds")
			_save(page,["net_s_load40_nearest_1_2_4x","net_s_sweep160_nearest_1_2_4x"][index],records)
			board.queue_free()
			await process_frame
		check(not focus_lost,"No armed focus loss during any readback")
		focus_armed=false
	for path: String in freeze.pins: check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Source after "+path)
	_finish(records,poses)
func _finish(records: Array,poses: Array) -> void:
	var report: Dictionary={"scope":"NET S starter TWO SOURCE STILLS ONLY; no cycle/Main/input/capture transaction/normal publication/E1 acceptance","passed":failures.is_empty(),"checks":checks,"failures":failures,"capture":capture,"focus_lost":focus_lost,"poses":poses,"images":records,"native_contract":{"movement_ms":320,"contact_ms":160,"reuse_ms":360,"precheck":3,"success_cost":3,"target_frozen":false,"WorkIntent":false},"Main_executed":false,"paid_AI_jobs":0}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null: file.store_string(JSON.stringify(report,"\t"));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"report":output_root+"/report01.json"}))
	quit(0 if failures.is_empty() else 1)
