extends SceneTree
const Motion=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const SOURCE="res://assets/art/action_v6/hoe_family02/full_review03/profile_prepared03.json"
const TIERS=["starter","copper","iron","lunar"]
const GEOMETRY=["dataset_id","rect","grip_primary","grip_secondary","working_edge","working_polygon","scale_height","segments"]
var preparations=0
var failures=[]
var max_primary=0.0
var max_secondary=0.0
var geometry_pairs=0
func _initialize(): run.call_deferred()
func run():
 var before={SOURCE:FileAccess.get_sha256(SOURCE),"res://scripts/semantic_renderer.gd":FileAccess.get_sha256("res://scripts/semantic_renderer.gd")}
 var raw=JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
 for source: String in raw.source_hashes:
  if FileAccess.get_sha256(source)!=raw.source_hashes[source]:failures.append({"source_hash":source})
 for direction: String in raw.actors.hero.families.hoe.directions:
  var clip: Dictionary=raw.actors.hero.families.hoe.directions[direction]
  for key: int in range(clip.frames.size()):
   var sample=Motion.decode_sample("hero","hoe",direction,float(clip.frames[key].start_phase),clip)
   var gear_raw=raw.equipment.hoe.starter[sample.tool.view_id]
   for tier: String in TIERS.slice(1):
    var variant=raw.equipment.hoe[tier][sample.tool.view_id]
    for field: String in GEOMETRY:
     geometry_pairs+=1
     if gear_raw.get(field)!=variant.get(field):failures.append({"tier":tier,"view":sample.tool.view_id,"field":field})
   var gear=Motion.decode_equipment(gear_raw)
   for base: Vector2 in [Vector2.ZERO,Vector2(800,688),Vector2(-800,-688)]:
    for nx: int in range(32):
     for ny: int in range(32):
      var feet=base+Vector2(float(nx)/32.0,float(ny)/32.0)
      var pose=Renderer.prepare(sample,gear,feet,47.0)
      preparations+=1
      if not pose.valid:
       if failures.size()<40:failures.append({"direction":direction,"key":key,"feet":[feet.x,feet.y],"reason":pose.reason_code})
      elif sample.tool.visible:
       max_primary=maxf(max_primary,float(pose.primary_error))
       if sample.sockets.secondary_active:max_secondary=maxf(max_secondary,float(pose.secondary_error))
 for source: String in before:
  if FileAccess.get_sha256(source)!=before[source]:failures.append({"source_changed":source})
 var result={"preparations":preparations,"failure_examples":failures,"geometry_comparisons":geometry_pairs,"max_active_primary":max_primary,"max_active_secondary":max_secondary,"sources":before,"scope":"All8directions100keys at32x32subpixels and3bases,47height; starter geometry once, all3othermaterial decoded-geometry inputs checked exact perkey. N12criticalF32probes tested separately622080preparations; no Main/art/normalmanifestwrites; not opticalapproval."}
 DirAccess.make_dir_recursive_absolute("res://test-results/e1_hoe_canvas64_grips_20261030/probe01")
 var file=FileAccess.open("res://test-results/e1_hoe_canvas64_grips_20261030/probe01/report01.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(result,"\t"));file.close()
 print(JSON.stringify(result))
 quit(0 if failures.is_empty() else 1)
