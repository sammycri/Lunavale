extends SceneTree
## Two own body-only source stills. No Main, Game transaction, catalog mutation,
## motion/controller, inventory, cycle or publication. Textures strongly owned.
const FIXTURE="res://assets/art/action_v6/seed_southeast_pose01/rig_stills01/fixture.json"
const FIXTURE_SHA="0b35c54d712d27d67eeeb2ed1afe82a7839a80be69a2dff8ba04f5442045b013"
const Actor=preload("res://scripts/actor_motion_catalog.gd")
var checks: int=0
var failures: Array[String]=[]
var capture: bool=false
var focus_lost: bool=false
var output_root: String=""
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label)
func number(v: Variant) -> bool:return (v is int or v is float) and is_finite(float(v))
func vector(v: Variant,count: int=2) -> bool:
	if not v is Array or v.size()!=count:return false
	for n: Variant in v:
		if not number(n):return false
	return true
func point(v: Array) -> Vector2:return Vector2(float(v[0]),float(v[1]))
func rect(v: Array) -> Rect2:return Rect2(float(v[0]),float(v[1]),float(v[2]),float(v[3]))
func issues(raw: Variant) -> Array[String]:
	var result: Array[String]=[]
	if not raw is Dictionary or raw.has("equipment"):result.append("Root body-only dictionary, no equipment");return result
	if not raw.get("source_hashes") is Dictionary:result.append("PNG pin dictionary missing");return result
	for p: Variant in raw.source_hashes:
		if not p is String or not raw.source_hashes[p] is String or not p.begins_with("res://") or ".." in p:result.append("Invalid source pin path/hash")
	var cursor: Variant=raw
	for k: String in ["actors","hero","families","seed","directions","down_right"]:
		if not cursor is Dictionary or not cursor.has(k):result.append("Missing source hierarchy:"+k);return result
		cursor=cursor[k]
	if not cursor is Dictionary:result.append("Clip dictionary required");return result
	var clip: Dictionary=cursor
	if clip.get("equipment_mode")!="none" or not clip.get("dataset_id") is String:result.append("Body-only clip identity required")
	if raw.get("normal_publication")!=false:result.append("Source cannot publish")
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:
		if not vector(clip.get(key)):result.append("Invalid clip vector:"+key)
	for key: String in ["scale_height","duration_ms","contact_ms","contact_frame","contact_phase"]:
		if not number(clip.get(key)):result.append("Invalid clip number:"+key)
	var plane_spec: Variant=clip.get("body_plane_order")
	if not plane_spec is Array or plane_spec.is_empty():result.append("Declared body plane order required");return result
	var ids: Dictionary={};var plane_depths: Dictionary={};var previous: int=-1000
	for plane: Variant in plane_spec:
		if not plane is Dictionary or not plane.get("id") is String or str(plane.id).is_empty() or not number(plane.get("depth")):result.append("Invalid body plane declaration");continue
		if float(plane.depth)!=floorf(float(plane.depth)) or int(plane.depth)<=previous or ids.has(str(plane.id)) or plane_depths.has(int(plane.depth)):result.append("Duplicate/unordered declared body plane")
		ids[str(plane.id)]=true;plane_depths[int(plane.depth)]=true;previous=int(plane.depth)
	if not result.is_empty():return result
	if not clip.get("frames") is Array or clip.frames.size()!=2:result.append("Exactly two stills required");return result
	for i: int in range(2):
		var f: Variant=clip.frames[i]
		if not f is Dictionary:result.append("Frame dictionary required");continue
		if not f.get("key") is String or not number(f.get("start_phase")) or not vector(f.get("primary_hand")) or not vector(f.get("secondary_hand")) or not f.get("held_grain_visible") is bool or not f.get("secondary_active") is bool or not f.get("hand_plane") is String or not vector(f.get("shoulder")) or not vector(f.get("elbow")):result.append("Invalid still rig fields")
		if i==0 and f.get("release_socket")!=null:result.append("Pouch has no release socket")
		if i==1 and not vector(f.get("release_socket")):result.append("Open hand requires authored release socket")
		if not f.get("layers") is Array or f.layers.size()!=plane_spec.size():result.append("Every declared body plane required");continue
		var depths: Dictionary={};var layer_index: int=0
		for l: Variant in f.layers:
			if not l is Dictionary or not l.get("id") is String or not l.get("path") is String or not vector(l.get("rect"),4) or not number(l.get("depth")):result.append("Invalid body layer");continue
			if not raw.source_hashes.has(str(l.path)) or point([l.rect[2],l.rect[3]])!=Vector2(64,64) or rect(l.rect)!=Rect2(64*i,0,64,64):result.append("Source layer must be pinned exact native64 still")
			if float(l.depth)!=floorf(float(l.depth)) or str(l.id)!=str(plane_spec[layer_index].id) or int(l.depth)!=int(plane_spec[layer_index].depth) or depths.has(int(l.depth)):result.append("Ambiguous/foreign body depth")
			depths[int(l.depth)]=true;layer_index+=1
		var held: Variant=f.get("held_grain_layer")
		if not held is Dictionary or not held.get("path") is String or not vector(held.get("rect"),4) or not number(held.get("depth")):result.append("Missing separate held grain")
		elif float(held.depth)!=floorf(float(held.depth)) or depths.has(int(held.depth)):result.append("Ambiguous separate grain depth")
		elif not raw.source_hashes.has(str(held.path)) or rect(held.rect)!=Rect2(64*i,0,64,64):result.append("Held grain exact source rectangle/pin")
	for key: String in ["seed_vfx","idle_reference"]:
		var entry: Variant=raw.get(key)
		if not entry is Dictionary:result.append("Missing "+key);continue
		if not entry.get("path") is String or not entry.get("sha256") is String or not vector(entry.get("rect"),4):result.append("Invalid "+key)
	var vfx: Variant=raw.get("seed_vfx")
	if vfx is Dictionary:
		if not vfx.get("grains_require_captured_availability") is bool or not vfx.get("release_plane") is String or not number(vfx.get("release_depth")):result.append("Invalid availability/physical-plane contract")
		elif float(vfx.release_depth)!=floorf(float(vfx.release_depth)) or plane_depths.has(int(vfx.release_depth)):result.append("Ambiguous grain release depth")
	var reference: Variant=raw.get("idle_reference")
	if reference is Dictionary:
		for key: String in ["canvas","pivot","registration_offset"]:
			if not vector(reference.get(key)):result.append("Invalid idle reference geometry:"+key)
		if not number(reference.get("scale_height")):result.append("Invalid idle reference density")
	return result
func hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for p: String in raw.source_hashes:result[p]=FileAccess.get_sha256(p)
	for p: String in [FIXTURE,"res://tests/review_seed_southeast_stills01.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/actor_motion_catalog.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v3/actions.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json","res://project.godot"]:result[p]=FileAccess.get_sha256(p)
	return result

class Gallery extends Node2D:
	var fixture: Dictionary={}
	var clip: Dictionary={}
	var textures: Dictionary={}
	var rendered: int=0
	var grain_instances: Array[int]=[]
	var cards: Array[Dictionary]=[]
	func body_origin(at: Vector2,height: float=47.0) -> Vector2:
		var factor: float=height/56.0
		return (at-Vector2(32,60)*factor+Vector2(0,0)*factor).round()
	func actor(item: Dictionary) -> void:
		var at: Vector2=item.at;var factor: float=47.0/56.0;var size: Vector2=(Vector2(64,64)*factor).round();var origin: Vector2=body_origin(at)
		var target: Vector2=at+Vector2(0.7071067811865476,0.7071067811865476)*25
		# Fixed ground guide is behind every actor/grain layer; no target fitting.
		draw_line(target+Vector2(-2,0),target+Vector2(2,0),Color("758771"),1)
		draw_line(target+Vector2(0,-2),target+Vector2(0,2),Color("758771"),1)
		var grains: int=0
		if int(item.index)<0:
			draw_texture_rect_region(textures[str(fixture.idle_reference.path)],Rect2(origin,size),Rect2(0,0,64,64))
		else:
			var frame: Dictionary=clip.frames[int(item.index)]
			var commands: Array[Dictionary]=[]
			for l: Dictionary in frame.layers:
				if bool(item.diagnostic) and str(l.id)=="body_base":continue
				commands.append({"path":str(l.path),"source":Rect2(float(l.rect[0]),float(l.rect[1]),64,64),"destination":Rect2(origin,size),"depth":int(l.depth)})
			if bool(item.available) and bool(frame.held_grain_visible):
				var held: Dictionary=frame.held_grain_layer;commands.append({"path":str(held.path),"source":Rect2(float(held.rect[0]),float(held.rect[1]),64,64),"destination":Rect2(origin,size),"depth":int(held.depth)});grains+=1
			elif bool(item.available):
				var socket: Vector2=origin+Vector2(float(frame.release_socket[0]),float(frame.release_socket[1]))*size/Vector2(64,64)
				# Static original grain at the hand. No executable flight is claimed.
				commands.append({"path":str(fixture.seed_vfx.path),"source":Rect2(0,0,8,8),"destination":Rect2((socket-Vector2(3,2)*factor).round(),(Vector2(8,8)*factor).round()),"depth":int(fixture.seed_vfx.release_depth)});grains+=1
				if bool(item.diagnostic):draw_line(socket,target,Color("69785d"),1)
			commands.sort_custom(func(a: Dictionary,b: Dictionary):return int(a.depth)<int(b.depth))
			for command: Dictionary in commands:draw_texture_rect_region(textures[command.path],command.destination,command.source)
		rendered+=1;grain_instances.append(grains)
		draw_string(ThemeDB.fallback_font,at+Vector2(-170,67),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("e6dfc6"))
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,720),Color("263b36"));rendered=0;grain_instances.clear()
		draw_string(ThemeDB.fallback_font,Vector2(24,30),"Semear SE - duas poses proprias - corpo64/P32,60/REG0,0",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(24,56),"Grao original separado; disponibilidade so visual; guia Q25; sem ciclo/Main/plantio/publicacao",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		for item: Dictionary in cards:actor(item)

func abort_setup(reason: String,details: Array[String]) -> void:
	var file: FileAccess=FileAccess.open(output_root+"/setup_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"scope":"Source schema/setup abort, no native gameplay gate","reason":reason,"issues":details,"checks":checks,"failures":failures,"normal_publication":false},"\t"));file.close()
	print("SEED SE STILLS SETUP ABORT: "+reason);quit(2)
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if output_root.is_empty():output_root="res://test-results/seed_SE_stills_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".."in output_root or "\\"in output_root or DirAccess.dir_exists_absolute(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	if FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:abort_setup("Exact fixture pin required",["fixture_sha256"]);return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE));var bad: Array[String]=issues(parsed)
	if not bad.is_empty():abort_setup("Complete source schema required before compositor",bad);return
	var raw: Dictionary=parsed;var clip: Dictionary=raw.actors.hero.families.seed.directions.down_right;var before: Dictionary=hashes(raw)
	check(clip.dataset_id=="hero_seed_SE_stills01_bodyonly","Own unique SE dataset prefix")
	check(raw.source_hashes.size()==clip.body_plane_order.size()+3,"Declared body sources plus held grain/original grain/idle")
	check(bool(clip.frames[0].held_grain_visible) and not bool(clip.frames[1].held_grain_visible),"Held grain only on pinch")
	check(clip.equipment_mode=="none" and raw.actors.hero.families.seed.directions.size()==1 and not raw.has("equipment"),"Only SE body-only source, no gear dummy or complete-family disguise")
	check(point(clip.canvas)==Vector2(64,64)and point(clip.pivot)==Vector2(32,60)and point(clip.registration_offset)==Vector2(0,0)and float(clip.scale_height)==56.0,"Current normal SE geometry retained")
	check(int(clip.duration_ms)==320 and int(clip.contact_ms)==160,"Future action320/160 only, no executable cycle claim")
	check(bool(raw.seed_vfx.grains_require_captured_availability)and str(raw.seed_vfx.release_plane)=="front_body_below_head"and int(raw.seed_vfx.release_depth)==30,"Availability affects grain only; release in front below head")
	var idle: Dictionary=Actor.sample("hero","idle","down_right",0)
	check(not idle.is_empty()and str(idle.path)==str(raw.idle_reference.path)and idle.pivot==Vector2(32,60)and idle.registration_offset==Vector2(0,0),"Actual current normal idleDownRight source and registration")
	var gallery: Gallery=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;gallery.fixture=raw;gallery.clip=clip
	for p: String in raw.source_hashes:
		check(FileAccess.get_sha256(p)==str(raw.source_hashes[p]),"Exact source PNG "+p)
		var source: Image=Image.new();var okay: bool=source.load_png_from_buffer(FileAccess.get_file_as_bytes(p))==OK
		check(okay,"Actual source PNG decodes "+p)
		if okay:
			var expected: Vector2i=Vector2i(8,8) if p==str(raw.seed_vfx.path) else Vector2i(64,64) if p==str(raw.idle_reference.path) else Vector2i(128,64)
			check(source.get_size()==expected,"Complete source image dimensions "+p)
			gallery.textures[p]=ImageTexture.create_from_image(source)
	if not failures.is_empty():gallery.free();abort_setup("Source hash/texture validation",failures.duplicate());return
	var geometry: Array[Dictionary]=[]
	for height: float in [47.0,56.0]:
		for feet: Vector2 in [Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
			var factor: float=height/56.0;var origin: Vector2=(feet-Vector2(32,60)*factor+Vector2(0,0)*factor).round();var size: Vector2=(Vector2(64,64)*factor).round()
			var registered_ground: Vector2=feet+Vector2(0,0)*factor+(point(clip.contact_native)-Vector2(32,60))*factor
			check(registered_ground.distance_to(feet+Vector2(0.7071067811865476,0.7071067811865476)*25*height/47.0)<.001,"Fixed registered Q25 target, no pose/hand fitting")
			for i: int in range(2):
				var palm: Vector2=origin+point(clip.frames[i].primary_hand)*size/Vector2(64,64)
				check(palm.is_finite(),"Authored real palm finite")
				geometry.append({"pose":i,"height":height,"feet":feet,"origin":origin,"size":size,"palm":palm,"ground":registered_ground,"source_release":clip.frames[i].release_socket,"plane":clip.frames[i].hand_plane})
	var pngs: Array[Dictionary]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(1280,720);root.content_scale_size=Vector2i(1280,720);root.focus_exited.connect(func():focus_lost=true)
		gallery.cards=[{"at":Vector2(210.25,210.375),"index":-1,"available":false,"diagnostic":false,"label":"Normal idleDownRight atual"},{"at":Vector2(640.25,210.375),"index":0,"available":true,"diagnostic":false,"label":"Pinca SE - com grao"},{"at":Vector2(1060.25,210.375),"index":1,"available":true,"diagnostic":false,"label":"Abrir SE - grao a frente abaixo da cabeca"},{"at":Vector2(210.25,500.375),"index":0,"available":false,"diagnostic":false,"label":"Pinca SE - estoque0 sem grao"},{"at":Vector2(640.25,500.375),"index":1,"available":false,"diagnostic":false,"label":"Abrir SE - estoque0 sem grao"},{"at":Vector2(1060.25,500.375),"index":1,"available":true,"diagnostic":true,"label":"DIAGNOSTICO - sem corpo/cabeca"}]
		root.add_child(gallery);root.grab_focus();DisplayServer.window_move_to_foreground();await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered==6 and gallery.grain_instances==[0,1,1,0,0,1],"Normal/available/stock0/explicit diagnostic six cards actually draw")
		var image: Image=root.get_texture().get_image();var file: String=output_root+"/SE_two_stills_stock_idle_diagnostic_1x.png"
		check(image.save_png(file)==OK,"Save original full1280x720 native viewport");pngs.append({"path":file,"sha256":FileAccess.get_sha256(file),"kind":"Original native47 source cards; diagnostic explicitly labeled"})
		var enlarged: Image=Image.create_empty(1152,768,false,Image.FORMAT_RGBA8)
		for i: int in range(6):
			var at: Vector2=gallery.cards[i].at;var crop: Image=image.get_region(Rect2i(int(floor(at.x))-48,int(floor(at.y))-64,96,96));crop.resize(384,384,Image.INTERPOLATE_NEAREST);enlarged.blit_rect(crop,Rect2i(0,0,384,384),Vector2i(384*(i%3),384*(i/3)))
		file=output_root+"/SE_two_stills_native47_nearest4x.png";check(enlarged.save_png(file)==OK,"Save literal viewport crops nearest4x");pngs.append({"path":file,"sha256":FileAccess.get_sha256(file),"kind":"Six literal source viewport crops; no second actor rendering scale"})
		var doubled: Image=Image.create_empty(576,384,false,Image.FORMAT_RGBA8)
		for i: int in range(6):
			var at: Vector2=gallery.cards[i].at
			var crop: Image=image.get_region(Rect2i(int(floor(at.x))-48,int(floor(at.y))-64,96,96))
			crop.resize(192,192,Image.INTERPOLATE_NEAREST)
			doubled.blit_rect(crop,Rect2i(0,0,192,192),Vector2i(192*(i%3),192*(i/3)))
		file=output_root+"/SE_two_stills_native47_nearest2x.png"
		check(doubled.save_png(file)==OK,"Save literal viewport crops nearest2x")
		pngs.append({"path":file,"sha256":FileAccess.get_sha256(file),"kind":"Six literal native47 viewport crops nearest2x; no actor redraw at94"})
		check(not focus_lost and DisplayServer.window_is_focused(),"Native capture continuous focus")
		gallery.queue_free();await process_frame
	else:gallery.free()
	var after: Dictionary=hashes(raw);check(before==after,"Source and normal protected bytes stable")
	var report: Dictionary={"scope":"Two own SE body-only source stills. NormalSE/available/stock0/front-grain/body-head-removed diagnostic. No executable flight/cycle/Main/input/inventory/cost/plant/save/publication gate.","checks":checks,"failures":failures,"capture":capture,"focus_lost":focus_lost,"geometry":geometry,"PNG":pngs,"sources_before":before,"sources_after":after,"normal_publication":false,"Main_executed":false,"cycle_executed":false,"body_and_head_removed_only_in_labeled_diagnostic":true}
	var output: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE);output.store_string(JSON.stringify(report,"\t",true,true));output.close()
	print("SEED SE TWO STILLS01 | checks="+str(checks)+" | failures="+str(failures.size()));quit(0 if failures.is_empty()else 1)
