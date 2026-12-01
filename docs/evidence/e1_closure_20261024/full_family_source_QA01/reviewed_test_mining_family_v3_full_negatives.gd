extends "res://tests/test_mining_family_v3.gd"
## FULL-specific contract negatives. Requires a real32-pair baseline FIRST.
## Test-only authority/review/byte-gate JSONs are written only in fresh test-results
## to reach each intended guard, never used as production/artistic approval.
var baseline: Dictionary={}
var case_results: Array[Dictionary]=[]
var json_sequence:=0

func _write_test_json(value: Dictionary,label: String) -> Dictionary:
	var target:=output+"/TEST_ONLY_%03d_"%json_sequence+label+".json";json_sequence+=1
	var file:=FileAccess.open(target,FileAccess.WRITE)
	if file==null:return {}
	file.store_string(JSON.stringify(value,"",true,true));file.close()
	return {"path":target,"sha256":FileAccess.get_sha256(target)}

func _wrap_negative(raw: Dictionary,label: String,gate_patch: Dictionary={}) -> Dictionary:
	var payload: Dictionary=raw.duplicate(true);payload.erase("authority");payload.erase("family_gate")
	var authority_ref: Dictionary=_write_test_json(payload,label+"_authority")
	# Validate the actual serialized authority, including JSON's numeric roundtrip.
	# The mutation remains in that payload; the reader's exact guards stay intact.
	var tested: Dictionary=read(str(authority_ref.path))
	tested["authority"]=authority_ref
	var gate: Dictionary=read(baseline.family_gate.path)
	gate.schema="mining_family_review_gate_v3";gate.family_id=tested.family_id
	gate.authority_sha256=tested.authority.sha256;gate.available_pairs=tested.available_pairs.duplicate()
	gate.approved_for_full_family_review=true;gate.approved_complete_family=false;gate.publication_ready=false
	gate.TEST_ONLY=true;gate.purpose="Negative-test envelope only; not a real family/art/publication gate."
	for key: String in gate_patch:gate[key]=gate_patch[key]
	tested["family_gate"]=_write_test_json(gate,label+"_review_gate")
	return tested

func _expect(raw: Dictionary,label: String,reason: String,gate_patch: Dictionary={},publication_check: bool=false) -> void:
	var wrapped: Dictionary=_wrap_negative(raw,label,gate_patch)
	# Fail before testing the reader if our synthetic envelope is not plain JSON
	# or its payload diverges from the actual serialized authority.
	var authority_payload: Dictionary=wrapped.duplicate(true)
	authority_payload.erase("authority");authority_payload.erase("family_gate")
	var context_ok: bool=V3._json_values(wrapped) and V3._json_equal(authority_payload,read(str(wrapped["authority"]["path"])))
	check(context_ok,label+": TEST_ONLY envelope has String keys and exact serialized authority")
	if not context_ok:return
	var result: Dictionary=V3.publication_gate_v3(wrapped,Callable(self,"texture")) if publication_check else V3.validate_profile_v3(wrapped,Callable(self,"texture"))
	var exact: bool=not result.valid and str(result.reason_code)==reason
	check(exact,label+": exact guard "+reason+", actual="+str(result.reason_code))
	case_results.append({"case":label,"expected_reason_code":reason,"actual_reason_code":str(result.reason_code),"valid":result.valid,"exact_expected_guard":exact,"authority":wrapped.authority,"TEST_ONLY_review_gate":wrapped.family_gate})

func _patch_bytes_allowlist(raw: Dictionary,pair: String,mode: String="replace") -> void:
	var record: Dictionary=raw.materials[pair];var gate: Dictionary=read(record.bytes_gate.path)
	var wanted: Dictionary=baseline.materials[pair].source
	var kept: Array=[]
	for value: Dictionary in gate.allowed_sources:
		if V3._json_equal(value,wanted):
			if mode=="replace":kept.append(record.source.duplicate(true))
		else:kept.append(value.duplicate(true))
	gate.allowed_sources=kept;gate.TEST_ONLY=true
	gate.purpose="Negative-test byte-envelope mutation only, no source/art approval."
	if mode=="disabled":gate.approved_for_diagnostic_body_composition=false
	record.bytes_gate=_write_test_json(gate,"material_bytes_mutation")

