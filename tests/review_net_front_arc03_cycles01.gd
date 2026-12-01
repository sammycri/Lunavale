extends SceneTree
## One batch: three complete own net source cycles. No Main, target or capture.
const Source = preload("res://scripts/review/net_front_arc03_source01.gd")
const FREEZE = "res://docs/evidence/e1_net_w_se_sw_cycle_20261031/source_freeze01.json"
const ORIGINS = [Vector2.ZERO,Vector2(120.25,220.375),Vector2(17.125,31.875)]
var output: String=""
var capture: bool=false
var checks: int=0
var failures: Array[String]=[]
var records: Array[Dictionary]=[]
var poses: Array[Dictionary]=[]
var clocks: Array[Dictionary]=[]
var focus_armed: bool=false
var focus_lost: bool=false
var focus_ledger: Array[Dictionary]=[]

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok:failures.append(label);push_error(label)
	return ok

class Pose extends Node2D:
	var source: RefCounted
	var direction: String=""
	var index: int=-1
	var tint: Color=Color.WHITE
	var okay: bool=false
	func _draw() -> void:
		if index<0:
			var path: String=source.raw.directions[direction].idle_reference
			draw_texture_rect_region(source.textures[path],Rect2(53,50,54,54),Rect2(0,0,64,64))
			okay=true
		else:okay=source.draw_pose(self,source.prepare_key(direction,index,Vector2(80,100),47),tint)

