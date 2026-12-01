extends SceneTree
## Geometry screen only. Historical serialized positions are fixtures here,
## never a claim of a new input route, LOS, effects, body animation or publication.
const Geometry=preload("res://scripts/resource_geometry.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const BASE="res://assets/art/action_v5/pickaxe_east/body_keyposes02/short_active_feasibility01/"
const FIXTURE="res://assets/art/action_v5/pickaxe_east/body_keyposes02/main_holds01/fixture.json"
const METADATA={
	"stone":"res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot02/geometry_candidates/stone_01.json",
	"copper":"res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/candidate_geometry.json",
	"iron":"res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot03b/geometry_candidate/candidate_geometry.json",
	"crystal":"res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot04b/geometry_candidate/candidate_geometry.json"}

func _initialize() -> void: _run.call_deferred()
func _v(value: Array) -> Vector2: return Vector2(value[0],value[1])

func _profile(fixture: Dictionary) -> Dictionary:
	var clip: Dictionary=fixture.actors.hero.families.pickaxe.directions.right
	var equipment: Dictionary=fixture.equipment.pickaxe.starter.carry_whole
	var keys: Array[Dictionary]=[]
	var phases: Array[float]=[0.0,0.2,0.4,0.7]
	for index: int in 4:
		var tool: Dictionary=clip.frames[index].tool
		var edge: Vector2=(_v(tool.origin)-_v(clip.pivot)+(_v(equipment.working_edge)-_v(equipment.grip_primary)).rotated(float(tool.rotation)))*Stroke.SCALE
		keys.append({"phase":phases[index],"tip":edge,"rotation":float(tool.rotation)})
	return {"schema_version":1,"revision":"E_keyposes02_short_active_SCREEN_ONLY","duration":0.42,"directions":{"0":{"active_from":0.4,"active_to":0.7,"keys":keys,"tool":{"path":equipment.path,"canvas":Vector2(equipment.rect[2],equipment.rect[3]),"grip_primary":_v(equipment.grip_primary),"grip_secondary":_v(equipment.grip_secondary),"working_edge":_v(equipment.working_edge)}}}}

func _sources() -> Dictionary:
	var result: Dictionary={}
	var paths: Array[String]=[BASE+"screen.gd",BASE+"historical_positions.json",FIXTURE,"res://scripts/resource_geometry.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd"]
	for path: String in METADATA.values(): paths.append(path)
	for path: String in paths:
		assert(FileAccess.file_exists(path),"Missing screen source: "+path)
		result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	var out:=BASE+"result01.json"
	if FileAccess.file_exists(out): push_error("Refusing to overwrite an earlier screen");quit(1);return
	var profiles: Dictionary={}
	for kind: String in METADATA: profiles[kind]=JSON.parse_string(FileAccess.get_file_as_string(METADATA[kind]))
	var installed:=Geometry.configure_profiles(profiles)
	if not installed.valid: push_error("Invalid candidate mineral profiles");quit(1);return
	var before:=_sources()
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var profile:=_profile(fixture)
	var source: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+"historical_positions.json"))
	var observations: Array[Dictionary]=[]
	var mismatches: Array[Dictionary]=[]
	var hits:=0
	for case: Dictionary in source.cases:
		var origin:=_v(case.origin)
		var resource: Dictionary={"id":"geometry_screen","kind":case.kind,"pos":Vector2(800,700),"hp":4}
		var stroke:=Stroke.capture(profile,Work.capture(origin,Vector2.RIGHT,"farm","pickaxe",0,1))
		if stroke.is_empty(): push_error("Candidate profile rejected");quit(1);return
		var contact: Dictionary={}
		for interval: Dictionary in Stroke.intervals(stroke,0,stroke.duration):
			var value:=Geometry.swept_head_contact(resource,origin,Vector2.RIGHT,interval.head_from,interval.head_to)
			if value.allowed:
				contact=value
				contact.contact_elapsed=lerpf(interval.from_time,interval.to_time,float(value.sweep_fraction))
				break
		var observation: Dictionary=case.duplicate(true)
		observation.merge({"new_geometry_hit":not contact.is_empty(),"contact":contact})
		observations.append(observation)
		if not contact.is_empty(): hits+=1
		if bool(case.expected_hit)!=not contact.is_empty(): mismatches.append(observation)
	var after:=_sources()
	if before!=after: push_error("Sources changed during screen");quit(1);return
	var report: Dictionary={"scope":"Geometry feasibility ONLY at historical serialized positions, not current walking or Main/LOS/animation/effects proof. No runtime profile installed.","profile":profile,"source_fixture":source.provenance,"cases":observations,"mismatches":mismatches,"hits":hits,"sources_before":before,"sources_after":after,"source_stable":true,"art_or_runtime_approved":false}
	var file:=FileAccess.open(out,FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
	print("SCREEN COMPLETE: %d historical positions, %d contacts, %d disagreements with previous intended hit/miss. Geometry only."%[observations.size(),hits,mismatches.size()])
	quit(0)
