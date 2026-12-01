extends SceneTree
## SOURCE family8x4 only. Native composition is not input/cost/soil/Main acceptance.
const Source=preload("res://scripts/review/watering_family8x4_source02.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const FREEZE="res://docs/evidence/e1_watering_diagonal_materials_20261030/source_freeze03.json"
var checks: int=0
var failures: Array[String]=[]
var output_root: String=""
var capture: bool=false
var focus_lost: bool=false
var source_textures: Dictionary={}
var texture_loads: int=0
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures.append(label)
		if failures.size()<=16:push_error(label)
func texture(path: String) -> Texture2D:
	if not source_textures.has(path):
		var image: Image=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
		source_textures[path]=ImageTexture.create_from_image(image);texture_loads+=1
	return source_textures[path]
func xy(value: Vector2) -> Array:return [value.x,value.y]
func hashes(freeze: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in freeze.pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE);return result
func exact(a: Variant,b: Variant) -> bool:
	if typeof(a)!=typeof(b):return false
	if a is Dictionary:
		if a.size()!=b.size():return false
		for key: Variant in a:
			if not b.has(key) or not exact(a[key],b[key]):return false
		return true
	if a is Array:
		if a.size()!=b.size():return false
		for index: int in range(a.size()):
			if not exact(a[index],b[index]):return false
		return true
	return a==b
func clean_pose(pose: Dictionary) -> Dictionary:
	var cleaned: Dictionary=pose.duplicate(true)
	for key: String in ["frame","phase","tier","tool_visible","flow_visible","flow_order","source_dataset"]:cleaned.erase(key)
	return cleaned
func append_image(images: Array[Dictionary],image: Image,name: String,kind: String) -> void:
	var path: String=output_root+"/"+name
	check(image.save_png(path)==OK,"Save "+name)
	images.append({"path":path,"sha256":FileAccess.get_sha256(path),"kind":kind,"size":[image.get_width(),image.get_height()]})
func abort_setup(reason: String) -> void:
	check(false,reason)
	var file: FileAccess=FileAccess.open(output_root+"/setup_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"reason":reason,"checks":checks,"failures":failures,"Main_executed":false},"\t"));file.close()
	quit(2)
class Gallery extends Node2D:
	var source: RefCounted
	var direction: String=""
	var mode: String=""
	var caption: String=""
	var items: Array[Dictionary]=[]
	var okay: Array[bool]=[]
	var normal_count: int=0
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,960),Color("263b36"));okay.clear();normal_count=0
		draw_string(ThemeDB.fallback_font,Vector2(20,28),"Water SOURCE8x4 - "+direction+" - four materials - actual47",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,55),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c0cbb8"))
		for item: Dictionary in items:
			var at: Vector2=item.at
			if bool(item.get("normal",false)):
				var idle: Dictionary=Actor.sample("hero","idle",direction,0)
				var factor: float=47.0/56.0
				var origin: Vector2=(at-idle.pivot*factor+idle.registration_offset*factor).round()
				draw_texture_rect_region(source.texture(str(idle.path)),Rect2(origin,(Vector2(64,64)*factor).round()),idle.rect);normal_count+=1
			else:okay.append(source.draw(self,direction,float(item.phase),at,47,int(item.tier),mode))
			draw_string(ThemeDB.fallback_font,at+Vector2(-32,35),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,940),"SOURCE only. No Main, real soil/cost event, normal selection, publication or E1 approval. Diagnostics are separate.",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c0cbb8"))
func table_items(source: RefCounted,direction: String) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	var clip: Dictionary=source.raw.actors.hero.families.watering.directions[direction]
	for tier: int in range(4):
		result.append({"at":Vector2(54.25,180.375+210*tier),"normal":true,"label":Source.TIERS[tier]+" idle"})
		for key: int in range(clip.frames.size()):
			result.append({"at":Vector2(54.25+72*(key+1),180.375+210*tier),"tier":tier,"phase":clip.frames[key].start_phase,"key":key,"label":"K%d %dms"%[key,roundi(float(clip.frames[key].start_phase)*420)]})
	return result
func row_crops(image: Image,items: Array[Dictionary],row: int,count: int,scale: int) -> Image:
	var board: Image=Image.create_empty(72*scale*count,112*scale,false,Image.FORMAT_RGBA8)
	for col: int in range(count):
		var at: Vector2=items[row*count+col].at
		var crop: Image=image.get_region(Rect2i(int(floor(at.x))-36,int(floor(at.y))-70,72,112))
		crop.resize(72*scale,112*scale,Image.INTERPOLATE_NEAREST)
		board.blit_rect(crop,Rect2i(0,0,72*scale,112*scale),Vector2i(col*72*scale,0))
	return board
