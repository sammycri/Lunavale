extends SceneTree
## Native imported-resource/cache and canonical RGBA8 checks, without export.
## template_mode=true is an isolated branch simulation; feature tags stay real.
const Family=preload("res://scripts/review/mining_family.gd")
const Fixture=preload("res://tests/mining_family_fixture.gd")
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var held_resources: Array[Resource]=[]
var textures: Dictionary={}
var output_root:="res://test-results/mining_family_source_integrity"

func _initialize() -> void: _run.call_deferred()
func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message);push_error(message)
func _texture(path: String) -> Texture2D:
	if not textures.has(path): textures[path]=load(path)
	return textures[path] as Texture2D
func _hash(data: PackedByteArray) -> String:
	var context:=HashingContext.new()
	context.start(HashingContext.HASH_SHA256);context.update(data)
	return context.finish().hex_encode()
func _pixels(data: PackedByteArray) -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(2,2,false,Image.FORMAT_RGBA8,data))
func _expect(result: Dictionary, reason: String, message: String) -> void:
	_check(not result.valid and result.reason_code==reason,message)
	observations.append({"case":message,"result":result})
func _source_hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/review/mining_family.gd","res://tests/mining_family_fixture.gd","res://tests/test_mining_family_source_integrity.gd","res://scripts/main.gd","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	for path: String in Fixture.build().source_hashes:
		result[path]=FileAccess.get_sha256(path)
	return result