func _patch_native(raw: Dictionary,pair: String,mode: String) -> void:
	var record: Dictionary=raw.materials[pair];var contract: Dictionary=read(record.native_contract.path)
	contract.TEST_ONLY=true;contract.purpose="Negative-test native-contract mutation, not a real production receipt."
	if mode=="wrong_direction":contract.direction="down"
	else:
		var keys: Array=[]
		for original: Dictionary in contract["keys"]:
			var value: Dictionary=original.duplicate(true)
			var selected: bool=value.get("tier")==record.tier and value.get("native_view_id")==record.native_view_id and value.get("key")==2
			if selected and mode=="missing_key":continue
			if selected and mode=="body":value.body_frame_literal.tool.rotation+=.1
			if selected and mode=="primary":value.starter_equipment_literal.grip_primary[0]+=1
			keys.append(value)
		contract["keys"]=keys
	record.native_contract=_write_test_json(contract,"native_contract_mutation")

func _prune_unused_sources(raw: Dictionary) -> void:
	var used: Dictionary={}
	for entry: Dictionary in raw.directions.values():
		for frame: Dictionary in entry.clip.frames:
			for layer: Dictionary in frame.layers:used[str(layer.path)]=true
	for tier: Dictionary in raw.equipment.values():
		for view: Dictionary in tier.values():used[str(view.path)]=true
	for source: String in raw.source_hashes.keys():
		if not used.has(source):raw.source_hashes.erase(source);raw.source_pixel_hashes.erase(source)

