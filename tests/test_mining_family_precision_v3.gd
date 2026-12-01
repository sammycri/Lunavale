extends SceneTree
## Quantization regression over every key/view/tier, independent of any target.
const Family=preload("res://scripts/review/mining_family.gd")
const FamilyV3=preload("res://scripts/review/mining_family_v3.gd")
const Fixture=preload("res://tests/mining_family_fixture.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Publication=preload("res://scripts/mining_family_catalog.gd")
var checks:=0
var failed_checks:=0
var failures: Array[String]=[]
var worst: Array[Dictionary]=[]
var textures: Dictionary={}
var profile_path:=""
var output_root:="res://test-results/mining_family_precision"
func _initialize() -> void: _run.call_deferred()
func _texture(path: String) -> Texture2D:
	if not textures.has(path): textures[path]=load(path)
	return textures[path] as Texture2D
func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		failed_checks+=1
		if failures.size()<50: failures.append(message);push_error(message)
func _fractions(body_offset: float, tool_offset: float) -> Array[float]:
	var values: Array[float]=[]
	for n: int in range(16): values.append(float(n)/16.0)
	# Probe either side of both independent rounding thresholds. These are fixed
	# test positions; no renderer/body/tool origin is corrected to pass them.
	for offset: float in [body_offset,tool_offset]:
		var boundary: float=fposmod(0.5-offset,1.0)
		for delta: float in [-0.001,0.0,0.001]:
			var value: float=fposmod(boundary+delta,1.0)
			if value not in values: values.append(value)
	return values
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--family-profile="): profile_path=arg.trim_prefix("--family-profile=")
		if arg.begins_with("--evidence-root="): output_root=arg.trim_prefix("--evidence-root=")
	var raw: Dictionary=Fixture.build()
	var source_mode:="synthetic logical fixture"
	if not profile_path.is_empty():
		raw=JSON.parse_string(FileAccess.get_file_as_string(profile_path));source_mode="explicit real candidate"
	else:
		var published:=Publication.load_production(_texture)
		_check(published.valid,"Production pointer remains valid before precision gate")
		if not published.valid: quit(1);return
		if published.enabled:
			raw=published.family.family_snapshot();source_mode="actual approved normal family";profile_path=published.profile_path
	var validity: Dictionary={"valid":false,"reason_code":"unsupported_precision_reader"}
	if raw.get("schema_version")==1 and not raw.has("reader_id"):
		validity=Family.validate_profile(raw,_texture)
	elif raw.get("schema_version")==3 and raw.get("schema")=="mining_family_sources_v3" and raw.get("reader_id")=="mining_family_v3":
		var approved_family:=FamilyV3.new()
		validity=approved_family.configure_family(raw,_texture,true)
	_check(validity.valid,"Complete source family validates before precision: "+str(validity.reason_code))
	if not validity.valid: quit(1);return
	var before: Dictionary={}
	for path: String in raw.source_hashes: before[path]=FileAccess.get_sha256(path)
	var total:=0
	for direction: String in Family.DIRECTIONS:
		var clip: Dictionary=raw.directions[direction].clip
		for tier: String in Family.TIERS:
			for key: int in range(5):
				var sample:=Semantic.decode_sample("hero","pickaxe",direction,float(clip.frames[key].start_phase),clip)
				var equipment:=Semantic.decode_equipment(raw.equipment[tier][str(sample.tool.view_id)])
				var row: Dictionary={"direction":direction,"tier":tier,"key":key,"primary_max":0.0,"active_secondary_max":0.0,"samples":0,"failed_by_height":{},"first_failure_by_height":{}}
				for height: float in [47.0,56.0]:
					var factor: float=height/56.0
					var xs:=_fractions(-float(sample.pivot.x)*factor,(float(sample.tool.origin.x)-float(sample.pivot.x))*factor)
					var ys:=_fractions(-float(sample.pivot.y)*factor,(float(sample.tool.origin.y)-float(sample.pivot.y))*factor)
					for base: Vector2 in [Vector2(16,16),Vector2(800,688)]:
						for x: float in xs:
							for y: float in ys:
								var feet:=base+Vector2(x,y)
								var prepared:=Renderer.prepare(sample,equipment,feet,height)
								_check(prepared.valid,"Fixed grip fails at "+direction+":"+tier+":"+str(key)+" feet="+str(feet)+" height="+str(height)+":"+str(prepared.get("reason_code","")))
								if not prepared.valid:
									var label: String=str(height)
									row.failed_by_height[label]=int(row.failed_by_height.get(label,0))+1
									if not row.first_failure_by_height.has(label): row.first_failure_by_height[label]={"feet":[feet.x,feet.y],"reason":prepared.get("reason_code","")}
								row.samples+=1;total+=1
								if prepared.valid:
									row.primary_max=maxf(float(row.primary_max),float(prepared.primary_error))
									if sample.sockets.secondary_active and sample.tool.visible: row.active_secondary_max=maxf(float(row.active_secondary_max),float(prepared.secondary_error))
				worst.append(row)
	var after: Dictionary={}
	for path: String in raw.source_hashes: after[path]=FileAccess.get_sha256(path)
	_check(before==after,"Precision sweep preserves literal sources")
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify({"checks":checks,"failed_checks":failed_checks,"failures":failures,"preparations":total,"source_mode":source_mode,"profile_path":profile_path,"worst_by_key_tier":worst,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"scope":"Every key in8views x4tiers at47/56,16x16fraction grid plus both sides/exact body/tool rounding thresholds, near-origin and ordinary positive world origins. Fixed source palms/tool/canvas; no target fitting, tolerance change or visual approval. Hidden/inactive grips remain diagnostic. At most50failed examples are printed/stored; failed_checks counts all failures."},"\t"));file.close()
	print("%s: %d precision checks; %d preparations; %d failures; %s"%["PASS" if failed_checks==0 else "FAIL",checks,total,failed_checks,source_mode])
	quit(0 if failed_checks==0 else 1)
