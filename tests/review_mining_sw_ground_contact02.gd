extends SceneTree
## Source-only SW STILL02, localized facial/elbow revision of retained01.
## Same strict geometry/source assertions; no Main/target/range/timing.
const Authored=preload("res://scripts/review/authored_sw_ground_contact_pose01.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Visibility=preload("res://scripts/review/contact_fx_witness.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const FIXTURE="res://assets/art/action_v6/mining_southwest_ground01/fixture_pending03.json"
const FIXTURE_SHA="2c13f0602aec8eb280d292126d4783cc01efc019a7cbfd435dbc05a47d6f6c6a"
var checks:=0
var failures: Array[String]=[]
var capture:=false
var output_root:=""
var focus_lost:=false
var visibility=Visibility.new()
var gallery: Gallery

class Gallery extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	var items: Array[Dictionary]=[]
	var crops: Array[Texture2D]=[]
	var rendered: Array[bool]=[]
	var diagnostic:=false
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(20,28),"Mineração SW · contato estático próprio · fonte em revisão",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,54),"Chão Q25SW fixo · pickaxe · compositor47 · sem Main/alvo/alcance/ciclo/publicação",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c0cbb8"))
		rendered.clear()
		for index: int in range(items.size()):
			var item: Dictionary=items[index]
			# Fixed logical plane and two support crosses; drawn BEFORE actor.
			draw_line(item.feet+Vector2(-24,0),item.feet+Vector2(24,0),Color("799b79"),1)
			for offset_x: float in[-11.0*47.0/56.0,7.0*47.0/56.0]:
				var cross: Vector2=item.feet+Vector2(offset_x,0)
				draw_line(cross-Vector2(0,3),cross+Vector2(0,3),Color("a9bd88"),1)
			rendered.append(Renderer.draw_commands(self,item.commands,Color.WHITE))
			draw_string(ThemeDB.fallback_font,item.feet+Vector2(-80,66),"1× · pés fracionários "+str(index+1),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e6dfc6"))
		if not crops.is_empty():
			draw_string(ThemeDB.fallback_font,Vector2(20,280),"2× literal dos pixels originais acima; não é ator preparado em outra escala",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("c0cbb8"))
			for index: int in range(crops.size()):draw_texture_rect(crops[index],Rect2(60+index*300,300,240,220),false)

func _initialize() -> void:_run.call_deferred()
func _check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)

func _names(raw: Dictionary) -> Dictionary:
	var value: Dictionary={}
	for key: Variant in raw:
		_check(key is String or key is StringName,"Adapter accepts text keys only")
		var name: String=str(key)
		_check(not value.has(name),"Adapter refuses colliding textual key:"+name)
		if value.has(name):return {}
		value[name]=raw[key]
	return value

func _sample(raw: Dictionary) -> Dictionary:
	var result: Dictionary=raw.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:result[key]=Motion._v2(raw[key])
	result["scale_height"]=float(raw.scale_height);result["key_index"]=int(raw.key_index)
	var layers: Array[Dictionary]=[]
	for layer: Dictionary in raw.layers:layers.append({"path":str(layer.path),"rect":Motion._rect(layer.rect),"depth":int(layer.depth)})
	result["layers"]=layers
	result["sockets"]={"primary_hand":Motion._v2(raw.sockets.primary_hand),"secondary_hand":Motion._v2(raw.sockets.secondary_hand),"secondary_active":bool(raw.sockets.secondary_active)}
	result["tool"]={"origin":Motion._v2(raw.tool.origin),"rotation":float(raw.tool.rotation),"depth":int(raw.tool.depth),"visible":bool(raw.tool.visible)}
	return _names(result)

