extends SceneTree
## Four complete starter source cycles, no Main/input/cost/plot/publication gate.
const Source=preload("res://scripts/review/watering_diagonal_cycles_source02.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const HEAD_LAST_ROW={"up_right":26,"up_left":26,"down_right":26,"down_left":26}
const FREEZE="res://docs/evidence/e1_watering_diagonals_cycle_20261030/source_freeze01.json"
var checks: int=0
var failures: Array[String]=[]
var output_root: String=""
var capture: bool=false
var focus_lost: bool=false
var source_textures: Dictionary={}
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func texture(path: String) -> Texture2D:
	if not source_textures.has(path):
		var image: Image=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
		source_textures[path]=ImageTexture.create_from_image(image)
	return source_textures[path]
func hashes(freeze: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in freeze.pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE);return result
func xy(value: Vector2) -> Array:return [value.x,value.y]
class Gallery extends Node2D:
	var source: RefCounted
	var items: Array[Dictionary]=[]
	var caption: String=""
	var okay: Array[bool]=[]
	var normal_count: int=0
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,960),Color("263b36"));okay.clear();normal_count=0
		draw_string(ThemeDB.fallback_font,Vector2(20,28),"Watering NE/NW/SE/SW - four own STARTER cycles420/210 - actual47",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,55),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		for item: Dictionary in items:
			var at: Vector2=item.at;var direction: String=item.direction
			draw_line(at-Vector2(3,0),at+Vector2(3,0),Color("70836a"),1)
			if bool(item.get("normal",false)):
				var idle: Dictionary=Actor.sample("hero","idle",direction,0)
				var factor: float=47.0/56.0;var origin: Vector2=(at-idle.pivot*factor+idle.registration_offset*factor).round()
				draw_texture_rect_region(source.texture(str(idle.path)),Rect2(origin,(Vector2(64,64)*factor).round()),idle.rect);normal_count+=1
			elif bool(item.get("body_only",false)):
				var pose: Dictionary=source.prepare(direction,float(item.ms)/420.0,at,47)
				var selected: Array[Dictionary]=[]
				for command: Dictionary in pose.commands:
					if command.kind=="body":selected.append(command)
				var resolved: Array[Dictionary]=Render.resolve_commands(selected,Callable(source,"texture"))
				okay.append(selected.size()==6 and resolved.size()==6 and Render.draw_commands(self,resolved,Color.WHITE))
			else:okay.append(source.draw(self,direction,float(item.ms)/420.0,at,47,bool(item.get("diagnostic",false))))
			draw_string(ThemeDB.fallback_font,at+Vector2(-44,44),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,940),"Source only: no event/cost/Main/tiers/publication. No-occluder/body-only diagnostics are not game appearance.",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
func table_items(body_only: bool=false) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	for row: int in range(4):
		var direction: String=Source.DIRS[row];var name: String=["NE","NW","SE","SW"][row]
		result.append({"at":Vector2(64.25,180.375+210*row),"direction":direction,"normal":true,"label":name+" normal"})
		for k: int in range(12):result.append({"at":Vector2(64.25+96*(k+1),180.375+210*row),"direction":direction,"ms":Source.START[k],"body_only":body_only,"label":name+" K%d %dms"%[k,Source.START[k]]})
	return result
func append_image(images: Array[Dictionary],image: Image,name: String,kind: String) -> void:
	var path: String=output_root+"/"+name
	check(image.save_png(path)==OK,"Save "+name);images.append({"path":path,"sha256":FileAccess.get_sha256(path),"kind":kind,"size":[image.get_width(),image.get_height()]})
func row_crops(image: Image,items: Array[Dictionary],row: int,count: int,scale: int) -> Image:
	var board: Image=Image.create_empty(96*scale*count,128*scale,false,Image.FORMAT_RGBA8)
	for col: int in range(count):
		var at: Vector2=items[row*count+col].at
		var crop: Image=image.get_region(Rect2i(int(floor(at.x))-48,int(floor(at.y))-76,96,128))
		crop.resize(96*scale,128*scale,Image.INTERPOLATE_NEAREST)
		board.blit_rect(crop,Rect2i(0,0,96*scale,128*scale),Vector2i(col*96*scale,0))
	return board
