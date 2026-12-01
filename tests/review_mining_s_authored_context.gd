extends SceneTree
## Static review only. Two recorded stances, four own tools, fixed rigid poses.
## No Main, action, FX, damage, movement, range, cycle or publication approval.
const Authored=preload("res://scripts/review/authored_contact_pose.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Motion=preload("res://scripts/semantic_motion.gd")
const Tiles=preload("res://scripts/tile_resource_geometry.gd")
const Dispatch=preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const FIXTURE="res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/rig_still_pending01.json"
const PROFILE="res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json"
const RECORD="res://test-results/e1_copper2x2_20261029/approach_gpu01/native/report01.json"
const VARIANT="res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/variant_pending02.json"
const ART_QA="res://docs/evidence/e1_source_stills_20261029/independent_review02/review01.json"
const TIERS=["starter","copper","iron","lunar"]
const REVIEW_DATASET="BL00708_S_manual03_context_still_review01"
const INPUT_PINS={
	"res://tests/test_authored_contact_pose.gd": "c2e06372474ec6229904aacbaebba5cefd1f4a6d5f5518c11744f60610661ca3",
	"res://scripts/review/authored_contact_pose.gd": "66a7f4cb735f7afe317e390f0d32e509dd429aa3ab2725718cf647158afeba5e",
	"res://scripts/semantic_renderer.gd": "81ebbe9e27b5d791f7bff5e3cde6bea33c9947bd45156ba8b2753fe9db61d687",
	"res://scripts/semantic_motion.gd": "7bc4a9fa1fae937e0b3b5f637e81a7aeda571fbd6449c7ebdf56cb801e356ac4",
	"res://scripts/tile_resource_geometry.gd": "33c7ef7c5460f0aba7f931ad23601813ae2d5c5a46c6d5f7c23854c90f3dc2cc",
	"res://scripts/generation/dungeon_generator_dispatch.gd": "0eebb1fe33074d0b83ebe7bacf16bd4d7852d1e7dabbc6afdaabde70eeef771c",
	"res://scripts/generation/dungeon_generator_v1.gd": "b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d",
	"res://scripts/generation/dungeon_generator_v2.gd": "d16e7e6f1a40bb955a186921e43c971a9d8e6b748d51db907976c3253a90799d",
	"res://scripts/main.gd": "c1bf94619336548fb499408567947717bb917d7e42f098c4b5a99d748ee8b8b8",
	"res://scripts/game_state.gd": "c7d448cbe94f4b2584a48855a56c6df679cf7ba248256e6d29ba1823cef99014",
	"res://scripts/world.gd": "0afd5a481d0d4021fbdd786acb9180f187056af6e1e3c27d3560b823f4db7f27",
	"res://project.godot": "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06",
	"res://assets/art/action_v5/manifest.json": "3d60269f59a20143cda14ea30a4a59d3f4e6edf09124ef0f0b649481e0dbf0f3",
	"res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/rig_still_pending01.json": "da9750d6de058b383169d8124ea2fb9248f3ab23e7533a03287472213f294430",
	"res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/source_handoff01.json": "c81a4f104a3278b00ec79455e972f0dcf26d4efb257a74ea2649be6499d74d03",
	"res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json": "fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae",
	"res://test-results/e1_copper2x2_20261029/approach_gpu01/native/report01.json": "fa82d7b47212623a5c1216b0eea9452a6e382c3b11302c9af2544ee3641e78d9",
	"res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/variant_pending02.json": "4f26ffd9f47b958a83fcf859d4c3a31885448234ad598ef973eca73d310069c5",
	"res://docs/evidence/e1_source_stills_20261029/independent_review02/review01.json": "7c3c0869b548b822619de2d789018d41818220576e241a5247591b34cb4c68b7",
	"res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png": "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f",
	"res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/render02/body_base.png": "5e54412d0e4fa3ec2a7faa38ac845504f32fdc071c4d4919ee78a0bc6284ca18",
	"res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/render02/hands_front.png": "9e380d3cd9a373347e07a6aada595067709edaebfd5d0f402e5d6c9f827d1933",
	"res://assets/art/action_v6/mining_tile_contact01/body/down/contact02/body_base.png": "61e20faff1be4a60c4d4ae1f4b048170ed410020729e3a8e3e60032a2adb08a2",
	"res://assets/art/action_v6/mining_tile_contact01/body/down/contact02/hands_front.png": "119137e403f1f741180f15977341a5010cb3995a606c131916041208c90e2daa",
	"res://assets/art/action_v6/mining_south_physical_repair01/tool03/native_sources01/south-physical03/full.png": "261027ed389cdc18ee4136b2569f2fe5e560d118b54d14c19aa5aaef54bef6eb",
	"res://assets/art/action_v6/mining_lunavale_tiers03/S/native_sources01/s-copper03/full.png": "db53f4b01f16daee0da56df083ea09c0e33c7b383bbbfeaa80e6874b60bc730e",
	"res://assets/art/action_v6/mining_lunavale_tiers03/S/native_sources01/s-iron03/full.png": "adae71fc6c03f8eba3391ed60938f2ac81f2ce016b1e812fa2d17105b1e65798",
	"res://assets/art/action_v6/mining_lunavale_tiers03/S/native_sources01/s-lunar03/full.png": "d0c9451fef7dc58388dbb7a9ca5b6d5fd8642ef7b2bc138e172db25ffad2defc"
}
var checks:=0
var failures: Array[String]=[]
var capture:=false
var output_root:=""
var focus_lost:=false
var before: Dictionary={}
var rows: Array[Dictionary]=[]
var images: Array[Dictionary]=[]
var mineral: Dictionary={}
var gallery: Gallery

class Gallery extends Node2D:
	const R=preload("res://scripts/semantic_renderer.gd")
	var items: Array[Dictionary]=[]
	var textures: Dictionary={}
	var page:=""
	var drawn: Array[bool]=[]
	func texture(path: String) -> Texture2D:return textures.get(path)
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("26302c"))
		draw_string(ThemeDB.fallback_font,Vector2(18,28),"S · "+page+" · pose rígida47 · contexto registrado",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("eadfc8"))
		draw_string(ThemeDB.fallback_font,Vector2(18,53),"1× real · duas posições, quatro materiais · sem ciclo, alcance, FX ou publicação",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c9d0ba"))
		drawn.clear()
		for item: Dictionary in items:
			var shift: Vector2=item.translation
			var panel: Rect2=item.panel
			draw_rect(panel,Color("415044"))
			var reserve: Rect2=item.mineral.reservation_world
			for x: int in range(3):
				draw_line(reserve.position+shift+Vector2(x*32,0),reserve.position+shift+Vector2(x*32,64),Color("7d8f68"),1)
			for y: int in range(3):
				draw_line(reserve.position+shift+Vector2(0,y*32),reserve.position+shift+Vector2(64,y*32),Color("7d8f68"),1)
			draw_rect(Rect2(Vector2(960,352)+shift,Vector2(32,32)),Color("b7c780"),false,1)
			var partition: Dictionary=item.partition
			var okay:=true
			if not partition.behind.is_empty():okay=R.draw_commands(self,partition.behind,Color.WHITE) and okay
			draw_texture_rect(textures[str(item.mineral.source)],Rect2(item.mineral.draw_rect.position+shift,item.mineral.draw_rect.size),false)
			if not partition.foreground.is_empty():okay=R.draw_commands(self,partition.foreground,Color.WHITE) and okay
			drawn.append(okay)
			# Explicit support diagnostics. No invented shadow or impact marker.
			var feet: Vector2=item.world_feet+shift
			draw_rect(Rect2(feet-Vector2(9,5),Vector2(18,10)),Color("d5b99b"),false,1)
			draw_line(feet+Vector2(-3,0),feet+Vector2(3,0),Color("d8dcd0"),1)
			draw_string(ThemeDB.fallback_font,panel.position+Vector2(8,19),str(item.tier)+" · "+str(item.condition),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("f0e1c8"))
			draw_string(ThemeDB.fallback_font,panel.position+Vector2(8,panel.size.y-11),"18×10: contorno · + pés · grade32",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("cad0bd"))

func _initialize() -> void:_run.call_deferred()
func _check(value: bool,label: String) -> bool:
	checks+=1
	if not value:failures.append(label)
	return value
func _json(path: String) -> Dictionary:
	var value: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	return value if value is Dictionary else {}
func _hashes() -> Dictionary:
	var hashes: Dictionary={}
	for path: String in INPUT_PINS:hashes[path]=FileAccess.get_sha256(path)
	hashes["res://tests/review_mining_s_authored_context.gd"]=FileAccess.get_sha256("res://tests/review_mining_s_authored_context.gd")
	return hashes
func _point(pair: Array) -> Vector2:return Vector2(float(pair[0]),float(pair[1]))
func _bytes_sha(bytes: PackedByteArray) -> String:
	var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(bytes)
	return hash.finish().hex_encode()
func _sample(raw: Dictionary) -> Dictionary:
	var sample: Dictionary=raw.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:sample[key]=_point(raw[key])
	for layer: Dictionary in sample.layers:layer.rect=Motion._rect(layer.rect);layer.depth=int(layer.depth)
	for key: String in ["primary_hand","secondary_hand"]:sample.sockets[key]=_point(raw.sockets[key])
	sample.tool.origin=_point(raw.tool.origin);sample.tool.depth=int(raw.tool.depth)
	return sample
func _translated(commands: Array,shift: Vector2) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	for command: Dictionary in commands:
		var value: Dictionary=command.duplicate(true)
		if value.kind=="equipment":value.origin+=shift
		else:value.destination=Rect2(value.destination.position+shift,value.destination.size)
		result.append(value)
	return result
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not capture:capture=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root are supported");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires focused GPU viewport");quit(2);return
	if output_root.is_empty():output_root="res://test-results/mining_s_still_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a NEW bounded test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	before=_hashes()
	for path: String in INPUT_PINS:_check(before[path]==INPUT_PINS[path],"Exact immutable input:"+path)
	if not failures.is_empty():_finish();return
	var fixture: Dictionary=_json(FIXTURE)
	var profile: Dictionary=_json(PROFILE)
	var record: Dictionary=_json(RECORD)
	var raw_variant: Dictionary=_json(VARIANT)
	var qa: Dictionary=_json(ART_QA)
	_check(qa.mining_S_manual03.release_isolated_pilot and not qa.normal_publication,"Source static approval releases only isolated pilot")
	var compiled: Dictionary=Tiles.compile_variant(raw_variant,FileAccess.get_file_as_bytes(str(raw_variant.path)))
	if not _check(compiled.valid,"Compile exact original copper geometry"):_finish();return
	var generated: Dictionary=Dispatch.generate(2,"82424",1,false,["copper/1x1","copper/2x2"],[Vector2i(1,1),Vector2i(2,2)])
	if not _check(generated.valid,"Pure canonical V2 layout reconstructs recorded target"):_finish();return
	var resource: Dictionary={}
	for ordinal: int in range(generated.data.ores.size()):
		if ordinal==1:
			resource=generated.data.ores[ordinal].duplicate(true)
			resource.id="ore:1:1:false:%d"%ordinal
			break
	if not _check(not resource.is_empty() and resource.tile_origin==Vector2i(29,11) and resource.pos==Vector2(960,384),"Same generated target without moving it"):_finish();return
	mineral=Tiles.resolve(resource,{compiled.profile.variant_key:compiled.profile})
	if not _check(mineral.valid,"Resolve exact mineral deployment"):_finish();return
	_check(mineral.draw_rect==Rect2(927,346,67,67) and mineral.reservation_world==Rect2(928,352,64,64),"Recorded raster/reservation unchanged; no Rect string parser")
	_check(generated.digest=="2694afa55888d05463fcb2b5c5821a4cb44edb7a41089221082ef1c3fcbe9805","Canonical layout matches executed record")
	var conditions: Array[Dictionary]=[]
	for entry: Dictionary in record.conditions:
		if entry.pair=="south_right":conditions.append(entry)
	_check(conditions.size()==2 and conditions[0].condition=="center" and conditions[1].condition=="first_collision","Both actual S_right records retained")
	if not failures.is_empty():_finish();return
	gallery=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	gallery.textures[str(mineral.source)]=load(str(mineral.source))
	var new_sample: Dictionary=_sample(fixture.sample)
	var new_contract: Dictionary=fixture.contract.duplicate(true)
	new_sample.dataset_id=REVIEW_DATASET;new_contract.dataset_id=REVIEW_DATASET;new_contract.review_id="S_manual03_context_still_review01"
	var old_sample: Dictionary=Motion.decode_sample("hero","pickaxe","down",0.4,profile.directions.down.clip)
	_check(old_sample.frame==2,"Baseline is literal published K2, not reconstructed pose")
	_check(_point(conditions[0].actual_feet)==Vector2(976.642578125,338.1375732421875) and _point(conditions[1].actual_feet)==Vector2(976.642578125,345.604248046875),"Use recorded fractional feet exactly, without stance fitting")
	for page: String in ["published_K2","manual03_authored_contact"]:
		for index: int in range(2):
			var condition: Dictionary=conditions[index]
			var feet: Vector2=_point(condition.actual_feet)
			var stored: Dictionary=condition.mineral_pose
			_check(condition.completed and condition.ore_id==mineral.resource_id and stored.source_sha256==mineral.source_sha256 and stored.source_pixel_sha256==mineral.source_pixel_sha256 and stored.variant_id==mineral.variant_id and float(stored.face_height_world)==float(mineral.face_height_world),"Recorded immutable target/source reconstructed for:"+str(condition.condition))
			for tier_index: int in range(4):
				var tier: String=TIERS[tier_index]
				var raw_equipment: Dictionary=profile.equipment[tier].south_contact
				var equipment: Dictionary=Motion.decode_equipment(raw_equipment)
				_check(equipment.grip_primary==_point(fixture.equipment.grip_primary) and equipment.grip_secondary==_point(fixture.equipment.grip_secondary) and equipment.working_edge==_point(fixture.equipment.working_edge) and equipment.rect==Motion._rect(fixture.equipment.rect) and equipment.segments==Motion.decode_equipment(fixture.equipment).segments,"All tiers retain exact common physical tool hardware")
				var sample: Dictionary=old_sample if page=="published_K2" else new_sample
				if page!="published_K2":equipment.dataset_id=REVIEW_DATASET
				var original_sample: Dictionary=sample.duplicate(true)
				var original_equipment: Dictionary=equipment.duplicate(true)
				var pose: Dictionary=Render.prepare(sample,equipment,feet,47) if page=="published_K2" else Authored.prepare(sample,equipment,feet,new_contract,47)
				if not _check(pose.get("valid",false),"Rigid real pose composes:"+str([page,condition.condition,tier])):continue
				var shift:=Vector2(tier_index*240-890,index*220-210)
				var shown: Dictionary=Render.prepare(sample,equipment,feet+shift,47) if page=="published_K2" else Authored.prepare(sample,equipment,feet+shift,new_contract,47)
				if not _check(shown.get("valid",false),"Rigid panel pose composes") :continue
				_check(shift==shift.round() and shown.commands==_translated(pose.commands,shift),"Common integer panel translation preserves literal raster commands")
				_check(pose.primary_error<=2 and pose.secondary_error<=2 and sample==original_sample and equipment==original_equipment,"Two real grips/rig/source remain unchanged")
				gallery.textures[str(equipment.path)]=load(str(equipment.path))
				for layer: Dictionary in sample.layers:gallery.textures[str(layer.path)]=load(str(layer.path))
				var resolved: Array[Dictionary]=Render.resolve_commands(shown.commands,Callable(gallery,"texture"))
				_check(resolved.size()==shown.commands.size(),"Every imported body/hand/tool source resolves without fallback")
				var split: Dictionary=Render.world_partition(resolved,feet.y+shift.y,mineral.sort_position.y+shift.y)
				rows.append({"page":page,"condition":condition.condition,"tier":tier,"world_feet":feet,"translation":shift,"panel":Rect2(tier_index*240+2,index*220+76,236,216),"record_case":condition.case,"record_first_contact_triplet":condition.first_contact_triplet,"source_dataset":fixture.sample.dataset_id if page!="published_K2" else old_sample.dataset_id,"review_dataset":sample.dataset_id,"sample":sample,"equipment":equipment,"world_pose":pose,"panel_pose":shown,"partition_split":split.split,"behind_count":split.behind.size(),"foreground_count":split.foreground.size(),"collider_world":Rect2(feet-Vector2(9,5),Vector2(18,10)),"sole_native_y":63 if page!="published_K2" else -1,"pivot_native_y":sample.pivot.y,"mineral":mineral,"partition":split})
	_check(rows.size()==16,"Exactly two fixed stances × four tiers × baseline/authored still")
	if capture and failures.is_empty():await _capture_pages()
	if is_instance_valid(gallery):gallery.queue_free();await process_frame
	_finish()
