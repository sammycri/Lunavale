extends SceneTree
## Two source stills only. No Main, action playback, input, hit, event or gameplay acceptance.
const Source = preload("res://scripts/review/sword_east_stills_source03.gd")
const FREEZE := "res://docs/evidence/e1_sword_e_stills_20261030/source_freeze04.json"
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
		draw_rect(Rect2(0,0,1280,800),Color("1c2e2a"))
		draw_string(ThemeDB.fallback_font,Vector2(20,30),"SWORD E / STARTER - normal + K1 preparation + K2 cut - SOURCE ONLY",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color.WHITE)
		for index: int in range(textures.size()):
			var x: float=20+index*420
			draw_string(ThemeDB.fallback_font,Vector2(x,65),["Normal idle literal","K1 - own preparation / metadata40ms","K2 - own cut / metadata120ms"][index],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color.WHITE)
			draw_texture_rect(textures[index],Rect2(x,80,96,100),false)
			draw_texture_rect(textures[index],Rect2(x,180,192,200),false)
			draw_texture_rect(textures[index],Rect2(x,380,384,400),false)
func registration_tests() -> void:
	var valid_data: Dictionary={"canvas":[64.0,64.0],"pivot":[32.0,60.0],"registration_offset":[0.0,0.0],"scale_height":56.0}
	check(Source._fixed_registration(valid_data),"JSON float registration accepted by exact numeric value")
	var integer_data: Dictionary={"canvas":[64,64],"pivot":[32,60],"registration_offset":[0,0],"scale_height":56}
	check(Source._fixed_registration(integer_data),"Integer registration accepted by exact numeric value")
	var malformed: Array=[null,{},"64,64",true,[],[64],[64,64,64],[true,64],["64",64],[64.25,64],[NAN,64],[INF,64],[-INF,64]]
	for field: String in ["canvas","pivot","registration_offset"]:
		for value: Variant in malformed:
			var changed: Dictionary=valid_data.duplicate(true)
			changed[field]=value
			check(not Source._fixed_registration(changed),"Malformed registration refuses before decode: "+field+" / "+str(value))
		var missing: Dictionary=valid_data.duplicate(true);missing.erase(field)
		check(not Source._fixed_registration(missing),"Missing registration refuses: "+field)
		var wrong: Dictionary=valid_data.duplicate(true);wrong[field]=[1.0,2.0]
		check(not Source._fixed_registration(wrong),"Wrong exact registration refuses: "+field)
	for value: Variant in [null,{},[],"56",true,NAN,INF,-INF,55.0,56.5]:
		var changed: Dictionary=valid_data.duplicate(true);changed.scale_height=value
		check(not Source._fixed_registration(changed),"Malformed scale refuses before decode: "+str(value))
	var missing: Dictionary=valid_data.duplicate(true);missing.erase("scale_height")
	check(not Source._fixed_registration(missing),"Missing scale refuses before decode")
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture": capture=true
		elif arg.begins_with("--evidence-root="):output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if output_root.is_empty():output_root="res://test-results/sword_E_stills_%d"%OS.get_process_id()
	if not output_root.begins_with("res://test-results/") or ".." in output_root or DirAccess.dir_exists_absolute(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary:quit(2);return
	for path: String in freeze.pins:check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Frozen source before "+path)
	registration_tests()
	var source: RefCounted=Source.new()
	check(source.valid,"Source setup: "+str(source.error))
	if not source.valid:_finish([]);return
	var poses: Array[Dictionary]=[]
	for index: int in range(2):
		for feet: Vector2 in [Vector2.ZERO,Vector2(120.25,220.375),Vector2(17.125,31.875)]:
			for height: float in [47.0,56.0,94.0]:
				var pose: Dictionary=source.prepare(index,feet,height)
				check(pose.get("valid",false),"Prepare %d/%s/%s"%[index,feet,height])
				if pose.get("valid",false):
					check(float(pose.primary_error)<=2.0,"Opaque primary grip <=2px")
					check(float(pose.contact_error)<=0.708,"Fixed blade marker raster rounding")
					check(pose.commands.size()==4,"Exactly three own body layers + one rigid tool")
					poses.append({"index":index,"feet":[feet.x,feet.y],"height":height,"primary_error":pose.primary_error,"blade_marker_error":pose.contact_error})
	check(not source.prepare(-1,Vector2.ZERO).get("valid",false),"No unknown still")
	check(not source.prepare(2,Vector2.ZERO).get("valid",false),"Only two stills")
	check(not source.prepare(0,Vector2.INF).get("valid",false),"Nonfinite actor refuses")
	check(not source.prepare(0,Vector2.ZERO,0).get("valid",false),"Nonpositive size refuses")
	check(not source.draw_pose(null,source.prepare(0,Vector2.ZERO)),"Null canvas refuses")
	check(source.loads==1 and source.textures.size()==6,"One setup with six strongly cached PNG sources")
	var images: Array[Dictionary]=[]
	if capture and failures.is_empty():
		var window: Window=root
		window.content_scale_size=Vector2i(1280,800)
		window.size=Vector2i(1280,800);window.title="Lunavale - sword E two source stills - DEBUG"
		window.focus_exited.connect(func(): focus_lost=true)
		window.grab_focus()
		var previews: Array[Texture2D]=[]
		for index: int in [-1,0,1]:
			var viewport:=SubViewport.new();viewport.size=Vector2i(96,100);viewport.transparent_bg=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
			viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
			var still:=Still.new();still.source=source;still.index=index;viewport.add_child(still);root.add_child(viewport)
			for wait_index: int in range(4):await process_frame
			await RenderingServer.frame_post_draw
			check(still.okay,"Native draw %d"%index)
			var image: Image=viewport.get_texture().get_image();check(not image.is_empty(),"Native image %d"%index)
			var path: String=output_root+"/still_%d_47.png"%index
			check(image.save_png(path)==OK,"Save native image")
			images.append({"path":path,"sha256":FileAccess.get_sha256(path),"kind":"normal" if index<0 else "own_still","literal_size":[96,100]})
			previews.append(ImageTexture.create_from_image(image));viewport.queue_free()
		var board:=Board.new();board.textures=previews;board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;root.add_child(board)
		for wait_index: int in range(4):await process_frame
		await RenderingServer.frame_post_draw
		var image: Image=root.get_texture().get_image();var path: String=output_root+"/normal_K1_K2_literal_1_2_4x.png"
		check(root.get_visible_rect().size==Vector2(1280,800),"Gallery real viewport1280x800")
		check(image.get_size()==Vector2i(1280,800),"Gallery raster1280x800 before save")
		var full: Rect2=Rect2(Vector2.ZERO,Vector2(1280,800))
		for column: int in range(3):
			var x: float=20+column*420
			for panel: Rect2 in [Rect2(x,80,96,100),Rect2(x,180,192,200),Rect2(x,380,384,400)]:
				check(full.encloses(panel),"Literal1/2/4x panel inside real viewport: "+str(column)+" / "+str(panel))
		if failures.is_empty():
			check(image.save_png(path)==OK,"Save complete gallery")
			images.append({"path":path,"sha256":FileAccess.get_sha256(path),"kind":"native47 + literal nearest2x/4x","raster_size":[image.get_width(),image.get_height()],"all9panels_in_bounds":true})
		else: check(false,"Refuse saving incomplete gallery")
		check(not focus_lost,"Capture focus remained owned")
	for path: String in freeze.pins:check(FileAccess.get_sha256(path)==str(freeze.pins[path]),"Frozen source after "+path)
	_finish(images,poses)
func _finish(images: Array,poses: Array=[]) -> void:
	var report: Dictionary={"scope":"E starter sword TWO SOURCE STILLS ONLY; no cycle/Main/tier/family/publication/E1 acceptance","checks":checks,"failures":failures,"passed":failures.is_empty(),"capture":capture,"focus_lost":focus_lost,"images":images,"poses":poses,"Main_executed":false,"paid_AI_jobs":0}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t"));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"report":output_root+"/report01.json"}));quit(0 if failures.is_empty() else 1)
