extends SceneTree
## Two SW bridge source stills only. No Main, action playback, input, hit, event or gameplay acceptance.
const Source = preload("res://scripts/review/mining_sw_bridge_stills_source03.gd")
const FREEZE := "res://docs/evidence/e1_mining_sw_bridge_stills_20261030/source_freeze03.json"
var checks := 0
var failures: Array[String] = []
var output_root := ""
var capture := false
var focus_lost := false
func _initialize() -> void: _run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok: failures.append(label);push_error(label)
class Still extends Node2D:
	var source: RefCounted
	var index := -1
	var okay := false
	func _draw() -> void:
		if index < 0:
			var path: String = source.raw.idle_reference
			draw_texture_rect_region(source.textures[path],Rect2(Vector2(40,90)-Vector2(27,50),Vector2(54,54)),Rect2(0,0,64,64))
			okay = true
		else: okay = source.draw_pose(self,source.prepare(index,Vector2(40,90),47))
class Board extends Node2D:
	var textures: Array[Texture2D] = []
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,1000),Color("1c2e2a"))
		draw_string(ThemeDB.fallback_font,Vector2(20,30),"SW MINING / STARTER - normal + early60 + recover330 - TWO STILLS ONLY",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color.WHITE)
		for index: int in range(textures.size()):
			var x: float=20+index*420
			draw_string(ThemeDB.fallback_font,Vector2(x,65),["Normal idle literal","Own early lift / proposed60ms","Own partial recovery / proposed330ms"][index],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color.WHITE)
			draw_texture_rect(textures[index],Rect2(x,80,96,130),false)
			draw_texture_rect(textures[index],Rect2(x,210,192,260),false)
			draw_texture_rect(textures[index],Rect2(x,470,384,520),false)
