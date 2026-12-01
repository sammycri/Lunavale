extends SceneTree
## Own SE source cycle only. Actual47 draw, literal enlarged viewport crops;
## no Main, inventory, tile effect, gameplay clock, dummy gear or publication.
const Body=preload("res://scripts/review/seed_southeast_body01.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const FIXTURE="res://assets/art/action_v6/seed_southeast_pose01/rig_cycle01/fixture.json"
const START=[0,20,50,80,120,160,190,220,250,280,300]
var checks: int=0
var failures: Array[String]=[]
var capture: bool=false
var focus_lost: bool=false
var output_root: String=""
var source_textures: Dictionary={}
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label)
func texture(path: String) -> Texture2D:
	if not source_textures.has(path):
		var image: Image=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
		source_textures[path]=ImageTexture.create_from_image(image)
	return source_textures[path]
func hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for p: String in raw.source_hashes:result[p]=FileAccess.get_sha256(p)
	for p: String in [FIXTURE,"res://scripts/review/seed_southeast_body01.gd","res://tests/review_seed_southeast_cycle01.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/actor_motion_catalog.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v3/actions.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json","res://docs/evidence/e1_seed_w_se_sw_20261030/independent_stills_review01/review01.json","res://project.godot"]:result[p]=FileAccess.get_sha256(p)
	return result