func _run() -> void:
	var options: Dictionary={}
	for arg: String in OS.get_cmdline_user_args():
		var key:=arg.get_slice("=",0)
		if not "="in arg or key not in ["--profile","--profile-sha","--evidence-root"] or options.has(key):printerr("Explicit full profile/pin/fresh output required");quit(2);return
		options[key]=arg.substr(key.length()+1)
	if options.size()!=3:printerr("Full32 baseline required; no synthetic tier filling");quit(2);return
	path=options["--profile"];digest=options["--profile-sha"];output=options["--evidence-root"]
	if not output.begins_with("res://test-results/") or output.trim_prefix("res://test-results/").is_empty() or ".."in output or "\\"in output or DirAccess.dir_exists_absolute(output) or FileAccess.file_exists(output):printerr("Fresh bounded test output required");quit(2);return
	baseline=read(path)
	var positive: Dictionary=V3.load_collection(path,digest,Callable(self,"texture"),true)
	check(positive.valid and positive.get("pair_count")==32,"Real pinned full32 baseline must pass BEFORE negative envelopes exist")
	if not positive.valid or positive.get("pair_count")!=32:printerr(str(positive));quit(1);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var pair:="right/copper";var other:="right/iron"
	var first_id: String=baseline.directions.right.clip.frames[0].tool.view_id
	var last_id: String=baseline.directions.right.clip.frames[4].tool.view_id
	var source: String=baseline.materials[pair].source.PNG_path
	var working: Dictionary
	# Missing sets/keys target map guards, not stale authority/family gates.
	working=baseline.duplicate(true);working.equipment.copper.erase(first_id);_expect(working,"missing_equipment_view","missing_direction_tier_key")
	working=baseline.duplicate(true);working.equipment.erase("iron");_expect(working,"missing_tier_map","missing_equipment_tier")
	working=baseline.duplicate(true);working.materials.erase(pair);_expect(working,"missing_material_record","material_record_required")
	working=baseline.duplicate(true);working.materials[pair].source["keys"].pop_back();_patch_bytes_allowlist(working,pair);_expect(working,"missing_source_key","material_layout_mismatch")
	working=baseline.duplicate(true);_patch_native(working,pair,"missing_key");_expect(working,"missing_native_key","native_key_body_mismatch")
	working=baseline.duplicate(true);working.available_pairs.erase(pair);working.materials.erase(pair)
	for frame: Dictionary in working.directions.right.clip.frames:working.equipment.copper.erase(str(frame.tool.view_id))
	_prune_unused_sources(working);_expect(working,"missing_complete_pair","incomplete_family")
	# Tier/body/source provenance cannot migrate into a different binding.
	working=baseline.duplicate(true);working.materials[pair].tier="lunar";_expect(working,"wrong_record_tier","material_pair_identity_mismatch")
	working=baseline.duplicate(true);working.materials[pair].source.body_fixture_sha256="0".repeat(64);_expect(working,"wrong_material_fixture","material_body_binding_mismatch")
	working=baseline.duplicate(true);working.materials[pair].source.body_dataset_id=working.materials[pair].source.material_dataset_id;_expect(working,"wrong_body_dataset","material_body_binding_mismatch")
	working=baseline.duplicate(true);working.source_hashes[source]="0".repeat(64);_expect(working,"wrong_source_index_hash","source_index_mismatch")
	working=baseline.duplicate(true);working.equipment.copper[first_id].path=working.materials[other].source.PNG_path;_expect(working,"wrong_equipment_source","literal_equipment_geometry_mismatch:"+pair)
	working=baseline.duplicate(true);working.materials[pair].source.PNG_sha256="0".repeat(64);working.source_hashes[source]="0".repeat(64);_patch_bytes_allowlist(working,pair);_expect(working,"wrong_actual_PNG_byte_hash","source_hash_mismatch:"+source)
	for field: String in ["rect","grip_primary","grip_secondary","working_edge"]:
		working=baseline.duplicate(true);working.equipment.copper[first_id][field][0]+=1;_expect(working,"wrong_"+field,"literal_equipment_geometry_mismatch:"+pair)
	working=baseline.duplicate(true);working.equipment.copper[first_id].segments[0].depth_offset+=1;_expect(working,"wrong_segments","literal_equipment_geometry_mismatch:"+pair)
	working=baseline.duplicate(true);working.equipment.copper[first_id].dataset_id=working.materials[pair].source.material_dataset_id;_expect(working,"material_dataset_in_compositor","literal_equipment_geometry_mismatch:"+pair)
	working=baseline.duplicate(true);working.equipment.copper[last_id].id=working.equipment.copper[first_id].id;_expect(working,"equipment_id_collision","invalid_or_colliding_equipment_id")
	working=baseline.duplicate(true);working.directions.right.contact_seconds+=.001;_expect(working,"wrong_direction_contact_clock","literal_body_clock_mismatch:right")
	working=baseline.duplicate(true);working.directions.right.clip.frames[2].start_phase+=.001;_expect(working,"wrong_key_phase","literal_body_clock_mismatch:right")
	# Anti-alias checks have their own early reasons before physical hash checks.
	working=baseline.duplicate(true)
	var starter_path: String=working.equipment.starter[first_id].path
	working.materials[pair].source.PNG_path=starter_path;working.materials[pair].source.PNG_sha256=working.source_hashes[starter_path]
	_patch_bytes_allowlist(working,pair);_expect(working,"starter_masquerading_upgrade","starter_alias_for_upgrade")
	working=baseline.duplicate(true);working.source_pixel_hashes[working.materials[other].source.PNG_path]=working.source_pixel_hashes[source];_expect(working,"duplicate_tier_pixels","duplicate_tier_pixels")
	# Actual metadata pins and exact allowlists/native contracts are independent.
	working=baseline.duplicate(true);working.materials[pair].bytes_gate.sha256="0".repeat(64);_expect(working,"wrong_bytes_gate_pin","material_evidence_pin_mismatch")
	working=baseline.duplicate(true);working.materials[pair].native_contract.sha256="0".repeat(64);_expect(working,"wrong_native_contract_pin","material_evidence_pin_mismatch")
	working=baseline.duplicate(true);_patch_bytes_allowlist(working,pair,"disabled");_expect(working,"disabled_bytes_gate","material_bytes_gate_required")
	working=baseline.duplicate(true);_patch_bytes_allowlist(working,pair,"remove");_expect(working,"source_absent_allowlist","material_not_exactly_allowed")
	working=baseline.duplicate(true);_patch_native(working,pair,"wrong_direction");_expect(working,"native_wrong_direction","native_contract_body_mismatch")
	working=baseline.duplicate(true);_patch_native(working,pair,"body");_expect(working,"native_wrong_body_frame","native_key_body_mismatch")
	working=baseline.duplicate(true);_patch_native(working,pair,"primary");_expect(working,"native_wrong_primary","native_key_geometry_mismatch:grip_primary")
	working=baseline.duplicate(true);working.materials[pair].source.canvas[0]=40;_patch_bytes_allowlist(working,pair);_expect(working,"crop_sized_canvas","material_crop_outside_declared_canvas")
	working=baseline.duplicate(true);working.materials[pair].source.canvas[0]+=40;_patch_bytes_allowlist(working,pair);_expect(working,"wrong_full_texture_canvas","material_full_canvas_texture_mismatch")
	working=baseline.duplicate(true);_expect(working,"disabled_full_review_gate","full_family_review_gate_mismatch",{"approved_for_full_family_review":false})
	working=baseline.duplicate(true);_expect(working,"TEST_ONLY_envelope_not_publishable","complete_family_publication_gate_required",{},true)
	check(FileAccess.get_sha256(path)==digest,"Real profile bytes remained intact")
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"Full32 real baseline plus explicit negative-only synthetic metadata envelopes. No real approval, engine image, source mutation or publication.","baseline_profile":path,"baseline_sha256":digest,"baseline_pairs":32,"checks":checks,"failures":failures,"cases":case_results,"TEST_ONLY_synthetic_metadata":true,"source_PNGs_modified":false,"publication":false},"\t"));file.close()
	print("V3 FULL NEGATIVES | cases="+str(case_results.size())+" | checks="+str(checks)+" | failures="+str(failures.size()));quit(0 if failures.is_empty()else 1)
