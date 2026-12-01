extends SceneTree
## Nine own S source keys and source clock only, not Main attack or logical shape.
const Source=preload("res://scripts/review/sword_south_cycle_source01.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const FREEZE="res://docs/evidence/e1_sword_s_cycle_20261030/source_freeze01.json"
const FEET=[Vector2(48,80),Vector2(48.125,80.375),Vector2(47.75,79.875)]
var source: RefCounted
var output: String=""
var capture: bool=false
var checks: int=0
var failures: Array[String]=[]
var before: Dictionary={}
var rows: Array[Dictionary]=[]
var pngs: Array[Dictionary]=[]
var readbacks: Array[Dictionary]=[]
var focus_armed: bool=false
var focus_lost: bool=false
var previews: Dictionary={}
var original_images: Dictionary={}
class Sprite extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	var source: RefCounted
	var pose: Dictionary={}
	var tint: Color=Color.WHITE
	var diagnostic: bool=false
	var reference: bool=false
	var rendered: bool=false
	func _draw() -> void:
		draw_rect(Rect2(0,0,96,112),Color("1c2e2a"))
		if reference:rendered=Renderer.draw_commands(self,Renderer.resolve_commands(pose.commands,Callable(source,"texture")),tint)
		else:rendered=source.draw_pose(self,pose,tint,diagnostic)
class Board extends Node2D:
	var images: Dictionary={}
	var items: Array[Dictionary]=[]
	var title: String=""
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,620),Color("1c2e2a"))
		draw_string(ThemeDB.fallback_font,Vector2(10,25),title,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("eadfc1"))
		draw_string(ThemeDB.fallback_font,Vector2(10,47),"OWN S CYCLE SOURCE / native47 + literal2x / right hand=observer LEFT / no Main or logical sweep",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("b7cbbb"))
		for i: int in range(items.size()):
			var x: int=(i%4)*320;var y: int=62+floori(float(i)/4.0)*260
			draw_string(ThemeDB.fallback_font,Vector2(x+5,y+16),str(items[i].label),HORIZONTAL_ALIGNMENT_LEFT,312,13,Color("eadfc1"))
			draw_texture_rect(images[items[i].id],Rect2(x+6,y+44,96,112),false)
			draw_texture_rect(images[items[i].id],Rect2(x+116,y+28,192,224),false)
		draw_string(ThemeDB.fallback_font,Vector2(10,608),"Own nine source keys: duration340/contact120. Native source gallery, not a Main film or damage contract.",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("b7cbbb"))
func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func hashes() -> Dictionary:
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FREEZE));var result: Dictionary={}
	for path: String in raw.pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE);return result