func _capture_pages() -> void:
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	root.focus_exited.connect(func():focus_lost=true)
	root.add_child(gallery);root.grab_focus()
	await process_frame;await RenderingServer.frame_post_draw
	for page: String in ["published_K2","manual03_authored_contact"]:
		gallery.items.clear();gallery.page=page
		for row: Dictionary in rows:
			if row.page==page:gallery.items.append(row)
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		var focused_before: bool=DisplayServer.window_is_focused()
		var pixels: Image=root.get_texture().get_image()
		var focused_after: bool=DisplayServer.window_is_focused()
		_check(not focus_lost and focused_before and focused_after,"Sticky focus before and after:"+page)
		_check(pixels.get_size()==Vector2i(960,540) and gallery.drawn.size()==8 and not gallery.drawn.has(false),"Actual native viewport and all eight poses drawn:"+page)
		var pixel_sha: String=_bytes_sha(pixels.get_data())
		var path: String=output_root+"/"+page+"_1x.png"
		_check(pixels.save_png(path)==OK,"Save unmodified full viewport:"+page)
		var reopened:=Image.new()
		_check(reopened.load(path)==OK,"Reopen original PNG:"+page)
		reopened.convert(pixels.get_format())
		_check(reopened.get_size()==pixels.get_size() and reopened.get_data()==pixels.get_data(),"Full image pixel/dimension roundtrip:"+page)
		images.append({"page":page,"path":path,"dimensions":pixels.get_size(),"format":pixels.get_format(),"pixel_sha256":pixel_sha,"file_sha256":FileAccess.get_sha256(path),"focus_before":focused_before,"focus_after":focused_after,"sticky_focus_lost":focus_lost,"ticks_usec":Time.get_ticks_usec(),"drawn_count":gallery.drawn.size(),"readback":"Full original viewport, no crop/rescale/paint"})
