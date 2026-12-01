extends SceneTree
## Opt-in isolated source gallery. No Main/FishingSession/Save5 or gameplay input.
const Source=preload("res://scripts/review/rod_east_exit_source03.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const FREEZE="res://docs/evidence/e1_rod_e_exit_20261030/source_freeze04.json"
const FEET=[Vector2(215.125,330.375),Vector2(684.75,362.125),Vector2(1000.000183,640)]
const ORDER=["K0","K1","K2","K3","K4","K5","K6","K7","C","R","F","L","H","B","G","idle","M","N2"]
var output: String=""
var capture: bool=false
var reader: RefCounted
var checks: int=0
var failures: Array[String]=[]
var rows: Array[Dictionary]=[]
var rates: Array[Dictionary]=[]
var pngs: Array[Dictionary]=[]
var before: Dictionary={}
var focus_armed: bool=false
var focus_lost: bool=false
var previews: Dictionary={}
var native_images: Dictionary={}
var draws: int=0
var raster_readbacks: Array[Dictionary]=[]

class Sprite extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	var source: RefCounted
	var prepared: Dictionary={}
	var tint: Color=Color.WHITE
	var diagnostic: bool=false
	var reference: bool=false
	var rendered: bool=false
	func _draw() -> void:
		draw_rect(Rect2(0,0,96,100),Color("1c2e2a"))
		if reference:rendered=Renderer.draw_commands(self,Renderer.resolve_commands(prepared.commands,Callable(source,"texture")),tint)
		else:rendered=source.draw_pose(self,prepared,tint,diagnostic)
class Board extends Node2D:
	var title: String=""
	var items: Array[Dictionary]=[]
	var images: Dictionary={}
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,620),Color("1c2e2a"))
		draw_string(ThemeDB.fallback_font,Vector2(10,25),title,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("eadfc1"))
		draw_string(ThemeDB.fallback_font,Vector2(10,47),"SOURCE ONLY / native47 + literal nearest2x / no Main, session, rewards or normal publication",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("b8cbbb"))
		for i: int in range(items.size()):
			var item: Dictionary=items[i]
			var x: int=(i%4)*320;var y: int=62+(i/4)*260
			draw_string(ThemeDB.fallback_font,Vector2(x+5,y+16),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,310,13,Color("eadfc1"))
			draw_texture_rect(images[item.id],Rect2(x+6,y+48,96,100),false)
			draw_texture_rect(images[item.id],Rect2(x+116,y+32,192,200),false)
		draw_string(ThemeDB.fallback_font,Vector2(10,606),"G/K0 storage is a separate optical gate. Native source samples do not certify temporal Main fluency.",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("b8cbbb"))

func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func hashes() -> Dictionary:
	var frozen: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	var result: Dictionary={}
	for path: String in frozen.pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE);return result
