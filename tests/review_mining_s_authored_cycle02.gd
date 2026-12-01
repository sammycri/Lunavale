extends SceneTree
## Five authored S keys in the isolated source compositor only. Never installs
## a catalog, Main, Game, target, movement, range, FX or damage hook.
const Authored=preload("res://scripts/review/authored_cycle_pose.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const FIXTURE="res://assets/art/action_v6/mining_reach_pilot01/body/down/cycle_manual03_01/export01/fixture_pending01.json"
var checks:=0
var failures: Array[String]=[]
var capture:=false
var output_root:=""
var focus_lost:=false
var gallery: Gallery

class Gallery extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	var items: Array=[]
	var crops: Array=[]
	var rendered: Array[bool]=[]
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(20,30),"Mineração S · cinco poses · fonte em revisão",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,57),"475ms / contato190ms · compositor47 · sem Main, alcance, FX ou publicação",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c0cbb8"))
		rendered.clear()
		for item: Dictionary in items:
			rendered.append(Renderer.draw_commands(self,item.commands,Color.WHITE))
			draw_string(ThemeDB.fallback_font,item.feet+Vector2(-61,59),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e6dfc6"))
		if not crops.is_empty():
			draw_string(ThemeDB.fallback_font,Vector2(20,314),"2× literal dos pixels do viewport acima; não é ator renderizado em outra escala",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("c0cbb8"))
			for index: int in range(crops.size()):draw_texture_rect(crops[index],Rect2(88+index*156,330,152,184),false)

func _initialize() -> void:_run.call_deferred()
func _check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func _point(raw: Array) -> Vector2:return Vector2(float(raw[0]),float(raw[1]))
func _sample_legacy(raw: Dictionary) -> Dictionary:
	var sample: Dictionary=raw.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:sample[key]=_point(raw[key])
	sample.scale_height=float(raw.scale_height);sample.key_index=int(raw.key_index)
	var layers: Array[Dictionary]=[]
	for layer: Dictionary in raw.layers:
		layers.append({"path":str(layer.path),"rect":Rect2(float(layer.rect[0]),float(layer.rect[1]),float(layer.rect[2]),float(layer.rect[3])),"depth":int(layer.depth)})
	sample.layers=layers
	sample.sockets={"primary_hand":_point(raw.sockets.primary_hand),"secondary_hand":_point(raw.sockets.secondary_hand),"secondary_active":bool(raw.sockets.secondary_active)}
	sample.tool={"origin":_point(raw.tool.origin),"rotation":float(raw.tool.rotation),"depth":int(raw.tool.depth),"visible":bool(raw.tool.visible)}
	return sample
# The integration boundary preserves all fields and values; only StringName
# key representation is converted to String. Unknown names still reach/refuse
# the exact helper allowlist, and ambiguous name collisions fail explicitly.
func _string_keys(value: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for key: Variant in value:
		_check(key is String or key is StringName,"Only textual adapter key types")
		var name: String=str(key)
		_check(not result.has(name),"Adapter never merges colliding textual keys:"+name)
		if result.has(name):return {}
		result[name]=value[key]
	return result
func _sample(raw: Dictionary) -> Dictionary:return _string_keys(_sample_legacy(raw))
func _key_diagnostic(sample: Dictionary,gear: Dictionary) -> Dictionary:
	var sample_types: Array[Dictionary]=[]
	var gear_types: Array[Dictionary]=[]
	for key: Variant in sample:sample_types.append({"name":str(key),"type":type_string(typeof(key))})
	for key: Variant in gear:gear_types.append({"name":str(key),"type":type_string(typeof(key))})
	return {"sample_size":sample.size(),"sample_keys":sample.keys(),"sample_key_types":sample_types,"sample_exact":Authored._exact_keys(sample,Authored.SAMPLE_KEYS),"gear_size":gear.size(),"gear_keys":gear.keys(),"gear_key_types":gear_types,"gear_allowed":Authored._allowed_keys(gear,Authored.EQUIPMENT_KEYS)}
func _hashes(raw: Dictionary) -> Dictionary:
	var pins: Dictionary={}
	for path: String in [FIXTURE,"res://tests/review_mining_s_authored_cycle02.gd","res://scripts/review/authored_cycle_pose.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://assets/art/action_v6/mining_publication.json","res://project.godot"]:pins[path]=FileAccess.get_sha256(path)
	for path: String in raw.source_authority:pins[path]=FileAccess.get_sha256(path)
	for path: String in raw.source_pins:pins[path]=FileAccess.get_sha256(path)
	return pins
func _sha(bytes: PackedByteArray) -> String:
	var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(bytes)
	return hash.finish().hex_encode()
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Use only --capture and one --evidence-root");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Original pixels require a graphical backend");quit(2);return
	if output_root.is_empty():output_root="res://test-results/mining_s_authored_cycle_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Fresh bounded test-results required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var before: Dictionary=_hashes(raw)
	var authored_keys: Array=raw["keys"]
	_check(authored_keys.size()==5 and raw.contract.duration_ms==475 and raw.contract.contact_ms==190,"Five-key game clock475/190 retained")
	_check(raw.preview_clock.native_GIF_total_ms==480 and raw.preview_clock.difference_ms==5,"Native GIF preview rounding is explicit, not timing proof")
	var textures: Dictionary={}
	for path: String in raw.source_authority:
		var declared: Dictionary=raw.source_authority[path]
		_check(FileAccess.get_sha256(path)==declared.sha256,"Actual source hash:"+path)
		var image:=Image.new()
		_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK,"Decode original PNG:"+path)
		_check(image.get_size()==Vector2i(int(declared["size"][ 0]),int(declared["size"][ 1])),"Actual PNG dimensions:"+path)
		textures[path]=ImageTexture.create_from_image(image)
	for path: String in raw.source_pins:_check(FileAccess.get_sha256(path)==str(raw.source_pins[path]),"Pinned authored source/helper:"+path)
	var poses: Array[Dictionary]=[]
	var samples: Array[Dictionary]=[]
	var equipment: Array[Dictionary]=[]
	for index: int in range(5):
		var key: Dictionary=authored_keys[index]
		_check(float(key.key_index)==index and float(key.sample.key_index)==index,"Declared exact key identity:"+str(index))
		_check(Authored._exact_keys(key.sample,Authored.SAMPLE_KEYS),"Raw JSON sample contains all and only13 declared fields")
		var legacy_sample: Dictionary=_sample_legacy(key.sample)
		var decoded_gear: Dictionary=Motion.decode_equipment(raw.equipment[str(key.equipment_view)])
		if index==0:print("S5_KEYS_LEGACY "+JSON.stringify(_key_diagnostic(legacy_sample,decoded_gear)))
		var sample: Dictionary=_string_keys(legacy_sample)
		var gear: Dictionary=_string_keys(decoded_gear)
		if index==0:print("S5_KEYS_ADAPTED "+JSON.stringify(_key_diagnostic(sample,gear)))
		samples.append(sample);equipment.append(gear)
		for feet: Vector2 in [Vector2(120.25+index*180,230.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
			var prepared: Dictionary=Authored.prepare(sample,gear,feet,raw.contract,raw.source_authority,47)
			_check(prepared.get("valid",false),"Actual rigid composition:"+str([index,feet,prepared.get("reason_code")]))
			if prepared.get("valid",false):
				_check(prepared.contact_checked==(index==2),"Only contact key claims contact")
				if index==2:_check(prepared.contact_error<=.708 and prepared.native_contact_error<=.001,"Authored contact has only fixed/raster rounding")
				if sample.tool.visible:_check(prepared.primary_error<=2 and (not sample.sockets.secondary_active or prepared.secondary_error<=2),"Visible real-grip errors remain in shared tolerance")
				if index==4:_check(not prepared.tool_visible and not prepared.secondary_active,"Own idle has no held tool")
			poses.append({"key":index,"feet":feet,"pose":prepared})
	var clocks: Array[Dictionary]=[]
	for rate: int in [30,60,144]:
		var visited: Array[int]=[]
		for tick: int in range(ceili(.475*rate)+1):
			var elapsed: float=minf(float(tick)/rate,.475)
			var key: int=Authored.key_for_elapsed(elapsed)
			_check(key>=0 and key<=4,"Valid authored key for simulation-rate sample")
			visited.append(key)
		clocks.append({"rate":rate,"visited":visited,"duration":.475,"contact_time":.190,"scope":"Pure source selection only; no action controller or input"})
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
			gallery.items.append({"commands":commands,"feet":feet,"label":"K%d · %dms"%[index,int(authored_keys[index].start_ms)]})
		root.add_child(gallery);DisplayServer.window_move_to_foreground()
		for tick: int in range(5):await process_frame
		await RenderingServer.frame_post_draw
		var image: Image=root.get_texture().get_image();image.convert(Image.FORMAT_RGBA8)
		var first: String=output_root+"/five_keys_1x.png"
		_check(image.save_png(first)==OK,"Save original viewport1x")
		_check(gallery.rendered.size()==5 and not gallery.rendered.has(false),"All five source keys actually draw")
		for index: int in range(5):
			var at: Vector2=gallery.items[index].feet
			var crop: Image=image.get_region(Rect2i(int(floor(at.x))-38,int(floor(at.y))-56,76,92))
			gallery.crops.append(ImageTexture.create_from_image(crop))
		images.append({"path":first,"sha256":FileAccess.get_sha256(first),"pixel_sha256":_sha(image.get_data()),"kind":"original viewport960x540; actual47 source keys"})
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		var second: String=output_root+"/five_keys_actual47_crops2x.png"
		var actual: Image=root.get_texture().get_image();actual.convert(Image.FORMAT_RGBA8)
		_check(actual.save_png(second)==OK,"Save viewport with literal2x crops")
		images.append({"path":second,"sha256":FileAccess.get_sha256(second),"pixel_sha256":_sha(actual.get_data()),"kind":"same source poses plus2x nearest crops of first viewport; no actor at new scale"})
		_check(not focus_lost,"Focus remains valid during capture")
		gallery.queue_free();await process_frame
	var after: Dictionary=_hashes(raw)
	_check(before==after,"All source/code/pointer hashes stable")
	var report: Dictionary={"schema":"lv_s_authored_cycle_source_review01","capture":capture,"checks":checks,"failures":failures,"focus_lost":focus_lost,"poses":poses,"clocks":clocks,"images":images,"sources_before":before,"sources_after":after,"normal_publication":false,"art_accepted":false,"Main_input_or_cycle_playback":false,"game_duration_ms":475,"game_contact_ms":190,"native_preview_duration_ms":480,"scope":"Five-key S starter source compositor at47, frozen native atlases and original equipment; three fractional feet numerically. K0/K1/K2 source exact; K3 authored rebound, K4 visible idle exact. Capture is five static source keys and literal crops, not input, temporalMain, range or FX approval. NativeWorkbench/GIF last75ms rounds80; canonical gamefixture remains475/190."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Could not save source review report");quit(1);return
	file.store_string(JSON.stringify(report,"	"));file.close()
	print("S AUTHORED CYCLE SOURCE | checks=%d | keys5 | failures=%d"%[checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
func _on_focus_exited() -> void:focus_lost=true