func identity_pixels(image: Image,items: Array[Dictionary],source: RefCounted,feet_only: bool) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	for row: int in range(4):
		var direction: String=Source.DIRS[row];var normal: Dictionary=Actor.sample("hero","idle",direction,0)
		var idle: Image=source.texture(str(normal.path)).get_image()
		var reference: Vector2=items[row*13].at
		var factor: float=47.0/56.0;var normal_origin: Vector2=(reference-Vector2(32,60)*factor).round()
		for k: int in range(12):
			var at: Vector2=items[row*13+k+1].at;var origin: Vector2=(at-Vector2(32,60)*factor).round();var different: int=0;var pixels: int=0
			for y: int in range(54):
				var sy: int=mini(63,int(floor((y+.5)*64.0/54.0)))
				if (feet_only and sy<53) or (not feet_only and sy>int(HEAD_LAST_ROW[direction])):continue
				for x: int in range(54):
					var sx: int=mini(63,int(floor((x+.5)*64.0/54.0)))
					if idle.get_pixel(sx,sy).a<=0:continue
					pixels+=1
					if image.get_pixelv(Vector2i(origin)+Vector2i(x,y))!=image.get_pixelv(Vector2i(normal_origin)+Vector2i(x,y)):different+=1
			check(pixels>0 and different==0,"Native "+("body-only feet" if feet_only else "actual opaque head")+" RGBA literal "+direction+" K"+str(k))
			result.append({"direction":direction,"key":k,"pixels":pixels,"different_RGBA":different,"scope":"Body-only feet diagnostic excludes physically occluding tool/flow" if feet_only else "Actual equipped/flowing opaque head mask rows0..26 only, excludes clothing row27; compared with current normal head"})
	return result
