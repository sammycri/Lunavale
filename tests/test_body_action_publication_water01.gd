extends SceneTree
## Actual production reader, exact Root02 bridge and private resource fixtures.
## Real feature tags. Cached resources are not PCK/template execution evidence.
const Family=preload("res://scripts/body_action_family.gd")
const Catalog=preload("res://scripts/body_action_publication.gd")
const RootFamily=preload("res://scripts/review/body_action_family02.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const ROOT_PROFILE="res://assets/art/action_v6/seed_family_envelope01/profile_candidate02.json"
const ROOT_SHA="683cedc2910aacd48a4b3984a1762095607fe65ddcba89199b6ae052463b7fb6"
const TEMPLATE="res://docs/evidence/e1_seed_production_loader_20261030/profile_template01.json"
const FREEZE="res://docs/evidence/e1_watering_publication_20261030/normal_validation01/seed_loader/source_freeze01.json"
const START=[0,20,50,80,120,160,190,220,250,280,300]
var output_root: String=""
var checks: int=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var textures: Dictionary={}
var held_resources: Array[Resource]=[]
var decoded: int=0
var resolver_calls: int=0
var samples: int=0
var before: Dictionary={}
var frozen: Dictionary={}
var normal_selection_status: Dictionary={}
var normal_pointer_before: String=""

func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures.append(label)
		if failures.size()<=16:push_error(label)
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
		for i: int in range(a.size()):
			if not exact(a[i],b[i]):return false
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
func hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in frozen.pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	result[Catalog.PUBLICATION_PATH]=FileAccess.get_sha256(Catalog.PUBLICATION_PATH) if FileAccess.file_exists(Catalog.PUBLICATION_PATH) else "ABSENT"
	return result
func write_json(path: String,value: Variant) -> bool:
	var file: FileAccess=FileAccess.open(path,FileAccess.WRITE)
	if file==null:return false
	file.store_string(JSON.stringify(value,"\t"));file.close();return true
func abort_setup(reason: String) -> void:
	check(false,reason)
	write_json(output_root+"/setup_abort01.json",{"reason":reason,"checks":checks,"failures":failures,"Main_executed":false})
	quit(2)
func times_ms() -> Array[float]:
	var unique: Dictionary={}
	for key: int in START+[320]:
		for offset: float in [-.001,0.0,.001]:unique[float(key)+offset]=true
	for key: int in [10,35,65,100,140,175,205,235,265,290,310]:unique[float(key)]=true
	var result: Array[float]=[]
	for value: float in unique:result.append(value)
	result.sort();return result
func cached(path: String,resource: Resource) -> void:
	resource.take_over_path(path);held_resources.append(resource)
	check(not FileAccess.file_exists(path),"Private cache fixture has no original PNG:"+path)
	check(ResourceLoader.exists(path),"Real ResourceLoader sees cached resource:"+path)
func backend_checks(profile: Dictionary) -> void:
	var grain_path: String=str(profile.directions.down.flight.path)
	var digest: String=str(profile.source_hashes[grain_path])
	var image_size: Vector2=Family.vector(profile.source_sizes[grain_path])
	for path: String in profile.source_hashes:
		var size: Vector2=Family.vector(profile.source_sizes[path])
		var imported: Dictionary=Family.imported_texture_result(path,str(profile.source_hashes[path]),size)
		check(imported.success and imported.texture is Texture2D,"Actual imported project texture retains native size:"+path)
		if imported.success:held_resources.append(imported.texture)
	var prefix: String=output_root+"/cached_"
	var valid_path: String=prefix+"texture.png"
	cached(valid_path,ImageTexture.create_from_image(Image.create(8,8,false,Image.FORMAT_RGBA8)))
	var valid: Dictionary=Family.imported_texture_result(valid_path,digest,image_size)
	check(valid.success and valid.texture is Texture2D,"Imported helper accepts real cached texture with absent source")
	var calls_before: int=resolver_calls
	var strict: Dictionary=Family.development_texture_result(valid_path,digest,image_size,texture)
	check(not strict.success and strict.reason_code=="missing_original_png" and resolver_calls==calls_before,"Development never falls back to cached texture when original absent")
	var chosen: Dictionary=Family.texture_result(valid_path,digest,image_size,texture)
	check(not chosen.success and chosen.reason_code=="missing_original_png","Actual editor feature branch remains development, no override")
	var wrong_type_path: String=prefix+"resource.png";cached(wrong_type_path,Resource.new())
	var wrong_type: Dictionary=Family.imported_texture_result(wrong_type_path,digest,image_size)
	check(not wrong_type.success and wrong_type.reason_code=="invalid_imported_texture","Imported helper checks runtime Texture2D type")
	var wrong_size_path: String=prefix+"size.png";cached(wrong_size_path,ImageTexture.create_from_image(Image.create(4,5,false,Image.FORMAT_RGBA8)))
	var wrong_size: Dictionary=Family.imported_texture_result(wrong_size_path,digest,image_size)
	check(not wrong_size.success and wrong_size.reason_code=="imported_size_mismatch","Imported size must equal declared source size")
	var missing: Dictionary=Family.imported_texture_result(prefix+"absent.png",digest,image_size)
	check(not missing.success and missing.reason_code=="missing_imported_texture","Missing import clean refusal before ResourceLoader.load")
	for entry: Dictionary in [{"hash":"x".repeat(64),"size":image_size,"reason":"invalid_source_hash"},{"hash":"0".repeat(63),"size":image_size,"reason":"invalid_source_hash"},{"hash":digest,"size":Vector2(8.5,8),"reason":"invalid_source_size"},{"hash":digest,"size":Vector2(INF,8),"reason":"invalid_source_size"},{"hash":digest,"size":Vector2.ZERO,"reason":"invalid_source_size"}]:
		var bad: Dictionary=Family.imported_texture_result(valid_path,entry.hash,entry.size)
		check(not bad.success and bad.reason_code==entry.reason,"Imported provenance/dimension metadata refusal:"+entry.reason)
	var wrong_hash: Dictionary=Family.development_texture_result(grain_path,"0".repeat(64),image_size,texture)
	check(not wrong_hash.success and wrong_hash.reason_code=="original_hash_mismatch","Wrong original hash refused despite a valid project import")
	var canvas: Dictionary=Family.development_texture_result(grain_path,digest,Vector2(9,8),texture)
	check(not canvas.success and canvas.reason_code=="original_size_mismatch","Original decoded size must equal metadata")
	for resolver: Callable in [no_texture,wrong_resource,small_texture]:
		var invalid: Dictionary=Family.development_texture_result(grain_path,digest,image_size,resolver)
		check(not invalid.success and invalid.texture==null,"Original valid PNG still requires resolver Texture2D/dimensions")
	# Corrupted private bytes are refused by original-source hash BEFORE decoding,
	# even with a real imported fixture at that path. No production JSON is touched.
	var corrupt_path: String=output_root+"/corrupted_private.png"
	var corrupt: FileAccess=FileAccess.open(corrupt_path,FileAccess.WRITE)
	if corrupt==null:check(false,"Create private corrupt fixture");return
	corrupt.store_buffer("not the original PNG".to_utf8_buffer());corrupt.close()
	var replacement: ImageTexture=ImageTexture.create_from_image(Image.create(8,8,false,Image.FORMAT_RGBA8));replacement.take_over_path(corrupt_path);held_resources.append(replacement)
	var corrupt_result: Dictionary=Family.development_texture_result(corrupt_path,digest,image_size,texture)
	check(not corrupt_result.success and corrupt_result.reason_code=="original_hash_mismatch","Corrupt original never silently replaced by available resource")
	observations.append({"case":"actual_readers","cached_imported_helper_success":valid.success,"development_absent":strict.reason_code,"wrong_type":wrong_type.reason_code,"wrong_size":wrong_size.reason_code,"limit":"Real ResourceLoader cache helpers in editor, not PCK/remap/template feature execution. Provenance hash format is checked in imported helper; original-byte equality is protected by approved profile/pointer hashes, not CTEX/readback hashing."})
func approved_fixture(template: Dictionary) -> Dictionary:
	var p: Dictionary=template.duplicate(true)
	p.status="approved";p.normal_publication=true;p.publication.review_status="approved"
	for direction: String in Family.DIRECTIONS:p.directions[direction].clip.review_status="approved"
	return p
func pointer_for(path: String,digest: String) -> Dictionary:
	return {"schema":"lv_body_action_publication01","actor":"hero","action":"seed","review_status":"approved","profile_path":path,"profile_sha256":digest}
func expect_catalog_refusal(p: Dictionary,label: String) -> void:
	var unchanged: PackedByteArray=var_to_bytes(p)
	var result: Dictionary=Catalog._seed_profile_result(p,texture)
	check(result.selected and not result.success and result.motion==null,"Atomic selected family refusal:"+label)
	check(var_to_bytes(p)==unchanged,"Catalog leaves rejected metadata unchanged:"+label)
	check(serializable(Catalog.serializable_status(result)),"Refusal status is serializable:"+label)
	observations.append({"case":label,"reason_code":result.reason_code})
func catalog_checks(template: Dictionary) -> void:
	Catalog.clear_cache()
	# Absence is exercised exclusively at a fresh private reference. The actual
	# public API must select the already-installed normal eight-view publication.
	var absent_private: String=output_root+"/private_absent_publication.json"
	check(not FileAccess.file_exists(absent_private),"Private optional pointer fixture is absent")
	var calls_absent: int=resolver_calls
	var optional: Dictionary=Catalog._read_seed_at(absent_private,texture)
	check(not optional.selected and optional.success and optional.reason_code=="not_selected" and optional.motion==null,"Absent private optional pointer preserves explicit legacy path")
	check(resolver_calls==calls_absent and Catalog._seed_result.is_empty(),"Private absence performs no resolution and cannot populate normal cache")
	check(FileAccess.file_exists(Catalog.PUBLICATION_PATH),"Normal publication must already be installed; test never writes it")
	var normal: Dictionary=Catalog.load_seed(texture)
	check(normal.selected and normal.success and normal.reason_code.is_empty() and normal.motion!=null and normal.motion.clips.size()==8 and normal.motion.textures.size()==45,"Public API automatically selects complete NORMAL8 from actual pointer")
	if not normal.get("success",false) or normal.get("motion")==null:return
	check(normal.sources.publication_path==Catalog.PUBLICATION_PATH and normal.sources.publication_sha256==FileAccess.get_sha256(Catalog.PUBLICATION_PATH) and FileAccess.get_sha256(normal.sources.profile_path)==normal.sources.profile_sha256,"Normal API reports actual pointer/profile source hashes")
	normal_selection_status=Catalog.serializable_status(normal)
	var calls: int=resolver_calls
	var normal_cached: Dictionary=Catalog.load_seed(no_texture)
	check(exact(normal_cached,normal) and normal_cached.motion==normal.motion and resolver_calls==calls,"Normal installed selection is cached once with same strong motion")
	var p: Dictionary=approved_fixture(template)
	var okay: Dictionary=Catalog._seed_profile_result(p,texture)
	check(okay.selected and okay.success and okay.motion!=null and okay.motion.clips.size()==8 and okay.motion.textures.size()==45,"All approved8/45 form one strong family")
	var serial: Dictionary=Catalog.serializable_status(okay)
	check(not serial.has("motion") and serializable(serial) and serial.sources.source_hashes.size()==45,"Success status contains provenance, no RefCounted/resources")
	var count_before: int=resolver_calls
	for direction: String in Family.DIRECTIONS:okay.motion.prepare(direction,.5,Vector2(225.25,330.375),47,true)
	check(resolver_calls==count_before,"Prepared family owns45strong textures; no per-frame resolver calls")
	expect_catalog_refusal(template,"pending template cannot publish")
	for id: String in ["missing_direction","unknown_replacement","pending_clip","dummy_gear","wrong_actor","wrong_action","bad_provenance","wrong_duration","wrong_contact","wrong_key_count","wrong_frame_duration","wrong_registration","source_count","source_size_missing","source_hash_corrupt","rect_bounds"]:
		var bad: Dictionary=p.duplicate(true)
		match id:
			"missing_direction":bad.directions.erase("up_left")
			"unknown_replacement":bad.directions["unknown"]=bad.directions.up_left;bad.directions.erase("up_left")
			"pending_clip":bad.directions.up.clip.review_status="pending"
			"dummy_gear":bad.directions.down.clip.equipment_mode="equipment"
			"wrong_actor":bad.publication.actor="rony"
			"wrong_action":bad.publication.action="pickaxe"
			"bad_provenance":bad.publication.source_profile.sha256="x".repeat(64)
			"wrong_duration":bad.directions.right.clip.duration_ms=321
			"wrong_contact":bad.directions.right.clip.contact_ms=159
			"wrong_key_count":bad.directions.right.clip.frames.pop_back()
			"wrong_frame_duration":bad.directions.right.clip.frames[1].duration_ms=31
			"wrong_registration":bad.directions.up.clip.registration_offset=[0,0]
			"source_count":bad.source_hashes.erase(str(bad.source_hashes.keys()[0]))
			"source_size_missing":bad.source_sizes.erase(str(bad.source_sizes.keys()[0]))
			"source_hash_corrupt":bad.source_hashes[str(bad.source_hashes.keys()[0])]="0".repeat(64)
			"rect_bounds":bad.directions.left.clip.frames[0].layers[0].rect[0]=90000
		expect_catalog_refusal(bad,id)
	var good_path: String=output_root+"/private_profile_fixture.json"
	check(write_json(good_path,p),"Write only private approved-status test fixture")
	var pointer: Dictionary=pointer_for(good_path,FileAccess.get_sha256(good_path))
	var pointer_path: String=output_root+"/private_pointer_fixture.json"
	check(write_json(pointer_path,pointer),"Write private pointer fixture")
	var actual: Dictionary=Catalog._read_seed_at(pointer_path,texture)
	check(actual.selected and actual.success and actual.motion!=null and actual.sources.profile_sha256==pointer.profile_sha256,"Actual private file reader validates pointer/profile hash and complete family")
	# The public cache was populated by load_seed at the normal pointer above,
	# never by installing the private fixture into the public cache.
	var calls_cached: int=resolver_calls
	var cached_result: Dictionary=Catalog.load_seed(no_texture)
	check(cached_result.success and cached_result.motion==normal.motion and resolver_calls==calls_cached,"Public cache retains actual normal motion without another source resolution")
	cached_result.sources.erase("source_hashes")
	check(Catalog.load_seed(no_texture).sources.has("source_hashes"),"Returned status dictionaries cannot mutate cached provenance")
	Catalog._seed_result=Catalog._seed_profile_result(template,texture)
	var error_cached: Dictionary=Catalog.load_seed(texture)
	check(error_cached.selected and not error_cached.success and error_cached.motion==null,"Cached selected error never silently falls back to legacy")
	Catalog.clear_cache()
	for id: String in ["present_array","wrong_actor","unapproved","malformed_hash","profile_missing","profile_hash_mismatch"]:
		var raw: Variant=pointer.duplicate(true)
		match id:
			"present_array":raw=[]
			"wrong_actor":raw.actor="rony"
			"unapproved":raw.review_status="pending"
			"malformed_hash":raw.profile_sha256="x".repeat(64)
			"profile_missing":raw.profile_path=output_root+"/absent_profile.json"
			"profile_hash_mismatch":raw.profile_sha256="0".repeat(64)
		var private_path: String=output_root+"/private_pointer_"+id+".json"
		check(write_json(private_path,raw),"Write private pointer adverse fixture:"+id)
		var result: Dictionary=Catalog._read_seed_at(private_path,texture)
		check(result.selected and not result.success and result.motion==null,"Present invalid pointer cannot turn into legacy/partial:"+id)
		observations.append({"case":"private_pointer_"+id,"reason_code":result.reason_code})
	Catalog.clear_cache()
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if output_root.is_empty():output_root="res://test-results/body_action_publication_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	check(not OS.has_feature("template"),"Real development feature branch in editor binary")
	var frozen_raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not frozen_raw is Dictionary or not frozen_raw.get("pins") is Dictionary:abort_setup("Closed finite freeze required");return
	frozen=frozen_raw;before=hashes()
	normal_pointer_before=FileAccess.get_file_as_string(Catalog.PUBLICATION_PATH)
	for path: String in frozen.pins:check(before[path]==frozen.pins[path],"Frozen source:"+path)
	if not failures.is_empty():abort_setup("Source drift before loader configure");return
	if FileAccess.get_sha256(ROOT_PROFILE)!=ROOT_SHA:abort_setup("Root candidate02 literal required");return
	var root_raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT_PROFILE))
	var template_raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(TEMPLATE))
	if not root_raw is Dictionary or not template_raw is Dictionary:abort_setup("Dictionary profiles required");return
	var original: Dictionary=root_raw;var template: Dictionary=template_raw
	var untouched: PackedByteArray=var_to_bytes(template)
	var remove_metadata: Dictionary=template.duplicate(true);remove_metadata.erase("source_sizes");remove_metadata.erase("publication")
	check(exact(remove_metadata,original),"Production metadata bridge changes no Root02 pose/data fields")
	var root_family: RefCounted=RootFamily.new();var production: RefCounted=Family.new()
	if not root_family.configure(original,texture) or not production.configure(template,texture):abort_setup("Valid original/production configure: "+str(production.error));return
	var configure_resolver_calls: int=resolver_calls
	var times: Array[float]=times_ms()
	for direction: String in Family.DIRECTIONS:
		for feet: Vector2 in [Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
			for height: float in [47.0,56.0,94.0]:
				for available: bool in [false,true]:
					for ms: float in times:
						var a: Dictionary=root_family.prepare(direction,ms/320.0,feet,height,available)
						var b: Dictionary=production.prepare(direction,ms/320.0,feet,height,available)
						check(exact(a,b),"Exact6768 pose/command bridge "+direction+" "+str(ms)+" "+str(height)+" "+str(available))
						var ac: Array[Dictionary]=Render.resolve_commands(a.commands,Callable(root_family,"texture"))
						var bc: Array[Dictionary]=Render.resolve_commands(b.commands,Callable(production,"texture"))
						check(ac.size()==a.commands.size() and bc.size()==b.commands.size() and exact(ac,bc),"Exact resolved textures/commands, no missing layer")
						samples+=1
						if samples%256==0:await process_frame
	check(times.size()==47 and samples==6768,"Exact finite matrix8x47x3x3x2")
	check(resolver_calls==configure_resolver_calls and textures.size()==45 and decoded==45,"All prepares reuse45strong sources with no repeated resolver/decode")
	for available: bool in [false,true]:check(not production.draw(null,"down",.5,Vector2.ZERO,47,Color.WHITE,available),"Null draw refuses without touching state")
	backend_checks(template);catalog_checks(template)
	var failed: RefCounted=Family.new();check(failed.configure(template,texture),"Reconfigure test starts with complete family")
	var bad: Dictionary=template.duplicate(true);bad.source_sizes.erase(str(bad.source_sizes.keys()[0]))
	check(not failed.configure(bad,texture) and failed.clips.is_empty() and failed.textures.is_empty(),"Failed reconfigure clears all prior clips/textures atomically")
	check(var_to_bytes(template)==untouched,"All valid/adverse reader tests preserve template metadata")
	var after: Dictionary=hashes();check(exact(before,after),"Closed source cohort and installed normal publication stable")
	check(FileAccess.get_file_as_string(Catalog.PUBLICATION_PATH)==normal_pointer_before,"Normal pointer exact text before/after all private/cache fixtures")
	var report: Dictionary={"scope":"Production support loader only: strict development original PNG and actual imported-reader helpers, private in-memory/file metadata and cache references, exact6768prepare/resolved-command bridge vs Root02. Normal installed selection/cache tested, Main not executed by this loader suite. No new art approval, export/PCK/platform/template-feature execution.","checks":checks,"failures":failures,"sample_count":samples,"time_ms":times,"resolver_PNG_decodes":decoded,"reader_validation_decodes_not_instrumented":true,"strong_source_count":textures.size(),"template_feature":OS.has_feature("template"),"observations":observations,"sources_before":before,"sources_after":after,"normal_publication":true,"normal_selection_status":normal_selection_status,"normal_pointer_before":normal_pointer_before,"normal_pointer_after":FileAccess.get_file_as_string(Catalog.PUBLICATION_PATH),"normal_pointer_modified":false,"Main_executed":false,"PCK_executed":false}
	if not write_json(output_root+"/report01.json",report):push_error("Cannot write private reader report");quit(2);return
	held_resources.clear();Catalog.clear_cache()
	print("BODY ACTION PRODUCTION READER | samples="+str(samples)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
