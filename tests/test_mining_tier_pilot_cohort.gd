extends SceneTree
## CPU-only reader/overlay equivalence against historical GPU02 metadata.
const Source=preload("res://tests/mining_tier_pilot_review_source.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
var passed:=0
var failed:=0
var results: Array[Dictionary]=[]
var folder: String
var manifest: Dictionary
var cohort: Dictionary

func _initialize() -> void:call_deferred("run")

func run() -> void:
	var options: Dictionary={}
	for arg: String in OS.get_cmdline_user_args():
		var name:=arg.get_slice("=",0)
		if not "=" in arg or name not in ["--manifest","--manifest-sha","--baseline","--baseline-sha","--output"] or options.has(name):push_error("Explicit unique cohort test options required.");quit(1);return
		options[name]=arg.substr(name.length()+1)
	if options.size()!=5:push_error("Five explicit cohort test options required.");quit(1);return
	folder=str(options["--output"])
	if not folder.begins_with("res://test-results/") or folder.trim_prefix("res://test-results/").is_empty() or ".." in folder or "\\" in folder or DirAccess.dir_exists_absolute(folder) or FileAccess.file_exists(folder):push_error("New bounded test output required.");quit(1);return
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:quit(1);return
	var loaded:=Source.read(str(options["--manifest"]),str(options["--manifest-sha"]))
	check("control_valid",loaded.get("valid",false),loaded.get("reason_code",""))
	if not loaded.get("valid",false):finish();return
	manifest=JSON.parse_string(FileAccess.get_file_as_string(str(options["--manifest"])))
	cohort=JSON.parse_string(FileAccess.get_file_as_string(str(manifest.cohort_ref.path)))
	if FileAccess.get_sha256(str(options["--baseline"]))!=str(options["--baseline-sha"]):check("baseline_pin",false);finish();return
	var old: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(options["--baseline"])))
	if not old is Dictionary or old.get("schema")!="mining_tier_pilot_composition01" or not old.get("panels") is Array or old.panels.size()!=12:check("historical_baseline",false);finish();return
	check("twelve_entries",loaded.entries.size()==12)
	for index: int in range(12):
		var entry: Dictionary=loaded.entries[index];var row: Dictionary=old.panels[index]
		check("panel_identity_%d"%index,entry.direction==row.direction and entry.tier==row.tier and entry.body_dataset_id==row.body_dataset_id and entry.material_dataset_id==row.material_dataset_id)
		check("body_source_%d"%index,FileAccess.get_sha256(str(row.body_fixture))==row.body_fixture_sha256 and Source._same(entry.fixture,JSON.parse_string(FileAccess.get_file_as_string(str(row.body_fixture)))))
		for key: int in range(5):
			var expected:=Semantic.decode_equipment(row["keys"][key].equipment)
			check("equipment_literal_%d_%d"%[index,key],Source._same(entry.equipment_by_key[key],expected))
			var actual_draw:=Renderer.prepare(entry.samples[key],entry.equipment_by_key[key],Vector2(800.47,688.47),47.0)
			var expected_draw:=Renderer.prepare(entry.samples[key],expected,Vector2(800.47,688.47),47.0)
			check("same_composition_%d_%d"%[index,key],actual_draw.get("valid",false) and Source._same(actual_draw,expected_draw))
	# Mutate only new metadata copies, never PNGs or frozen contracts/gates.
	var c: Dictionary=cohort.duplicate(true);c.materials.pop_back();negative("missing_pair",c,"three_bodies_nine_materials_required")
	c=cohort.duplicate(true);c.materials[1]=c.materials[0].duplicate(true);negative("duplicate_pair",c,"unique_direction_tier_required")
	c=cohort.duplicate(true);c.materials[0].tier="starter";negative("no_starter_fallback",c,"unique_direction_tier_required")
	c=cohort.duplicate(true);c.materials[0].revision=1.5;negative("fractional_revision",c,"material_body_or_revision")
	c=cohort.duplicate(true);c.materials[0].revision=true;negative("bool_not_revision",c,"material_body_or_revision")
	c=cohort.duplicate(true);c.materials[0].revision=2;negative("revision2_cannot_use_legacy_gate",c,"material_gate_scope_or_bytes")
	c=cohort.duplicate(true);c.materials[0].body_ref="body_up";negative("cross_direction_body",c,"material_body_or_revision")
	c=cohort.duplicate(true);c.materials[0].refs.contract=c.materials[3].refs.contract.duplicate();negative("cross_direction_contract",c,"native_contract_binding")
	c=cohort.duplicate(true);c.materials[0].native_view_id=c.materials[1].native_view_id;negative("cross_tier_witness",c,"native_witness_binding")
	c=cohort.duplicate(true);c.materials[0].png_sha256="0".repeat(64);negative("wrong_png_sha",c,"material_png_pin_or_member")
	c=cohort.duplicate(true);c.materials[0].keys.pop_back();negative("missing_key",c,"material_refs_keys_canvas")
	c=cohort.duplicate(true);c.materials[0].keys[0].view_id="north_load";negative("cross_view_binding",c,"explicit_unique_key_binding")
	c=cohort.duplicate(true);c.materials[1].keys[0].equipment_id=c.materials[0].keys[0].equipment_id;negative("duplicate_equipment_id",c,"explicit_unique_key_binding")
	c=cohort.duplicate(true);c.materials[0].rect=[0,0,40,56];negative("no_geometry_override",c,"material_record_fields")
	c=cohort.duplicate(true);c.materials[6].canvas=[200,56];negative("north_canvas_literal",c,"material_canvas")
	c=cohort.duplicate(true);c.materials[0].refs.gate.sha256="0".repeat(64);negative("gate_sha",c,"material_reference_pin:gate")
	c=cohort.duplicate(true);c.materials[0].material_dataset_id=c.body_refs[0].body_dataset_id;negative("material_is_not_body_dataset",c,"separate_material_identity_required")
	check("numeric_integral_float_equivalence",Source._same([1.0,2.0],[1,2]) and not Source._integer(1.1) and not Source._integer(true) and not Source._same(true,1) and not Source._same(0.1,0.1000001))
	for path: String in loaded.frozen:check("source_stable:"+path,FileAccess.get_sha256(path)==loaded.frozen[path])
	finish()