class Gallery extends Node2D:
	var body: RefCounted
	var idle: Dictionary={}
	var items: Array[Dictionary]=[]
	var rendered: int=0
	var okay: bool=true
	var counts: Array[int]=[]
	var caption: String=""
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,720),Color("263b36"));rendered=0;okay=true;counts.clear()
		draw_string(ThemeDB.fallback_font,Vector2(22,28),"Semear SE - fonte propria320/160 - atual47 - sem Main/plantio/publicacao",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(22,55),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		for item: Dictionary in items:
			var at: Vector2=item.at;var target: Vector2=at+Vector2(0.7071067811865476,0.7071067811865476)*25
			draw_line(target-Vector2(2,0),target+Vector2(2,0),Color("70836a"),1)
			draw_line(at-Vector2(3,0),at+Vector2(3,0),Color("70836a"),1)
			if bool(item.get("normal_idle",false)):
				var factor: float=47.0/56.0;var origin: Vector2=(at-Vector2(32,60)*factor+Vector2(0,0)*factor).round();var size: Vector2=(Vector2(64,64)*factor).round()
				draw_texture_rect_region(body.texture(str(idle.path)),Rect2(origin,size),idle.rect);counts.append(0)
			else:
				var pose: Dictionary=body.prepare_diagnostic(float(item.ms)/320.0,at,47,bool(item.available)) if bool(item.get("diagnostic",false)) else body.prepare(float(item.ms)/320.0,at,47,bool(item.available))
				if not pose.get("valid",false):okay=false;continue
				var commands: Array[Dictionary]=Render.resolve_commands(pose.commands,Callable(body,"texture"))
				var draw_ok: bool=Render.draw_commands(self,commands,Color.WHITE) if bool(item.get("diagnostic",false)) else body.draw(self,float(item.ms)/320.0,at,47,Color.WHITE,bool(item.available))
				okay=commands.size()==pose.commands.size() and draw_ok and okay
				counts.append(int(pose.held_grain_visible)+int(pose.grain.visible))
			rendered+=1
			draw_string(ThemeDB.fallback_font,at+Vector2(-82,58),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("e6dfc6"))

func abort_setup(reason: String) -> void:
	check(false,reason)
	var f: FileAccess=FileAccess.open(output_root+"/setup_abort01.json",FileAccess.WRITE)
	if f!=null:f.store_string(JSON.stringify({"scope":"Source-only setup/schema abort before compositor","reason":reason,"checks":checks,"failures":failures,"normal_publication":false},"\t"));f.close()
	print("SEED N CYCLE SETUP ABORT "+reason);quit(2)
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=")and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if output_root.is_empty():output_root="res://test-results/seed_SE_cycle_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/")or ".."in output_root or "\\"in output_root or DirAccess.dir_exists_absolute(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not parsed is Dictionary:abort_setup("Source JSON dictionary required");return
	var body: RefCounted=Body.new()
	# configure validates the complete exact schema, authority and strong textures
	# before any caller traverses fields or invokes prepare/draw.
	if not body.configure(texture):abort_setup("Source configure: "+str(body.error));return
	var raw: Dictionary=parsed;var clip: Dictionary=raw.actors.hero.families.seed.directions.down_right
	var expected_sources: int=clip.body_plane_order.size()+3
	var before: Dictionary=hashes(raw)
	check(body.snapshot().configure_calls==1 and body.snapshot().strong_texture_count==expected_sources and body.snapshot().texture_requests==expected_sources,"Once configured, all declared strong sources held")
	check(not raw.has("equipment")and clip.frames.size()==11 and raw.actors.hero.families.seed.directions.size()==1,"SE-only11keys, body-only no gear")
	check(not body.draw(null,0.0,Vector2.ZERO,47,Color.WHITE,true),"Draw returns false for null canvas before any renderer call")
	var idle: Dictionary=Actor.sample("hero","idle","down_right",0)
	check(str(idle.path)=="res://assets/art/motion_v3/hero/idle/down_right/00.png"and idle.pivot==Vector2(32,60)and idle.registration_offset==Vector2(0,0),"Current normal idleDownRight geometry/source exact")
	var poses: Array[Dictionary]=[];var boundaries: Array[Dictionary]=[]
	for height: float in [47.0,56.0]:
		for feet: Vector2 in [Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
			for available: bool in [false,true]:
				for i: int in range(11):
					var pose: Dictionary=body.prepare(START[i]/320.0,feet,height,available)
					var flight: bool=available and START[i]>=160 and START[i]<250;var held: bool=available and i in [3,4]
					var factor: float=height/56.0
					check(pose.get("valid",false)and pose.frame==i and pose.equipment_mode=="none","Exact authored key without equipment")
					check(pose.body_origin==(feet-Vector2(32,60)*factor+Vector2(0,0)*factor).round()and pose.body_size==(Vector2(64,64)*factor).round(),"Same raster origin/size as current SE idle")
					check(bool(pose.grain.visible)==flight and bool(pose.held_grain_visible)==held and pose.commands.size()==clip.body_plane_order.size()+int(flight or held),"Availability gates only held/flight commands")
					var previous: int=-1000;var ground_index: int=-1;var body_index: int=-1
					for n: int in range(pose.commands.size()):
						var cmd: Dictionary=pose.commands[n];check(int(cmd.depth)>previous,"Actual command array sorted before draw");previous=int(cmd.depth)
						if cmd.path==Body.BASE:body_index=n
						if cmd.path==Body.GRAIN or (held and i==4 and "held_grain"in str(cmd.path)):ground_index=n
					if flight or(held and i==4):check(ground_index>=0 and ground_index>body_index,"Front grain command actually follows opaque body/head")
					if flight:check(pose.grain.landing==feet+Vector2(0.7071067811865476,0.7071067811865476)*25*height/47.0,"Fixed Q25 SE landing independent of hand/head occlusion")
					poses.append({"height":height,"feet":feet,"available":available,"requested_key":i,"pose":pose})
	check(poses.size()==132,"11keys x3fractional feet x2heights x2availability =132")
	for i: int in range(1,11):
		var phase: float=START[i]/320.0;var prior: Dictionary=body.prepare((START[i]-.001)/320.0,Vector2(225.25,330.375),47,true);var exact: Dictionary=body.prepare(phase,Vector2(225.25,330.375),47,true)
		check(prior.frame==i-1 and exact.frame==i,"One microsecond before/exact source key boundary")
		boundaries.append({"key":i,"start_ms":START[i],"prior_ms":START[i]-.001,"prior_key":prior.frame,"exact_key":exact.frame})
	for ms: float in [159.999,160.0,190.0,220.0,249.999,250.0,320.0]:
		var positive: Dictionary=body.prepare(ms/320.0,Vector2(225.25,330.375),47,true);var zero: Dictionary=body.prepare(ms/320.0,Vector2(225.25,330.375),47,false)
		check(bool(positive.grain.visible)==(ms>=160 and ms<250)and not zero.grain.visible and not zero.held_grain_visible,"Exact half-open flight160..250, stock0grainless")
		var body_only: Array[Dictionary]=[]
		for cmd: Dictionary in positive.commands:
			if cmd.path!=Body.GRAIN and not("held_grain"in str(cmd.path)):body_only.append(cmd)
		check(body_only==zero.commands,"Availability never changes body/palm commands or their order")
	check(body.snapshot().configure_calls==1 and body.snapshot().texture_requests==expected_sources,"All source sampling does not reparse/reload textures")
	var images: Array[Dictionary]=[];var actual_visibility: Array[Dictionary]=[];var seam: Array[Dictionary]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(1280,720);root.content_scale_size=Vector2i(1280,720);root.focus_exited.connect(func():focus_lost=true)
		var gallery: Gallery=Gallery.new();gallery.body=body;gallery.idle=idle;gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		gallery.caption="Onze poses47; K3/K5 stills literais; K0/K10 idle literal; grao a frente abaixo da cabeca"
		for i: int in range(11):gallery.items.append({"at":Vector2(110.25+210*(i%6),210.375+310*(i/6)),"ms":START[i],"available":true,"label":"K%d - %dms"%[i,START[i]]})
		root.add_child(gallery);root.grab_focus();DisplayServer.window_move_to_foreground();await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered==11 and gallery.okay,"All eleven actual47 source poses draw")
		var image: Image=root.get_texture().get_image();var file: String=output_root+"/SE_cycle11_actual47.png"
		check(image.save_png(file)==OK,"Save original full1280x720 cycle viewport");images.append({"path":file,"sha256":FileAccess.get_sha256(file),"kind":"Original actual47 source11keys"})
		var zoom: Image=Image.create_empty(1152,384,false,Image.FORMAT_RGBA8)
		for i: int in range(11):
			var at: Vector2=gallery.items[i].at;var crop: Image=image.get_region(Rect2i(int(floor(at.x))-48,int(floor(at.y))-64,96,96));crop.resize(192,192,Image.INTERPOLATE_NEAREST);zoom.blit_rect(crop,Rect2i(0,0,192,192),Vector2i(192*(i%6),192*(i/6)))
		file=output_root+"/SE_cycle11_literal_crops2x.png";check(zoom.save_png(file)==OK,"Literal native47 viewport crops2x, never height94 redraw");images.append({"path":file,"sha256":FileAccess.get_sha256(file),"kind":"Literal nearest2x sourceviewport crops"})
		var cycle_four: Image=Image.create_empty(2304,768,false,Image.FORMAT_RGBA8)
		for i: int in range(11):
			var at: Vector2=gallery.items[i].at
			var crop: Image=image.get_region(Rect2i(int(floor(at.x))-48,int(floor(at.y))-64,96,96))
			crop.resize(384,384,Image.INTERPOLATE_NEAREST)
			cycle_four.blit_rect(crop,Rect2i(0,0,384,384),Vector2i(384*(i%6),384*(i/6)))
		file=output_root+"/SE_cycle11_literal_crops4x.png"
		check(cycle_four.save_png(file)==OK,"Literal native47 cycle viewport crops4x")
		images.append({"path":file,"sha256":FileAccess.get_sha256(file),"kind":"Literal nearest4x full cycle crops, never height188 redraw"})
		gallery.items.clear();gallery.caption="Voo160..250: disponivel acima / estoque0 abaixo; nada de grao sobre cabelo"
		var flow: Array[float]=[120,159.999,160,190,220,249.999,250]
		for row: int in range(2):
			for i: int in range(7):gallery.items.append({"at":Vector2(90.25+180*i,210.375+310*row),"ms":flow[i],"available":row==0,"label":str(flow[i])+"ms - "+("com grao"if row==0 else"estoque0")})
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered==14 and gallery.okay and gallery.counts==[1,1,1,1,1,1,0,0,0,0,0,0,0,0],"Available held/flight and stock0 comparison draws")
		image=root.get_texture().get_image();file=output_root+"/SE_flight_available_stock0_actual47.png";check(image.save_png(file)==OK,"Save whole available/stock0 native view");images.append({"path":file,"sha256":FileAccess.get_sha256(file),"kind":"Original availability/occlusion cards; drawcount does not claim grain visible through body"})
		for i: int in range(7):
			var a: Vector2=gallery.items[i].at;var b: Vector2=gallery.items[i+7].at
			var ca: Image=image.get_region(Rect2i(int(floor(a.x))-48,int(floor(a.y))-64,96,96));var cb: Image=image.get_region(Rect2i(int(floor(b.x))-48,int(floor(b.y))-64,96,96))
			var delta: int=0
			for y: int in range(96):
				for x: int in range(96):
					if ca.get_pixel(x,y)!=cb.get_pixel(x,y):delta+=1
			actual_visibility.append({"ms":flow[i],"available_vs_stock0_actual_RGBA_pixel_differences":delta,"scope":"Pixel differences measure actual visible grain only; zero may be correct physical head/body occlusion, not inventory absence."})
		gallery.items.clear();gallery.caption="Somente DIAGNOSTICO: corpo/cabeca removidos para inspecionar fonte sem oclusor"
		for i: int in range(5):gallery.items.append({"at":Vector2(128.25+256*i,240.375),"ms":[120.0,160.0,190.0,220.0,249.999][i],"available":true,"diagnostic":true,"label":"DIAGNOSTICO - "+str([120.0,160.0,190.0,220.0,249.999][i])+"ms"})
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered==5 and gallery.okay,"Explicit body/head removed diagnostic draws separately")
		image=root.get_texture().get_image();file=output_root+"/SE_front_flight_DIAGNOSTIC_body_removed_actual47.png";check(image.save_png(file)==OK,"Save separate diagnostic original");images.append({"path":file,"sha256":FileAccess.get_sha256(file),"kind":"DIAGNOSTIC ONLY - occluder removed, never game appearance"})
		zoom=Image.create_empty(1920,384,false,Image.FORMAT_RGBA8)
		for i: int in range(5):
			var at: Vector2=gallery.items[i].at;var crop: Image=image.get_region(Rect2i(int(floor(at.x))-48,int(floor(at.y))-64,96,96));crop.resize(384,384,Image.INTERPOLATE_NEAREST);zoom.blit_rect(crop,Rect2i(0,0,384,384),Vector2i(384*i,0))
		file=output_root+"/SE_front_flight_DIAGNOSTIC_literal_crops4x.png";check(zoom.save_png(file)==OK,"Literal diagnostic viewport crops4x");images.append({"path":file,"sha256":FileAccess.get_sha256(file),"kind":"Literal nearest4x diagnostic crops"})
		gallery.items.clear();gallery.caption="Normal idleDownRight / K0 / K10 - registro e tamanho normais literais"
		for i: int in range(3):gallery.items.append({"at":Vector2(200.25+420*i,240.375),"ms":0 if i<2 else 300,"available":false,"normal_idle":i==0,"label":["Normal idleDownRight atual","K0 inicio literal","K10 retorno literal"][i]})
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered==3 and gallery.okay,"Normal idle and both action endpoints actually draw")
		image=root.get_texture().get_image();file=output_root+"/SE_normal_idle_K0_K10_actual47.png";check(image.save_png(file)==OK,"Save original normal-idle/endpoints view");images.append({"path":file,"sha256":FileAccess.get_sha256(file),"kind":"Normal currentSE and literal endpoints at same47 raster"})
		var reference: PackedByteArray=PackedByteArray()
		for i: int in range(3):
			var at: Vector2=gallery.items[i].at;var factor: float=47.0/56.0;var origin: Vector2=(at-Vector2(32,60)*factor+Vector2(0,0)*factor).round();var crop: Image=image.get_region(Rect2i(Vector2i(origin),Vector2i(54,54)))
			if i==0:reference=crop.get_data()
			else:check(crop.get_data()==reference,"Normal idle/K0/K10 exact native54x54RGBA")
			seam.append({"card":i,"origin":origin,"size":Vector2i(54,54),"exact_normal_reference":crop.get_data()==reference})
		check(not focus_lost and DisplayServer.window_is_focused(),"Actual native capture focus remained uninterrupted")
		gallery.queue_free();await process_frame
	var after: Dictionary=hashes(raw);check(before==after,"Own source and normal baseline bytes stable")
	check(body.snapshot().configure_calls==1 and body.snapshot().texture_requests==expected_sources,"Sampling/drawing used only strong cached source textures")
	var report: Dictionary={"scope":"Own SE body-only source11keys320/160;132fractional-height-presence poses. Source presentation only: no Main/action/input/inventory/cost/plot/species/persistence/normalpublication gate.","checks":checks,"failures":failures,"capture":capture,"focus_lost":focus_lost,"samples":poses,"boundaries":boundaries,"PNGs":images,"actual_grain_visibility":actual_visibility,"idle_seams":seam,"cache":body.snapshot(),"sources_before":before,"sources_after":after,"Main_executed":false,"normal_publication":false,"diagnostic_body_removed_is_not_game_appearance":true}
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("SEED SE SOURCE CYCLE01 | samples="+str(poses.size())+" | checks="+str(checks)+" | failures="+str(failures.size()));quit(0 if failures.is_empty()else 1)