func native_identity(image: Image,items: Array[Dictionary],source: RefCounted,direction: String,feet_only: bool) -> Array[Dictionary]:
	var records: Array[Dictionary]=[]
	var idle: Dictionary=Actor.sample("hero","idle",direction,0)
	var normal: Image=source.texture(str(idle.path)).get_image()
	var clip: Dictionary=source.raw.actors.hero.families.watering.directions[direction]
	var count: int=clip.frames.size()+1
	var registration: Vector2=idle.registration_offset
	for tier: int in range(4):
		var ref_at: Vector2=items[tier*count].at
		var ref_origin: Vector2=(ref_at-Vector2(32,60)*47.0/56.0+registration*47.0/56.0).round()
		for key: int in range(clip.frames.size()):
			var at: Vector2=items[tier*count+key+1].at
			var origin: Vector2=(at-Vector2(32,60)*47.0/56.0+registration*47.0/56.0).round()
			var pixels: int=0;var changed: int=0
			for y: int in range(54):
				var sy: int=mini(63,int(floor((y+.5)*64.0/54.0)))
				if (feet_only and sy<53) or (not feet_only and sy>26):continue
				for x: int in range(54):
					var sx: int=mini(63,int(floor((x+.5)*64.0/54.0)))
					if normal.get_pixel(sx,sy).a<=0:continue
					pixels+=1
					if image.get_pixelv(Vector2i(origin)+Vector2i(x,y))!=image.get_pixelv(Vector2i(ref_origin)+Vector2i(x,y)):changed+=1
			check(pixels>0 and changed==0,"Native "+("DIAGNOSTIC body feet" if feet_only else "actual head rows0..26")+direction+"/"+Source.TIERS[tier]+" K"+str(key))
			records.append({"direction":direction,"tier":tier,"key":key,"pixels":pixels,"different_RGBA":changed,"scope":"Explicit body-only feet, physically occluding tool/flow excluded" if feet_only else "Actual equipped/flowing opaque normal head rows0..26; clothing row27 excluded"})
	return records
