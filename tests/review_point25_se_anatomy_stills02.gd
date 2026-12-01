extends SceneTree
## Small native source gallery only. No Main, input, selector or resource contact.
const Source=preload("res://scripts/review/point25_se_anatomy_stills01.gd")
const FREEZE="res://docs/evidence/e1_point25_se_anatomy_stills_20261030/source_freeze02.json"
const ORIGINS=[Vector2(0.125,0.375),Vector2(120.25,220.375),Vector2(17.125,31.875)]
const TINT=Color(0.72,0.84,0.93,1)
var checks:=0
var failures: Array[String]=[]
var output:=""
var capture:=false
var focus_lost:=false
var focus_armed:=false
var focus_ledger: Array[Dictionary]=[]
var source: RefCounted
var freeze: Dictionary={}
var pose_rows: Array[Dictionary]=[]
var saved_images: Array[Dictionary]=[]
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
class Cell extends Node2D:
	var source: RefCounted
	var id: String
	var feet: Vector2
	var panel:=0
	var okay:=false
	func _draw() -> void:
		var mode: String="legs" if panel==1 else "equipped"
		var pose: Dictionary=source.prepare(id,feet,47.0,mode)
		okay=source.draw_pose(self,pose,TINT if panel==3 else Color.WHITE)
		if okay and panel==2:
			draw_line(pose.primary,pose.tool_origin,Color.YELLOW,1)
			draw_line(pose.secondary,pose.secondary_grip,Color.MAGENTA,1)
			draw_circle(pose.primary,1.5,Color.CYAN,false,1)
			draw_circle(pose.secondary,1.5,Color.YELLOW,false,1)
			draw_circle(pose.tool_origin,0.7,Color.MAGENTA)