func negative(name: String,data: Dictionary,reason: String) -> void:
	var cohort_path:=folder+"/"+name+"_cohort.json"
	write(cohort_path,data)
	var trial: Dictionary=manifest.duplicate(true)
	trial.cohort_ref={"path":cohort_path,"sha256":FileAccess.get_sha256(cohort_path)}
	var manifest_path:=folder+"/"+name+"_manifest.json"
	write(manifest_path,trial)
	var result:=Source.read(manifest_path,FileAccess.get_sha256(manifest_path))
	check(name,result.get("valid")==false and result.get("reason_code")==reason and not result.has("entries"),result.get("reason_code",""))

func write(path: String,value: Dictionary) -> void:
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if file==null:check("write:"+path,false);return
	file.store_string(JSON.stringify(value,"\t",true,true)+"\n");file.close()

func check(name: String,ok: bool,detail: Variant="") -> void:
	if ok:passed+=1
	else:failed+=1
	results.append({"name":name,"passed":ok,"detail":detail})

func finish() -> void:
	write(folder+"/result.json",{"schema":"mining_tier_pilot_cohort_reader_test01","passed":passed,"failed":failed,"checks":results,"GPU_executed":false,"material_identity_final":false,"tier_expansion":false,"publication":false,"future_bytes_gate_positive_tested":false})
	print("COHORT CONTROL TEST | passed="+str(passed)+" | failed="+str(failed));quit(0 if failed==0 else 1)
