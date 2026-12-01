extends SceneTree
## SOURCE GALLERY ONLY: native six-frame slime + candidate logical body overlay.
## No Main, combat event, hit eligibility, target placement or gameplay mutation.
const Catalog = preload("res://scripts/enemy_visual_catalog.gd")
const Contact = preload("res://scripts/review/enemy_body_candidates01.gd")
const FREEZE := "res://docs/evidence/e1_enemy_body_candidates_20261030/source_freeze01.json"
var actor_kind := ""
var visual_id := ""
var actor_height := 36.0
var candidate_body := Rect2()
const FEET := Vector2(40,96)
var output_root := ""
var capture := false
var checks := 0
var failures: Array[String] = []
var source_atlas: Texture2D
var frame_textures: Array[Texture2D] = []
var preview_textures: Array[Texture2D] = []
var source_pair_images: Array[Image] = []
var source_before: Dictionary = {}
var source_pins: Dictionary = {}
var focus_armed := false
var focus_lost := false
var focus_ledger: Array[Dictionary] = []
var rows: Array[Dictionary] = []
var images: Array[Dictionary] = []

func _initialize() -> void: _run.call_deferred()
func check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok:failures.append(label);push_error(label)
	return ok

class Pair extends Node2D:
	var actor: Texture2D
	var actor_kind := ""
	var visual_id := ""
	var actor_height := 36.0
	var candidate_body := Rect2()
	var frame := 0
	var draw_record: Dictionary = {}
	func _draw() -> void:
		draw_rect(Rect2(0,0,160,112),Color("1c2e2a"))
		var size: Vector2=Catalog.draw_size(visual_id,frame,actor_height)
		var pivot:=Vector2(size.x/2,size.y)
		var data: Dictionary=Catalog.visual(visual_id)
		if data.has("pivots"):
			var anchor: Array=data.pivots[frame]
			pivot=Vector2(anchor[0],anchor[1])*actor_height/float(data.source_height)
		var destination:=Rect2((FEET-pivot).round(),size.round())
		# Identical size/pivot/rounding as native Main.draw_actor. AtlasTexture
		# region/filter_clip matches ArtLibrary.actor_texture, without loading Main.
		draw_texture_rect(actor,destination,false,Color.WHITE)
		var comparison:=destination
		comparison.position+=Vector2(80,0)
		draw_texture_rect(actor,comparison,false,Color.WHITE)
		var body: Dictionary=Contact.body(actor_kind,FEET+Vector2(80,0))
		if not body.get("valid",false):return
		draw_rect(body.rect,Color(1.0,.63,.19,.12),true)
		draw_rect(body.rect,Color("ffbd64"),false,1.0)
		draw_line(FEET+Vector2(78,0),FEET+Vector2(82,0),Color("8de4df"),1.0)
		draw_line(FEET+Vector2(80,-2),FEET+Vector2(80,2),Color("8de4df"),1.0)
		draw_record={"valid":true,"frame":frame,"source_rect":Catalog.frame_rect(visual_id,frame),"normal_size_unrounded":size,"normal_pivot":pivot,"plain_draw_rect":destination,"overlay_draw_rect":comparison,"plain_feet":FEET,"overlay_feet":FEET+Vector2(80,0),"overlay_body":body.rect,"candidate_profile":candidate_body,"height":actor_height,"same_normal_transforms":true,"diagnostic_only":true,"alpha_eligibility":false}