class Board extends Node2D:
	var strips: Array[Texture2D]=[] # Strong ownership until native readback.
	var origin: Vector2
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,960),Color("1c2e2a"))
		draw_string(ThemeDB.fallback_font,Vector2(18,24),"SE near02 / far03 - TWO SOURCE STILLS ONLY - feet "+str(origin),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
		for row: int in range(2):
			var y: float=60+440*row
			for panel: int in range(4):
				var x: float=20+310*panel
				draw_string(ThemeDB.fallback_font,Vector2(x,y-10),Source.IDS[row]+" / "+["equipped47","legs diagnostic","grips diagnostic","opaque tint"][panel],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)
				var region:=Rect2(panel*128,0,128,128)
				draw_texture_rect_region(strips[row],Rect2(x,y,128,128),region)
				draw_texture_rect_region(strips[row],Rect2(x,y+140,256,256),region)
		draw_string(ThemeDB.fallback_font,Vector2(18,935),"Original47 + literal nearest2x. No ore, target, damage, playback, family or normal publication approval.",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color.WHITE)
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture":capture=true
		elif argument.begins_with("--evidence-root=") and output.is_empty():output=argument.trim_prefix("--evidence-root=")
		else:quit(2);return
	if output.is_empty() or not output.begins_with("res://test-results/") or ".." in output or DirAccess.dir_exists_absolute(output):quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not parsed is Dictionary or not parsed.get("pins") is Dictionary:quit(2);return
	freeze=parsed
	for path: String in freeze.pins:check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Literal source before "+path)
	source=Source.new()
	check(source.valid,"Source setup: "+str(source.error))
	if not source.valid:finish();return
	for id: String in Source.IDS:
		for feet: Vector2 in ORIGINS:
			var pose: Dictionary=source.prepare(id,feet)
			var legs: Dictionary=source.prepare(id,feet,47,"legs")
			check(pose.get("valid",false) and legs.get("valid",false),"Prepare own source47 "+id+" "+str(feet))
			if not pose.get("valid",false):continue
			check(pose.commands.size()==4 and legs.commands.size()==1,"Two body layers/two rigid tool segments; one legs diagnostic")
			check(pose.primary_error<=2 and pose.secondary_error<=2,"Both composed grips within existing2px policy")
			check(pose.contact_checked==false and pose.contact_expected==null and not pose.publication,"No contact or publication claim")
			check(pose.body_origin==(feet-Vector2(32,60)*(47.0/56.0)).round() and pose.body_size==Vector2(54,81),"Literal source registration and F32 rounding")
			var depths: Array=[]
			for command: Dictionary in pose.commands:
				depths.append(command.depth)
				if command.kind=="equipment":check(command.rotation==2.1 and command.factor==47.0/56.0,"Tool05 rigid rotation/density literal")
			check(depths==[-10,0,10,20],"Handle behind/body/metal/palms order")
			pose_rows.append({"id":id,"feet":[feet.x,feet.y],"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"body_origin":pose.body_origin,"tool_origin":pose.tool_origin,"height":47,"contact_checked":false})
	check(not source.prepare("far02",Vector2.ZERO).get("valid",false),"Rejected predecessor is not a selectable source")
	check(not source.prepare("near02",Vector2.INF).get("valid",false),"Nonfinite feet refuse")
	for height: float in [0,56,94,NAN]:check(not source.prepare("near02",Vector2.ZERO,height).get("valid",false),"Only source47 density "+str(height))
	check(not source.prepare("near02",Vector2.ZERO,47,"contact").get("valid",false),"No invented contact diagnostic mode")
	check(not source.draw_pose(null,source.prepare("near02",Vector2.ZERO)),"Null draw canvas refuses")
	var dummy:=Node2D.new()
	var forged: Dictionary=source.prepare("near02",Vector2.ZERO).duplicate(true)
	forged.commands[0]["source"]=Rect2(9000,0,40,23)
	check(not source.draw_pose(dummy,forged),"Caller-forged texture bounds refuse before draw")
	check(not source.draw_pose(dummy,source.prepare("near02",Vector2.ZERO),Color(NAN,1,1,1)),"Nonfinite tint refuses before draw")
	dummy.free()
	check(source.loads==1 and source.png_reads==13 and source.textures.size()==13,"One setup; thirteen strong cached sources")
	if capture and failures.is_empty():await capture_gallery()
	check(source.loads==1 and source.png_reads==13 and source.textures.size()==13,"Prepare/draw introduce no PNG reload or weak-cache loss")
	for path: String in freeze.pins:check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Literal source after "+path)
	finish()
func _capture_focus_event(event: String) -> void:
	focus_ledger.append({"event":event,"tick_usec":Time.get_ticks_usec(),"focused":DisplayServer.window_is_focused(),"armed":focus_armed})
	if event!="out" or not focus_armed:return
	focus_lost=true
	var file:=FileAccess.open(output+"/focus_abort02.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"reason":"Armed native source focus loss; abort without reacquisition","ledger":focus_ledger,"images_completed":saved_images.size()},"\t",true,true));file.close()
	quit(2)
func _capture_focus_start() -> bool:
	root.focus_entered.connect(func():_capture_focus_event("in"))
	root.focus_exited.connect(func():_capture_focus_event("out"))
	var stable:=0
	for tick: int in range(120):
		if tick%30==0:DisplayServer.window_move_to_foreground();root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:
			focus_armed=true;_capture_focus_event("armed_before_first_source_readback")
			check(true,"Initial native source focus stable for eight frames")
			return true
	check(false,"No stable initial native source focus");return false
func _capture_focus_ok(label: String) -> bool:
	var okay: bool=DisplayServer.window_is_focused() and not focus_lost
	check(okay,label)
	if not okay:quit(2)
	return okay
func capture_gallery() -> void:
	root.content_scale_size=Vector2i(1280,960);root.size=Vector2i(1280,960)
	root.title="Lunavale - Point25 SE two anatomy source stills - DEBUG"
	root.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	if not await _capture_focus_start():return
	for origin_index: int in range(ORIGINS.size()):
		var feet: Vector2=ORIGINS[origin_index]
		var strips: Array[Texture2D]=[]
		for id: String in Source.IDS:
			var viewport:=SubViewport.new();viewport.size=Vector2i(512,128);viewport.transparent_bg=true
			viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
			viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
			var cells: Array[Cell]=[]
			for panel: int in range(4):
				var cell:=Cell.new();cell.source=source;cell.id=id;cell.feet=feet;cell.panel=panel;cell.position=Vector2(panel*128,0)
				viewport.add_child(cell);cells.append(cell)
			root.add_child(viewport)
			await process_frame # Register viewport World2D canvas before camera API.
			if not viewport.is_inside_tree():
				check(false,"Source SubViewport entered tree before canvas transform")
				viewport.queue_free();return
			check(true,"Source SubViewport entered tree before canvas transform")
			# Integer camera offset preserves the ORIGINAL fractional feet/rounding.
			viewport.canvas_transform=Transform2D(0.0,Vector2(48,100)-feet.floor())
			for cell: Cell in cells:cell.queue_redraw()
			for wait_index: int in range(4):await process_frame
			await RenderingServer.frame_post_draw
			for cell: Cell in cells:check(cell.okay,"Native draw source/mode "+id+"/"+str(cell.panel))
			if not _capture_focus_ok("Focused source strip readback after canvas attachment"):
				viewport.queue_free();return
			var image: Image=viewport.get_texture().get_image()
			check(image.get_size()==Vector2i(512,128),"Full four-mode native strip512x128")
			var white: Image=image.get_region(Rect2i(0,0,128,128))
			var tinted: Image=image.get_region(Rect2i(384,0,128,128))
			var alpha_same:=true;var RGB_changed:=false;var opaque_pixels:=0
			for y: int in range(128):
				for x: int in range(128):
					var a: Color=white.get_pixel(x,y);var b: Color=tinted.get_pixel(x,y)
					alpha_same=alpha_same and a.a==b.a
					if a.a>0.0:opaque_pixels+=1;RGB_changed=RGB_changed or a!=b
			check(alpha_same and RGB_changed and opaque_pixels>0,"Opaque tint changes RGB while preserving source silhouette")
			var path: String=output+"/%s_origin%d_original47_modes.png"%[id,origin_index]
			check(image.save_png(path)==OK,"Save full source strip")
			saved_images.append({"path":path,"sha256":FileAccess.get_sha256(path),"kind":"original47 four128px panels","feet":[feet.x,feet.y],"id":id,"modes":["equipped","legs","grips","tint"]})
			strips.append(ImageTexture.create_from_image(image));viewport.queue_free()
		var board:=Board.new();board.strips=strips;board.origin=feet;board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(board)
		for wait_index: int in range(4):await process_frame
		await RenderingServer.frame_post_draw
		if not _capture_focus_ok("Focused complete board readback"):
			board.queue_free();return
		var raster: Image=root.get_texture().get_image()
		check(root.get_visible_rect().size==Vector2(1280,960) and raster.get_size()==Vector2i(1280,960),"Full real gallery viewport1280x960")
		var whole:=Rect2(0,0,1280,960)
		for row: int in range(2):
			for panel: int in range(4):
				check(whole.encloses(Rect2(20+310*panel,60+440*row,128,128)) and whole.encloses(Rect2(20+310*panel,200+440*row,256,256)),"Original and literal2x panel fully in bounds")
		if failures.is_empty():
			var path: String=output+"/source47_origin%d_literal2x_gallery.png"%origin_index
			check(raster.save_png(path)==OK,"Save complete source gallery")
			saved_images.append({"path":path,"sha256":FileAccess.get_sha256(path),"kind":"native47 + literal nearest2x","raster_size":[1280,960],"origin_index":origin_index})
		board.queue_free();await process_frame
	check(not focus_lost,"Capture kept native window focus")
	if not _capture_focus_ok("Focused final source readback boundary"):return
	_capture_focus_event("all_readbacks_finished")
	focus_armed=false
	var ledger_file:=FileAccess.open(output+"/focus_ledger02.json",FileAccess.WRITE)
	if ledger_file!=null:ledger_file.store_string(JSON.stringify({"events":focus_ledger,"focus_lost":focus_lost},"\t",true,true));ledger_file.close()
func finish() -> void:
	var report: Dictionary={"schema":"lv_point25_SE_two_source_native_gallery01","scope":"near02 and far03 only; source composition/grips/tint/legs. No contact, selector, ore, temporal, tier or full-domain approval.","checks":checks,"failures":failures,"passed":failures.is_empty(),"capture":capture,"focus_lost":focus_lost,"poses":pose_rows,"images":saved_images,"cache":source.snapshot() if source!=null else {},"normal_publication":false,"contact_approved":false,"E1_complete":false}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"images":saved_images.size()}))
	quit(0 if failures.is_empty() else 1)
