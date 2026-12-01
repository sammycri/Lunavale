extends SceneTree
## Own E/starter source cycle only, not Main gameplay, capture mechanics or publication.
const Source = preload("res://scripts/review/net_east_cycle_source01.gd")
const FREEZE := "res://docs/evidence/e1_net_e_cycle_20261030/source_freeze01.json"
const START_MS := [0,16,40,80,160,200,240,280,310]
var checks := 0
var failures: Array[String] = []
var output_root := ""
var capture := false
var focus_lost := false
var focus_armed := false
var records: Array[Dictionary] = []

func _initialize() -> void: _run.call_deferred()

func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)

class Pose extends Node2D:
	var source: RefCounted
	var index := -1
	var okay := false
	func _draw() -> void:
		if index<0:
			draw_texture_rect_region(source.textures[str(source.raw.idle_reference)],Rect2(17,50,54,54),Rect2(0,0,64,64))
			okay = true
		else:
			okay = source.draw_pose(self,source.prepare_key(index,Vector2(44,100),47))

class Board extends Node2D:
	var textures: Array[Texture2D] = []
	var page := 0
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,800),Color("1c2e2a"))
		draw_string(ThemeDB.fallback_font,Vector2(20,30),"NET E / own starter SOURCE CYCLE / actual47 + literal2x4x / page"+str(page+1),HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.WHITE)
		for column: int in range(2):
			var index: int=page*2+column
			if index>=textures.size(): continue
			var x: float=column*640
			draw_string(ThemeDB.fallback_font,Vector2(x+20,65),"V%d / %dms"%[index,int(START_MS[index])],HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
			draw_texture_rect(textures[index],Rect2(x,80,160,120),false)
			draw_texture_rect(textures[index],Rect2(x+160,80,320,240),false)
			draw_texture_rect(textures[index],Rect2(x,320,640,480),false)

func _clock_checks(source: RefCounted) -> void:
	check(Source.DURATION==0.32 and Source.CONTACT==0.16,"Native320/160 seconds literals")
	for index: int in range(START_MS.size()):
		var at: float = float(START_MS[index])/1000.0
		check(Source.index_for_elapsed(at)==index,"Exact start selects authored key "+str(index))
		check(Source.index_for_elapsed(at+0.000001)==index,"Start+1us selects key "+str(index))
		if index>0: check(Source.index_for_elapsed(at-0.000001)==index-1,"Start-1us remains previous key "+str(index))
		var expected: float = 0.5*at/0.16 if at<=0.16 else 0.5+0.5*(at-0.16)/0.16
		check(absf(Source.phase_for_elapsed(at)-expected)<0.000000000001,"Literal piecewise phase "+str(index))
	check(Source.phase_for_elapsed(0.16)==0.5,"Contact160ms is body phase0.5")
	check(Source.phase_for_elapsed(0.16-0.000001)<0.5 and Source.phase_for_elapsed(0.16+0.000001)>0.5,"Contact boundary1us does not move event")
	check(Source.index_for_elapsed(-1)==0 and Source.index_for_elapsed(0.32)==8 and Source.index_for_elapsed(1)==8,"Clamp endpoints; no wrap or repeated action")
	check(Source.index_for_elapsed(NAN)==-1 and Source.index_for_elapsed(INF)==-1,"Nonfinite elapsed refuses")
	for rate: int in [30,60,144]:
		for tick: int in range(int(ceil(0.32*rate))+1):
			var elapsed: float = float(tick)/rate
			var expected_key := 0
			for key: int in range(START_MS.size()):
				if elapsed>=float(START_MS[key])/1000.0: expected_key=key
			var pose: Dictionary = source.prepare(elapsed,Vector2(44,100),47)
			check(pose.get("valid",false) and int(pose.get("frame",-1))==expected_key,"Native clock sample %dHz tick%d"%[rate,tick])
			records.append({"kind":"source_clock_only","rate":rate,"tick":tick,"elapsed":elapsed,"frame":int(pose.get("frame",-1)),"phase":float(pose.get("phase",-1))})

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture": capture=true
		elif arg.begins_with("--evidence-root="): output_root=arg.trim_prefix("--evidence-root=")
		else: quit(2);return
	if capture and DisplayServer.get_name()=="headless": quit(2);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or DirAccess.dir_exists_absolute(output_root): quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK: quit(2);return
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary: quit(2);return
	for path: String in freeze.pins: check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Source before "+path)
	var source: RefCounted = Source.new()
	check(source.valid,"Source setup: "+str(source.error))
	if not source.valid or not failures.is_empty(): _finish([]);return
	_clock_checks(source)
	var poses: Array[Dictionary] = []
	for index: int in range(9):
		for feet: Vector2 in [Vector2.ZERO,Vector2(120.25,220.375),Vector2(17.125,31.875)]:
			var pose: Dictionary = source.prepare_key(index,feet,47)
			check(pose.get("valid",false),"Canonical47 prepare %d/%s"%[index,feet])
			if not pose.get("valid",false): continue
			check(float(pose.primary_error)<=2.0,"Actual palm rigid grip <=2px")
			check(float(pose.contact_error)<=0.708,"Opening marker uses fixed rounded transform")
			var expected_count: int = 1 if index in [0,8] else 7
			check(pose.commands.size()==expected_count,"Own body layers + one real visible net or canonical idle")
			poses.append({"frame":index,"feet":[feet.x,feet.y],"height":47,"primary_error":pose.primary_error,"opening_marker_error":pose.contact_error,"commands":pose.commands.size()})
	check(source.loads==1 and source.textures.size()==17 and source.images.size()==17,"One setup;17 strong PNG sources cached")
	check(not source.prepare_key(-1,Vector2.ZERO).get("valid",false) and not source.prepare_key(9,Vector2.ZERO).get("valid",false),"Unknown frame refuses")
	check(not source.prepare(NAN,Vector2.ZERO).get("valid",false),"Nonfinite time refuses")
	check(not source.prepare(0,Vector2.INF).get("valid",false),"Nonfinite actor refuses")
	check(not source.prepare(0,Vector2.ZERO,0).get("valid",false),"Nonpositive size refuses")
	check(not source.draw_pose(null,source.prepare(0,Vector2.ZERO)),"Null draw refuses")
	var images: Array[Dictionary] = []
	if capture and failures.is_empty():
		root.content_scale_size=Vector2i(1280,800)
		root.size=Vector2i(1280,800)
		root.title="Lunavale - own net E starter SOURCE cycle - DEBUG"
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
		var textures: Array[Texture2D] = []
		var normal_image: Image
		for index: int in range(-1,9):
			var viewport := SubViewport.new()
			viewport.size=Vector2i(160,120)
			viewport.transparent_bg=true
			viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
			viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
			var node := Pose.new()
			node.source=source;node.index=index
			viewport.add_child(node);root.add_child(viewport)
			for wait_index: int in range(4): await process_frame
			await RenderingServer.frame_post_draw
			check(node.okay,"Native composition "+str(index))
			check(root.has_focus() and not focus_lost,"Source readback strict focus")
			var image: Image = viewport.get_texture().get_image()
			check(image.get_size()==Vector2i(160,120),"Native160x120 original "+str(index))
			if index<0: normal_image=image
			elif index in [0,8]: check(image.get_data()==normal_image.get_data(),"Full canonical idle RGBA equality "+str(index))
			var path: String = output_root+"/pose_%02d_actual47.png"%index
			check(image.save_png(path)==OK,"Save native original "+str(index))
			images.append({"path":path,"sha256":FileAccess.get_sha256(path),"frame":index,"kind":"canonical_reference" if index<0 else "source_pose","literal_size":[160,120]})
			if index>=0: textures.append(ImageTexture.create_from_image(image))
			viewport.queue_free()
		var board := Board.new()
		board.textures=textures
		board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(board)
		for page: int in range(5):
			board.page=page;board.queue_redraw()
			for wait_index: int in range(4): await process_frame
			await RenderingServer.frame_post_draw
			check(root.has_focus() and not focus_lost,"Full page strict focus")
			var image: Image = root.get_texture().get_image()
			check(root.get_visible_rect().size==Vector2(1280,800) and image.get_size()==Vector2i(1280,800),"Full native viewport before board save")
			var full := Rect2(0,0,1280,800)
			for column: int in range(2):
				var x: float=column*640
				for panel: Rect2 in [Rect2(x,80,160,120),Rect2(x+160,80,320,240),Rect2(x,320,640,480)]: check(full.encloses(panel),"Native1/2/4x panel is inside viewport")
			var path: String = output_root+"/page_%02d_actual47_literal1_2_4x.png"%(page+1)
			check(image.save_png(path)==OK,"Save complete board")
			images.append({"path":path,"sha256":FileAccess.get_sha256(path),"kind":"native47 + literal nearest2x4x","page":page+1,"raster_size":[1280,800]})
		check(not focus_lost,"Capture focus remained owned")
		focus_armed=false
	for path: String in freeze.pins: check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Source after "+path)
	_finish(images,poses)

func _finish(images: Array,poses: Array=[]) -> void:
	var report: Dictionary = {"scope":"Own E starter net SOURCE cycle only; not Main/tiers/normal/publication/E1","passed":failures.is_empty(),"checks":checks,"failures":failures,"capture":capture,"focus_lost":focus_lost,"poses":poses,"images":images,"source_clock_samples":records,"Main_executed":false,"duration_ms":320,"contact_ms":160,"energy_contact_success_metadata_only":3,"reuse_ms_metadata_only":360,"paid_AI_jobs":0}
	var file := FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null: file.store_string(JSON.stringify(report,"\t"));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"report":output_root+"/report01.json"}))
	quit(0 if failures.is_empty() else 1)