func numeric_tests(source: RefCounted,poses: Array[Dictionary],boundaries: Array[Dictionary],phase_samples: Array[Dictionary]) -> void:
	for direction: String in Source.DIRS:
		var clip: Dictionary=source.raw.actors.hero.families.watering.directions[direction]
		var idle: Dictionary=Actor.sample("hero","idle",direction,0)
		var heading: Vector2={"down":Vector2.DOWN,"down_right":Vector2(1,1).normalized(),"right":Vector2.RIGHT,"up_right":Vector2(1,-1).normalized(),"up":Vector2.UP,"up_left":Vector2(-1,-1).normalized(),"left":Vector2.LEFT,"down_left":Vector2(-1,1).normalized()}[direction]
		check(not idle.is_empty() and idle.rect==Rect2(0,0,64,64) and idle.pivot==Vector2(32,60) and idle.registration_offset==(Vector2(0,2) if direction=="up" else Vector2.ZERO),"Current real normal registration "+direction)
		for tier: int in range(4):
			for key: int in range(clip.frames.size()):
				var phase: float=float(clip.frames[key].start_phase)
				var native_sample: Dictionary=Motion.decode_sample("hero","watering",direction,phase,clip)
				var native_gear: Dictionary=Motion.decode_equipment(source.raw.equipment.watering[Source.TIERS[tier]][str(native_sample.tool.view_id)])
				for height: float in[47.0,56.0]:
					for feet: Vector2 in[Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
						var pose: Dictionary=source.prepare(direction,phase,feet,height,tier)
						var direct: Dictionary=Render.prepare(native_sample,native_gear,feet,height)
						check(pose.get("valid",false) and exact(clean_pose(pose),direct),"Literal source decoder/renderer full pose bridge "+direction+"/"+Source.TIERS[tier]+" K"+str(key))
						if not pose.get("valid",false):continue
						check(pose.frame==key and pose.tool_visible==bool(native_sample.tool.visible),"Own frame and rigid projection selection")
						if pose.tool_visible:check(pose.primary_error<=2 and (not native_sample.sockets.secondary_active or pose.secondary_error<=2),"Normal2px primary/active secondary grips unchanged")
						check(Render.resolve_commands(pose.commands,Callable(source,"texture")).size()==pose.commands.size(),"Complete strongly cached command resolution")
						check(Vector2(pose.contact_expected).distance_to(feet+heading*25*height/47.0)<.001,"Literal canonical Q25 ground, independent of raised spout")
						var factor: float=height/56.0
						var origin: Vector2=(feet-idle.pivot*factor+idle.registration_offset*factor).round()
						for command: Dictionary in pose.commands:
							if command.kind=="body":check(command.destination.position==origin and command.destination.size==(Vector2(64,64)*factor).round(),"Normal body raster origin and density")
							else:check(command.rotation==native_sample.tool.rotation and command.factor==factor,"Unchanged tool native rotation and density")
						poses.append({"direction":direction,"tier":tier,"key":key,"height":height,"feet":xy(feet),"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"tool_visible":pose.tool_visible,"flow_visible":pose.flow_visible,"flow_order":pose.flow_order,"spout":xy(pose.working_edge),"landing":xy(pose.contact_expected)})
				if key>0:
					for delta: float in[-.001,0.0,.001]:
						var ms: float=phase*420+delta
						var sampled: Dictionary=source.prepare(direction,ms/420.0,Vector2(225.25,330.375),47,tier)
						var expected: int=key-1 if delta<0 else key
						check(sampled.frame==expected,"One microsecond source boundary "+direction+" "+str(ms))
						boundaries.append({"direction":direction,"tier":tier,"ms":ms,"key":sampled.frame,"expected":expected})
			for hz: int in[30,60,144]:
				for step: int in range(ceili(.420*float(hz))+1):
					var ms: float=minf(float(step)*1000.0/float(hz),420)
					var pose: Dictionary=source.prepare(direction,ms/420,Vector2(449.1785583496094,561.1785278320312),47,tier)
					check(pose.get("valid",false) and pose.flow_visible==(ms>=210 and ms<290),"Pure source time sample, not Main/FPS")
					phase_samples.append({"direction":direction,"tier":tier,"hz":hz,"ms":ms,"key":pose.get("frame",-1),"flow":pose.get("flow_visible",false)})
			for ms: float in[209.999,210.0,210.001,289.999,290.0,290.001,419.999,420.0]:
				var pose: Dictionary=source.prepare(direction,ms/420.0,Vector2.ZERO,47,tier)
				check(pose.flow_visible==(ms>=210 and ms<290),"Half-open flow210..290, independent from source frame count")
			check(source.prepare(direction,1.01,Vector2.ZERO,47,tier).frame==clip.frames.size()-1,"One shot recovery never wraps")
	check(poses.size()==2400,"100own source poses x4materials x3feet x2heights=2400")
func schema_negative_tests(source: RefCounted) -> void:
	for name: String in["missing_view","missing_tier","missing_size","fractional_rect","outside_rect","string_socket","bad_phase","wrong_registration","bad_grip","missing_flow","extra_source","fractional_size"]:
		var bad: Dictionary=source.raw.duplicate(true)
		match name:
			"missing_view":bad.actors.hero.families.watering.directions.erase("up_left")
			"missing_tier":bad.equipment.watering.erase("iron")
			"missing_size":bad.source_sizes.erase(str(bad.source_sizes.keys()[0]))
			"fractional_rect":bad.actors.hero.families.watering.directions.right.frames[0].layers[0].rect[0]=8.5
			"outside_rect":bad.actors.hero.families.watering.directions.up.frames[0].layers[0].rect[0]=99999
			"string_socket":bad.actors.hero.families.watering.directions.down.frames[0].sockets.primary_hand=["32",30]
			"bad_phase":bad.actors.hero.families.watering.directions.left.frames[1].start_phase=0
			"wrong_registration":bad.actors.hero.families.watering.directions.up.registration_offset=[0,0]
			"bad_grip":bad.equipment.watering.lunar.ne_water_prepare_own_cycle01.grip_primary=[true,3]
			"missing_flow":bad.fluid_by_direction.erase("up_right")
			"extra_source":bad.source_hashes["res://missing.png"]="0".repeat(64)
			"fractional_size":bad.source_sizes[str(bad.source_sizes.keys()[0])]=[80.5,36]
		check(not Source.schema_issues(bad).is_empty(),"Malformed schema refused before typed decoder "+name)
	# Timing authority is always the complete authorial timeline, not optional
	# duplicated frame fields. Exercise each view without editing source data.
	var original_bytes: PackedByteArray=var_to_bytes(source.raw)
	for direction: String in Source.DIRS:
		var optional_absent: Dictionary=source.raw.duplicate(true)
		for frame: Dictionary in optional_absent.actors.hero.families.watering.directions[direction].frames:
			frame.erase("start_ms");frame.erase("duration_ms")
		check(Source.schema_issues(optional_absent).is_empty(),"Complete timeline remains authoritative when optional frame duplicates absent "+direction)
	for name: String in["missing_duration","zero_duration","negative_duration","fractional_duration","string_duration","gap","overlap","last_end","bad_key","missing_flow","frame_duration_mismatch","frame_duration_type","frame_start_mismatch","frame_start_type","frame_flow_mismatch"]:
		var bad_clock: Dictionary=source.raw.duplicate(true)
		var timeline: Array=bad_clock.timelines_by_direction.down
		var frame: Dictionary=bad_clock.actors.hero.families.watering.directions.down.frames[0]
		match name:
			"missing_duration":timeline[0].erase("duration_ms")
			"zero_duration":timeline[0].duration_ms=0
			"negative_duration":timeline[0].duration_ms=-30
			"fractional_duration":timeline[0].duration_ms=30.5
			"string_duration":timeline[0].duration_ms="30"
			"gap":timeline[0].duration_ms=29
			"overlap":timeline[0].duration_ms=31
			"last_end":timeline[11].duration_ms=21
			"bad_key":timeline[0].key=1
			"missing_flow":timeline[0].erase("flow")
			"frame_duration_mismatch":frame["duration_ms"]=31
			"frame_duration_type":frame["duration_ms"]="30"
			"frame_start_mismatch":frame["start_ms"]=1
			"frame_start_type":frame["start_ms"]="0"
			"frame_flow_mismatch":frame["flow_on"]=true
		check(not Source.schema_issues(bad_clock).is_empty(),"Clock schema refuses before typed decoder "+name)
	check(var_to_bytes(source.raw)==original_bytes,"Clock schema never fabricates or mutates accepted frame fields")
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_source8x4_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:abort_setup("Closed source cohort required");return
	var before: Dictionary=hashes(frozen)
	for path: String in frozen.pins:check(before[path]==frozen.pins[path],"Frozen source before any decoder "+path)
	if not failures.is_empty():abort_setup("Source changed before configure");return
	var source: RefCounted=Source.new()
	if not source.configure(texture):abort_setup("Family source configure "+str(source.error));return
	var cache_before: Dictionary=source.samples.duplicate(true)
	var poses: Array[Dictionary]=[];var boundaries: Array[Dictionary]=[];var phase_samples: Array[Dictionary]=[]
	numeric_tests(source,poses,boundaries,phase_samples);schema_negative_tests(source)
	check(not source.draw(null,"down",0,Vector2.ZERO,47,0),"Null canvas refuses")
	check(not source.prepare("invalid",0,Vector2.ZERO).get("valid",false),"Unknown direction refuses")
	check(not source.prepare("down",NAN,Vector2.ZERO).get("valid",false),"NaN phase refuses")
	check(not source.prepare("down",0,Vector2.INF).get("valid",false),"Nonfinite feet refuses")
	check(not source.prepare("down",0,Vector2.ZERO,0).get("valid",false),"Nonpositive height refuses")
	for tier: int in[-1,4]:check(not source.prepare("down",0,Vector2.ZERO,47,tier).get("valid",false),"Out of range material refuses")
	var images: Array[Dictionary]=[];var heads: Array[Dictionary]=[];var body_feet: Array[Dictionary]=[];var seams: Array[Dictionary]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(1280,960);root.content_scale_size=Vector2i(1280,960);root.focus_exited.connect(func():focus_lost=true)
		var gallery: Gallery=Gallery.new();gallery.source=source;gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;root.add_child(gallery);root.grab_focus();DisplayServer.window_move_to_foreground()
		for direction: String in Source.DIRS:
			var clip: Dictionary=source.raw.actors.hero.families.watering.directions[direction]
			var count: int=clip.frames.size()+1
			gallery.direction=direction;gallery.mode="";gallery.items=table_items(source,direction);gallery.caption="Current normal + own12keys (N16); starter/copper/iron/lunar; original47 and nearest-only enlargements"
			gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
			check(gallery.normal_count==4 and gallery.okay.size()==4*clip.frames.size() and not gallery.okay.has(false),"All actual direction/material source cards draw "+direction)
			var image: Image=root.get_texture().get_image();append_image(images,image,direction+"_materials_actual47.png","Original native1280x960 full can/body/flow; no Main")
			heads.append_array(native_identity(image,gallery.items,source,direction,false))
			for tier: int in range(4):
				for scale: int in[2,4]:append_image(images,row_crops(image,gallery.items,tier,count,scale),direction+"_"+Source.TIERS[tier]+"_literal"+str(scale)+"x.png","Literal72x112 viewport crop per card nearest enlargement; no height94/188 redraw")
			# Whole54x54 endpoints use ordinary idle placement, not alpha probes.
			var idle: Dictionary=Actor.sample("hero","idle",direction,0)
			for tier: int in range(4):
				var normal_at: Vector2=gallery.items[tier*count].at
				var normal_origin: Vector2=(normal_at-idle.pivot*47.0/56.0+idle.registration_offset*47.0/56.0).round()
				var reference: PackedByteArray=image.get_region(Rect2i(Vector2i(normal_origin),Vector2i(54,54))).get_data()
				for key: int in[0,clip.frames.size()-1]:
					var at: Vector2=gallery.items[tier*count+key+1].at
					var origin: Vector2=(at-idle.pivot*47.0/56.0+idle.registration_offset*47.0/56.0).round()
					var same: bool=reference==image.get_region(Rect2i(Vector2i(origin),Vector2i(54,54))).get_data()
					check(same,"Entire native54RGBA normal/endpoint "+direction+" "+str([tier,key]));seams.append({"direction":direction,"tier":tier,"key":key,"entire54_RGBA_equal":same})
			gallery.mode="body_only";gallery.caption="BODY-ONLY SOURCE DIAGNOSTIC - equipment and flow omitted for feet identity; never gameplay appearance"
			gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
			check(not gallery.okay.has(false),"Explicit body-only source diagnostic draws "+direction)
			image=root.get_texture().get_image();append_image(images,image,direction+"_DIAGNOSTIC_body_identity_actual47.png","Explicit body-only source page; physically occluding tool/flow omitted")
			body_feet.append_array(native_identity(image,gallery.items,source,direction,true))
			gallery.mode="no_body_head";gallery.items.clear();gallery.caption="NO BODY/HEAD DIAGNOSTIC ONLY - connected palms, rigid can and physically ordered flow; not game appearance"
			var keys: Array[int]=[];keys.assign([5,7,8,9] if direction=="up" else[4,6,7,8])
			for tier: int in range(4):
				for col: int in range(4):
					var key: int=keys[col]
					gallery.items.append({"at":Vector2(160.25+320*col,180.375+210*tier),"tier":tier,"phase":clip.frames[key].start_phase,"label":Source.TIERS[tier]+" DIAG K"+str(key)})
			gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
			check(gallery.okay.size()==16 and not gallery.okay.has(false),"Separate16no-body/head palm/flow diagnostic draws "+direction)
			append_image(images,root.get_texture().get_image(),direction+"_DIAGNOSTIC_no_body_head_actual47.png","No body/head occluder; source diagnostic only")
		check(not focus_lost and DisplayServer.window_is_focused(),"Continuous native capture focus valid")
		gallery.queue_free();await process_frame
	check(exact(source.samples,cache_before),"Cached source samples immutable")
	var snapshot: Dictionary=source.snapshot()
	check(snapshot.configure_count==1 and snapshot.sample_decodes==100 and snapshot.gear_decodes==64 and snapshot.strong_texture_count==93 and snapshot.texture_requests==93 and texture_loads==93,"100body samples/64gear projections/93strong textures decoded once only")
	var after: Dictionary=hashes(frozen);check(before==after,"Closed source cohort unchanged by all tests")
	var report: Dictionary={"scope":"SOURCE candidate watering8x4 only:2400numeric compositions,400actual47cards,12new material atlases. Not Main/input/cost/soil/persistence/tier capture/normal publication/E1 acceptance.","checks":checks,"failures":failures,"capture":capture,"focus_lost":focus_lost,"poses":poses,"boundaries":boundaries,"phase_samples":phase_samples,"PNGs":images,"actual_head_RGBA":heads,"body_only_foot_RGBA":body_feet,"idle_seams":seams,"cache":snapshot,"sources_before":before,"sources_after":after,"Main_executed":false,"normal_publication":false,"E1_complete":false,"diagnostics_are_not_game_appearance":true}
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot save source report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER SOURCE8x4 | poses="+str(poses.size())+" | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