class Board extends Node2D:
	var previews: Array[Texture2D] = []
	var label := ""
	var body_label := ""
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,1140),Color("1c2e2a"))
		draw_string(ThemeDB.fallback_font,Vector2(12,24),label,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
		draw_string(ThemeDB.fallback_font,Vector2(12,43),body_label,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("d7c9a6"))
		for index: int in range(previews.size()):
			var x: float=(index%2)*640
			var y: float=50+floori(index/2.0)*360
			draw_string(ThemeDB.fallback_font,Vector2(x+5,y+20),"Frame%d"%index,HORIZONTAL_ALIGNMENT_LEFT,155,15,Color.WHITE)
			draw_string(ThemeDB.fallback_font,Vector2(x+5,y+39),"plain / body box",HORIZONTAL_ALIGNMENT_LEFT,155,13,Color("e8d7b7"))
			draw_texture_rect(previews[index],Rect2(x,y+48,160,112),false)
			draw_string(ThemeDB.fallback_font,Vector2(x+5,y+150),"Native1x | literal3x ->",HORIZONTAL_ALIGNMENT_LEFT,155,12,Color("d7c9a6"))
			draw_texture_rect(previews[index],Rect2(x+160,y,480,336),false)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in source_pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	return result

func _focus_event(event: String) -> void:
	focus_ledger.append({"event":event,"armed":focus_armed,"focused":DisplayServer.window_is_focused(),"tick_usec":Time.get_ticks_usec()})
	if event=="out" and focus_armed:
		focus_lost=true
		var file:=FileAccess.open(output_root+"/focus_abort01.json",FileAccess.WRITE)
		if file!=null:file.store_string(JSON.stringify({"reason":"Source gallery lost focus after armed; no reacquire/acceptance","focus":focus_ledger},"\t"));file.close()
		quit(2)

func _focus_start() -> bool:
	root.focus_entered.connect(func():_focus_event("in"))
	root.focus_exited.connect(func():_focus_event("out"))
	var stable:=0
	for index: int in range(120):
		if index%30==0:DisplayServer.window_move_to_foreground();root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:focus_armed=true;_focus_event("armed_source_gallery");return true
	return check(false,"OS did not grant stable source-gallery focus")

func _run() -> void:
	var options: Dictionary={}
	for arg: String in OS.get_cmdline_user_args():
		var key: String=arg.get_slice("=",0)
		if options.has(key):quit(2);return
		options[key]=true
		if arg=="--capture":capture=true
		elif arg.begins_with("--kind="):actor_kind=arg.trim_prefix("--kind=")
		elif arg.begins_with("--evidence-root="):output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if actor_kind not in ["bat","machine","guardian"]:quit(2);return
	visual_id="crystal_crab" if actor_kind=="machine" else actor_kind
	actor_height=72.0 if actor_kind=="guardian" else 36.0
	candidate_body=Contact.BODIES[actor_kind]
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or freeze.get("schema")!="lv_enemy_body_candidates_source_freeze01" or not freeze.get("pins") is Dictionary:quit(2);return
	source_pins=freeze.pins.duplicate(true);source_before=_hashes()
	for path: String in source_pins:check(source_before[path]==str(source_pins[path]),"Frozen source before "+path)
	if not failures.is_empty():_finish();return
	var data: Dictionary=Catalog.visual(visual_id)
	var fps: float=float(data.fps)
	check(Catalog.frame_indices(visual_id)==[0,1,2,3,4,5],"Six literal catalog frames")
	check(candidate_body.size.x>0 and candidate_body.size.y>0,"Finite positive candidate body")
	check(not Contact.body("unknown",FEET).valid and not Contact.body(actor_kind,Vector2.INF).valid,"Unknown species and nonfinite position refuse")
	var source_path: String=str(data.path)
	if not check(source_pins.has(source_path),"Original source PNG is inside closed cohort"):_finish();return
	var image:=Image.new()
	if not check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(source_path))==OK,"Decode literal own slime source PNG"):_finish();return
	image.convert(Image.FORMAT_RGBA8)
	source_atlas=ImageTexture.create_from_image(image)
	for index: int in range(6):
		var rect: Rect2i=Catalog.frame_rect(visual_id,index)
		check(Rect2i(Vector2i.ZERO,image.get_size()).encloses(rect),"Original source frame in PNG bounds")
		var atlas:=AtlasTexture.new();atlas.atlas=source_atlas;atlas.region=Rect2(rect);atlas.filter_clip=true
		frame_textures.append(atlas)
		var midpoint: float=(float(index)+.5)/fps
		check(Catalog.animation_frame(visual_id,"down",midpoint,true)==index,"Actual catalog frame at source interval midpoint")
		var next_time: float=float(index+1)/fps
		check(Catalog.animation_frame(visual_id,"down",next_time-.000001,true)==index and Catalog.animation_frame(visual_id,"down",next_time+.000001,true)==(index+1)%6,"Full750ms cycle boundaries ±1us")
		var size: Vector2=Catalog.draw_size(visual_id,index,actor_height)
		check(size.y==actor_height and size==Vector2(rect.size)*actor_height/float(data.source_height),"Native catalog density, no forced square or per-frame height")
		check(Contact.body(actor_kind,FEET).get("rect")==Rect2(FEET+candidate_body.position,candidate_body.size),"Same logical body every frame, no alpha or shape following")
		rows.append({"frame":index,"interval_seconds":[float(index)/fps,float(index+1)/fps],"catalog_midpoint_seconds":midpoint,"source_rect":rect,"draw_size":size,"body":Rect2(FEET+candidate_body.position,candidate_body.size)})
	check(Catalog.animation_frame(visual_id,"down",6.0/fps,true)==0,"Full source cycle wraps normally")
	check(Catalog.animation_frame(visual_id,"down",.55,false)==(int(data.idle_frame) if actor_kind!="bat" else int(.55*fps)%6),"Native idle/hover distinction preserved")
	if capture and failures.is_empty():
		root.size=Vector2i(1280,1140);root.content_scale_size=Vector2i(1280,1140);root.title="Lunavale - "+actor_kind+" body source diagnosis - DEBUG"
		if not await _focus_start():_finish();return
		for index: int in range(6):
			var viewport:=SubViewport.new();viewport.size=Vector2i(160,112);viewport.transparent_bg=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
			viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
			var pair:=Pair.new();pair.actor=frame_textures[index];pair.frame=index;pair.actor_kind=actor_kind;pair.visual_id=visual_id;pair.actor_height=actor_height;pair.candidate_body=candidate_body;pair.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
			viewport.add_child(pair);root.add_child(viewport)
			for tick: int in range(3):await process_frame
			await RenderingServer.frame_post_draw
			check(pair.draw_record.get("valid",false),"Normal source draw and fixed diagnostic body "+str(index))
			var actual: Image=viewport.get_texture().get_image()
			check(actual.get_size()==Vector2i(160,112) and not actual.is_empty(),"Native36 source pair raster160x112")
			var path: String=output_root+"/frame_%d_native_plain_body.png"%index
			check(actual.save_png(path)==OK,"Save native plain/body source pair")
			images.append({"path":path,"sha256":FileAccess.get_sha256(path),"size":[160,112],"frame":index,"literal_native_height":actor_height,"draw":pair.draw_record.duplicate(true),"diagnostic_overlay_only":true})
			source_pair_images.append(actual)
			preview_textures.append(ImageTexture.create_from_image(actual));viewport.queue_free();await process_frame
			check(not focus_lost and DisplayServer.window_is_focused(),"Focused source pair readback "+str(index))
		var board:=Board.new();board.previews=preview_textures;board.label=actor_kind+" / six native frames / plain + candidate body / SOURCE ONLY";board.body_label=str(candidate_body)+" fixed relative to feet; no alpha eligibility or publication";board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;root.add_child(board)
		for tick: int in range(3):await process_frame
		await RenderingServer.frame_post_draw
		var board_image: Image=root.get_texture().get_image()
		check(root.get_visible_rect().size==Vector2(1280,1140) and board_image.get_size()==Vector2i(1280,1140),"Whole actual gallery1280x1140, no project960x540 crop")
		var bounds:=Rect2(0,0,1280,1140)
		for index: int in range(6):
			var x: float=(index%2)*640;var y: float=50+floori(index/2.0)*360
			check(bounds.encloses(Rect2(x,y+48,160,112)) and bounds.encloses(Rect2(x+160,y,480,336)),"Native1x and literal3x pair fully inside board "+str(index))
			var expected: Image=source_pair_images[index].duplicate()
			expected.convert(Image.FORMAT_RGBA8)
			var actual1x: Image=board_image.get_region(Rect2i(int(x),int(y)+48,160,112));actual1x.convert(Image.FORMAT_RGBA8)
			check(actual1x.get_data()==expected.get_data(),"Board1x is literal opaque native source pair "+str(index))
			expected.resize(480,336,Image.INTERPOLATE_NEAREST)
			var actual3x: Image=board_image.get_region(Rect2i(int(x)+160,int(y),480,336));actual3x.convert(Image.FORMAT_RGBA8)
			check(actual3x.get_data()==expected.get_data(),"Board3x is exact literal nearest enlargement "+str(index))
		if failures.is_empty():
			var path: String=output_root+"/six_frames_native_literal3x.png"
			check(board_image.save_png(path)==OK,"Save complete six-frame board")
			images.append({"path":path,"sha256":FileAccess.get_sha256(path),"size":[1280,1140],"source_pair_size":[160,112],"literal_enlargement":3,"diagnostic_only":true})
		check(not focus_lost and DisplayServer.window_is_focused(),"No lost-focus image accepted")
		_focus_event("readbacks_finished");focus_armed=false
	_finish()

func _finish() -> void:
	var after: Dictionary=_hashes() if not source_before.is_empty() else {}
	if not source_before.is_empty():check(after==source_before,"All source bytes unchanged after source gallery")
	var report: Dictionary={"schema":"lv_enemy_body_candidates_source_gallery01","scope":"Six own catalog frames at native height with fixed candidate body. No Main/action/hit/alpha eligibility/acceptance.","kind":actor_kind,"height":actor_height,"candidate_body":candidate_body,"passed":failures.is_empty(),"checks":checks,"failures":failures,"capture":capture,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"rows":rows,"images":images,"sources_before":source_before,"sources_after":after,"source_atlas_strong":source_atlas!=null,"six_frame_textures_strong":frame_textures.size(),"six_previews_strong":preview_textures.size(),"Main_executed":false,"private_or_personal_save_accessed":false,"body_profile_approved":false,"normal_publication":false,"E1_complete":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"frames":rows.size(),"PNGs":images.size(),"report":output_root+"/report01.json"}))
	quit(0 if failures.is_empty() else 1)