func _finish() -> void:
	var after: Dictionary=_hashes();_check(after==before,"All sources/runtime/harness inputs remain byte-identical")
	# Commands retain source paths/geometry; runtime textures are not JSON evidence.
	for row: Dictionary in rows:row.erase("partition")
	var report: Dictionary={"schema":"lv_S_manual03_fixed_context_still_review01","is_gate":false,"capture":capture,"checks":checks,"failures":failures,"completed":failures.is_empty(),"normal_publication":false,"cycle_approved":false,"range_approved":false,"display_server":DisplayServer.get_name(),"configured_renderer":ProjectSettings.get_setting("rendering/renderer/rendering_method",""),"rendering_device_available":RenderingServer.get_rendering_device()!=null,"height":47,"sticky_focus_lost":focus_lost,"sources_before":before,"sources_after":after,"mineral":mineral,"rows":rows,"images":images,"scope":"Stationary opt-in authored still at recorded world feet and exact copper deployment. No Main/gameplay/FX/hit/surface/range/cycle/publication claim. Body density47/56 and hardware unchanged; common integer panel translation only. Soles y63/pivot60/collider18x10 deliberately exposed."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write static gallery report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("S AUTHORED CONTEXT STILL | checks="+str(checks)+" | failures="+str(failures.size())+" | is_gate=false")
	quit(0 if failures.is_empty() else 1)
