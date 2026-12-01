extends SceneTree
## INACTIVE TEMPLATE: installed normalWater loader plus private absent/error fixtures.
## Never writes the normal pointer/Main. Actual normal public selection required.
## --capture compares real GPU RGBA against accepted private presentation math.
const Family=preload("res://scripts/rigid_action_family.gd")
const Catalog=preload("res://scripts/watering_publication.gd")
const Backend=preload("res://scripts/body_action_family.gd")
const RootSource=preload("res://scripts/review/watering_family8x4_source02.gd")
const RootBinding=preload("res://scripts/review/watering_flow_binding01.gd")
const Binding=preload("res://scripts/watering_flow_binding.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Work=preload("res://scripts/work_intent.gd")
const ROOT_PROFILE="res://assets/art/action_v6/watering_family8x4_source01/profile_pending01.json"
const TEMPLATE="res://docs/evidence/e1_watering_normal_support_20261030/support01/quarantine01/profile_template01.json"
const POINTER_TEMPLATE="res://docs/evidence/e1_watering_normal_support_20261030/support01/quarantine01/publication_template01.json"
const FREEZE="res://docs/evidence/e1_watering_publication_20261030/normal_validation01/water_loader/source_freeze01.json"
var output_root: String=""
var capture_requested: bool=false
var checks: int=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var textures: Dictionary={}
var held_resources: Array[Resource]=[]
var resolver_calls: int=0
var decoded: int=0
var sample_count: int=0
var expected_samples: int=0
var frozen: Dictionary={}
var captures: Array[Dictionary]=[]
var normal_selection_status: Dictionary={}
var normal_pointer_before: String=""

class BridgeCanvas extends Node2D:
	const R=preload("res://scripts/semantic_renderer.gd")
	const B=preload("res://scripts/review/watering_flow_binding01.gd")
	var family: RefCounted
	var source: RefCounted
	var use_production: bool=false
	var direction: String="right"
	var phase: float=.5
	var tier: int=0
	var feet: Vector2=Vector2(160.25,118.375)
	var captured: Dictionary={}
	var tint: Color=Color.WHITE
	var valid_draw: bool=false
	func baseline_segments(pose: Dictionary) -> Array[Dictionary]:
		var result: Array[Dictionary]=[]
		var count: int=6 if direction in["right","up"] else 8
		var offset: float=.5 if int(pose.frame)==(8 if direction=="up" else 7) else 0.0
		for index: int in range(count):
			var t: float=(float(index)+offset)/float(count) if direction in["right","up","down","left"] else float(index)/7.0
			var at: Vector2=Vector2(pose.working_edge).lerp(Vector2(pose.contact_expected),t)
			result.append({"from":at,"to":at+Vector2(0,1)})
		return result
	func baseline_flow(shown: Dictionary) -> void:
		if tint==Color.WHITE:source.flow(self,shown.flow_pose,direction)
		else:
			for segment: Dictionary in shown.segments:draw_line(segment["from"],segment["to"],Color("89c6cf")*tint,1)
		draw_rect(Rect2(shown.impact_draw_origin,Vector2.ONE),Color("89c6cf")*tint,true)
	func _draw() -> void:
		valid_draw=false
		draw_rect(Rect2(0,0,320,180),Color("182d29"),true)
		if use_production:
			valid_draw=family.draw_prepared(self,family.presentation(direction,phase,feet,47.0,tier,captured),tint);return
		var prepared: Dictionary=source.prepare(direction,phase,feet,47.0,tier)
		if not prepared.get("valid",false):return
		var bound: Dictionary=B.bind(captured,prepared)
		if not bound.get("valid",false):return
		var commands: Array[Dictionary]=R.resolve_commands(prepared.commands,Callable(source,"texture"))
		if commands.size()!=prepared.commands.size():return
		var shown: Dictionary={"flow_pose":bound.flow_pose,"segments":baseline_segments(bound.flow_pose),"impact_draw_origin":Vector2(bound.flow_landing_projected).floor()}
		if prepared.flow_visible and str(prepared.flow_order).begins_with("behind_"):baseline_flow(shown)
		if not R.draw_commands(self,commands,tint):return
		if prepared.flow_visible and str(prepared.flow_order)=="front_after_actor_tool":baseline_flow(shown)
		valid_draw=true

func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures.append(label)
		if failures.size()<=16:push_error(label)
func exact(a: Variant,b: Variant) -> bool:
	if typeof(a)!=typeof(b):return false
	if a is float:return is_finite(a) and is_finite(b) and a==b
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
func serializable(value: Variant) -> bool:
	if value is Dictionary:
		for key: Variant in value:
			if not key is String or not serializable(value[key]):return false
		return true
	if value is Array:
		for entry: Variant in value:
			if not serializable(entry):return false
		return true
	return typeof(value) in [TYPE_NIL,TYPE_BOOL,TYPE_INT,TYPE_FLOAT,TYPE_STRING]
func texture(path: String) -> Texture2D:
	resolver_calls+=1
	if not textures.has(path):
		var image: Image=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
		textures[path]=ImageTexture.create_from_image(image);decoded+=1
	return textures[path]
func no_texture(_path: String) -> Variant:return null
func wrong_resource(_path: String) -> Variant:return Resource.new()
func small_texture(_path: String) -> Texture2D:return ImageTexture.create_from_image(Image.create(2,2,false,Image.FORMAT_RGBA8))
func write_json(path: String,value: Variant) -> bool:
	var file: FileAccess=FileAccess.open(path,FileAccess.WRITE)
	if file==null:return false
	file.store_string(JSON.stringify(value,"\t"));file.close();return true
func hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in frozen.pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	result[Catalog.PUBLICATION_PATH]=FileAccess.get_sha256(Catalog.PUBLICATION_PATH) if FileAccess.file_exists(Catalog.PUBLICATION_PATH) else "ABSENT"
	return result
func abort_setup(reason: String) -> void:
	check(false,reason)
	write_json(output_root+"/setup_abort01.json",{"checks":checks,"failures":failures,"Main_executed":false,"capture_executed":false})
	quit(2)
func approved_fixture(template: Dictionary) -> Dictionary:
	var profile: Dictionary=template.duplicate(true)
	profile.status="approved";profile.normal_publication=true;profile.publication.review_status="approved"
	return profile
func pointer_for(path: String,digest: String) -> Dictionary:
	return {"schema":"lv_watering_publication01","actor":"hero","action":"watering","review_status":"approved","profile_path":path,"profile_sha256":digest}
func times_ms(clip: Dictionary) -> Array[float]:
	var unique: Dictionary={}
	for row: Dictionary in clip.frames:
		var ms: float=float(row.start_phase)*420.0
		for offset: float in [-.001,0.0,.001]:unique[ms+offset]=true
	for ms: float in [290.0,420.0]:
		for offset: float in [-.001,0.0,.001]:unique[ms+offset]=true
	var result: Array[float]=[]
	for ms: float in unique:result.append(ms)
	result.sort();return result
func expect_refusal(profile: Dictionary,label: String,predecode: bool=true) -> void:
	var untouched: PackedByteArray=var_to_bytes(profile)
	var calls: int=resolver_calls
	var result: Dictionary=Catalog._watering_profile_result(profile,texture)
	check(result.selected and not result.success and result.motion==null,"Atomic selected family refusal:"+label)
	check(var_to_bytes(profile)==untouched,"Rejected profile unchanged:"+label)
	if predecode:check(resolver_calls==calls,"Schema refusal happens before any resolver/decode:"+label)
	check(serializable(Catalog.serializable_status(result)),"Refusal status serializable:"+label)
	observations.append({"case":label,"reason_code":result.reason_code})
func adverse_checks(profile: Dictionary,template: Dictionary) -> void:
	expect_refusal(template,"pending quarantine template")
	for id: String in ["missing_direction","unknown_replacement","missing_tier","unknown_tier","source_count","bad_hash_format","size_bool","frame_phase_bool","registration","layer_rect","socket_bool","tool_rotation_bool","gear_polygon","gear_segments","wrong_flow_order","wrong_clock","missing_gate","wrong_gate","unknown_projection"]:
		var bad: Dictionary=profile.duplicate(true)
		match id:
			"missing_direction":bad.actors.hero.families.watering.directions.erase("up_left")
			"unknown_replacement":bad.actors.hero.families.watering.directions["unknown"]=bad.actors.hero.families.watering.directions.up_left;bad.actors.hero.families.watering.directions.erase("up_left")
			"missing_tier":bad.equipment.watering.erase("copper")
			"unknown_tier":bad.equipment.watering["gold"]=bad.equipment.watering.copper;bad.equipment.watering.erase("copper")
			"source_count":bad.source_hashes.erase(str(bad.source_hashes.keys()[0]))
			"bad_hash_format":bad.source_hashes[str(bad.source_hashes.keys()[0])]="x".repeat(64)
			"size_bool":bad.source_sizes[str(bad.source_sizes.keys()[0])]=[true,64]
			"frame_phase_bool":bad.actors.hero.families.watering.directions.down.frames[1].start_phase=true
			"registration":bad.actors.hero.families.watering.directions.up.registration_offset=[0,0]
			"layer_rect":bad.actors.hero.families.watering.directions.left.frames[0].layers[0].rect[0]=99999
			"socket_bool":bad.actors.hero.families.watering.directions.down.frames[0].sockets.secondary_active=1
			"tool_rotation_bool":bad.actors.hero.families.watering.directions.right.frames[0].tool.rotation=true
			"gear_polygon":bad.equipment.watering.starter.east_can02.working_polygon=[false]
			"gear_segments":bad.equipment.watering.starter.east_can02["segments"]=[{"rect":[0,0,1,1],"depth_offset":true}]
			"wrong_flow_order":bad.fluid_by_direction.up.order="front_after_actor_tool"
			"wrong_clock":bad.timelines_by_direction.down[0].duration_ms=21
			"missing_gate":bad.publication.erase("source_gate")
			"wrong_gate":bad.publication.source_gate.sha256="0".repeat(64)
			"unknown_projection":bad.equipment.watering.starter["unknown"]=bad.equipment.watering.starter.east_can02;bad.equipment.watering.starter.erase("east_can02")
		expect_refusal(bad,id)
	var original_hash: Dictionary=profile.duplicate(true);original_hash.source_hashes[str(original_hash.source_hashes.keys()[0])]="0".repeat(64)
	expect_refusal(original_hash,"wrong original source bytes",false)
	var bad_geometry: Dictionary=profile.duplicate(true);bad_geometry.actors.hero.families.watering.directions.down.frames[6].tool.origin=[0,0]
	expect_refusal(bad_geometry,"selected invalid detached geometry",false)
	var failed: RefCounted=Family.new()
	check(failed.configure(profile,texture),"Reconfigure starts complete")
	var broken: Dictionary=profile.duplicate(true);broken.source_sizes.clear()
	check(not failed.configure(broken,texture) and failed.raw.is_empty() and failed.samples.is_empty() and failed.gears.is_empty() and failed.textures.is_empty(),"Failed reconfigure clears all strong selected family caches")
func cached(path: String,resource: Resource) -> void:
	resource.take_over_path(path);held_resources.append(resource)
	check(not FileAccess.file_exists(path) and ResourceLoader.exists(path),"Actual ResourceLoader cache fixture has no original PNG")
func backend_checks(profile: Dictionary) -> void:
	var path: String=str(profile.source_hashes.keys()[0])
	var digest: String=str(profile.source_hashes[path])
	var size: Vector2=Family.point(profile.source_sizes[path])
	for source_path: String in profile.source_hashes:
		var actual: Dictionary=Backend.imported_texture_result(source_path,str(profile.source_hashes[source_path]),Family.point(profile.source_sizes[source_path]))
		check(actual.success and actual.texture is Texture2D,"Actual project ResourceLoader texture/size:"+source_path)
		if actual.success:held_resources.append(actual.texture)
	var valid_path: String=output_root+"/cached_texture.png"
	cached(valid_path,ImageTexture.create_from_image(Image.create(int(size.x),int(size.y),false,Image.FORMAT_RGBA8)))
	var imported: Dictionary=Backend.imported_texture_result(valid_path,digest,size)
	check(imported.success and imported.texture is Texture2D,"Imported helper accepts real cached resource without source PNG")
	var calls: int=resolver_calls
	var strict: Dictionary=Backend.development_texture_result(valid_path,digest,size,texture)
	check(not strict.success and strict.reason_code=="missing_original_png" and resolver_calls==calls,"Development remains strict despite available cache")
	var selected: Dictionary=Backend.texture_result(valid_path,digest,size,texture)
	check(not selected.success and selected.reason_code=="missing_original_png","Actual editor selects development; no fake feature flag")
	var resource_path: String=output_root+"/cached_wrong_resource.png";cached(resource_path,Resource.new())
	var wrong: Dictionary=Backend.imported_texture_result(resource_path,digest,size)
	check(not wrong.success and wrong.reason_code=="invalid_imported_texture","Imported helper rejects non Texture2D")
	var small_path: String=output_root+"/cached_wrong_size.png";cached(small_path,ImageTexture.create_from_image(Image.create(2,2,false,Image.FORMAT_RGBA8)))
	var smaller: Dictionary=Backend.imported_texture_result(small_path,digest,size)
	check(not smaller.success and smaller.reason_code=="imported_size_mismatch","Imported helper rejects wrong size")
	var absent: Dictionary=Backend.imported_texture_result(output_root+"/missing_import.png",digest,size)
	check(not absent.success and absent.reason_code=="missing_imported_texture","Missing imported source refuses cleanly")
	var bad_hash: Dictionary=Backend.development_texture_result(path,"0".repeat(64),size,texture)
	check(not bad_hash.success and bad_hash.reason_code=="original_hash_mismatch","Source hash cannot be replaced by cached texture")
	var bad_size: Dictionary=Backend.development_texture_result(path,digest,size+Vector2.ONE,texture)
	check(not bad_size.success and bad_size.reason_code=="original_size_mismatch","Decoded original size must match")
	for resolver: Callable in [no_texture,wrong_resource,small_texture]:
		var bad: Dictionary=Backend.development_texture_result(path,digest,size,resolver)
		check(not bad.success and bad.texture==null,"Valid source still needs resolver Texture2D of exact size")
	observations.append({"case":"texture_backend","imported_cached_helper":true,"real_feature_template":OS.has_feature("template"),"PCK_executed":false,"limit":"Real ResourceLoader helpers in editor, not export/remap/template execution."})
func catalog_checks(profile: Dictionary,template: Dictionary) -> void:
	check(FileAccess.file_exists(Catalog.PUBLICATION_PATH),"Installed normal Water pointer required; loader never writes it")
	normal_pointer_before=FileAccess.get_file_as_string(Catalog.PUBLICATION_PATH)
	Catalog.clear_cache()
	var normal: Dictionary=Catalog.load_watering(texture)
	check(normal.selected and normal.success and normal.reason_code.is_empty() and normal.motion!=null and normal.motion.textures.size()==93,"Public normal API selects complete installed32/93 family")
	if not normal.get("success",false) or normal.get("motion")==null:return
	normal_selection_status=Catalog.serializable_status(normal)
	check(normal.sources.publication_path==Catalog.PUBLICATION_PATH and normal.sources.publication_sha256==FileAccess.get_sha256(Catalog.PUBLICATION_PATH) and normal.sources.profile_sha256==FileAccess.get_sha256(normal.sources.profile_path),"Normal API reports actual pointer/profile hashes")
	var absent_path: String=output_root+"/private_absent_pointer.json"
	check(not FileAccess.file_exists(absent_path),"Private optional-pointer fixture absent")
	var absent: Dictionary=Catalog._read_watering_at(absent_path,texture)
	check(not absent.selected and absent.success and absent.reason_code=="not_selected" and absent.motion==null,"Only private absent fixture tests optional selection")
	var cached_calls: int=resolver_calls
	var normal_cached: Dictionary=Catalog.load_watering(no_texture)
	var selected_again: Dictionary=Catalog.load_watering(no_texture)
	check(exact(normal,normal_cached) and selected_again.motion==normal.motion and resolver_calls==cached_calls,"Actual normal installed selection cached independently of private reader")
	var template_result: Dictionary=Catalog._read_watering_at(POINTER_TEMPLATE,texture)
	check(template_result.selected and not template_result.success and template_result.motion==null and template_result.reason_code=="unapproved_publication","Quarantine pointer is explicitly pending, cannot publish")
	var profile_path: String=output_root+"/private_profile.json"
	check(write_json(profile_path,profile),"Write private approved-status fixture only")
	var pointer: Dictionary=pointer_for(profile_path,FileAccess.get_sha256(profile_path))
	var pointer_path: String=output_root+"/private_pointer.json"
	check(write_json(pointer_path,pointer),"Write private pointer only")
	var actual: Dictionary=Catalog._read_watering_at(pointer_path,texture)
	check(actual.selected and actual.success and actual.motion!=null and actual.motion.textures.size()==93,"Private file reader returns all32 together")
	var status: Dictionary=Catalog.serializable_status(actual)
	check(serializable(status) and not status.has("motion") and status.sources.source_hashes.size()==93,"Success status contains provenance, no resources")
	check(Catalog.load_watering(no_texture).motion==normal.motion,"Private selection never replaces actual normal cache")
	# Error-cache behavior remains an isolated memory fixture; real normal disk untouched.
	Catalog._watering_result=actual
	var calls_after: int=resolver_calls
	var again: Dictionary=Catalog.load_watering(no_texture)
	check(again.motion==actual.motion and resolver_calls==calls_after,"Cached selected motion retains93strong textures without resolver")
	again.sources.clear()
	check(Catalog.load_watering(no_texture).sources.has("source_hashes"),"Returned status cannot mutate cached provenance")
	Catalog._watering_result=Catalog._watering_profile_result(template,texture)
	var refusal: Dictionary=Catalog.load_watering(texture)
	check(refusal.selected and not refusal.success and refusal.motion==null,"Cached selected invalid family refuses without legacy")
	Catalog.clear_cache()
	for id: String in ["array","actor","pending","hash_format","missing_profile","hash_mismatch"]:
		var raw: Variant=pointer.duplicate(true)
		match id:
			"array":raw=[]
			"actor":raw.actor="rony"
			"pending":raw.review_status="pending"
			"hash_format":raw.profile_sha256="x".repeat(64)
			"missing_profile":raw.profile_path=output_root+"/missing_profile.json"
			"hash_mismatch":raw.profile_sha256="0".repeat(64)
		var at: String=output_root+"/private_pointer_"+id+".json"
		check(write_json(at,raw),"Write private adverse pointer:"+id)
		var result: Dictionary=Catalog._read_watering_at(at,texture)
		check(result.selected and not result.success and result.motion==null,"Present invalid pointer is selected and never partial:"+id)
	Catalog.clear_cache()
	var restored: Dictionary=Catalog.load_watering(texture)
	check(restored.selected and restored.success and restored.motion!=null,"Normal disk family restored after private error fixtures")
	check(FileAccess.get_file_as_string(Catalog.PUBLICATION_PATH)==normal_pointer_before,"All private fixtures leave actual normal pointer bytes untouched")
	normal_selection_status=Catalog.serializable_status(restored)

func bridge_checks(template: Dictionary,source: RefCounted,production: RefCounted) -> void:
	var calls: int=resolver_calls
	var initial_source: Dictionary=source.snapshot()
	var initial_production: Dictionary=production.snapshot()
	var changed_endpoint: int=0
	var literal_endpoint: int=0
	for direction: String in Family.DIRS:
		var clip: Dictionary=template.actors.hero.families.watering.directions[direction]
		var times: Array[float]=times_ms(clip)
		expected_samples+=times.size()*3*4
		for feet: Vector2 in [Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
			for tier: int in range(4):
				var captured: Dictionary=Work.capture(feet,Work.DIRECTIONS[Render.DIRECTIONS.find(direction)],"farm","watering",tier,7)
				check(not captured.is_empty(),"Pure captured test intent:"+direction)
				for ms: float in times:
					var a: Dictionary=source.prepare(direction,ms/420.0,feet,47.0,tier)
					var b: Dictionary=production.prepare(direction,ms/420.0,feet,47.0,tier)
					check(a.get("valid",false) and exact(a,b),"Exact prepare/F32/round/commands:"+direction+":"+str(tier)+":"+str(ms))
					if not a.get("valid",false) or not b.get("valid",false):return # Abort this bridge group; no invalid downstream fields.
					var ac: Array[Dictionary]=Render.resolve_commands(a.commands,Callable(source,"texture"))
					var bc: Array[Dictionary]=Render.resolve_commands(b.commands,Callable(production,"texture"))
					check(ac.size()==a.commands.size() and bc.size()==b.commands.size() and exact(ac,bc),"Exact resolved strong textures and commands")
					var old_bound: Dictionary=RootBinding.bind(captured,a)
					var untouched: PackedByteArray=var_to_bytes(b)
					var bound: Dictionary=Binding.bind(captured,b)
					check(exact(old_bound,bound) and var_to_bytes(b)==untouched,"Literal pure binding and unchanged prepared bico/body")
					if not old_bound.get("valid",false) or not bound.get("valid",false):
						check(false,"Invalid binding aborts bridge group before flow fields:"+str(bound.get("reason_code","")));return
					var shown: Dictionary=production.presentation(direction,ms/420.0,feet,47.0,tier,captured)
					if not shown.get("valid",false):
						check(false,"Invalid presentation aborts bridge group before flow fields:"+str(shown.get("reason_code","missing_valid_presentation")));return
					check(exact(shown.prepared,a) and exact(shown.binding,old_bound),"Presentation uses exact source and copied endpoint only")
					if bound.zero_delta:literal_endpoint+=1
					else:changed_endpoint+=1
					var flowing: bool=clampf(ms/420.0,0,1)>=210.0/420.0 and clampf(ms/420.0,0,1)<290.0/420.0
					check(bool(shown.flow)==flowing and bool(shown.impact_active)==flowing,"Half-open210..290ms flow and arrival never success-dependent")
					var reference_segments: Array[Dictionary]=[]
					if flowing:
						var count: int=6 if direction in["right","up"] else 8
						var offset: float=.5 if int(a.frame)==(8 if direction=="up" else 7) else 0.0
						for index: int in range(count):
							var t: float=(float(index)+offset)/float(count) if direction in["right","up","down","left"] else float(index)/7.0
							var at: Vector2=Vector2(a.working_edge).lerp(Vector2(old_bound.flow_pose.contact_expected),t)
							reference_segments.append({"from":at,"to":at+Vector2(0,1)})
					check(exact(shown.segments,reference_segments) and shown.impact_draw_origin==Vector2(old_bound.flow_landing_projected).floor(),"Accepted per-view flow pattern/bead floor literal")
					sample_count+=1
					if sample_count%128==0:await process_frame
	check(sample_count==expected_samples and sample_count==3888,"Complete finite source bridge, no gameplay matrix repeated")
	check(changed_endpoint>0 and literal_endpoint>0,"Both zero-delta literal and nonzero copied binding exercised")
	check(exact(initial_source,source.snapshot()) and exact(initial_production,production.snapshot()) and resolver_calls==calls,"Prepare never repeats100/64decode or source resolution")
	check(not production.draw_prepared(null,{},Color.WHITE),"Null draw refuses without touching resource state")
	check(not production.presentation("unknown",.5,Vector2.ZERO,47.0,0,{}).get("valid",false),"Unknown direction refuses")
	check(not production.presentation("right",.5,Vector2.ZERO,47.0,4,{}).get("valid",false),"Unknown tier refuses")
	check(not production.presentation("right",.5,Vector2.ZERO,47.0,0,{}).get("valid",false),"Missing captured flow values refuse, no synthetic target")
	observations.append({"case":"complete_source_bridge","poses":sample_count,"source_keys":100,"gears":64,"sources":93,"zero_delta":literal_endpoint,"nonzero_delta":changed_endpoint,"height":47,"fractions":"three existing origin classes; each authored boundary and210/290/420 Â±1us"})

func gpu_checks(source: RefCounted,production: RefCounted,profile: Dictionary) -> void:
	var viewport: SubViewport=SubViewport.new()
	viewport.size=Vector2i(320,180);viewport.disable_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var board: BridgeCanvas=BridgeCanvas.new()
	board.source=source;board.family=production;board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	viewport.add_child(board);get_root().add_child(viewport)
	var cases: Array[Dictionary]=[{"view":"right","phase":.5,"tier":0},{"view":"left","phase":.5,"tier":1},{"view":"up","phase":.5,"tier":2},{"view":"up","phase":float(profile.actors.hero.families.watering.directions.up.frames[8].start_phase),"tier":3},{"view":"down","phase":.5,"tier":0},{"view":"up_right","phase":.5,"tier":3},{"view":"down","phase":1.0,"tier":2}]
	for index: int in range(cases.size()):
		var row: Dictionary=cases[index]
		var white: PackedByteArray=PackedByteArray()
		for tint_index: int in range(2):
			board.direction=str(row.view);board.phase=float(row.phase);board.tier=int(row.tier)
			board.tint=Color.WHITE if tint_index==0 else Color(.55,.75,.35,.65)
			board.captured=Work.capture(Vector2(240,336),Work.DIRECTIONS[Render.DIRECTIONS.find(board.direction)],"farm","watering",board.tier,9)
			var images: Array[Image]=[]
			var paths: Array[String]=[]
			for production_pass: bool in [false,true]:
				board.use_production=production_pass;board.queue_redraw()
				await process_frame
				await process_frame
				await RenderingServer.frame_post_draw
				check(board.valid_draw,"Actual draw accepted full body/tool/flow/tint")
				var image: Image=viewport.get_texture().get_image()
				var at: String=output_root+"/pair%02d_tint%d_%s.png"%[index,tint_index,"production" if production_pass else "accepted_reference"]
				check(not image.is_empty() and image.get_size()==Vector2i(320,180) and image.save_png(at)==OK,"Save actual independent viewport readback")
				images.append(image);paths.append(at)
			var a: PackedByteArray=images[0].get_data()
			var b: PackedByteArray=images[1].get_data()
			check(a==b,"GPU exactRGBA source/Main pattern vs production, tint once")
			var content: int=0
			var background: Color=images[1].get_pixel(0,0)
			for y: int in range(180):
				for x: int in range(320):
					if images[1].get_pixel(x,y)!=background:content+=1
			check(content>100,"GPU image contains sprite pixels, not empty/white RID placeholders")
			if tint_index==0:white=b
			else:check(b!=white,"Nonwhite alpha tint actually changes pixels")
			captures.append({"case":index,"direction":board.direction,"phase":board.phase,"tier":board.tier,"tint_index":tint_index,"reference":paths[0],"reference_sha256":FileAccess.get_sha256(paths[0]),"production":paths[1],"production_sha256":FileAccess.get_sha256(paths[1]),"RGBA_equal":a==b,"content_pixels":content})
	viewport.queue_free();await process_frame
	check(captures.size()==14,"Seven representative source/flow/bookend states x2tints,28actualPNG")

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		elif arg=="--capture" and not capture_requested:capture_requested=true
		else:quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_support_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	check(not OS.has_feature("template"),"Actual editor branch; no fake exported feature")
	var freeze_raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze_raw is Dictionary or not freeze_raw.get("pins") is Dictionary:abort_setup("Finite source freeze required");return
	frozen=freeze_raw
	var before: Dictionary=hashes()
	for path: String in frozen.pins:check(before[path]==frozen.pins[path],"Frozen source:"+path)
	if not failures.is_empty():abort_setup("Source drift before support run");return
	if FileAccess.get_sha256(ROOT_PROFILE)!=Catalog.SOURCE_PROFILE_SHA:abort_setup("Accepted644c source required");return
	var original_raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT_PROFILE))
	var template_raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(TEMPLATE))
	if not original_raw is Dictionary or not template_raw is Dictionary:abort_setup("Dictionary source/template required");return
	var original: Dictionary=original_raw;var template: Dictionary=template_raw
	var untouched: PackedByteArray=var_to_bytes(template)
	var restored: Dictionary=template.duplicate(true)
	for key: String in ["schema","action","status","publication"]:restored.erase(key)
	for key: String in template.publication.historical_source_metadata:restored[key]=template.publication.historical_source_metadata[key]
	check(exact(restored,original),"Template bridge changes envelope only; literal accepted runtime payload")
	var source: RefCounted=RootSource.new();var production: RefCounted=Family.new()
	if not source.configure(texture) or not production.configure(template,texture):abort_setup("Source/production configure: "+str(production.error));return
	var initial: Dictionary=production.snapshot()
	check(initial.configure_count==1 and initial.sample_decodes==100 and initial.gear_decodes==64 and initial.strong_texture_count==93 and initial.texture_requests==93,"Exactly100/64decode and93strong textures once")
	check(decoded==93 and textures.size()==93,"Resolver decodes every PNG once despite two readers")
	await bridge_checks(template,source,production)
	var approved: Dictionary=approved_fixture(template)
	adverse_checks(approved,template);backend_checks(approved);catalog_checks(approved,template)
	if capture_requested:
		if DisplayServer.get_name()=="headless":check(false,"GPU capture requested with headless backend; no false pixel proof")
		else:await gpu_checks(source,production,template)
	check(var_to_bytes(template)==untouched,"All bridge/adverse/cache cases preserve quarantine metadata")
	var after: Dictionary=hashes()
	check(exact(before,after),"Source cohort/Main/normal publications stable with Water pointer unchanged")
	check(FileAccess.file_exists(Catalog.PUBLICATION_PATH) and FileAccess.get_file_as_string(Catalog.PUBLICATION_PATH)==normal_pointer_before,"Loader never changes the installed normal Water pointer")
	Catalog.clear_cache()
	var report: Dictionary={"scope":"Production Water32 NORMAL loader; literal source/prepare/flow binding bridge, strict development PNG and actual ResourceLoader helper cases, selected-invalid atomic refusal/cache, optional realGPU reference/tint comparison. No Main execution, pointer write, export or PCK/template execution; actual public reader selects installed normal family.","checks":checks,"failures":failures,"samples":sample_count,"expected_samples":expected_samples,"source_keys":100,"equipment_keys":64,"strong_texture_count":production.textures.size(),"resolver_unique_decodes":decoded,"configure":production.snapshot(),"source_gate_sha256":Catalog.SOURCE_GATE_SHA,"capture_requested":capture_requested,"captures":captures,"observations":observations,"sources_before":before,"sources_after":after,"normal_publication":true,"normal_selection_status":normal_selection_status,"normal_pointer_before":normal_pointer_before,"normal_pointer_after":FileAccess.get_file_as_string(Catalog.PUBLICATION_PATH),"normal_pointer_modified":false,"normal_pointer_present":FileAccess.file_exists(Catalog.PUBLICATION_PATH),"Main_executed":false,"PCK_executed":false,"template_feature":OS.has_feature("template")}
	if not write_json(output_root+"/report01.json",report):push_error("Cannot write support report");quit(2);return
	print("WATERING_SUPPORT01 checks=",checks," failures=",failures.size()," bridge=",sample_count," captures=",captures.size())
	quit(0 if failures.is_empty() else 1)
