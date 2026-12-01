extends SceneTree
const Motion=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/review/semantic_renderer_order01.gd")
const SOURCE="res://assets/art/action_v6/hoe_family02/full_review01/profile_prepared01.json"
const TIERS=["starter","copper","iron","lunar"]
var checks=0
var bad=[]
var max_primary=0.0
var max_secondary=0.0
func _initialize(): run.call_deferred()
func run():
 var raw=JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
 var clip: Dictionary=raw.actors.hero.families.hoe.directions.up.duplicate(true)
 clip.pivot=[32,60]
 clip.registration_offset=[0,2]
 var ys: Array[float]=[115.178558349609375,115.1785659790039,115.1785736083984375,449.17852783203125,449.1785583496094,449.1785888671875,561.178466796875,561.1785278320312,561.1785888671875,1023.178466796875,1023.1785278320312,1023.1785888671875]
 for base: float in [-800.0,0.0,800.0]:
  for n: int in range(32): ys.append(base+float(n)/32.0)
 for tier: String in TIERS:
  for key: int in range(clip.frames.size()):
   var sample=Motion.decode_sample("hero","hoe","up",float(clip.frames[key].start_phase),clip)
   var gear=Motion.decode_equipment(raw.equipment.hoe[tier][sample.tool.view_id])
   for base_x: float in [-800.0,0.0,800.0]:
    for nx: int in range(32):
     for y: float in ys:
      var feet=Vector2(base_x+float(nx)/32.0,y)
      var pose=Renderer.prepare(sample,gear,feet,47.0)
      checks+=1
      if not pose.valid:
       if bad.size()<40:bad.append({"tier":tier,"key":key,"feet":[feet.x,feet.y],"reason":pose.reason_code})
      else:
       max_primary=maxf(max_primary,float(pose.primary_error))
       if sample.tool.visible and sample.sockets.secondary_active:max_secondary=maxf(max_secondary,float(pose.secondary_error))
 var result={"preparations":checks,"failure_examples":bad,"max_primary_all":max_primary,"max_active_secondary":max_secondary,"scope":"N15keys4tiers,32xsubpixels at3bases;108Yincluding12criticalF32and96regularsubpixels;reviewrenderer+NmetadataP60R2only.NoMain/art/Corewrites."}
 DirAccess.make_dir_recursive_absolute("res://test-results/e1_north_order_grips_20261030/probe01")
 var file=FileAccess.open("res://test-results/e1_north_order_grips_20261030/probe01/report01.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(result,"\t"));file.close()
 print(JSON.stringify(result))
 quit(0 if bad.is_empty() else 1)
