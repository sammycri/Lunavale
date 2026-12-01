extends SceneTree
## Deliberately body-only opt-in compositor for source stills. Core currently
## requires gear; do not forge a dummy tool or inject this into its catalog.
const FIXTURE:="res://assets/art/action_v6/seed_south_pose01/rig_stills02/fixture.json"
var checks:=0
var failures: Array[String]=[]
var capture:=false
var output_root:=""
var focus_lost:=false

class Gallery extends Node2D:
	var items: Array=[]
	var textures: Dictionary={}
	var zoom: Texture2D
	var rendered:=0
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("1f2b28"))
		draw_string(ThemeDB.fallback_font,Vector2(25,38),"Semear S · pinçar na bolsa / abrir a mão",HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(25,66),"Duas poses próprias · corpo sem equipamento · sem ciclo ou plantio",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("c0cbb8"))
		rendered=0
		for item: Dictionary in items:
			var at: Vector2=item.at
			var size: Vector2=(Vector2(64,64)*47.0/56.0).round()
			var origin: Vector2=(at-Vector2(32,60)*47.0/56.0+Vector2.ZERO*47.0/56.0).round()
			var target: Vector2=at+Vector2(0,25)
			draw_rect(Rect2(Vector2(floor(target.x/32.0),floor(target.y/32.0))*32,Vector2(32,32)),Color("819b68"),false,1)
			draw_line(at-Vector2(5,0),at+Vector2(5,0),Color("8c9e83"),1)
			for layer: Dictionary in item.frame.layers:
				draw_texture_rect_region(textures[str(layer.path)],Rect2(origin,size),Rect2(float(layer.rect[0]),float(layer.rect[1]),float(layer.rect[2]),float(layer.rect[3])))
			if bool(item.frame.held_grain_visible):
				var held: Dictionary=item.frame.held_grain_layer
				draw_texture_rect_region(textures[str(held.path)],Rect2(origin,size),Rect2(float(held.rect[0]),float(held.rect[1]),float(held.rect[2]),float(held.rect[3])))
			else:
				# One explicitly diagnostic grain at the authored release socket;
				# line to Q25 is trajectory guidance, never a gameplay transaction.
				var socket: Vector2=origin+Vector2(34,49)*size/Vector2(64,64)
				draw_line(socket,target,Color("a19d65"),1)
				draw_texture_rect_region(textures[item.grain.path],Rect2((socket-Vector2(3,2)*47.0/56.0).round(),(Vector2(8,8)*47.0/56.0).round()),Rect2(0,0,8,8))
			rendered+=1
			draw_string(ThemeDB.fallback_font,at+Vector2(-72,61),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e6dfc6"))
		if zoom!=null:
			draw_texture_rect(zoom,Rect2(560,120,384,384),false)
			draw_string(ThemeDB.fallback_font,Vector2(560,103),"3× dos pixels da pose de soltar1×",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e6dfc6"))

func _initialize() -> void:_run.call_deferred()
func _check(value: bool,label: String) -> void:
	checks+=1
	if not value:failures.append(label)
func _hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [FIXTURE,"res://tests/review_seed_south_stills.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://assets/art/action_v5/manifest.json","res://project.godot",str(raw.seed_vfx.path)]:result[path]=FileAccess.get_sha256(path)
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
	if output_root.is_empty():output_root="res://test-results/seed_s_stills_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Use a new bounded test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var before: Dictionary=_hashes(raw)
	var clip: Dictionary=raw.actors.hero.families.seed.directions.down
	_check(clip.equipment_mode=="none" and not raw.has("equipment"),"Explicit body-only source; no dummy gear")
	_check(clip.frames.size()==2 and int(clip.contact_frame)==1 and float(clip.contact_phase)==0.5,"Exactly pinch/open stills; no full-cycle claim")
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
	gallery.textures[str(raw.seed_vfx.path)]=load(str(raw.seed_vfx.path))
	_check(gallery.textures[str(raw.seed_vfx.path)] is Texture2D,"Own separate seed grain texture")
	var png_path:=""
	if capture and failures.is_empty():
		root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
		root.focus_exited.connect(func():focus_lost=true)
		for index: int in range(2):gallery.items.append({"at":Vector2(225.25+225*index,330.375),"frame":clip.frames[index],"grain":raw.seed_vfx,"label":"Pinçar na bolsa ·1×" if index==0 else "Soltar com palma aberta ·1×"})
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		var image: Image=root.get_texture().get_image()
		gallery.zoom=ImageTexture.create_from_image(image.get_region(Rect2i(386,242,128,128)))
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		_check(gallery.rendered==2,"Both literal body-only poses draw")
		_check(not focus_lost and DisplayServer.window_is_focused(),"Viewport remained focused")
		png_path=output_root+"/two_stills_1x_release3x.png"
		_check(root.get_texture().get_image().save_png(png_path)==OK,"Save original logical viewport")
		gallery.queue_free();await process_frame
	else:gallery.free()
	var after: Dictionary=_hashes(raw)
	_check(before==after,"All normal, fixture, texture and harness sources unchanged")
	var report: Dictionary={"scope":"Two stationary authored seed stills through opt-in explicit body-only compositor with canonical body rectangle; Core remains unchanged. No sampler/Main/input/gameplay/save/cycle/family/publication acceptance.","is_gate":false,"normal_publication":false,"checks":checks,"failures":failures,"capture":capture,"PNG":png_path,"focus_lost":focus_lost,"body_rectangles":rectangles,"sources_before":before,"sources_after":after}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("SEED S TWO STILLS | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
