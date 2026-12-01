extends SceneTree
## Additional C2 geometry hypothesis ONLY, on the same rounded historical fixtures.
## No Main/input/LOS/body acceptance, no normal profile or artwork mutation.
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
func _v(a: Array) -> Vector2:return Vector2(a[0],a[1])

func _profile(fixture: Dictionary) -> Dictionary:
 var clip: Dictionary=fixture.actors.hero.families.pickaxe.directions.right
 var equipment: Dictionary=fixture.equipment.pickaxe.starter.carry_whole
 var keys: Array[Dictionary]=[]
 var phases: Array[float]=[0.0,0.2,0.4,0.7]
 for index: int in 4:
  var tool: Dictionary=clip.frames[index].tool
  var edge: Vector2=(_v(tool.origin)-_v(clip.pivot)+(_v(equipment.working_edge)-_v(equipment.grip_primary)).rotated(float(tool.rotation)))*Stroke.SCALE
  keys.append({"phase":phases[index],"tip":edge,"rotation":float(tool.rotation)})
  if index==2:keys.append({"phase":0.5,"tip":Vector2(16,-12),"rotation":deg_to_rad(75)})
 return {"schema_version":1,"revision":"E_keyposes02_C2_16_m12_75_SCREEN_ONLY","duration":0.42,"directions":{"0":{"active_from":0.4,"active_to":0.7,"keys":keys,"tool":{"path":equipment.path,"canvas":Vector2(equipment.rect[2],equipment.rect[3]),"grip_primary":_v(equipment.grip_primary),"grip_secondary":_v(equipment.grip_secondary),"working_edge":_v(equipment.working_edge)}}}}

func _sources(fixture: Dictionary,source: Dictionary) -> Dictionary:
 var result: Dictionary={}
 var paths: Array[String]=[BASE+"screen.gd",BASE+"result01.json",BASE+"screen_bridge.gd",BASE+"historical_positions.json",BASE+"extract_positions.py",FIXTURE,"res://scripts/resource_geometry.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd",str(fixture.equipment.pickaxe.starter.carry_whole.path),"res://"+str(source.provenance.source)]
 for path: String in METADATA.values():paths.append(path)
 for path: String in paths:
  assert(FileAccess.file_exists(path),"Missing bridge screen source: "+path)
  result[path]=FileAccess.get_sha256(path)
 return result

func _run() -> void:
 var out:=BASE+"result02.json"
 if FileAccess.file_exists(out):push_error("Refusing to overwrite bridge screen02");quit(1);return
 var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
 var source: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+"historical_positions.json"))
 var prior: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+"result01.json"))
 for path: String in prior.sources_before:
  if FileAccess.get_sha256(path)!=prior.sources_before[path]:push_error("Previous study source no longer matches: "+path);quit(1);return
 if FileAccess.get_sha256("res://"+str(source.provenance.source))!=source.provenance.sha256:push_error("Historical input provenance changed");quit(1);return
 var before:=_sources(fixture,source)
 for path: String in before:
  var dest:=BASE+"bridge02_snapshot/payload/"+path.trim_prefix("res://")
  DirAccess.make_dir_recursive_absolute(dest.get_base_dir())
  if DirAccess.copy_absolute(path,dest)!=OK or FileAccess.get_sha256(dest)!=before[path]:push_error("Snapshot copy failed: "+path);quit(1);return
 var profiles: Dictionary={}
 for kind: String in METADATA:profiles[kind]=JSON.parse_string(FileAccess.get_file_as_string(METADATA[kind]))
 var installed:=Geometry.configure_profiles(profiles)
 if not installed.valid:push_error("Invalid unchanged candidate mineral profiles");quit(1);return
 var profile:=_profile(fixture)
 var observations: Array[Dictionary]=[]
 var mismatches: Array[Dictionary]=[]
 var hits:=0
 for case: Dictionary in source.cases:
  var origin:=_v(case.origin)
  var resource: Dictionary={"id":"geometry_screen","kind":case.kind,"pos":Vector2(800,700),"hp":4}
  var stroke:=Stroke.capture(profile,Work.capture(origin,Vector2.RIGHT,"farm","pickaxe",0,1))
  if stroke.is_empty():push_error("Bridge profile rejected by unchangedStroke contract");quit(1);return
  var contact: Dictionary={}
  for interval: Dictionary in Stroke.intervals(stroke,0,stroke.duration):
   var value:=Geometry.swept_head_contact(resource,origin,Vector2.RIGHT,interval.head_from,interval.head_to)
   if value.allowed:
    contact=value
    contact.contact_elapsed=lerpf(interval.from_time,interval.to_time,float(value.sweep_fraction))
    contact.contact_segment_index=interval.index
    break
  var observation: Dictionary=case.duplicate(true)
  observation.merge({"new_geometry_hit":not contact.is_empty(),"contact":contact,"rate_is_historical_position_label_only":true})
  observations.append(observation)
  if not contact.is_empty():hits+=1
  if bool(case.expected_hit)!=not contact.is_empty():mismatches.append(observation)
 var neutral:=Stroke.capture(profile,Work.capture(Vector2.ZERO,Vector2.RIGHT,"farm","pickaxe",0,1))
 var c2:=Stroke.sample(neutral,0.5*float(neutral.duration))
 var pivot:=_v(fixture.actors.hero.families.pickaxe.directions.right.pivot)
 var after:=_sources(fixture,source)
 if before!=after:push_error("Sources changed during bridge screen");quit(1);return
 var report: Dictionary={"scope":"C2 geometry feasibility ONLY on unchanged historical serialized positions. No new walking/currentdt/Main/LOS/effects, body or publication proof. Candidate mineral profiles installed only in this isolated process.","hypothesis":"Only addC2tip(16,-12)/75deg/phase0.5 between priorC1.4 andD2.7. All original keys/window/duration/tool/geometry unchanged.","profile":profile,"c2_derived":{"tip_relative":c2.tip,"rotation":c2.rotation,"primary_native":pivot+Vector2(c2.origin)/Stroke.SCALE,"secondary_native":pivot+Vector2(c2.secondary)/Stroke.SCALE,"grip_separation_native":Vector2(c2.origin).distance_to(c2.secondary)/Stroke.SCALE,"ground_radius":(Vector2(c2.tip)+Vector2(0,12)).length(),"body_art_exists":false},"source_fixture":source.provenance,"prior_result01_sha256":before[BASE+"result01.json"],"cases":observations,"mismatches":mismatches,"hits":hits,"sources_before":before,"sources_after":after,"source_stable":true,"art_or_runtime_approved":false}
 var file:=FileAccess.open(out,FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
 print("SCREEN02 COMPLETE: %d historical positions, %d contacts, %d disagreements. Geometry only, not input/art approval."%[observations.size(),hits,mismatches.size()])
 quit(0)