class Board extends Node2D:
	var textures: Array[Texture2D]=[]
	var direction: String=""
	var page: int=0
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,1000),Color("1c2e2a"))
		draw_string(ThemeDB.fallback_font,Vector2(18,28),"NET "+direction+" / OWN FULL SOURCE CYCLE / same equipment, no material tiers",HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color.WHITE)
		for column: int in range(2):
			var index: int=page*2+column
			if index>=textures.size():continue
			var x: float=column*640
			draw_string(ThemeDB.fallback_font,Vector2(x+16,62),"V%d / %dms / original47 + literal2x4x"%[index,int(Source.START_MS[index])],HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
			draw_texture_rect(textures[index],Rect2(x,80,160,152),false)
			draw_texture_rect(textures[index],Rect2(x+160,80,320,304),false)
			draw_texture_rect(textures[index],Rect2(x,390,640,608),false)

func _focus_event(event: String) -> void:
	focus_ledger.append({"event":event,"tick_usec":Time.get_ticks_usec(),"focused":DisplayServer.window_is_focused(),"armed":focus_armed})
	if event!="out" or not focus_armed:return
	focus_lost=true
	var file:=FileAccess.open(output+"/focus_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"reason":"Source batch armed focus loss; abort without reacquisition","ledger":focus_ledger,"images_completed":records.size()},"\t",true,true));file.close()
	quit(2)

func _focus_start() -> bool:
	root.focus_entered.connect(func():_focus_event("in"))
	root.focus_exited.connect(func():_focus_event("out"))
	var stable: int=0
	for tick: int in range(120):
		if tick%30==0:DisplayServer.window_move_to_foreground();root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:
			focus_armed=true;_focus_event("armed_before_first_source_readback")
			return check(true,"Initial source focus stable8frames")
	return check(false,"No stable initial source focus")

func _focus_ok() -> bool:
	var okay: bool=DisplayServer.window_is_focused() and not focus_lost
	check(okay,"Strict source focus at every readback")
	if not okay:quit(2)
	return okay

func _clock_checks(source: RefCounted) -> void:
	for direction: String in Source.VIEWS:
		for index: int in range(9):
			var seconds: float=float(Source.START_MS[index])/1000.0
			check(Source.index_for_elapsed(seconds)==index and Source.index_for_elapsed(seconds+.000001)==index,"Exact/+1us authored key "+direction+str(index))
			if index>0:check(Source.index_for_elapsed(seconds-.000001)==index-1,"Start-1us previous source key")
			check(absf(Source.phase_for_elapsed(seconds)-seconds/.32)<1e-12,"Literal native net body phase")
		for rate: int in [30,60,144]:
			for tick: int in range(ceili(.32*rate)+1):
				var seconds: float=float(tick)/rate
				var wanted: int=0
				for key: int in range(9):
					if seconds>=float(Source.START_MS[key])/1000.0:wanted=key
				var pose: Dictionary=source.prepare(direction,seconds,Vector2(80,100),47)
				check(pose.get("valid",false) and pose.frame==wanted,"Source clock "+direction+" "+str(rate)+"Hz/"+str(tick))
				clocks.append({"direction":direction,"rate":rate,"tick":tick,"elapsed":seconds,"frame":pose.get("frame",-1),"not_Main_or_FPS":true})
	check(Source.index_for_elapsed(-1)==0 and Source.index_for_elapsed(.32)==8 and Source.index_for_elapsed(10)==8,"Clamp source endpoints without looping")
	check(Source.index_for_elapsed(NAN)==-1 and Source.index_for_elapsed(INF)==-1,"Nonfinite source time refuses")

func _raster(source: RefCounted,direction: String,index: int,tint: Color=Color.WHITE) -> Image:
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(160,152);viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var node:=Pose.new();node.source=source;node.direction=direction;node.index=index;node.tint=tint
	viewport.add_child(node);root.add_child(viewport)
	for tick: int in range(4):await process_frame
	await RenderingServer.frame_post_draw
	check(node.okay,"Actual source composition "+direction+"/"+str(index))
	if not _focus_ok():viewport.queue_free();return Image.new()
	var image: Image=viewport.get_texture().get_image()
	check(image.get_size()==Vector2i(160,152),"Original160x152 source raster")
	viewport.queue_free()
	return image

func _save(image: Image,name: String,meta: Dictionary={}) -> void:
	var path: String=output+"/"+name+".png"
	check(image.save_png(path)==OK,"Save source readback "+name)
	var row: Dictionary={"path":path,"sha256":FileAccess.get_sha256(path),"size":[image.get_width(),image.get_height()]}
	row.merge(meta,true);records.append(row)

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary:quit(2);return
	for path: String in freeze.pins:check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Source before "+path)
	var source: RefCounted=Source.new()
	if not check(source.valid,"Whole three-view source setup: "+str(source.error)) or not failures.is_empty():_finish(source);return
	_clock_checks(source)
	for direction: String in Source.VIEWS:
		for index: int in range(9):
			for feet: Vector2 in ORIGINS:
				var pose: Dictionary=source.prepare_key(direction,index,feet,47)
				check(pose.get("valid",false),"Three-view fractional prepare "+direction+"/"+str(index))
				if not pose.get("valid",false):continue
				check(pose.primary_error<=2 and pose.contact_error<=.708,"Real primary grip and fixed mouth registration")
				check(pose.commands.size()==(1 if index in [0,8] else 7),"Canonical idle or six body layers and one rigid net")
				check(not source.samples[direction][index].sockets.secondary_active,"Empty counterbalance is not a second active grip")
				poses.append({"direction":direction,"frame":index,"feet":[feet.x,feet.y],"primary_error":pose.primary_error,"mouth_registration_error":pose.contact_error,"height":47})
		for bad: int in [-1,9]:check(not source.prepare_key(direction,bad,Vector2.ZERO).get("valid",false),"Unknown key refuses")
		for height: float in [0,56,94,NAN]:check(not source.prepare_key(direction,0,Vector2.ZERO,height).get("valid",false),"Fixed source47 density only")
		check(not source.prepare(direction,NAN,Vector2.ZERO).get("valid",false) and not source.prepare(direction,0,Vector2.INF).get("valid",false),"Nonfinite source time/feet refuse")
	for absent: String in ["right","down","up","up_right","up_left",""]:
		check(not source.prepare(absent,0,Vector2.ZERO).get("valid",false),"Other directions absent in this batch, no fabricated completion")
	check(not source.draw_pose(null,source.prepare("left",0,Vector2.ZERO)),"Null draw refuses")
	check(source.loads==1 and source.png_reads==33 and source.images.size()==33 and source.textures.size()==33,"One setup,33 strong source pairs, no material tiers")
	if capture and failures.is_empty():
		root.size=Vector2i(1280,1000);root.content_scale_size=Vector2i(1280,1000)
		root.title="Lunavale - own W SE SW net source cycles - DEBUG"
		root.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		if not await _focus_start():_finish(source);return
		for direction: String in Source.VIEWS:
			var normal: Image=await _raster(source,direction,-1)
			if normal.is_empty():_finish(source);return
			_save(normal,direction+"_normal47",{"kind":"canonical_reference","direction":direction})
			var textures: Array[Texture2D]=[]
			var contact: Image
			for index: int in range(9):
				var image: Image=await _raster(source,direction,index)
				if image.is_empty():_finish(source);return
				if index in [0,8]:check(image.get_data()==normal.get_data(),"Full native canonical idle RGBA "+direction+"/"+str(index))
				if index==4:contact=image
				_save(image,direction+"_key%02d_actual47"%index,{"direction":direction,"frame":index,"kind":"source_pose"})
				textures.append(ImageTexture.create_from_image(image))
			var tinted: Image=await _raster(source,direction,4,Color(.72,.84,.93,1))
			var same_alpha: bool=true
			var changed_rgb: bool=false
			for y: int in range(152):
				for x: int in range(160):
					var a: Color=contact.get_pixel(x,y)
					var b: Color=tinted.get_pixel(x,y)
					same_alpha=same_alpha and a.a==b.a
					if a.a>0:changed_rgb=changed_rgb or a!=b
			check(same_alpha and changed_rgb,"Opaque source tint preserves silhouette and reaches body/net "+direction)
			_save(tinted,direction+"_contact_tint47",{"kind":"tint_not_material","direction":direction})
			var board:=Board.new();board.textures=textures;board.direction=direction;board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
			root.add_child(board)
			for page: int in range(5):
				board.page=page;board.queue_redraw()
				for tick: int in range(4):await process_frame
				await RenderingServer.frame_post_draw
				if not _focus_ok():board.queue_free();_finish(source);return
				var image: Image=root.get_texture().get_image()
				check(root.get_visible_rect().size==Vector2(1280,1000) and image.get_size()==Vector2i(1280,1000),"Complete native1280x1000 page")
				var full:=Rect2(0,0,1280,1000)
				for column: int in range(2):
					var x: float=column*640
					for panel: Rect2 in [Rect2(x,80,160,152),Rect2(x+160,80,320,304),Rect2(x,390,640,608)]:check(full.encloses(panel),"Original1/2/4x panels wholly inside viewport")
				_save(image,direction+"_page%02d_literal1_2_4x"%(page+1),{"kind":"whole_source_board","direction":direction,"page":page+1})
			board.queue_free();await process_frame
		check(not focus_lost,"No armed focus loss in source batch")
		_focus_event("all_source_readbacks_finished");focus_armed=false
	check(source.loads==1 and source.png_reads==33 and source.textures.size()==33,"No prepare/draw source reload or per-frame texture creation")
	for path: String in freeze.pins:check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Source after "+path)
	_finish(source)

func _finish(source: RefCounted) -> void:
	var report: Dictionary={"schema":"lv_net_W_SE_SW_source_native01","passed":failures.is_empty(),"checks":checks,"failures":failures,"capture":capture,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"poses":poses,"clocks":clocks,"images":records,"source_loads":source.loads if source!=null else 0,"PNG_reads":source.png_reads if source!=null else 0,"equipment":{"id":"net","upgradable":false,"tier":0,"four_materials":false},"scope":"Three own full source cycles only, no Main/capture volume/target/normal/family8/E1 acceptance; fixed-rate source samples are not FPS or controller fluency."}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"poses":poses.size(),"images":records.size()}))
	quit(0 if failures.is_empty() else 1)

