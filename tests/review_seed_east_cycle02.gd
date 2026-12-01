extends SceneTree
## Source-only body composition. No Game, Main, fake equipment or catalog injection.
const Body=preload("res://scripts/review/seed_east_body01.gd")
const FIXTURE="res://assets/art/action_v6/seed_east_pose01/rig_cycle01/fixture.json"
const START_MS=[0,20,50,80,120,160,190,220,250,280,300]
var checks: int=0
var failures: Array[String]=[]
var capture: bool=false
var output_root: String=""
var focus_lost: bool=false
# Keep strong Resource references until every queued draw/capture has finished.
var source_textures: Dictionary={}

class Gallery extends Node2D:
	var body: RefCounted
	var items: Array=[]
	var rendered: int=0
	var caption: String=""
	var grain_counts: Array[int]=[]
	var draw_okay: bool=true
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("1f2b28"))
		draw_string(ThemeDB.fallback_font,Vector2(20,32),"Semear E | ciclo proprio320/160 | corpo sem equipamento",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,58),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		rendered=0;grain_counts.clear();draw_okay=true
		for item: Dictionary in items:
			var count: int=0
			for multiple: float in [1.0,2.0]:
				var at: Vector2=item.at+Vector2(28 if multiple==1.0 else 88,133)
				var pose: Dictionary=body.prepare(float(item.ms)/320.0,at,47.0*multiple,bool(item.available))
				draw_line(at-Vector2(5,0),at+Vector2(5,0),Color("8c9e83"),1)
				var target: Vector2=at+Vector2(25,0)*multiple
				draw_line(target-Vector2(2,0),target+Vector2(2,0),Color("819b68"),1)
				draw_okay=body.draw(self,float(item.ms)/320.0,at,47.0*multiple,Color.WHITE,bool(item.available)) and draw_okay
				if multiple==1.0:count=int(pose.held_grain_visible)+int(pose.grain.visible)
				draw_string(ThemeDB.fallback_font,at+Vector2(-6,18),str(int(multiple))+"x",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("c0cbb8"))
			grain_counts.append(count);rendered+=1
			draw_string(ThemeDB.fallback_font,item.at+Vector2(4,176),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("e6dfc6"))

func _initialize() -> void:_run.call_deferred()
func _check(value: bool,label: String) -> void:
	checks+=1
	if not value:failures.append(label)
func _texture(path: String) -> Texture2D:
	if not source_textures.has(path):source_textures[path]=load(path) as Texture2D
	return source_textures[path]
