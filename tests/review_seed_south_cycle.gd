extends SceneTree
## Deliberately body-only opt-in compositor for source cycle. Core currently
## requires gear; do not forge a dummy tool or inject this into its catalog.
const FIXTURE:="res://assets/art/action_v6/seed_south_pose01/rig_cycle01/fixture.json"
var checks:=0
var failures: Array[String]=[]
var capture:=false
var output_root:=""
var focus_lost:=false

class Gallery extends Node2D:
	var items: Array=[]
	var textures: Dictionary={}
	var rendered:=0
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("1f2b28"))
		draw_string(ThemeDB.fallback_font,Vector2(20,32),"Semear S | ciclo proprio320/160 |11 poses1x/2x",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,58),"Corpo sem equipamento | K4/K5 literais | sem Main ou plantio",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("c0cbb8"))
		rendered=0
		for item: Dictionary in items:
			for multiple: float in [1.0,2.0]:
				var at: Vector2=item.at+Vector2(35 if multiple==1.0 else 110,140)
				var factor: float=47.0/56.0*multiple
				var size: Vector2=(Vector2(64,64)*factor).round()
				var origin: Vector2=(at-Vector2(32,60)*factor+Vector2.ZERO*factor).round()
				draw_line(at-Vector2(8,0),at+Vector2(8,0),Color("8c9e83"),1)
				for layer: Dictionary in item.frame.layers:
					draw_texture_rect_region(textures[str(layer.path)],Rect2(origin,size),Rect2(float(layer.rect[0]),float(layer.rect[1]),float(layer.rect[2]),float(layer.rect[3])))
				if bool(item.frame.held_grain_visible):
					var held: Dictionary=item.frame.held_grain_layer
					draw_texture_rect_region(textures[str(held.path)],Rect2(origin,size),Rect2(float(held.rect[0]),float(held.rect[1]),float(held.rect[2]),float(held.rect[3])))
				draw_string(ThemeDB.fallback_font,at+Vector2(-8,17),str(int(multiple))+"x",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("c0cbb8"))
			rendered+=1
			draw_string(ThemeDB.fallback_font,item.at+Vector2(8,190),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("e6dfc6"))

func _initialize() -> void:_run.call_deferred()
func _check(value: bool,label: String) -> void:
	checks+=1
	if not value:failures.append(label)
func _hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [FIXTURE,"res://tests/review_seed_south_cycle.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://assets/art/action_v5/manifest.json","res://project.godot"]:result[path]=FileAccess.get_sha256(path)
	for frame: Dictionary in raw.actors.hero.families.seed.directions.down.frames:
		for layer: Dictionary in frame.layers:result[str(layer.path)]=FileAccess.get_sha256(str(layer.path))
		result[str(frame.held_grain_layer.path)]=FileAccess.get_sha256(str(frame.held_grain_layer.path))
	return result
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not capture:capture=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root are supported");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires GPU");quit(2);return
	if output_root.is_empty():output_root="res://test-results/seed_s_cycle_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Use a new bounded test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var before: Dictionary=_hashes(raw)
	var clip: Dictionary=raw.actors.hero.families.seed.directions.down
	_check(clip.equipment_mode=="none" and not raw.has("equipment"),"Explicit body-only source; no dummy gear")
	_check(clip.frames.size()==11 and int(clip.contact_frame)==5 and float(clip.contact_phase)==0.5,"Eleven poses with release160ms of320ms")
	var literal_ms: Array[int]=[0,20,50,80,120,160,190,220,250,280,300]
	var literal_durations: Array[int]=[20,30,30,40,40,30,30,30,30,20,20]
	_check(int(clip.duration_ms)==320 and int(clip.contact_ms)==160,"Exact native action clock declaration")
	for index: int in range(clip.frames.size()):
		_check(int(clip.frames[index].start_ms)==literal_ms[index] and int(clip.frames[index].duration_ms)==literal_durations[index] and absf(float(clip.frames[index].start_phase)-literal_ms[index]/320.0)<1e-14,"Literal authored phase K"+str(index))
	_check(Vector2(float(clip.canvas[0]),float(clip.canvas[1]))==Vector2(64,64) and Vector2(float(clip.pivot[0]),float(clip.pivot[1]))==Vector2(32,60) and Vector2(float(clip.registration_offset[0]),float(clip.registration_offset[1]))==Vector2.ZERO,"Canonical idle canvas and registration")
	var rectangles: Array=[]
	for height: float in [47.0,56.0]:
		for feet: Vector2 in [Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
			var factor: float=height/56.0
			var origin: Vector2=(feet-Vector2(32,60)*factor+Vector2.ZERO*factor).round()
			var size: Vector2=(Vector2(64,64)*factor).round()
			_check(origin.is_finite() and size.x>0 and size.y>0,"Canonical body rectangle finite")
			rectangles.append({"height":height,"feet":feet,"origin":origin,"size":size})
	var gallery:=Gallery.new()
	gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for frame: Dictionary in clip.frames:
		for layer: Dictionary in frame.layers:
			var path: String=layer.path
			gallery.textures[path]=load(path)
			_check(gallery.textures[path] is Texture2D,"Actual imported body texture "+path)
		gallery.textures[str(frame.held_grain_layer.path)]=load(str(frame.held_grain_layer.path))
		_check(gallery.textures[str(frame.held_grain_layer.path)] is Texture2D,"Actual held grain texture")

	var png_path:=""
	if capture and failures.is_empty():
		root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
		root.focus_exited.connect(func():focus_lost=true)
		for index: int in range(11):gallery.items.append({"at":Vector2((index%6)*160,80+floori(index/6.0)*220),"frame":clip.frames[index],"label":"K%d |%dms"%[index,int(clip.frames[index].start_ms)]})
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw

		_check(gallery.rendered==11,"All11 literal body-only poses draw at1x/2x")
		_check(not focus_lost and DisplayServer.window_is_focused(),"Viewport remained focused")
		png_path=output_root+"/cycle_11poses_1x_2x.png"
		_check(root.get_texture().get_image().save_png(png_path)==OK,"Save original logical viewport")
		gallery.queue_free();await process_frame
	else:gallery.free()
	var after: Dictionary=_hashes(raw)
	_check(before==after,"All normal, fixture, texture and harness sources unchanged")
	var report: Dictionary={"scope":"Eleven authored seed cycle poses through opt-in body-only compositor with canonical body rectangle. Core unchanged. No sampler/Main/input/gameplay/save/family/publication acceptance.","is_gate":false,"normal_publication":false,"checks":checks,"failures":failures,"capture":capture,"PNG":png_path,"focus_lost":focus_lost,"body_rectangles":rectangles,"sources_before":before,"sources_after":after}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("SEED S SOURCE CYCLE | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