func _approved(raw: Dictionary) -> Dictionary:
	var copy:=raw.duplicate(true);copy.review_status="approved"
	for direction: String in copy.directions: copy.directions[direction].clip.review_status="approved"
	for tier: String in copy.equipment:
		for view: Dictionary in copy.equipment[tier].values(): view.review_status="approved"
	return copy

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
	var before:=_source_hashes()
	_check(not OS.has_feature("template"),"Native editor execution keeps its actual non-template feature tag")
	var raw:=Fixture.build()
	_check(Family.validate_profile(raw,Callable(self,"_texture")).valid,"Complete synthetic logical family validates both source indices")
	var original: Texture2D=_texture(Fixture.TOOL)
	_check(original!=null,"Actual imported project tool resolves through native ResourceLoader")
	if original==null: _finish(before);return
	var native_image_before: PackedByteArray=original.get_image().get_data()
	var canonical:=Family.canonical_texture_hash(original)
	_check(canonical.valid and canonical.sha256==raw.source_pixel_hashes[Fixture.TOOL],"Native imported RGBA8 canonical hash equals mandatory index")
	if not canonical.valid: _finish(before);return
	var byte_sha: String=FileAccess.get_sha256(Fixture.TOOL)
	var native_valid:=Family.source_check(Fixture.TOOL,byte_sha,str(canonical.sha256),original,false)
	_check(native_valid.valid and native_valid.source_mode=="png_and_imported_texture","Development checks original PNG bytes and imported pixels together")
	_check(Family.source_check(Fixture.TOOL,byte_sha,str(canonical.sha256),original,true).valid,"Present PNG still validates strictly in simulated template branch")
	_expect(Family.source_check(Fixture.TOOL,"0".repeat(64),str(canonical.sha256),original,false),"source_hash_mismatch","Development refuses wrong PNG SHA despite correct native pixels")
	_expect(Family.source_check(Fixture.TOOL,"0".repeat(64),str(canonical.sha256),original,true),"source_hash_mismatch","Simulated template cannot ignore wrong raw SHA when PNG exists")
	_expect(Family.source_check(Fixture.TOOL,byte_sha,"0".repeat(64),original,false),"source_pixel_hash_mismatch","Development refuses altered imported pixels despite matching PNG SHA")
	_expect(Family.source_check(Fixture.TOOL,byte_sha,"",original,false),"invalid_source_pixel_hash","Missing canonical digest never bypasses source validation")
	_expect(Family.source_check(Fixture.TOOL,byte_sha,str(canonical.sha256),null,false),"invalid_imported_texture","Missing native texture cannot pass with valid raw bytes")
	_expect(Family.source_check(Fixture.TOOL,byte_sha,str(canonical.sha256),Resource.new(),true),"invalid_imported_texture","Non-texture resource cannot pass native template branch")
	_expect(Family.source_check("res://assets/art/../invalid.png",byte_sha,str(canonical.sha256),original,true),"invalid_source_path","Native template branch still rejects traversal")
	_expect(Family.source_check(Fixture.TOOL,"x".repeat(64),str(canonical.sha256),original,true),"invalid_source_hash","Native template branch requires well-formed PNG provenance")
	_check(original.get_image().get_data()==native_image_before,"Canonicalization preserves the native source image bytes")
	observations.append({"case":"actual_native_import","resource_class":original.get_class(),"raw_sha256":byte_sha,"canonical_rgba8_sha256":canonical.sha256,"result":native_valid})

	# These byte arrays are an independent, literal normalization oracle. They
	# deliberately include opaque, partial-alpha and nonzero alpha-zero RGB.
	var original_pixels:=PackedByteArray([7,11,19,255,53,101,149,80,203,7,51,0,2,254,73,0])
	var normalized_pixels:=PackedByteArray([7,11,19,255,53,101,149,80,0,0,0,0,0,0,0,0])
	var expected: String=_hash(normalized_pixels)
	var transparent_variant:=PackedByteArray([7,11,19,255,53,101,149,80,1,240,11,0,222,9,190,0])
	var synthetic_path:="res://assets/art/__family_rgba_simulation_%d_%d.png"%[OS.get_process_id(),Time.get_ticks_usec()]
	_check(not FileAccess.file_exists(synthetic_path),"Literal RGBA branch fixture has no original PNG")
	var literal_texture:=_pixels(original_pixels)
	var literal_before: PackedByteArray=literal_texture.get_image().get_data()
	_check(Family.source_check(synthetic_path,byte_sha,expected,literal_texture,true).valid,"Literal RGBA normalization matches independent expected bytes")
	_check(Family.source_check(synthetic_path,byte_sha,expected,_pixels(transparent_variant),true).valid,"RGB changes only under alpha zero are accepted")
	_check(Family.source_check(synthetic_path,byte_sha,expected.to_upper(),literal_texture,true).valid,"Canonical SHA comparison consistently accepts hexadecimal case")
	var opaque_changed:=original_pixels.duplicate();opaque_changed[0]=8
	_expect(Family.source_check(synthetic_path,byte_sha,expected,_pixels(opaque_changed),true),"source_pixel_hash_mismatch","An opaque RGB change remains detectable")
	var partial_changed:=original_pixels.duplicate();partial_changed[4]=54
	_expect(Family.source_check(synthetic_path,byte_sha,expected,_pixels(partial_changed),true),"source_pixel_hash_mismatch","A partial-alpha RGB change remains detectable")
	var alpha_changed:=original_pixels.duplicate();alpha_changed[11]=1
	_expect(Family.source_check(synthetic_path,byte_sha,expected,_pixels(alpha_changed),true),"source_pixel_hash_mismatch","An alpha change at a formerly transparent pixel remains detectable")
	_check(literal_texture.get_image().get_data()==literal_before and original_pixels==literal_before,"Canonicalization neither rewrites source texture nor fixture bytes")

	# ResourceLoader really returns the held, native imported Texture2D through
	# an unsaved cache path without a PNG. Only source_check receives simulated
	# template mode; no OS feature/catalog/runtime mode is overridden.
	var cached_path:="res://assets/art/__family_native_cache_%d_%d.png"%[OS.get_process_id(),Time.get_ticks_usec()]
	var original_resource_path: String=original.resource_path
	original.take_over_path(cached_path);held_resources.append(original)
	_check(not FileAccess.file_exists(cached_path),"Native resource cache fixture has no original PNG bytes")
	_check(ResourceLoader.exists(cached_path),"Real ResourceLoader sees native texture under unsaved logical PNG path")
	var cached: Resource=ResourceLoader.load(cached_path)
	_check(cached is Texture2D and cached==original,"ResourceLoader returns the retained native imported texture")
	var simulated:=Family.source_check(cached_path,byte_sha,str(canonical.sha256),cached,true)
	_check(simulated.valid and simulated.source_mode=="imported_template_texture","Simulated template branch accepts validated native cached RGBA8 without original PNG")
	_expect(Family.source_check(cached_path,byte_sha,str(canonical.sha256),cached,false),"missing_source","Development refuses native cached texture when original PNG is absent")
	_expect(Family.source_check(cached_path,byte_sha,"",cached,true),"invalid_source_pixel_hash","Missing pixel provenance also fails in simulated template branch")
	_expect(Family.source_check(cached_path,byte_sha,"0".repeat(64),cached,true),"source_pixel_hash_mismatch","Wrong native pixel digest fails without original PNG")
	observations.append({"case":"native_cached_texture_without_original","actual_template_feature":OS.has_feature("template"),"simulated_template_mode":true,"resource_class":cached.get_class(),"result":simulated,"limit":"Native ResourceLoader cache and isolated mode-branch simulation only. No PCK/remap, template executable, export or platform certification."})
	original.take_over_path(original_resource_path)
	_check(original.resource_path==original_resource_path,"Native imported resource logical path is restored after cache simulation")
	_check(original.get_image().get_data()==native_image_before,"Native cache simulation leaves imported pixels unchanged")

	var approved:=_approved(raw)
	_check(Family.publication_gate(approved,Callable(self,"_texture")).valid,"Complete declared-approved synthetic family passes structural gate only")
	var absent_index:=approved.duplicate(true);absent_index.erase("source_pixel_hashes")
	_check(not Family.publication_gate(absent_index,Callable(self,"_texture")).valid,"Missing pixel index blocks publication of the whole family")
	var one_missing:=approved.duplicate(true);one_missing.source_pixel_hashes.erase(Fixture.TOOL)
	_check(not Family.publication_gate(one_missing,Callable(self,"_texture")).valid,"One missing pixel entry blocks the whole family")
	var one_changed:=approved.duplicate(true);one_changed.source_pixel_hashes[Fixture.TOOL]="0".repeat(64)
	var refused:=Family.new()
	_check(not refused.configure_family(one_changed,Callable(self,"_texture"),true).valid,"One corrupted native pixel digest refuses atomic configuration")
	_check(refused.family_snapshot().is_empty(),"Failed source gate installs no partial family")
	var outside:=approved.duplicate(true);outside.source_pixel_hashes[synthetic_path]=expected
	_check(not Family.publication_gate(outside,Callable(self,"_texture")).valid,"Extra pixel index entry cannot hide a disconnected source")
	var resolver_counts: Dictionary={}
	var counted_resolver: Callable=func(path: String) -> Texture2D:
		resolver_counts[path]=int(resolver_counts.get(path,0))+1
		return _texture(path)
	var once:=Family.new()
	_check(once.configure_family(raw,counted_resolver).valid,"Complete native texture family configures once for all32 direction/tier combinations")
	for path: String in raw.source_hashes:
		_check(resolver_counts.get(path,0)==1,"Every distinct native texture is resolved once before installing full family: "+path)
	var snap:=once.family_snapshot();snap.source_pixel_hashes.clear()
	_check(once.family_snapshot().source_pixel_hashes==raw.source_pixel_hashes,"Pixel index snapshots have no mutable outward alias")
	_finish(before)

func _finish(before: Dictionary) -> void:
	var after:=_source_hashes()
	_check(before==after,"Runtime, helper, fixture, configuration and original PNGs remain byte-identical")
	var report: Dictionary={"scope":"Native ResourceLoader imports and cache with canonical RGBA8 alpha-zero-only RGB normalization; isolated template-mode branch simulation with actual editor features unchanged. No exported PCK/remap/template executable/platform or artistic certification.","checks":checks,"failures":failures,"actual_template_feature":OS.has_feature("template"),"template_branch_simulated":true,"normalization":"rgba8_zero_rgb_only_when_alpha_zero","observations":observations,"sources_before":before,"sources_after":after,"hashes_stable":before==after}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write source-integrity report")
	held_resources.clear()
	print("%s: %d mining-family source-integrity checks; %d failures; simulated template branch, no export"%["PASS" if failures.is_empty() else "FAIL",checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