func _hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [FIXTURE,"res://tests/review_seed_east_cycle02.gd","res://scripts/review/seed_east_body01.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://assets/art/action_v5/manifest.json","res://project.godot","res://assets/art/motion_v3/hero/idle/right/00.png","res://assets/art/action_v6/seed_south_pose01/grain01/full.png","res://docs/evidence/e1_seed_e_20261030/independent_stills_review01/review01.json","res://docs/evidence/e1_seed_s_integration_20261030/independent_Main_review04/review01.json"]:result[path]=FileAccess.get_sha256(path)
	for frame: Dictionary in raw.actors.hero.families.seed.directions.right.frames:
		for layer: Dictionary in frame.layers:result[str(layer.path)]=FileAccess.get_sha256(str(layer.path))
		result[str(frame.held_grain_layer.path)]=FileAccess.get_sha256(str(frame.held_grain_layer.path))
	return result
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not capture:capture=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root supported");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires GPU");quit(2);return
	if output_root.is_empty():output_root="res://test-results/seed_e_cycle_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Use a new bounded test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var before: Dictionary=_hashes(raw)
	var clip: Dictionary=raw.actors.hero.families.seed.directions.right
	_check(clip.equipment_mode=="none" and not raw.has("equipment"),"Explicit body-only, no dummy gear")
	_check(clip.frames.size()==11 and int(clip.contact_frame)==5 and float(clip.contact_phase)==0.5,"Eleven poses; contact key5")
	_check(int(clip.duration_ms)==320 and int(clip.contact_ms)==160,"Native320/160 clock declaration")
	_check(raw.seed_vfx.grains_require_captured_availability==true,"Captured availability source contract")
	var durations: Array[int]=[20,30,30,40,40,30,30,30,30,20,20]
	for i: int in range(11):_check(int(clip.frames[i].start_ms)==START_MS[i] and int(clip.frames[i].duration_ms)==durations[i],"Literal authored clock K"+str(i))
	var body: RefCounted=Body.new()
	_check(body.configure(_texture),"Body-only fixture/texture configure: "+str(body.error))
	var samples: Array=[]
	if failures.is_empty():
		for height: float in [47.0,56.0]:
			for feet: Vector2 in [Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
				for available: bool in [false,true]:
					for i: int in range(11):
						var pose: Dictionary=body.prepare(START_MS[i]/320.0,feet,height,available)
						var flight: bool=available and START_MS[i]>=160 and START_MS[i]<250
						var held: bool=available and i in[3,4]
						var factor: float=height/56.0
						_check(pose.valid and int(pose.frame)==i,"Requested literal source key sampled")
						_check(pose.body_origin==(feet-Vector2(32,60)*factor+Vector2.ZERO*factor).round() and pose.body_size==(Vector2(64,64)*factor).round(),"Canonical idle raster rectangle")
						_check(bool(pose.grain.visible)==flight and bool(pose.held_grain_visible)==held and pose.commands.size()==3+int(flight or held),"Availability gates held and flight only")
						if flight:_check(pose.grain.landing==feet+Vector2(25,0)*height/47.0,"Flight lands Q25 right at native height")
						samples.append({"height":height,"feet":feet,"available":available,"requested_key":i,"pose":pose})
		for ms: float in [159.999,160.0,190.0,220.0,249.999,250.0,320.0]:
			var positive: Dictionary=body.prepare(ms/320.0,Vector2(225.25,330.375),47.0,true)
			var empty: Dictionary=body.prepare(ms/320.0,Vector2(225.25,330.375),47.0,false)
			_check(bool(positive.grain.visible)==(ms>=160.0 and ms<250.0),"Flight exact presentation boundary "+str(ms))
			_check(not empty.grain.visible and not empty.held_grain_visible and empty.commands.size()==3,"Stock0 source preview retains body, no grain "+str(ms))
			_check(positive.commands.slice(0,3)==empty.commands,"Availability never alters body source commands")
	var pngs: Array[String]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=Gallery.new();gallery.body=body;gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		gallery.caption="Onze poses1x/2x | K4/K5 literais | repousoE literal | sem Main/plantio"
		for i: int in range(11):gallery.items.append({"at":Vector2((i%6)*160,80+floori(i/6.0)*210),"ms":START_MS[i],"available":true,"label":"K%d |%dms"%[i,START_MS[i]]})
		root.add_child(gallery);root.grab_focus();await process_frame;await RenderingServer.frame_post_draw
		_check(gallery.rendered==11 and gallery.draw_okay,"Eleven source poses draw1x/2x")
		var path: String=output_root+"/cycle_11poses_1x_2x.png"
		_check(root.get_texture().get_image().save_png(path)==OK,"Save complete original source viewport");pngs.append(path)
		gallery.items.clear();gallery.caption="Voo160..250 | acima disponível / abaixo vazio | comparacao declarada, sem inventario"
		var flight_ms: Array[float]=[120.0,159.999,160.0,190.0,220.0,249.999,250.0]
		for row: int in range(2):
			for i: int in range(7):gallery.items.append({"at":Vector2(i*137,80+row*210),"ms":flight_ms[i],"available":row==0,"label":str(flight_ms[i])+"ms"})
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		_check(gallery.rendered==14 and gallery.draw_okay and gallery.grain_counts==[1,1,1,1,1,1,0,0,0,0,0,0,0,0],"Available flight/held and zero-grain row")
		path=output_root+"/flight_available_empty_1x_2x.png"
		_check(root.get_texture().get_image().save_png(path)==OK,"Save original flight and absence viewport");pngs.append(path)
		_check(not focus_lost and DisplayServer.window_is_focused(),"Viewport remained focused")
		gallery.queue_free();await process_frame
	var after: Dictionary=_hashes(raw)
	_check(before==after,"All normal and source hashes stable")
	var report: Dictionary={"scope":"Own seedE body-only source cycle and presentation flight. Declared availability only; no native inventory/Main/input/save/seed species transaction/family/publication acceptance.","is_gate":false,"normal_publication":false,"checks":checks,"failures":failures,"capture":capture,"PNGs":pngs,"focus_lost":focus_lost,"samples":samples,"sources_before":before,"sources_after":after}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("SEED E SOURCE CYCLE | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