func _pins(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [FIXTURE,"res://tests/review_mining_sw_ground_contact02.gd","res://scripts/review/authored_sw_ground_contact_pose01.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/main.gd","res://assets/art/action_v6/mining_publication.json","res://project.godot","res://scripts/review/mining_s_materials_source01.gd","res://tests/review_main_s5_materials01.gd","res://tests/test_s5_materials_main01.gd"]:result[path]=FileAccess.get_sha256(path)
	for path: String in raw.source_authority:result[path]=FileAccess.get_sha256(path)
	for path: String in raw.source_pins:result[path]=FileAccess.get_sha256(path)
	return result

func _refusal(sample: Dictionary,gear: Dictionary,contract: Dictionary,authority: Dictionary,label: String,expected: String="") -> void:
	var result: Dictionary=Authored.prepare(sample,gear,Vector2(120.25,180.375),contract,authority,47)
	_check(not result.get("valid",false) and (expected.is_empty() or result.get("reason_code")==expected),"Strict refusal:"+label+":"+str(result.get("reason_code")))

func _adversaries(sample: Dictionary,gear: Dictionary,raw: Dictionary) -> void:
	var broken: Dictionary=sample.duplicate(true);broken["family"]="hoe"
	var wrong_contract: Dictionary=raw.contract.duplicate(true);wrong_contract["family"]="hoe"
	_refusal(broken,gear,wrong_contract,raw.source_authority,"No family hoe metadata disguise","unsupported_review_scope")
	broken=sample.duplicate(true);broken["direction"]="down";wrong_contract=raw.contract.duplicate(true);wrong_contract["direction"]="down"
	_refusal(broken,gear,wrong_contract,raw.source_authority,"No S contract reuse","unsupported_review_scope")
	for key: String in ["pivot","registration_offset","canvas","contact_native"]:
		broken=sample.duplicate(true);broken[key]=Vector2(broken[key])+Vector2(1,0)
		wrong_contract=raw.contract.duplicate(true);wrong_contract[key]=[broken[key].x,broken[key].y]
		_refusal(broken,gear,wrong_contract,raw.source_authority,"Fixed artistic geometry:"+key,"review_geometry_mismatch")
	broken=sample.duplicate(true);broken["key_index"]=0
	_refusal(broken,gear,raw.contract,raw.source_authority,"No other cycle key","contact_still_only")
	broken=sample.duplicate(true);broken["tool"]["origin"]+=Vector2(.1,0)
	_refusal(broken,gear,raw.contract,raw.source_authority,"No per-position tool adjustment","authored_contact_edge_mismatch")
	broken=sample.duplicate(true);broken["tool"]["rotation"]+=.01
	_refusal(broken,gear,raw.contract,raw.source_authority,"No per-position angle adjustment","authored_contact_edge_mismatch")
	broken=sample.duplicate(true);broken["sockets"]["secondary_active"]=false
	_refusal(broken,gear,raw.contract,raw.source_authority,"Two visible real grips required","contact_requires_visible_two_hand_tool")
	broken=sample.duplicate(true);broken["tool"]["visible"]=false
	_refusal(broken,gear,raw.contract,raw.source_authority,"Cannot hide contact tool","contact_requires_visible_two_hand_tool")
	broken=sample.duplicate(true);broken["canonical_contact_claim"]=false
	_refusal(broken,gear,raw.contract,raw.source_authority,"Unknown sample keys refused","invalid_pose_keys")
	var other_gear: Dictionary=gear.duplicate(true);other_gear["scale_height"]=55.0
	_refusal(sample,other_gear,raw.contract,raw.source_authority,"No tool scaling","density_mismatch")
	other_gear=gear.duplicate(true);other_gear["dataset_id"]="foreign"
	_refusal(sample,other_gear,raw.contract,raw.source_authority,"No foreign identity","dataset_mismatch")
	var authority: Dictionary=raw.source_authority.duplicate(true);authority.erase(str(sample.layers[0].path))
	_refusal(sample,gear,raw.contract,authority,"Source bounds required","unauthorized_body_source")
	wrong_contract=raw.contract.duplicate(true);wrong_contract["publication"]=true
	_refusal(sample,gear,wrong_contract,raw.source_authority,"Cannot publish review","review_cannot_publish")
	_check(not Authored.prepare(sample,gear,Vector2(NAN,0),raw.contract,raw.source_authority,47).get("valid",false),"Nonfinite actor refuses")
	_check(not Authored.prepare(sample,gear,Vector2.ZERO,raw.contract,raw.source_authority,48).get("valid",false),"No display-height variation")
	var normal: Dictionary=Render.prepare(sample,gear,Vector2(120.25,180.375),47)
	_check(not normal.get("valid",false) and normal.get("reason_code")=="noncanonical_contact","Normal pickaxe renderer still explicitly rejects this authored ground projection")

func _sha(bytes: PackedByteArray) -> String:
	var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(bytes)
	return hash.finish().hex_encode()

func _anatomy_owners(raw: Dictionary,images: Dictionary) -> Dictionary:
	var owner: Dictionary={}
	var combined:=Image.create_empty(64,96,false,Image.FORMAT_RGBA8)
	for part: Dictionary in raw.anatomy.parts:
		var image: Image=images[str(part.path)]
		for y: int in range(96):
			for x: int in range(64):
				var color: Color=image.get_pixel(x,y)
				if color.a>0:
					owner[Vector2i(x,y)]=str(part.name)
					combined.set_pixel(x,y,color)
	_check(combined.get_data()==images[str(raw.sample.layers[0].path)].get_data(),"Ordered anatomy layers EXACTLY reconstruct final runtime body")
	return owner

func _anatomy_final(raw: Dictionary,images: Dictionary,owner: Dictionary,prepared: Dictionary,viewport: Image=null) -> Dictionary:
	var body_command: Dictionary={}
	for command: Dictionary in prepared.commands:
		if command.kind=="body" and command.path==str(raw.sample.layers[0].path):body_command=command
	var counts: Dictionary={}
	for name: String in raw.anatomy.required:counts[name]={"own_body_visible_samples":0,"unoccluded_expected_samples":0,"actual_RGBA_matches":0,"samples":[]}
	if body_command.is_empty():_check(false,"Actual composed body command missing");return {"valid":false}
	var rectangle: Rect2=body_command.destination
	var source: Image=images[str(body_command.path)]
	for y: int in range(int(rectangle.size.y)):
		for x: int in range(int(rectangle.size.x)):
			var native: Vector2i=Vector2i(((Vector2(x,y)+Vector2(.5,.5))*Vector2(64,96)/rectangle.size).floor())
			var part: String=str(owner.get(native,""))
			if not counts.has(part):continue
			counts[part].own_body_visible_samples+=1
			var pixel: Vector2i=Vector2i(rectangle.position)+Vector2i(x,y)
			var visible: Dictionary=visibility._head_visible(pixel,prepared.commands,body_command,func(path: String):return images.get(path))
			_check(visible.get("valid",false),"Read-only actual actor/tool occlusion context")
			if not visible.get("visible",false):continue
			counts[part].unoccluded_expected_samples+=1
			if viewport!=null:
				var expected: int=source.get_pixelv(native).to_rgba32()
				var actual: int=viewport.get_pixelv(pixel).to_rgba32()
				if expected==actual:
					counts[part].actual_RGBA_matches+=1
					if counts[part].samples.size()<3:counts[part].samples.append({"native":[native.x,native.y],"viewport":[pixel.x,pixel.y],"RGBA32":actual})
	for name: String in raw.anatomy.required:
		_check(counts[name].unoccluded_expected_samples>0,"Support chain survives final BODY+tool+hands composition:"+name)
		if viewport!=null:_check(counts[name].actual_RGBA_matches>0,"Support chain actually visible in original47RGBA viewport:"+name)
	return {"valid":true,"feet":prepared.feet,"parts":counts,"viewport_checked":viewport!=null,"floor_native_y":60,"art_accepted":false,"scope":"Ownership from same native part commands/order, actual body PNG exact; later tool/hands occlusion applied, original viewportRGBA matched. Presence does not approve readability/anatomy."}

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("GPU required for original source pixels");quit(2);return
	if output_root.is_empty():output_root="res://test-results/SW_ground_still02_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Fresh bounded output required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	if FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:push_error("Known source schema changed before decode");quit(2);return
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var before: Dictionary=_pins(raw)
	_check(FileAccess.get_sha256(FIXTURE)==FIXTURE_SHA,"Pinned source fixture")
	for path: String in raw.source_pins:_check(FileAccess.get_sha256(path)==str(raw.source_pins[path]),"Pinned original/helper:"+path)
	var textures: Dictionary={};var images: Dictionary={}
	for path: String in raw.source_authority:
		var declared: Dictionary=raw.source_authority[path]
		_check(FileAccess.get_sha256(path)==str(declared.sha256),"Real source file SHA:"+path)
		var image:=Image.new()
		_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK,"Actual source PNG decode:"+path)
		_check(image.get_size()==Vector2i(int(declared["size"][0]),int(declared["size"][1])),"Actual PNG dimension:"+path)
		images[path]=image;textures[path]=ImageTexture.create_from_image(image)
	var sample: Dictionary=_sample(raw.sample);var gear: Dictionary=_names(Motion.decode_equipment(raw.equipment))
	_check(Authored._exact_keys(sample,Authored.SAMPLE_KEYS) and Authored._allowed_keys(gear,Authored.EQUIPMENT_KEYS),"Typed adapter preserves all and only declared fields")
	var anatomy_owner: Dictionary=_anatomy_owners(raw,images)
	var anatomy_source: Array[Dictionary]=[]
	var anatomy_GPU: Array[Dictionary]=[]
	var hand_image: Image=images[str(sample.layers[1].path)]
	for key: String in ["primary_hand","secondary_hand"]:
		_check(hand_image.get_pixelv(Vector2i(sample.sockets[key]))==Color("fcad6d"),"Real visible skin pixel at declared palm:"+key)
	var places: Array[Vector2]=[Vector2(180.25,180.375),Vector2(480.75,180.125),Vector2(780.125,180.75)]
	var observations: Array[Dictionary]=[]
	for feet: Vector2 in places:
		var prepared: Dictionary=Authored.prepare(sample,gear,feet,raw.contract,raw.source_authority,47)
		_check(prepared.get("valid",false),"Fixed source composition:"+str([feet,prepared.get("reason_code")]))
		if prepared.get("valid",false):
			_check(prepared.primary_error<=2 and prepared.secondary_error<=2 and prepared.native_contact_error<=.001 and prepared.contact_error<=.708,"Shared grip/raster tolerances only")
			_check(prepared.canonical_contact_claim==false and prepared.publication==false and prepared.still_only and prepared.key_index==2,"Honest SW still-only separate domain")
			_check(Vector2(prepared.native_working_edge).distance_to(Authored.CONTACT)<.001,"One fixed intrinsic native edge at every feet fraction")
		if prepared.get("valid",false):anatomy_source.append(_anatomy_final(raw,images,anatomy_owner,prepared))
		observations.append({"feet":feet,"prepared":prepared})
	_adversaries(sample,gear,raw)
	var captured: Array[Dictionary]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540);root.focus_exited.connect(func():focus_lost=true)
		gallery=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for row: Dictionary in observations:
			var commands: Array[Dictionary]=Render.resolve_commands(row.prepared.commands,func(path: String):return textures.get(path))
			_check(commands.size()==row.prepared.commands.size(),"All verified sources resolve before drawing")
			gallery.items.append({"commands":commands,"feet":row.feet})
		root.add_child(gallery);DisplayServer.window_move_to_foreground()
		for tick: int in range(5):await process_frame
		await RenderingServer.frame_post_draw
		_check(DisplayServer.window_is_focused() and not focus_lost,"Focused source gallery")
		var first: Image=root.get_texture().get_image();first.convert(Image.FORMAT_RGBA8)
		for row: Dictionary in observations:anatomy_GPU.append(_anatomy_final(raw,images,anatomy_owner,row.prepared,first))
		var path: String=output_root+"/SW03_three_fractional_stills_1x.png"
		_check(first.save_png(path)==OK,"Save original actual47 viewport")
		_check(gallery.rendered.size()==3 and not gallery.rendered.has(false),"All original SW source poses actually draw")
		captured.append({"path":path,"file_sha256":FileAccess.get_sha256(path),"pixel_sha256":_sha(first.get_data()),"dimensions":first.get_size()})
		for row: Dictionary in observations:
			var at: Vector2=row.feet
			var crop: Image=first.get_region(Rect2i(int(floor(at.x))-60,int(floor(at.y))-70,120,110))
			gallery.crops.append(ImageTexture.create_from_image(crop))
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		var second: Image=root.get_texture().get_image();second.convert(Image.FORMAT_RGBA8)
		path=output_root+"/SW03_actual47_nearest2x_crops.png"
		_check(second.save_png(path)==OK,"Save literal nearest2x viewport crops")
		captured.append({"path":path,"file_sha256":FileAccess.get_sha256(path),"pixel_sha256":_sha(second.get_data()),"dimensions":second.get_size(),"scope":"2x nearest original viewport crops; not actor rendered at another scale"})
		_check(DisplayServer.window_is_focused() and not focus_lost,"Focused throughout original readbacks")
		var literal4:=Image.create_empty(1440,440,false,Image.FORMAT_RGBA8)
		for index: int in range(observations.size()):
			var at: Vector2=observations[index].feet
			var crop: Image=first.get_region(Rect2i(int(floor(at.x))-60,int(floor(at.y))-70,120,110));crop.resize(480,440,Image.INTERPOLATE_NEAREST)
			literal4.blit_rect(crop,Rect2i(0,0,480,440),Vector2i(index*480,0))
		path=output_root+"/SW03_actual47_nearest4x_crops.png"
		_check(literal4.save_png(path)==OK,"Save literal4x original pixels, no94px rerender")
		captured.append({"path":path,"file_sha256":FileAccess.get_sha256(path),"pixel_sha256":_sha(literal4.get_data()),"scope":"Literal4x of source original actual47"})
		gallery.crops.clear()
		for item: Dictionary in gallery.items:
			var technical: Array[Dictionary]=[]
			for command: Dictionary in item.commands:
				if command.kind=="equipment" or command.path==str(sample.layers[1].path):technical.append(command)
			item["commands"]=technical
		gallery.diagnostic=true;gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		var diagnostic: Image=root.get_texture().get_image()
		path=output_root+"/SW03_actual47_DIAGNOSTIC_NO_BODY.png"
		_check(diagnostic.save_png(path)==OK and gallery.rendered.size()==3 and not gallery.rendered.has(false),"Separate no-body real palms/tool diagnostic")
		captured.append({"path":path,"file_sha256":FileAccess.get_sha256(path),"scope":"Diagnostic removes body only; no tool/hand position adjustment; not final composition"})
		_check(DisplayServer.window_is_focused() and not focus_lost,"Focus throughout diagnostic readback")
		gallery.queue_free();await process_frame
	var after: Dictionary=_pins(raw)
	_check(before==after,"All new/original/helper/normal/S4 bytes unchanged during review")
	var report: Dictionary={"schema":"lv_SW_authored_ground_contact_source_review03","publication":false,"art_accepted":false,"Main_accepted":false,"cycle_accepted":false,"completed":failures.is_empty(),"checks":checks,"failures":failures,"capture":capture,"focus_lost":focus_lost,"observations":observations,"images":captured,"anatomy_source":anatomy_source,"anatomy_original47":anatomy_GPU,"sources_before":before,"sources_after":after,"scope":"ONE authored SW contact still with honest separate pickaxe groundQ25 contract. Actual PNG bytes/dimensions and real palm pixels checked before source authority. No Main, ore, reach, HP, hero movement, timing, tier, FX or publication claim. Canonical renderer remains unchanged and refuses noncanonical_contact."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write source report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("SW SOURCE CONTACT STILL | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
