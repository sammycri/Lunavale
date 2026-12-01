extends SceneTree
## Five authored SW keys in the isolated source compositor only. Never installs
## a catalog, Main, Game, target, movement, range, FX or damage hook.
const Authored=preload("res://scripts/review/authored_sw_cycle_pose01.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const FIXTURE="res://assets/art/action_v6/mining_southwest_cycle01/fixture_pending01.json"
const FIXTURE_SHA="fde135aadf6ba2a913d0eb8a44e9bf0d04531d71e93aff4dfe5c02576de899b2"
var checks:=0
var failures: Array[String]=[]
var capture:=false
var output_root:=""
var focus_lost:=false
var gallery: Gallery
var textures: Dictionary={}

class Gallery extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	var items: Array=[]
	var crops: Array=[]
	var diagnostic:=false
	var rendered: Array[bool]=[]
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(20,30),"Mining SW - five source keys - pending independent review",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,57),"475ms / contact190ms - actual47 - isolated source, no Main or publication",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c0cbb8"))
		rendered.clear()
		for item: Dictionary in items:
			draw_line(item.feet+Vector2(-27,0),item.feet+Vector2(27,0),Color("799b79"),1)
			var commands: Array[Dictionary]=[]
			for command: Dictionary in item.commands:
				if not diagnostic or command.kind=="equipment" or int(command.depth)==20:commands.append(command)
			rendered.append(true if diagnostic and commands.is_empty() else Renderer.draw_commands(self,commands,Color.WHITE))
			draw_string(ThemeDB.fallback_font,item.feet+Vector2(-61,59),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e6dfc6"))
		if not crops.is_empty():
			draw_string(ThemeDB.fallback_font,Vector2(20,314),"2x nearest crops from original47; no-body diagnostic is separate",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("c0cbb8"))
			for index: int in range(crops.size()):draw_texture_rect(crops[index],Rect2(88+index*156,330,152,184),false)

func _initialize() -> void:_run.call_deferred()
func _check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func _point(raw: Array) -> Vector2:return Vector2(float(raw[0]),float(raw[1]))
func _names(raw: Dictionary) -> Dictionary:
	# decode_equipment appends StringName("segments") via a dot assignment.
	# Preserve every field/value, canonicalize key representation only, and
	# refuse collisions/nontext keys rather than discarding unknown fields.
	var result: Dictionary={}
	for key: Variant in raw:
		if not (key is String or key is StringName):
			_check(false,"Adapter rejects non-text key");return {}
		var name: String=str(key)
		if result.has(name):
			_check(false,"Adapter rejects colliding text keys");return {}
		result[name]=raw[key]
	return result
func _sample(raw: Dictionary) -> Dictionary:
	var sample: Dictionary=raw.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:sample[key]=_point(raw[key])
	sample.scale_height=float(raw.scale_height);sample.key_index=int(raw.key_index)
	var layers: Array[Dictionary]=[]
	for layer: Dictionary in raw.layers:
		layers.append({"path":str(layer.path),"rect":Rect2(float(layer.rect[0]),float(layer.rect[1]),float(layer.rect[2]),float(layer.rect[3])),"depth":int(layer.depth)})
	sample.layers=layers
	sample.sockets={"primary_hand":_point(raw.sockets.primary_hand),"secondary_hand":_point(raw.sockets.secondary_hand),"secondary_active":bool(raw.sockets.secondary_active)}
	sample.tool={"origin":_point(raw.tool.origin),"rotation":float(raw.tool.rotation),"depth":int(raw.tool.depth),"visible":bool(raw.tool.visible)}
	return _names(sample)
func _hashes(raw: Dictionary) -> Dictionary:
	var pins: Dictionary={}
	for path: String in [FIXTURE,"res://tests/review_mining_sw_authored_cycle01.gd","res://scripts/review/authored_sw_cycle_pose01.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/resource_geometry.gd"]:pins[path]=FileAccess.get_sha256(path)
	for path: String in raw.source_authority:pins[path]=FileAccess.get_sha256(path)
	for path: String in raw.source_pins:pins[path]=FileAccess.get_sha256(path)
	return pins
func _sha(bytes: PackedByteArray) -> String:
	var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(bytes)
	return hash.finish().hex_encode()
func _raw_point(value: Variant,size: int=2) -> bool:
	if not value is Array or value.size()!=size:return false
	for number: Variant in value:
		if not Render._number(number):return false
	return true
func _raw_schema(raw: Dictionary) -> bool:
	if raw.get("schema","")!="lv_authored_SW_native_cycle_source01" or not raw.get("contract") is Dictionary or not raw.get("keys") is Array or raw["keys"].size()!=5 or not raw.get("equipment") is Dictionary or not raw.get("source_authority") is Dictionary or not raw.get("source_pins") is Dictionary or not raw.get("provenance") is Dictionary or not raw.get("endpoint_policy") is Dictionary:return false
	if not Authored._exact_keys(raw.contract,Authored.CONTRACT_KEYS):return false
	for key: Variant in raw["keys"]:
		if not key is Dictionary or not key.get("sample") is Dictionary or not key.get("equipment_view") is String or not raw.equipment.get(key.equipment_view) is Dictionary:return false
		var sample: Dictionary=key.sample
		if not Authored._exact_keys(sample,Authored.SAMPLE_KEYS):return false
		for field: String in ["canvas","pivot","registration_offset","contact_native"]:
			if not _raw_point(sample.get(field)):return false
		if not Render._number(sample.get("scale_height")) or not Render._number(sample.get("key_index")) or float(sample.key_index)!=floorf(float(sample.key_index)) or not sample.get("layers") is Array or sample.layers.is_empty() or not sample.get("sockets") is Dictionary or not sample.get("tool") is Dictionary:return false
		for layer: Variant in sample.layers:
			if not layer is Dictionary or not Authored._exact_keys(layer,["path","rect","depth"]) or not layer.get("path") is String or not _raw_point(layer.get("rect"),4) or not Render._number(layer.get("depth")) or float(layer.depth)!=floorf(float(layer.depth)):return false
		if not Authored._exact_keys(sample.sockets,["primary_hand","secondary_hand","secondary_active"]) or not _raw_point(sample.sockets.get("primary_hand")) or not _raw_point(sample.sockets.get("secondary_hand")) or not sample.sockets.get("secondary_active") is bool:return false
		if not Authored._exact_keys(sample.tool,["origin","rotation","depth","visible"]) or not _raw_point(sample.tool.get("origin")) or not Render._number(sample.tool.get("rotation")) or not Render._number(sample.tool.get("depth")) or float(sample.tool.depth)!=floorf(float(sample.tool.depth)) or not sample.tool.get("visible") is bool:return false
		var gear: Dictionary=raw.equipment[key.equipment_view]
		if not Authored._allowed_keys(gear,Authored.EQUIPMENT_KEYS) or not Render._number(gear.get("scale_height")) or not gear.get("path") is String or not _raw_point(gear.get("rect"),4) or not gear.get("segments") is Array:return false
		for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
			if not _raw_point(gear.get(anchor)):return false
		for segment: Variant in gear.segments:
			if not segment is Dictionary or not Authored._exact_keys(segment,["rect","depth_offset"]) or not _raw_point(segment.get("rect"),4) or not Render._number(segment.get("depth_offset")) or float(segment.depth_offset)!=floorf(float(segment.depth_offset)):return false
	return true

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Use only --capture and one --evidence-root");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Original pixels require a graphical backend");quit(2);return
	if output_root.is_empty():output_root="res://test-results/mining_sw_authored_cycle01_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Fresh bounded test-results required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var fixture_pin: bool=FileAccess.get_sha256(FIXTURE)==FIXTURE_SHA
	_check(fixture_pin,"Complete fixture pinned BEFORE decode")
	if not fixture_pin:quit(1);return
	var decoded: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not decoded is Dictionary:_check(false,"Fixture must decode as Dictionary");quit(1);return
	var raw: Dictionary=decoded
	var schema_valid: bool=_raw_schema(raw)
	_check(schema_valid,"Complete raw JSON schema BEFORE numeric/flag coercion")
	if not schema_valid:quit(1);return
	var before: Dictionary=_hashes(raw)
	var authored_keys: Array=raw["keys"]
	_check(authored_keys.size()==5 and raw.contract.duration_ms==475 and raw.contract.contact_ms==190,"Five-key game clock475/190 retained")
	_check(raw.preview_clock.native_GIF_total_ms==480 and raw.preview_clock.difference_ms==5,"Native GIF preview rounding is explicit, not timing proof")
	textures.clear()
	for path: String in raw.source_authority:
		var declared: Dictionary=raw.source_authority[path]
		_check(FileAccess.get_sha256(path)==declared.sha256,"Actual source hash:"+path)
		var image:=Image.new()
		_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK,"Decode original PNG:"+path)
		_check(image.get_size()==Vector2i(int(declared["size"][ 0]),int(declared["size"][ 1])),"Actual PNG dimensions:"+path)
		textures[path]=ImageTexture.create_from_image(image)
	for path: String in raw.source_pins:_check(FileAccess.get_sha256(path)==str(raw.source_pins[path]),"Pinned authored source/helper:"+path)
	var preserved: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(str(raw.provenance.source_K2)))
	_check(authored_keys[2].sample==preserved.sample and raw.equipment[authored_keys[2].equipment_view]==preserved.equipment,"K2 full raw sample/equipment literal approved03")
	_check(authored_keys[0].sample.layers==authored_keys[4].sample.layers and authored_keys[0].sample.layers.size()==1 and authored_keys[0].sample.layers[0].path==raw.endpoint_policy.source,"Both endpoints reuse SAME standalone normal idle source including hiddenRGB")
	var poses: Array[Dictionary]=[]
	var samples: Array[Dictionary]=[]
	var equipment: Array[Dictionary]=[]
	for index: int in range(5):
		var key: Dictionary=authored_keys[index]
		_check(float(key.key_index)==index and float(key.sample.key_index)==index,"Declared exact key identity:"+str(index))
		var sample: Dictionary=_sample(key.sample)
		var gear: Dictionary=_names(Motion.decode_equipment(raw.equipment[str(key.equipment_view)]))
		samples.append(sample);equipment.append(gear)
		for feet: Vector2 in [Vector2(120.25+index*180,230.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
			var prepared: Dictionary=Authored.prepare(sample,gear,feet,raw.contract,raw.source_authority,47)
			_check(prepared.get("valid",false),"Actual rigid composition:"+str([index,feet,prepared.get("reason_code")]))
			if prepared.get("valid",false):
				_check(prepared.contact_checked==(index==2),"Only contact key claims contact")
				if index==2:_check(prepared.contact_error<=.708 and prepared.native_contact_error<=.001,"Authored contact has only fixed/raster rounding")
				if sample.tool.visible:_check(prepared.primary_error<=2 and (not sample.sockets.secondary_active or prepared.secondary_error<=2),"Visible real-grip errors remain in shared tolerance")
				if index in [0,4]:_check(not prepared.tool_visible and not prepared.secondary_active,"Own idle has no held tool")
			poses.append({"key":index,"feet":feet,"pose":prepared})
	var broken: Dictionary=samples[0].duplicate(true);broken.tool.visible=true
	_check(not Authored.prepare(broken,equipment[0],Vector2.ZERO,raw.contract,raw.source_authority,47).get("valid",false),"Idle cannot show dummy equipment")
	broken=samples[0].duplicate(true);broken.canvas=Vector2(64,96)
	_check(not Authored.prepare(broken,equipment[0],Vector2.ZERO,raw.contract,raw.source_authority,47).get("valid",false),"Idle cannot acquire action padding")
	broken=samples[1].duplicate(true);broken.tool.visible=false
	_check(not Authored.prepare(broken,equipment[1],Vector2.ZERO,raw.contract,raw.source_authority,47).get("valid",false),"Action cannot hide tool")
	broken=samples[2].duplicate(true);broken.tool.origin+=Vector2(.1,0)
	_check(not Authored.prepare(broken,equipment[2],Vector2.ZERO,raw.contract,raw.source_authority,47).get("valid",false),"Contact cannot be fitted")
	broken=samples[2].duplicate(true);broken.extra=true
	_check(not Authored.prepare(broken,equipment[2],Vector2.ZERO,raw.contract,raw.source_authority,47).get("valid",false),"Unknown sample keys refused")
	_check(not Authored.prepare(samples[2],equipment[2],Vector2.ZERO,raw.contract,raw.source_authority,48).get("valid",false),"No height scaling")
	var malformed: Dictionary=raw.duplicate(true);malformed["keys"][1].sample.sockets.secondary_active="true"
	_check(not _raw_schema(malformed),"Text bool rejected before decoder")
	malformed=raw.duplicate(true);malformed["keys"][1].sample.scale_height=true
	_check(not _raw_schema(malformed),"Bool density rejected before float coercion")
	var clocks: Array[Dictionary]=[]
	for rate: int in [30,60,144]:
		var visited: Array[int]=[]
		for tick: int in range(ceili(.475*rate)+1):
			var elapsed: float=minf(float(tick)/rate,.475)
			var key: int=Authored.key_for_elapsed(elapsed)
			_check(key>=0 and key<=4,"Valid authored key for simulation-rate sample")
			visited.append(key)
		clocks.append({"rate":rate,"visited":visited,"duration":.475,"contact_time":.190,"scope":"Pure source selection only; no action controller or input"})
	var boundaries: Array[Dictionary]=[]
	for start_ms: int in [150,190,230,400]:
		var event: float=float(start_ms)/1000.0
		var previous: int=Authored.STARTS_MS.find(start_ms)-1
		var next: int=previous+1
		_check(Authored.key_for_elapsed(event-.000001)==previous and Authored.key_for_elapsed(event)==next and Authored.key_for_elapsed(event+.000001)==next,"Exact1us before/at/after source boundary:"+str(start_ms))
		boundaries.append({"start_ms":start_ms,"before":Authored.key_for_elapsed(event-.000001),"at":Authored.key_for_elapsed(event),"after":Authored.key_for_elapsed(event+.000001)})
	_check(Authored.key_for_elapsed(-.000001)==-1 and Authored.key_for_elapsed(.475001)==-1,"Selector refuses outside duration")
	var images: Array[Dictionary]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
		root.focus_exited.connect(_on_focus_exited)
		gallery=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for index: int in range(5):
			var feet:=Vector2(120.25+index*180,230.375)
			var prepared: Dictionary=Authored.prepare(samples[index],equipment[index],feet,raw.contract,raw.source_authority,47)
			var commands: Array[Dictionary]=Render.resolve_commands(prepared.commands,func(path: String):return textures.get(path))
			_check(not commands.is_empty(),"Actual sources resolve for visible key:"+str(index))
			gallery.items.append({"commands":commands,"feet":feet,"label":"K%d - %dms"%[index,int(authored_keys[index].start_ms)]})
		root.add_child(gallery);DisplayServer.window_move_to_foreground()
		for tick: int in range(5):await process_frame
		await RenderingServer.frame_post_draw
		var image: Image=root.get_texture().get_image();image.convert(Image.FORMAT_RGBA8)
		var endpoint0: Dictionary=Authored.prepare(samples[0],equipment[0],gallery.items[0].feet,raw.contract,raw.source_authority,47)
		var endpoint4: Dictionary=Authored.prepare(samples[4],equipment[4],gallery.items[4].feet,raw.contract,raw.source_authority,47)
		var idle0: Image=image.get_region(Rect2i(Vector2i(endpoint0.body_origin),Vector2i(endpoint0.body_size)))
		var idle4: Image=image.get_region(Rect2i(Vector2i(endpoint4.body_origin),Vector2i(endpoint4.body_size)))
		_check(idle0.get_size()==Vector2i(54,54) and idle4.get_size()==Vector2i(54,54) and idle0.get_data()==idle4.get_data(),"Actual47 normal first/last54x54 idle rectangles RGBA exact at integer-separated gallery positions")
		var first: String=output_root+"/five_keys_1x.png"
		_check(image.save_png(first)==OK,"Save original viewport1x")
		_check(gallery.rendered.size()==5 and not gallery.rendered.has(false),"All five source keys actually draw")
		var original_crops: Array[Image]=[]
		for index: int in range(5):
			var at: Vector2=gallery.items[index].feet
			var crop: Image=image.get_region(Rect2i(int(floor(at.x))-38,int(floor(at.y))-56,76,92))
			original_crops.append(crop)
			gallery.crops.append(ImageTexture.create_from_image(crop))
		images.append({"path":first,"sha256":FileAccess.get_sha256(first),"pixel_sha256":_sha(image.get_data()),"kind":"original viewport960x540; actual47 source keys"})
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		var second: String=output_root+"/five_keys_actual47_crops2x.png"
		var actual: Image=root.get_texture().get_image();actual.convert(Image.FORMAT_RGBA8)
		_check(actual.save_png(second)==OK,"Save viewport with literal2x crops")
		images.append({"path":second,"sha256":FileAccess.get_sha256(second),"pixel_sha256":_sha(actual.get_data()),"kind":"same source poses plus2x nearest crops of first viewport; no actor at new scale"})
		var board4:=Image.create_empty(1520,368,false,Image.FORMAT_RGBA8)
		for index: int in range(5):
			var enlarged: Image=original_crops[index].duplicate() as Image
			enlarged.resize(304,368,Image.INTERPOLATE_NEAREST)
			board4.blit_rect(enlarged,Rect2i(Vector2i.ZERO,enlarged.get_size()),Vector2i(index*304,0))
		var crop4: String=output_root+"/five_keys_actual47_nearest4x.png"
		_check(board4.save_png(crop4)==OK,"Save4x literal nearest crops only; no new actor rendering")
		images.append({"path":crop4,"sha256":FileAccess.get_sha256(crop4),"pixel_sha256":_sha(board4.get_data()),"kind":"DERIVED4x nearest contact sheet from first original47, crop76x92; not viewport original"})
		gallery.diagnostic=true;gallery.crops.clear();gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		var no_body: Image=root.get_texture().get_image();no_body.convert(Image.FORMAT_RGBA8)
		var diagnostic_path: String=output_root+"/five_keys_tool_hands_diagnostic.png"
		_check(no_body.save_png(diagnostic_path)==OK,"Separate tool+palms diagnostic WITHOUT body occluder; never final actor")
		images.append({"path":diagnostic_path,"sha256":FileAccess.get_sha256(diagnostic_path),"pixel_sha256":_sha(no_body.get_data()),"kind":"Separate diagnostic without body occluder; source47 tool+palms, not anatomy acceptance"})
		_check(not focus_lost,"Focus remains valid during capture")
		gallery.queue_free();await process_frame
	var after: Dictionary=_hashes(raw)
	_check(before==after,"All source/code/pointer hashes stable")
	var report: Dictionary={"schema":"lv_sw_authored_cycle_source_review01","capture":capture,"checks":checks,"failures":failures,"focus_lost":focus_lost,"poses":poses,"clocks":clocks,"boundaries_1us":boundaries,"images":images,"sources_before":before,"sources_after":after,"normal_publication":false,"art_accepted":false,"Main_input_or_cycle_playback":false,"game_duration_ms":475,"game_contact_ms":190,"native_preview_duration_ms":480,"scope":"Five-key SW starter source compositor47. K0/K4 direct normal idle original64, K1/K3 own body, K2 sample/equipment03 literal. Three fractional compositions/pure source clocks/1us boundaries. NativeGIF body-only480ms vs gamefixture475/190. Static boards, derived nearest crops and separated no-body diagnostic do not prove Main/input/damage/FX/temporal playback or artistic acceptance."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Could not save source review report");quit(1);return
	file.store_string(JSON.stringify(report,"	"));file.close()
	print("SW AUTHORED CYCLE SOURCE | checks=%d | keys5 | failures=%d"%[checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
func _on_focus_exited() -> void:focus_lost=true
