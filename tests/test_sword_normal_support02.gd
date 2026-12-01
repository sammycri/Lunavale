extends SceneTree
## Source/geometry parity for the disabled production-support proposal only.
const Normal = preload("res://scripts/sword_action_family02.gd")
const OldE = preload("res://scripts/review/sword_e_material_source02.gd")
const OldS = preload("res://scripts/review/sword_s_material_source01.gd")
const OldArc = preload("res://scripts/review/sword_own_arc6_source03.gd")
const EastContact = preload("res://scripts/review/melee_contact_e05.gd")
const OtherContact = preload("res://scripts/review/melee_contact_s_arc6_01.gd")
const PROFILE := "res://assets/art/rigid_actions_v1/sword/profile_candidate01.json"
const FREEZE := "res://docs/evidence/e1_sword_normal_support_20261111/source_freeze02.json"

var checks := 0
var failures: Array[String] = []
var output := ""
var pose_comparisons := 0
var contact_comparisons := 0

func _initialize() -> void:
	run.call_deferred()

func check(value: bool, label: String) -> bool:
	checks += 1
	if not value:
		failures.append(label)
		push_error(label)
	return value

func imported(path: String) -> Texture2D:
	return ResourceLoader.load(path) as Texture2D

func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():
			output=arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or output.contains(char(92)) or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:
		quit(2)
		return
	var pins: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE)).pins
	for path: String in pins:
		check(FileAccess.get_sha256(path)==pins[path],"Pinned input "+path)
	if not failures.is_empty():
		finish()
		return
	var resolver := Callable(self,"imported")
	var disabled := Normal.load_production(resolver)
	check(not disabled.selected and disabled.success and disabled.reason_code=="not_selected","No production pointer or activation")
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	var family: RefCounted = Normal.new()
	var e: RefCounted = OldE.new()
	var s: RefCounted = OldS.new()
	var arc: RefCounted = OldArc.new()
	if not check(family.configure(raw,resolver) and e.valid and s.valid and arc.valid,"All normal candidate and accepted source readers load: "+family.error):
		finish()
		return
	check(family.textures.size()==380 and family.clips.size()==8 and family.shapes.size()==8,"Exact sealed 380 texture cache, eight profiles")
	var identity: Dictionary = {}
	for path: String in family.textures:
		identity[path]=family.texture(path).get_instance_id()
	for view: String in Normal.VIEWS:
		for tier: int in range(4):
			for feet: Vector2 in [Vector2(48,80),Vector2(215.125,330.375),Vector2(-811.25,1532.125)]:
				for ms: int in Normal.STARTS:
					for offset: float in [-0.000001,0.0,0.000001]:
						var elapsed: float = float(ms)/1000.0+offset
						var prior: Dictionary = {}
						match view:
							"right": prior=e.prepare_tier(elapsed,feet,tier,47.0)
							"down": prior=s.prepare_tier(elapsed,feet,tier,47.0)
							_: prior=arc.prepare(view,elapsed,feet,tier,47.0)
						var current: Dictionary = family.prepare(view,elapsed,feet,47.0,tier)
						var label := "%s %d %s %.6f" % [view,tier,feet,elapsed]
						check(prior.valid and current.valid,"Exact source usable "+label)
						for field: String in ["frame","commands","working_edge","contact_expected","contact_error","primary_error","secondary_error","scale"]:
							check(current.get(field)==prior.get(field),"Exact visual "+field+" "+label)
						pose_comparisons+=1
			var profile: Dictionary = family.capture(view,tier)
			var expected: Dictionary = EastContact.capture(view,tier) if view=="right" else OtherContact.capture(view,tier)
			check(profile==expected,"Exact captured directional/material identity")
			for origin: Vector2 in [Vector2.ZERO,Vector2(688.125,576.375),Vector2(-811.25,1532.125)]:
				for species: String in ["slime","bat","machine","guardian"]:
					for delta: Vector2 in [Vector2(0,23),Vector2(0,-24),Vector2(24,0),Vector2(-24,0),Vector2(31.40625,0),Vector2(32,32)]:
						var feet := origin+delta
						var prior: Dictionary = EastContact.evaluate(expected,origin,species,feet) if view=="right" else OtherContact.evaluate(expected,origin,species,feet)
						check(family.evaluate(profile,origin,species,feet)==prior,"Exact accepted world F32/F64 contact and witness")
						contact_comparisons+=1
	for path: String in identity:
		check(family.texture(path).get_instance_id()==identity[path],"No per-sample texture reload")
	check(family.capture("unavailable",0).is_empty() and family.capture("up",4).is_empty(),"Invalid direction/material never selected")
	var partial: Dictionary = raw.duplicate(true)
	partial.clips.erase("up")
	var rejected: RefCounted = Normal.new()
	check(not rejected.configure(partial,resolver) and rejected.textures.is_empty(),"Partial family refused atomically")
	var wrong_rect: Dictionary = raw.duplicate(true)
	wrong_rect.clips.left.rows[4].gear.rect=[0,0,39,40]
	check(not rejected.configure(wrong_rect,resolver) and rejected.clips.is_empty(),"Corrupt projection refuses whole family")
	var bad_pointer: String = output+"/pointer_to_candidate.json"
	var file := FileAccess.open(bad_pointer,FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema":"lv_sword_publication01","status":"approved","profile":PROFILE,"profile_sha256":FileAccess.get_sha256(PROFILE)}))
	file.close()
	var candidate := Normal.read_publication(bad_pointer,resolver)
	check(candidate.selected and not candidate.success and candidate.reason_code=="unapproved_profile","Pointer cannot publish an unapproved source")
	for path: String in pins:
		check(FileAccess.get_sha256(path)==pins[path],"Sources stable "+path)
	finish()

func finish() -> void:
	var report := FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	report.store_string(JSON.stringify({
		"schema":"lv_sword_normal_disabled_support_bridge02","checks":checks,"failures":failures,
		"poses":pose_comparisons,"contact_evaluations":contact_comparisons,"Main_patch_applied":false,
		"normal_publication":false,
	},"\t"))
	report.close()
	print("Sword support bridge: %d checks / %d failures / %d poses / %d contacts" % [checks,failures.size(),pose_comparisons,contact_comparisons])
	quit(0 if failures.is_empty() else 1)