func bag_mask_tests(source: RefCounted) -> void:
	var masks: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://docs/evidence/e1_mining_sw_bridge_stills_20261030/bag_masks03.json"))
	var original: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/action_v6/mining_southwest_bridge_stills01/rig_stills02/fixture_pending02.json"))
	check(masks is Array and masks.size()==2 and original is Dictionary,"Two explicit pouch masks and predecessor fixture")
	if not masks is Array or masks.size()!=2 or not original is Dictionary:return
	for index: int in range(2):
		var row: Dictionary=source.raw.rows[index]
		var previous: Dictionary=original.rows[index]
		var old_image:=Image.new()
		check(old_image.load_png_from_buffer(FileAccess.get_file_as_bytes(str(previous.sample.layers[0].path)))==OK,"Read original body for masked RGBA proof")
		var new_image: Image=source.images[str(row.sample.layers[0].path)]
		var outside_diffs:=0
		var outside_compared:=0
		var changed_inside:=0
		for y: int in range(96):
			for x: int in range(64):
				var inside:=false
				for rect: Array in masks[index].rectangles_inclusive:
					if x>=int(rect[0]) and x<=int(rect[2]) and y>=int(rect[1]) and y<=int(rect[3]):inside=true
				var changed: bool=old_image.get_pixel(x,y)!=new_image.get_pixel(x,y)
				if inside:
					if changed:changed_inside+=1
				else:
					outside_compared+=1
					if changed:outside_diffs+=1
		check(outside_compared>5900 and outside_diffs==0,"Every RGBA pixel outside pouch/strap mask literal: "+str(index))
		check(changed_inside>0,"Localized bag shape/volume changed: "+str(index))
		check(row.sample.layers[1].path==previous.sample.layers[1].path,"Palms source path literal")
		check(source.raw.source_authority[row.sample.layers[1].path]==original.source_authority[previous.sample.layers[1].path],"Palms PNG authority literal")
		for field: String in ["sockets","tool","canvas","pivot","registration_offset","contact_native","scale_height"]:
			check(row.sample[field]==previous.sample[field],"Pose/gear transform unchanged: "+field)
		check(row.equipment==previous.equipment,"Rigid own equipment literal")
	check(source.raw.contact_K2_literal==original.contact_K2_literal,"K2 literal outside localized source task")
	check(source.raw.native_clock_metadata_only==original.native_clock_metadata_only,"475/190 metadata literal, no timeline added")
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture": capture=true
		elif arg.begins_with("--evidence-root="):output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if output_root.is_empty():output_root="res://test-results/SW_mining_bridge_stills_%d"%OS.get_process_id()
	if not output_root.begins_with("res://test-results/") or ".." in output_root or DirAccess.dir_exists_absolute(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary:quit(2);return
	for path: String in freeze.pins:check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Frozen source before "+path)
	var source: RefCounted=Source.new()
	check(source.valid,"Source setup: "+str(source.error))
	if not source.valid:_finish([]);return
	bag_mask_tests(source)
	var poses: Array[Dictionary]=[]
	for index: int in range(2):
		for feet: Vector2 in [Vector2.ZERO,Vector2(120.25,220.375),Vector2(17.125,31.875)]:
			for height: float in [47.0]:
				var pose: Dictionary=source.prepare(index,feet,height)
				check(pose.get("valid",false),"Prepare %d/%s/%s"%[index,feet,height])
				if pose.get("valid",false):
					check(float(pose.primary_error)<=2.0,"Opaque primary grip <=2px")
					check(float(pose.secondary_error)<=2.0,"Real secondary grip <=2px; no Q25 fitting")
					check(pose.commands.size()==4,"Exactly two own body layers + two rigid tool segments")
					poses.append({"index":index,"feet":[feet.x,feet.y],"height":height,"primary_error":pose.primary_error,"secondary_error":pose.secondary_error})
	for height: float in [56.0,94.0]:check(not source.prepare(0,Vector2.ZERO,height).get("valid",false),"Composition only47; enlargements are literal copies")
	for index: int in range(2):
		var noncontact: Dictionary=source.prepare(index,Vector2.ZERO,47)
		check(noncontact.get("contact_checked",true)==false and noncontact.get("contact_expected") == null,"Source still makes no contact claim")
		check(noncontact.get("still_id")==source.raw.rows[index].id and not noncontact.has("key_index"),"Only own still identity, never five-key impersonation")
	check(not source.prepare(-1,Vector2.ZERO).get("valid",false),"No unknown still")
	check(not source.prepare(2,Vector2.ZERO).get("valid",false),"Only two stills")
	check(not source.prepare(0,Vector2.INF).get("valid",false),"Nonfinite actor refuses")
	check(not source.prepare(0,Vector2.ZERO,0).get("valid",false),"Nonpositive size refuses")
	check(not source.draw_pose(null,source.prepare(0,Vector2.ZERO)),"Null canvas refuses")
	check(source.loads==1 and source.textures.size()==6,"One setup with six strongly cached PNG sources")
	var images: Array[Dictionary]=[]
	if capture and failures.is_empty():
		var window: Window=root
		window.content_scale_size=Vector2i(1280,1000)
		window.size=Vector2i(1280,1000);window.title="Lunavale - SW mining two bridge stills - DEBUG"
		window.focus_exited.connect(func(): focus_lost=true)
		window.grab_focus()
		var previews: Array[Texture2D]=[]
		for index: int in [-1,0,1]:
			var viewport:=SubViewport.new();viewport.size=Vector2i(96,130);viewport.transparent_bg=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
			viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
			var still:=Still.new();still.source=source;still.index=index;viewport.add_child(still);root.add_child(viewport)
			for wait_index: int in range(4):await process_frame
			await RenderingServer.frame_post_draw
			check(still.okay,"Native draw %d"%index)
			var image: Image=viewport.get_texture().get_image();check(not image.is_empty(),"Native image %d"%index)
			var path: String=output_root+"/still_%d_47.png"%index
			check(image.save_png(path)==OK,"Save native image")
			images.append({"path":path,"sha256":FileAccess.get_sha256(path),"kind":"normal" if index<0 else "own_still","literal_size":[96,130]})
			previews.append(ImageTexture.create_from_image(image));viewport.queue_free()
		var board:=Board.new();board.textures=previews;board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;root.add_child(board)
		for wait_index: int in range(4):await process_frame
		await RenderingServer.frame_post_draw
		var image: Image=root.get_texture().get_image();var path: String=output_root+"/normal_early60_recover330_literal_1_2_4x.png"
		check(root.get_visible_rect().size==Vector2(1280,1000),"Gallery real viewport1280x1000")
		check(image.get_size()==Vector2i(1280,1000),"Gallery raster1280x1000 before save")
		var full: Rect2=Rect2(Vector2.ZERO,Vector2(1280,1000))
		for column: int in range(3):
			var x: float=20+column*420
			for panel: Rect2 in [Rect2(x,80,96,130),Rect2(x,210,192,260),Rect2(x,470,384,520)]:
				check(full.encloses(panel),"Literal1/2/4x panel inside real viewport: "+str(column)+" / "+str(panel))
		if failures.is_empty():
			check(image.save_png(path)==OK,"Save complete gallery")
			images.append({"path":path,"sha256":FileAccess.get_sha256(path),"kind":"native47 + literal nearest2x/4x","raster_size":[image.get_width(),image.get_height()],"all9panels_in_bounds":true})
		else: check(false,"Refuse saving incomplete gallery")
		check(not focus_lost,"Capture focus remained owned")
	for path: String in freeze.pins:check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Frozen source after "+path)
	_finish(images,poses)
func _finish(images: Array,poses: Array=[]) -> void:
	var report: Dictionary={"scope":"SW mining TWO BRIDGE SOURCE STILLS ONLY; no cycle/Main/tier/family/publication/E1 acceptance","checks":checks,"failures":failures,"passed":failures.is_empty(),"capture":capture,"focus_lost":focus_lost,"images":images,"poses":poses,"Main_executed":false,"paid_AI_jobs":0}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t"));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"report":output_root+"/report01.json"}));quit(0 if failures.is_empty() else 1)