func focus_out() -> void:
	if not focus_armed:return
	focus_lost=true
	var file:=FileAccess.open(output+"/focus_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"reason":"Actual native source-gallery focus loss; no reset/reacquire","last_readback":readbacks.back() if not readbacks.is_empty() else {}},"\t"));file.close()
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
	for path: String in frozen.pins:check(before[path]==str(frozen.pins[path]),"Source pin "+path)
	if not failures.is_empty():finish();return
	source=Source.new();check(source.valid,"Own S source cycle initialized: "+source.error)
	if not source.valid:finish();return
	check(source.loads==1 and source.base.loads==1 and source.textures.size()==31 and source.rows.size()==9,"Single own/base initialization;31 strong unique textures;nine own source keys")
	var idle: Dictionary=Actor.sample("hero","idle","down",0)
	check(not idle.is_empty() and idle.path=="res://assets/art/motion_v3/hero/idle/down/00.png" and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2.ZERO and float(idle.scale_height)==56,"Actual canonical frontal S registration/identity")
	var ids: Dictionary={}
	for path: String in source.textures:ids[path]=source.textures[path].get_instance_id()
	for key: int in range(9):
		for feet: Vector2 in FEET:
			for height: float in [47.0,56.0]:
				var pose: Dictionary=source.prepare_key(key,feet,height)
				check(pose.get("valid",false),"Actual rigid S key prepare "+str([key,feet,height]))
				if not pose.get("valid",false):continue
				check(not pose.secondary_active and not pose.logical_S_sweep_defined,"Free counterhand is not a second grip or logical cut")
				var body: int=0;var gear: int=0
				for command: Dictionary in pose.commands:
					if command.kind=="body":body+=1;check(command.source==Rect2(0,0,64,64),"Canonical whole body64 source")
					else:
						gear+=1
						check(command.source==Rect2(0,0,40,40) and command.destination==Rect2(-Source.v(source.rows[key].pose.gear_grip),Vector2(40,40)) and float(command.factor)==height/56.0 and float(command.rotation)==0,"One own40 rigid projection; no stretch/rotation/target fit")
				check(body==(1 if key in [0,8] else 6) and gear==(0 if key in [0,8] else 1),"Native whole idle or6body+one blade")
				if key not in [0,8]:check(pose.primary_error<=2,"Actual one-hand F32 grip <=2")
				if key in [2,4]:
					var accepted: Dictionary=source.base.prepare_key(0 if key==2 else 1,feet,height)
					check(pose.commands==accepted.commands,"Approved40/120 exact commands/transforms")
				if key in [0,8]:
					check(pose.commands[0].path==idle.path and pose.commands[0].destination==Rect2((feet-Vector2(32,60)*(height/56.0)).round(),(Vector2(64,64)*(height/56.0)).round()),"Canonical idle body and destination exact")
				rows.append({"kind":"key","key":key,"id":pose.key,"reference_ms":pose.reference_ms,"feet":[feet.x,feet.y],"height":height,"primary_error":pose.primary_error,"body_commands":body,"gear_commands":gear})
	for key: int in range(1,9):
		var at: float=float(Source.START_MS[key])/1000.0
		check(Source.index_for_elapsed(at-0.000001)==key-1 and Source.index_for_elapsed(at)==key and Source.index_for_elapsed(at+0.000001)==key,"Closed source clock boundary +/-1us "+str(key))
	for rate: int in [30,60,144]:
		for tick: int in range(ceili(.34*rate)+1):
			var elapsed: float=minf(float(tick)/float(rate),.34);var expected: int=0
			for n: int in range(9):
				if elapsed>=float(Source.START_MS[n])/1000.0:expected=n
			var pose: Dictionary=source.prepare(elapsed,FEET[1],47)
			check(pose.get("valid",false) and int(pose.frame)==expected and pose.elapsed==elapsed,"Pure source clock sample "+str([rate,tick]))
			rows.append({"kind":"source_clock","rate":rate,"tick":tick,"elapsed":elapsed,"key":pose.get("frame",-1),"not_Main_or_performance_FPS":true})
	check(source.prepare(-1,FEET[0]).frame==0 and source.prepare(1,FEET[0]).frame==8,"No recast/modulo outside source duration")
	check(not source.prepare_key(-1,FEET[0]).valid and not source.prepare_key(9,FEET[0]).valid and not source.prepare_key(true,FEET[0]).valid and not source.prepare_key(.5,FEET[0]).valid,"Invalid key selector rejected")
	check(not source.prepare_key(0,Vector2.INF).valid and not source.prepare_key(0,FEET[0],0).valid and not source.prepare_key(0,FEET[0],INF).valid and not source.prepare(NAN,FEET[0]).valid,"Invalid origin/density/nonfinite clock rejected")
	for path: String in ids:check(source.textures[path].get_instance_id()==ids[path],"Strong cache stable/no prepare IO "+path)
	check(source.loads==1 and source.base.loads==1 and source.textures.size()==31,"Finite cache has no growth")
	if capture and failures.is_empty():await capture_source()
	finish()
func raster(pose: Dictionary,tint: Color=Color.WHITE,diagnostic: bool=false,reference: bool=false) -> Image:
	var viewport:=SubViewport.new();viewport.size=Vector2i(96,112);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var sprite:=Sprite.new();sprite.source=source;sprite.pose=pose;sprite.tint=tint;sprite.diagnostic=diagnostic;sprite.reference=reference;sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;viewport.add_child(sprite);root.add_child(viewport)
	for tick: int in range(3):await process_frame
	await RenderingServer.frame_post_draw
	var focused: bool=not focus_lost and DisplayServer.window_is_focused()
	check(sprite.rendered and focused,"Actual nonempty source commands drawn with focused readback")
	var image: Image=viewport.get_texture().get_image();image.convert(Image.FORMAT_RGBA8)
	check(image.get_size()==Vector2i(96,112),"Native source crop96x112 includes independent blade below body")
	readbacks.append({"call":readbacks.size()+1,"still":pose.key,"diagnostic":diagnostic,"reference_renderer":reference,"rendered":sprite.rendered,"focused":focused,"tint":[tint.r,tint.g,tint.b,tint.a],"body_rect":[pose.body_rect.position.x,pose.body_rect.position.y,pose.body_rect.size.x,pose.body_rect.size.y]})
	viewport.queue_free();await process_frame;return image
func save_png(image: Image,name: String) -> void:
	var path: String=output+"/"+name+".png";check(image.save_png(path)==OK,"Save actual source original "+name);pngs.append({"path":path,"sha256":FileAccess.get_sha256(path),"width":image.get_width(),"height":image.get_height()})
func board(title: String,items: Array[Dictionary],images: Dictionary,name: String) -> void:
	var gallery:=Board.new();gallery.title=title;gallery.items=items;gallery.images=images;gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;root.add_child(gallery)
	for tick: int in range(3):await process_frame
	await RenderingServer.frame_post_draw
	check(not focus_lost and DisplayServer.window_is_focused(),"Focused full source board")
	var image: Image=root.get_texture().get_image();image.convert(Image.FORMAT_RGBA8)
	check(image.get_size()==Vector2i(1280,620),"Native full source board bounds")
	for i: int in range(items.size()):
		var x: int=(i%4)*320;var y: int=62+floori(float(i)/4.0)*260
		var original: Image=images[items[i].id].get_image();original.convert(Image.FORMAT_RGBA8);var enlarged: Image=original.duplicate();enlarged.resize(192,224,Image.INTERPOLATE_NEAREST)
		check(image.get_region(Rect2i(x+6,y+44,96,112)).get_data()==original.get_data(),"Literal native1x pair")
		check(image.get_region(Rect2i(x+116,y+28,192,224)).get_data()==enlarged.get_data(),"Literal nearest2x pair")
	save_png(image,name);gallery.queue_free();await process_frame
func capture_source() -> void:
	root.size=Vector2i(1280,620);root.content_scale_size=Vector2i(1280,620);root.title="Lunavale / own S sword SOURCE CYCLE ONLY"
	root.focus_exited.connect(focus_out);var stable: int=0
	for tick: int in range(120):
		if tick%30==0:DisplayServer.window_move_to_foreground();root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:break
	check(stable>=8,"Stable gallery focus before first readback")
	if stable<8:return
	focus_armed=true
	var page: Array[Dictionary]=[];var page_no: int=1
	for key: int in range(9):
		var pose: Dictionary=source.prepare_key(key,FEET[0],47);var image: Image=await raster(pose);var id: String="K"+str(key)
		previews[id]=ImageTexture.create_from_image(image);original_images[id]=image;save_png(image,id+"_"+pose.key+"_native47")
		page.append({"id":id,"label":id+" "+pose.key+" / "+str(pose.reference_ms)+"ms"})
		if page.size()==4 or key==8:
			await board("Own S source keys / page"+str(page_no),page,previews,"cycle_page"+str(page_no)+"_native47_literal2x")
			page.clear();page_no+=1
	check(original_images.K0.get_data()==original_images.K8.get_data(),"Canonical full idle bookends actual54px raster exact")
	var fractional: Array[Dictionary]=[]
	for key: int in [2,4,7]:
		for n: int in [1,2]:
			var pose: Dictionary=source.prepare_key(key,FEET[n],47);var image: Image=await raster(pose);var id: String="K"+str(key)+"_f"+str(n)
			previews[id]=ImageTexture.create_from_image(image);save_png(image,id+"_native47");fractional.append({"id":id,"label":id+" actual fractional feet"})
	await board("S approved keys + recovery / actual fractional origins",fractional,previews,"fractions_native47_literal2x")
	var diagnostic_images: Dictionary={};var diagnostic_items: Array[Dictionary]=[];page_no=1
	for key: int in range(1,8):
		var pose: Dictionary=source.prepare_key(key,FEET[0],47);var image: Image=await raster(pose,Color.WHITE,true);var id: String="K"+str(key)
		diagnostic_images[id]=ImageTexture.create_from_image(image);diagnostic_items.append({"id":id,"label":id+" primary palm + rigid steel only"});save_png(image,id+"_grip_diagnostic")
		if diagnostic_items.size()==4 or key==7:
			await board("Diagnostic removes torso/head occlusion only",diagnostic_items,diagnostic_images,"grip_page"+str(page_no)+"_native47_literal2x")
			diagnostic_items.clear();page_no+=1
	for key: int in [1,4,7]:
		var pose: Dictionary=source.prepare_key(key,FEET[0],47);var tinted: Image=await raster(pose,Color(1,.65,.6));var reference: Image=await raster(pose,Color(1,.65,.6),false,true)
		check(tinted.get_data()==reference.get_data() and tinted.get_data()!=original_images["K"+str(key)].get_data(),"Body/steel tint unchanged renderer once")
		save_png(tinted,"K"+str(key)+"_tint")
	check(not focus_lost and DisplayServer.window_is_focused(),"All source cycle readbacks focused");focus_armed=false
func finish() -> void:
	var after: Dictionary=hashes();check(after==before,"Closed source/normal witnesses unchanged")
	var result: Dictionary={"schema":"lv_sword_S_cycle_native01","checks":checks,"failures":failures,"rows":rows,"readbacks":readbacks,"PNG":pngs,"capture":capture,"focus_lost":focus_lost,"sources_before":before,"sources_after":after,"strong_cache":source.textures.size() if source!=null else 0,"Main_executed":false,"source_clock_sampled":true,"Main_cycle_executed":false,"logical_S_sweep_defined":false,"normal_publication":false,"source_optical_gate_accepted_by_harness":false,"E1_complete":false}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(result,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"source_prepares":rows.size(),"PNG":pngs.size(),"readbacks":readbacks.size(),"report":output+"/report01.json"}))
	quit(0 if failures.is_empty() else 1)