func abort_setup(reason: String) -> void:
	check(false,reason)
	var file: FileAccess=FileAccess.open(output_root+"/setup_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"scope":"Private source setup refusal, no gameplay gate","reason":reason,"checks":checks,"failures":failures},"\t"));file.close()
	quit(2)
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if output_root.is_empty():output_root="res://test-results/water_diagonal_cycles_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".."in output_root or "\\"in output_root or DirAccess.dir_exists_absolute(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:abort_setup("Closed source freeze required");return
	var before: Dictionary=hashes(frozen)
	for path: String in frozen.pins:check(before[path]==frozen.pins[path],"Frozen source literal "+path)
	if not failures.is_empty():abort_setup("Source changed before decoder");return
	var source: RefCounted=Source.new()
	if not source.configure(texture):abort_setup("Source configure "+str(source.error));return
	check(not source.draw(null,"up_right",0,Vector2.ZERO,47),"Null canvas refused before draw")
	check(not source.prepare("invalid",0,Vector2.ZERO,47).get("valid",false),"Unknown diagonal request refused")
	check(not source.prepare("up_right",NAN,Vector2.ZERO,47).get("valid",false),"Nonfinite phase refused")
	check(not source.prepare("up_right",0,Vector2.INF,47).get("valid",false),"Nonfinite feet refused")
	check(not source.prepare("up_right",0,Vector2.ZERO,0).get("valid",false),"Nonpositive height refused")
	var cache_before: Dictionary=source.samples.duplicate(true)
	var poses: Array[Dictionary]=[];var boundaries: Array[Dictionary]=[]
	for direction: String in Source.DIRS:
		var idle: Dictionary=Actor.sample("hero","idle",direction,0)
		check(not idle.is_empty() and idle.rect==Rect2(0,0,64,64) and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2.ZERO and idle.scale_height==56,"Current own diagonal normal geometry "+direction)
		for height: float in[47.0,56.0]:
			for feet: Vector2 in[Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
				for k: int in range(12):
					var pose: Dictionary=source.prepare(direction,Source.START[k]/420.0,feet,height)
					check(pose.get("valid",false),"Valid rigid composition "+str([direction,k,height,feet]))
					if not pose.get("valid",false):continue
					check(pose.frame==k and pose.tool_visible==Source.SHOWN[k] and pose.flow_visible==(k in[6,7]),"Exact key/tool/flow clock "+direction+" K"+str(k))
					if pose.tool_visible:check(pose.primary_error<=2 and pose.secondary_error<=2,"Two real hands within normal2px "+direction+" K"+str(k))
					var heading: Vector2=Vector2(1 if direction.ends_with("right") else -1,-1 if direction.begins_with("up") else 1).normalized()
					check(Vector2(pose.contact_expected).distance_to(feet+heading*25*height/47.0)<.001,"Q25 ground independent of raised spout")
					var factor: float=height/56.0;var origin: Vector2=(feet-Vector2(32,60)*factor).round();var size: Vector2=(Vector2(64,64)*factor).round();var body_count: int=0;var tool_count: int=0
					for command: Dictionary in pose.commands:
						if command.kind=="body":body_count+=1;check(command.destination.position==origin and command.destination.size==size,"All six planes keep normal raster origin/size")
						else:tool_count+=1;check(command.rotation==0 and command.factor==factor,"Rigid literal two-view can, no bitmap angle distortion")
					check(body_count==6 and tool_count==int(Source.SHOWN[k]),"Complete six body planes plus one rigid tool only when shown")
					var resolved: Array[Dictionary]=Render.resolve_commands(pose.commands,Callable(source,"texture"))
					check(resolved.size()==pose.commands.size(),"No missing texture/partial resolved frame")
					poses.append({"direction":direction,"key":k,"height":height,"feet":xy(feet),"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"spout":xy(pose.working_edge),"landing":xy(pose.contact_expected),"tool_visible":pose.tool_visible,"flow_visible":pose.flow_visible,"flow_order":pose.flow_order})
		for k: int in range(1,12):
			var prior: Dictionary=source.prepare(direction,(Source.START[k]-.001)/420.0,Vector2(225.25,330.375),47)
			var exact: Dictionary=source.prepare(direction,Source.START[k]/420.0,Vector2(225.25,330.375),47)
			check(prior.frame==k-1 and exact.frame==k,"Source key boundary1us before/exact "+direction+" K"+str(k));boundaries.append({"direction":direction,"key":k,"prior_key":prior.frame,"exact_key":exact.frame})
		for ms: float in[209.999,210.0,210.001,289.999,290.0,290.001,419.999,420.0]:
			var pose: Dictionary=source.prepare(direction,ms/420.0,Vector2(225.25,330.375),47)
			check(pose.flow_visible==(ms>=210 and ms<290),"Actual half-open source flow210..290 "+direction+" "+str(ms))
		check(source.prepare(direction,1,Vector2.ZERO,47).frame==11 and source.prepare(direction,1.01,Vector2.ZERO,47).frame==11,"One shot recovery stays last idle, no loop/wrap")
	check(poses.size()==288,"4directions x12keys x3fractionalfeet x2heights =288 source compositions")
	check(source.snapshot().configure_count==1 and source.snapshot().sample_decodes==48 and source.snapshot().gear_decodes==8 and source.snapshot().strong_texture_count==40 and source.snapshot().texture_requests==40,"Decode48samples/8projections once, own40strong PNG refs")
	var images: Array[Dictionary]=[];var actual_heads: Array[Dictionary]=[];var body_feet: Array[Dictionary]=[];var seams: Array[Dictionary]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(1280,960);root.content_scale_size=Vector2i(1280,960);root.focus_exited.connect(func():focus_lost=true)
		var gallery: Gallery=Gallery.new();gallery.source=source;gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		gallery.caption="Normal current idle + twelve own frames per row; actual47; K4 prepare/K6,K7 pour literal; no Main/material publication"
		gallery.items=table_items();root.add_child(gallery);root.grab_focus();DisplayServer.window_move_to_foreground();await process_frame;await RenderingServer.frame_post_draw
		check(gallery.normal_count==4 and gallery.okay.size()==48 and not gallery.okay.has(false),"All48fully equipped/flowing actual47 source frames draw through guarded helper")
		var image: Image=root.get_texture().get_image();append_image(images,image,"diagonal_cycles12x4_actual47.png","Original1280x960 native47 full can/body/flow")
		actual_heads=identity_pixels(image,gallery.items,source,false)
		for row: int in range(4):
			for scale: int in[2,4]:append_image(images,row_crops(image,gallery.items,row,13,scale),Source.DIRS[row]+"_cycle12_with_normal_literal"+str(scale)+"x.png","Literal96x128 viewport crops nearest; normal+12poses, no height94/188 redraw")
		gallery.caption="BODY-ONLY SOURCE DIAGNOSTIC: can and flow omitted to verify unchanged feet; not game appearance"
		gallery.items=table_items(true);gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		check(gallery.normal_count==4 and gallery.okay.size()==48 and not gallery.okay.has(false),"Explicit body-only source identity diagnostic draws")
		image=root.get_texture().get_image();append_image(images,image,"DIAGNOSTIC_body_only_identity_actual47.png","Explicit body-only/source identity only; physically occluding carried can/flow omitted")
		body_feet=identity_pixels(image,gallery.items,source,true)
		gallery.items.clear();gallery.caption="Normal current idle / K0 / K11 - entire native54x54RGBA must be identical, can hidden"
		for row: int in range(4):
			for col: int in range(3):gallery.items.append({"at":Vector2(200.25+420*col,180.375+210*row),"direction":Source.DIRS[row],"normal":col==0,"ms":0 if col<2 else 400,"label":["normal","K0 literal","K11 literal"][col]})
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		check(gallery.normal_count==4 and gallery.okay.size()==8 and not gallery.okay.has(false),"Four normal idles and all8full action endpoints draw")
		image=root.get_texture().get_image();append_image(images,image,"diagonal_normal_idle_K0_K11_actual47.png","Actual normal and both literal idle endpoints")
		for row: int in range(4):
			var reference: PackedByteArray=PackedByteArray()
			for col: int in range(3):
				var at: Vector2=gallery.items[row*3+col].at;var origin: Vector2=(at-Vector2(32,60)*47.0/56.0).round()
				var cropped: Image=image.get_region(Rect2i(Vector2i(origin),Vector2i(54,54)))
				if col==0:reference=cropped.get_data()
				check(reference==cropped.get_data(),"Full normal/K0/K11native54RGBA "+Source.DIRS[row]+" "+str(col));seams.append({"direction":Source.DIRS[row],"card":col,"entire54_RGBA_equal":reference==cropped.get_data()})
		gallery.items.clear();gallery.caption="NO BODY/HEAD DIAGNOSTIC ONLY: own arms/palms + rigid can + correctly ordered flow; never final appearance"
		for row: int in range(4):
			for col: int in range(4):gallery.items.append({"at":Vector2(160.25+320*col,180.375+210*row),"direction":Source.DIRS[row],"ms":[140,210,250,290][col],"diagnostic":true,"label":"DIAG K"+str([4,6,7,8][col])})
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		check(gallery.okay.size()==16 and not gallery.okay.has(false),"16separate no-body/head arm/grip/flow diagnostics actually draw")
		image=root.get_texture().get_image();append_image(images,image,"DIAGNOSTIC_no_body_head_keys4_6_7_8_actual47.png","Diagnostic only: no body/head occluder, never game appearance")
		for row: int in range(4):append_image(images,row_crops(image,gallery.items,row,4,4),Source.DIRS[row]+"_DIAGNOSTIC_literal4x.png","Literal nearest4x no-body/head diagnostic crops")
		check(not focus_lost and DisplayServer.window_is_focused(),"Continuous native capture focus valid")
		gallery.queue_free();await process_frame
	check(source.samples==cache_before,"Cached decoded poses never mutated by sampling/drawing phase")
	check(source.snapshot().sample_decodes==48 and source.snapshot().gear_decodes==8 and source.snapshot().texture_requests==40,"Sampling/drawing never reparses or reloads source data")
	var after: Dictionary=hashes(frozen);check(before==after,"Original stills/four private cycles/Core/normal sources unchanged")
	var report: Dictionary={"scope":"Four diagonal STARTER source cycles only.288numerical compositions, own pose/tool/flow/idle source; no Main/input/cost/plot/material/family/publication/E1 approval.","checks":checks,"failures":failures,"capture":capture,"focus_lost":focus_lost,"poses":poses,"boundaries":boundaries,"PNGs":images,"actual_head_RGBA":actual_heads,"body_only_foot_RGBA":body_feet,"idle_seams":seams,"cache":source.snapshot(),"sources_before":before,"sources_after":after,"Main_executed":false,"normal_publication":false,"body_only_and_no_occluder_pages_are_diagnostic":true}
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER DIAGONALS CYCLE01 | poses="+str(poses.size())+" | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