func focus_out() -> void:
	if not focus_armed:return
	focus_lost=true
	var file:=FileAccess.open(output+"/focus_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"reason":"Actual native gallery focus loss; no reacquisition or optical acceptance","last_PNG":pngs.back() if not pngs.is_empty() else {}},"\t"));file.close()
	quit(2)
func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:quit(2);return
	before=hashes()
	for path: String in frozen.pins:check(before[path]==str(frozen.pins[path]),"Frozen source "+path)
	if not failures.is_empty():finish();return
	reader=Source.new()
	check(reader.valid,"Own source configured: "+reader.error)
	if not reader.valid:finish();return
	check(reader.loads==1 and reader.cast.textures.size()==28 and reader.textures.size()==55 and reader.texture_loads==27,"One finite strong55-resource union;28 cast textures shared plus27 new")
	var idle: Dictionary=Actor.sample("hero","idle","right",0)
	check(not idle.is_empty() and idle.path=="res://assets/art/motion_v3/hero/idle/right/00.png" and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2.ZERO and float(idle.scale_height)==56,"Actual current E idle registration/source")
	var snapshots: Dictionary={}
	for path: String in reader.textures:snapshots[path]=reader.textures[path].get_instance_id()
	for id: String in Source.IDS:
		var path: Dictionary=reader.paths[id]
		for key: int in range(path.times_ms.size()):
			for feet: Vector2 in FEET:
				var shown: Dictionary=reader.prepare_path(id,float(path.times_ms[key])/1000.0,feet,47)
				check(shown.get("valid",false),"Prepared source "+str([id,key,feet]))
				if not shown.get("valid",false):continue
				check(shown.primary_error<=2 and (not shown.secondary_active or shown.secondary_error<=2),"Real rounded active grips "+str([id,key]))
				check(_gear_count(shown)==(0 if shown.pose_id=="idle" else 1),"One rigid rod, zero at literal final idle")
				if key==0:
					var approved: Dictionary=reader.cast.prepare(float(Source.Cast.START_MS[int(path.entry_key)])/1000.0,feet,47)
					check(shown.commands==approved.commands and shown.equipment_transform==approved.equipment_transform and shown.line_tip==approved.line_tip and shown.anchors_world==approved.anchors_world and shown.body_rect==approved.body_rect,"Literal approved entry commands/F32 transforms, not just similar pose")
				if shown.pose_id=="idle":
					check(shown.commands.size()==1 and shown.commands[0].path==idle.path and shown.commands[0].source==idle.rect and shown.commands[0].destination==Rect2((feet-idle.pivot*(47.0/56.0)).round(),(Vector2(64,64)*(47.0/56.0)).round()),"Whole canonical idle exact command/rectangle")
				rows.append({"path":id,"key":key,"pose_id":shown.pose_id,"feet":[feet.x,feet.y],"height":47,"primary_error":shown.primary_error,"secondary_error":shown.secondary_error,"secondary_active":shown.secondary_active,"gear_commands":_gear_count(shown)})
		for index: int in range(1,path.times_ms.size()):
			var t: float=float(path.times_ms[index])/1000.0
			check(reader.key_for_elapsed(id,t-.000001)==index-1 and reader.key_for_elapsed(id,t)==index and reader.key_for_elapsed(id,t+.000001)==index,"Half-open boundary plus/minus1us "+id+"/"+str(index))
		var end: Dictionary=reader.prepare_path(id,float(path.duration_ms)/1000.0,FEET[0],47)
		check(end.commands==reader.prepare_path(id,50.0,FEET[0],47).commands and end.pose_id=="idle","Late samples remain idle, no modulo/recast")
		for rate: int in [30,60,144]:
			var observed: Array[String]=[]
			for tick: int in range(ceili(float(path.duration_ms)/1000.0*rate)+1):
				var seconds: float=minf(float(path.duration_ms)/1000.0,float(tick)/rate)
				var shown: Dictionary=reader.prepare_path(id,seconds,FEET[0],47)
				check(shown.get("valid",false),"Source phase sampler "+str([id,rate,tick]))
				if shown.get("valid",false) and not observed.has(shown.pose_id):observed.append(shown.pose_id)
			if id!="abortK0":check(observed.has("L") and observed.has("M") and observed.has("N2") and observed.has("idle"),"Common stow phases observed at source rate, including30Hz")
			rates.append({"path":id,"rate":rate,"pose_ids":observed,"fixed_sampling_not_Main_or_FPS":true})
	for entry: int in range(8):
		for feet: Vector2 in FEET:
			var shown: Dictionary=reader.prepare(entry,false,0,feet,56)
			var approved: Dictionary=reader.cast.prepare(float(Source.Cast.START_MS[entry])/1000.0,feet,56)
			check(shown.commands==approved.commands and shown.equipment_transform==approved.equipment_transform,"Reference56 exact entry "+str(entry))
	for entry: int in range(7):check(reader.select_path(entry,true).is_empty(),"Caught source only admits captured K7")
	check(reader.select_path(7,true)=="catchK7" and reader.select_path(7,false)=="lowerK7" and reader.select_path(true,false).is_empty() and reader.select_path(1.5,false).is_empty() and reader.select_path(0,"false").is_empty(),"Strict entry/caught types, no bool/float-array coercion")
	check(not reader.prepare_path("no_path",0,FEET[0]).valid and not reader.prepare_path("catchK7",-.1,FEET[0]).valid and not reader.prepare_path("catchK7",INF,FEET[0]).valid and not reader.prepare_path("catchK7",0,Vector2.INF).valid and not reader.prepare_path("catchK7",0,FEET[0],0).valid,"Invalid path/time/actor/density rejected")
	check(reader.loads==1 and reader.texture_loads==27 and reader.textures.size()==55,"No frame IO or cache growth through all sampling")
	for path: String in snapshots:check(reader.textures[path].get_instance_id()==snapshots[path],"Strong texture identity stable "+path)
	if capture and failures.is_empty():await capture_source()
	finish()

func _gear_count(pose: Dictionary) -> int:
	var count: int=0
	for command: Dictionary in pose.commands:
		if command.kind=="equipment":count+=1
	return count
func _find(id: String,feet: Vector2=Vector2(48,80)) -> Dictionary:
	for path_id: String in Source.IDS:
		var path: Dictionary=reader.paths[path_id]
		var index: int=path.pose_ids.find(id)
		if index>=0:return reader.prepare_path(path_id,float(path.times_ms[index])/1000.0,feet,47)
	return {"valid":false,"reason_code":"gallery_unknown_pose"}
func _raster(pose: Dictionary,tint: Color=Color.WHITE,diagnostic: bool=false,reference: bool=false,expect_empty_terminal_diagnostic: bool=false) -> Image:
	var view:=SubViewport.new();view.size=Vector2i(96,100);view.render_target_update_mode=SubViewport.UPDATE_ALWAYS;view.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var sprite:=Sprite.new();sprite.source=reader;sprite.prepared=pose;sprite.tint=tint;sprite.diagnostic=diagnostic;sprite.reference=reference;sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;view.add_child(sprite);root.add_child(view)
	for tick: int in range(3):await process_frame
	await RenderingServer.frame_post_draw
	var focused: bool=not focus_lost and DisplayServer.window_is_focused()
	var filtered_count: int=0
	for command: Dictionary in pose.commands:
		if reference or not diagnostic or command.kind=="equipment" or int(command.depth) in [30,40]:filtered_count+=1
	check(focused,"Per-call actual focus checked independently of drawing")
	if expect_empty_terminal_diagnostic:
		var terminal_shape: bool=diagnostic and not reference and str(pose.get("pose_id",""))=="idle" and pose.commands.size()==1 and pose.commands[0].kind=="body" and int(pose.commands[0].depth)==0 and _gear_count(pose)==0
		check(terminal_shape and filtered_count==0 and not sprite.rendered,"Only explicit terminal single-body diagnostic expects zero filtered commands and no renderer draw")
	else:
		check(sprite.rendered and not focus_lost and DisplayServer.window_is_focused(),"Actual source commands drawn, focused readback")
	var image: Image=view.get_texture().get_image();image.convert(Image.FORMAT_RGBA8)
	check(image.get_size()==Vector2i(96,100),"Native47 source crop dimensions")
	var pixels: PackedByteArray=image.get_data()
	var foreground_pixels: int=0
	for i: int in range(0,pixels.size(),4):
		if pixels[i]!=28 or pixels[i+1]!=46 or pixels[i+2]!=42 or pixels[i+3]!=255:foreground_pixels+=1
	if expect_empty_terminal_diagnostic:
		var background: Image=Image.create_empty(96,100,false,Image.FORMAT_RGBA8)
		background.fill(Color("1c2e2a"))
		check(image.get_data()==background.get_data() and foreground_pixels==0,"Explicit terminal diagnostic readback is pure actual declared background")
	if str(pose.get("pose_id",""))=="G" and not diagnostic and not reference:
		check(sprite.rendered and _gear_count(pose)==1 and pose.commands.size()==2 and foreground_pixels>0,"Normal G draws one body and one rigid rod with a nonempty actual readback")
	raster_readbacks.append({"call_one_based":draws+1,"pose_id":str(pose.get("pose_id","")),"source_path":str(pose.get("exit_path","")),"exit_frame":int(pose.get("exit_frame",-1)),"diagnostic":diagnostic,"reference_renderer":reference,"expected_empty_terminal_diagnostic":expect_empty_terminal_diagnostic,"prepared_commands":pose.commands.size(),"filtered_commands":filtered_count,"sprite_rendered":sprite.rendered,"focused":focused,"non_background_pixels":foreground_pixels})
	view.queue_free();await process_frame;draws+=1;return image
func _save(image: Image,name: String) -> void:
	var path: String=output+"/"+name+".png"
	check(image.save_png(path)==OK,"Save actual source original "+name)
	pngs.append({"path":path,"sha256":FileAccess.get_sha256(path),"width":image.get_width(),"height":image.get_height()})
func _board(title: String,items: Array[Dictionary],images: Dictionary,name: String) -> void:
	var board:=Board.new();board.title=title;board.items=items;board.images=images;board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;root.add_child(board)
	for tick: int in range(3):await process_frame
	await RenderingServer.frame_post_draw
	check(not focus_lost and DisplayServer.window_is_focused(),"Focused source board")
	var image: Image=root.get_texture().get_image();image.convert(Image.FORMAT_RGBA8)
	check(image.get_size()==Vector2i(1280,620),"Native source board1280x620")
	for i: int in range(items.size()):
		var x: int=(i%4)*320;var y: int=62+(i/4)*260
		var original: Image=images[items[i].id].get_image();original.convert(Image.FORMAT_RGBA8)
		var enlarged: Image=original.duplicate();enlarged.resize(192,200,Image.INTERPOLATE_NEAREST)
		check(image.get_region(Rect2i(x+6,y+48,96,100)).get_data()==original.get_data(),"Literal1x source board cell")
		check(image.get_region(Rect2i(x+116,y+32,192,200)).get_data()==enlarged.get_data(),"Literal nearest2x source board cell")
	_save(image,name);board.queue_free();await process_frame
func capture_source() -> void:
	root.size=Vector2i(1280,620);root.content_scale_size=Vector2i(1280,620);root.title="Lunavale / rod E exit SOURCE ONLY"
	root.focus_exited.connect(focus_out)
	var stable: int=0
	for tick: int in range(120):
		if tick%30==0:DisplayServer.window_move_to_foreground();root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:break
	check(stable>=8,"Stable source-gallery focus before first readback")
	if stable<8:return
	focus_armed=true
	for id: String in ORDER:
		var image: Image=await _raster(_find(id));native_images[id]=image;previews[id]=ImageTexture.create_from_image(image);_save(image,"pose_"+id+"_native47")
	check(native_images["G"].get_data()!=native_images["idle"].get_data(),"Normal G has actual native gear-color difference from whole idle")
	for id: String in Source.IDS:
		var path: Dictionary=reader.paths[id];var items: Array[Dictionary]=[]
		for i: int in range(path.pose_ids.size()):items.append({"id":path.pose_ids[i],"label":id+" / "+str(int(path.times_ms[i]))+"ms / "+str(path.pose_ids[i])})
		await _board("E/starter exit source / "+id,items,previews,"path_"+id+"_native47_2x")
	var seams: Array[Dictionary]=[]
	for id: String in ["L","M","M","N2","N2","idle"]:seams.append({"id":id,"label":"New stow seams / "+id})
	await _board("L -> M -> N2 -> idle / new source seams",seams,previews,"new3_seams_native47_2x")
	for id: String in ["M","N2"]:
		for i: int in range(2):
			var feet: Vector2=Vector2(48.125,80.375) if i==0 else Vector2(47.75,79.875)
			var image: Image=await _raster(_find(id,feet));_save(image,"fraction_"+id+"_"+str(i))
	var diagnostics: Dictionary={};var items: Array[Dictionary]=[]
	for id: String in ["K0","G","L","M","N2","idle"]:
		var image: Image=await _raster(_find(id),Color.WHITE,true,false,id=="idle");diagnostics[id]=ImageTexture.create_from_image(image);items.append({"id":id,"label":"Diagnostic only / "+id});_save(image,"diagnostic_"+id)
	await _board("No-occluder diagnostic / K0,G have no separate arm layers",items,diagnostics,"stow_diagnostic_native47_2x")
	for id: String in ["M","N2"]:
		var pose: Dictionary=_find(id)
		var tinted: Image=await _raster(pose,Color(1,.65,.6))
		var reference: Image=await _raster(pose,Color(1,.65,.6),false,true)
		check(tinted.get_data()==reference.get_data() and tinted.get_data()!=native_images[id].get_data(),"Body/rigid rod receive the exact single renderer tint, no double modulate")
		_save(tinted,"tint_"+id)
	check(not focus_lost and DisplayServer.window_is_focused(),"All source readbacks stayed focused")
	focus_armed=false
func finish() -> void:
	var after: Dictionary=hashes();check(after==before,"Closed source/provenance/normal witnesses unchanged")
	var result: Dictionary={"schema":"lv_rod_E_exit_source_native04","checks":checks,"failures":failures,"rows":rows,"rates":rates,"PNG":pngs,"draw_calls":draws,"raster_readbacks":raster_readbacks,"empty_terminal_diagnostic_handled_explicitly":true,"capture":capture,"focus_lost":focus_lost,"sources_before":before,"sources_after":after,"strong_cache":reader.textures.size() if reader!=null else 0,"paths":9,"Main_executed":false,"FishingSession_executed":false,"fixed_source_sampling_not_FPS":true,"G_K0_optical_gate_separate":true,"source_gate_accepted_by_harness":false,"normal_publication":false,"E1_complete":false}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(result,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"rows":rows.size(),"PNG":pngs.size(),"report":output+"/report01.json"}))
	quit(0 if failures.is_empty() else 1)
