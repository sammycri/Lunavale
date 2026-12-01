"""Six native recipes only. Source inspection and one-bit masks stay in memory.
No tool RGBA raster, PNG, engine, service or AI is produced by this preparer.
"""
from copy import deepcopy
from hashlib import sha256
import json
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

HERE=Path(__file__).resolve().parent
ROOT=next(parent for parent in HERE.parents if (parent/"project.godot").exists())
C="docs/evidence/e1_closure_20261023/"
PLAN=C+"Tier_iron_lunar_revision_plan02/geometry_constraints01.json"
QA=C+"tier_pilot_composition02_GPU_qa/review01.json"
INVENTORY=C+"Starter_family_tiers_inventory02.json"
PINS={PLAN:"ef102f639ca99c53c3cd10d1a194df5d66251d3b642b0fcf17426e44217d2ba5",
      QA:"4443ee2c198a5fdbce7b418633f166df195c9a497a5da64350acc77c1023bdf5",
      INVENTORY:"220d0fc1089f61acce51647fb6194f382044ebcb70dc61d2605cecbbfb353649"}
RECIPES={"E":"assets/art/action_v6/mining_east_projection01/tool01/recipe_native01.json",
         "S":"assets/art/action_v6/mining_south_projection01/tool01/recipe_native01.json",
         "N":"assets/art/action_v6/mining_north_human_pilot02/tool_lunavale01/recipe_native01.json"}
JOBS={"E":"east01","S":"south01","N":"north01"}
MATERIALS={"iron":{"steel_dark":"#344955","steel_mid":"#6d8793","steel_light":"#d4dfd5","collar":"#a9bfc2"},
           "lunar":{"steel_dark":"#284b58","steel_mid":"#558b91","steel_light":"#c0dfcf","collar":"#6bc2b4"}}

# Each pair is a left/near return and a right/far return, hand-authored by pose.
# A local collar expands; the long points and entire shaft are not scaled.
COLLARS={
 "E":{
  "iron":{
   "raised":[[[11,12],[12,12],[12,15],[12,16],[10,16],[10,14],[11,14]],[[16,12],[17,12],[17,14],[18,14],[18,16],[17,17],[16,16]]],
   "advance":[[[11,13],[12,13],[12,16],[12,17],[10,17],[10,15],[11,15]],[[16,13],[17,13],[17,15],[18,15],[18,17],[17,18],[16,17]]],
   "contact":[[[11,14],[12,14],[12,17],[12,18],[10,18],[10,16],[11,16]],[[16,14],[17,14],[17,16],[18,16],[18,18],[17,19],[16,18]]],
   "recover":[[[11,18],[12,18],[12,20],[12,21],[10,21],[10,20],[11,20]],[[16,18],[17,18],[18,19],[18,20],[17,21],[16,20]]]},
  "lunar":{
   "raised":[[[11,12],[12,13],[12,14],[11,15],[10,15],[10,14]],[[16,12],[17,13],[18,14],[18,15],[17,17],[16,16]]],
   "advance":[[[11,13],[12,14],[12,15],[11,16],[10,16],[10,15]],[[16,13],[17,14],[18,15],[18,16],[17,18],[16,17]]],
   "contact":[[[11,14],[12,15],[12,16],[11,17],[10,17],[10,16]],[[16,14],[17,15],[18,16],[18,17],[17,19],[16,18]]],
   "recover":[[[11,18],[12,19],[12,20],[11,21],[10,21],[10,20]],[[16,18],[17,19],[18,20],[17,21],[16,20]]]}},
 "S":{
  "iron":{
   "raised":[[[11,11],[12,11],[12,13],[11,14],[11,17],[10,17],[10,15],[10,14],[9,13],[10,13]],[[17,11],[18,11],[18,13],[19,13],[19,15],[18,16],[18,17],[17,16]]],
   "advance":[[[11,11],[12,11],[12,13],[11,14],[11,17],[10,17],[10,15],[10,14],[9,13],[10,13]],[[17,11],[18,11],[18,13],[19,13],[18,15],[18,16],[18,17],[17,16]]],
   "contact":[[[11,12],[12,12],[12,14],[11,15],[11,18],[10,18],[10,16],[10,15],[9,14],[10,14]],[[17,12],[18,12],[18,14],[19,14],[18,15],[18,16],[18,17],[18,18],[17,17]]],
   "recover":[[[11,11],[12,11],[12,13],[11,14],[11,17],[10,17],[10,15],[10,14],[9,13],[10,13]],[[17,11],[18,11],[18,13],[19,13],[19,15],[18,16],[18,17],[17,16]]]},
  "lunar":{
   "raised":[[[11,11],[12,12],[12,13],[11,15],[10,16],[10,14],[9,13],[10,12]],[[17,11],[18,12],[19,14],[19,15],[18,17],[17,16],[17,14]]],
   "advance":[[[11,11],[12,12],[12,13],[11,15],[10,16],[10,14],[9,13],[10,12]],[[17,11],[18,12],[19,14],[18,15],[18,17],[17,16],[17,14]]],
   "contact":[[[11,12],[12,13],[12,14],[11,16],[10,17],[10,15],[9,14],[10,13]],[[17,12],[18,13],[19,14],[18,15],[18,16],[18,18],[17,17],[17,15]]],
   "recover":[[[11,11],[12,12],[12,13],[11,15],[10,16],[10,14],[9,13],[10,12]],[[17,11],[18,12],[19,14],[19,15],[18,17],[17,16],[17,14]]]}},
 "N":{
  "iron":{
   "raised":[[[22,30],[23,31],[23,33],[22,34],[21,35],[20,34],[20,31],[21,30]],[[28,31],[29,31],[30,32],[30,35],[29,37],[28,36],[28,34]]],
   "advance":[[[23,36],[24,37],[24,39],[23,40],[23,41],[22,41],[22,38],[23,37]],[[29,37],[30,37],[31,38],[31,40],[30,42],[29,41],[29,39]]],
   "contact":[],
   "withdraw":[[[22,41],[23,42],[23,44],[22,45],[22,46],[21,46],[21,43],[20,43],[21,41]],[[28,42],[29,42],[30,43],[30,45],[29,47],[28,46],[28,44]]]},
  "lunar":{
   "raised":[[[22,30],[23,31],[23,33],[22,35],[21,35],[20,33],[21,31]],[[28,31],[29,32],[30,34],[30,35],[29,36],[28,35],[28,33]]],
   "advance":[[[23,36],[24,37],[24,39],[23,41],[22,41],[22,38]],[[29,37],[30,38],[31,39],[31,40],[30,42],[29,41],[29,39]]],
   "contact":[],
   "withdraw":[[[22,41],[23,42],[23,44],[22,46],[21,46],[21,44],[20,43],[21,42]],[[28,42],[29,43],[30,44],[30,45],[29,47],[28,46],[28,44]]]}}}

def local(path):return ROOT/str(path).removeprefix("res://")
def sha(path):return sha256(local(path).read_bytes()).hexdigest()
def load(path):return json.loads(local(path).read_text(encoding="utf-8-sig"))
def write(path,value):
 with Path(path).open("x",encoding="utf-8",newline="\n")as file:file.write(json.dumps(value,indent=2)+"\n")
def rgba(value):return tuple(bytes.fromhex(value.removeprefix("#")))+(255,)
def color_core(ops,tier):
 result=deepcopy(ops)
 for op in result:
  for field in ("color","outline"):
   if op.get(field)in("steel_dark","steel_mid","steel_light"):op[field]=tier+"_"+op[field]
  if op["op"]=="pixels":
   for pixel in op["pixels"]:
    if pixel[2]in("steel_dark","steel_mid","steel_light"):pixel[2]=tier+"_"+pixel[2]
 return result
def collar_ops(name,tier,pose):
 result=[]
 for side,points in enumerate(COLLARS[name][tier][pose]):
  plane="steel_dark"if(side==0 if tier=="iron"else side==1)else"steel_mid"
  result.append({"op":"polygon","points":points,"color":tier+"_"+plane,"outline":"ink","stroke_width":1})
  result.append({"op":"path","points":points[1:3],"color":tier+"_"+("steel_light"if side==0 else"collar"),"stroke_width":1})
 return result
def mask_for(ops,slot):
 # Deliberate in-memory 1-bit *validation mask*, never an RGBA tool raster or file.
 image=Image.new("1",tuple(slot));draw=ImageDraw.Draw(image)
 for op in ops:
  if op["op"]=="polygon":draw.polygon([tuple(point)for point in op["points"]],fill=1)
  elif op["op"]=="path":draw.line([tuple(point)for point in op["points"]],fill=1,width=op["stroke_width"])
  else:raise ValueError("Unsupported collar validation operation")
 return np.array(image,dtype=bool)
def dilate2(alpha):
 h,w=alpha.shape;result=np.zeros_like(alpha)
 for dy in range(-2,3):
  for dx in range(-2,3):
   if dx*dx+dy*dy>4:continue
   sy0=max(0,-dy);sy1=min(h,h-dy);sx0=max(0,-dx);sx1=min(w,w-dx)
   result[sy0+dy:sy1+dy,sx0+dx:sx1+dx]|=alpha[sy0:sy1,sx0:sx1]
 return result
def errors(mask,source,eq,roi,no_alpha):
 alpha=source[:,:,3]>0;new=mask&~alpha;fail=[]
 if no_alpha and np.any(new):fail.append("N_contact_extra_alpha")
 allowed=np.zeros_like(alpha)
 if roi:allowed[roi[1]:roi[3],roi[0]:roi[2]]=True
 if np.any(mask&~allowed):fail.append("envelope")
 if np.any(new&~dilate2(alpha)):fail.append("normal_distance_over2")
 wood_colors=[rgba(value)for value in ("#593b29","#8b5b34","#bd8a4e")]
 wood=np.any(np.stack([np.all(source==color,axis=2)for color in wood_colors]),axis=0)
 if np.any(mask&wood):fail.append("wood")
 ys,xs=np.where(mask)
 for label in("grip_primary","grip_secondary"):
  x,y=eq[label]
  if np.any((abs(xs-x)<=2)&(abs(ys-y)<=2)):fail.append(label+"_guard2")
 x,y=eq["working_edge"]
 if np.any((abs(xs-x)<=1)&(abs(ys-y)<=1)):fail.append("working_edge_guard1")
 px,py=eq["grip_primary"];vx=x-px;vy=y-py
 ay,ax=np.where(alpha);maximum=int(np.max((ax-px)*vx+(ay-py)*vy))
 ny,nx=np.where(new)
 if len(nx)and np.any((nx-px)*vx+(ny-py)*vy>maximum):fail.append("reach_dot_advance")
 return fail

for path,pin in PINS.items():assert sha(path)==pin
plan=load(PLAN);qa=load(QA);inventory=load(INVENTORY)
assert qa["approved_diagnostic_body_composition"]and not qa["approved_material_identity_final"]
refs=dict(PINS)
jobs=[];models=[];negative=[];prepared=[]
for direction in plan["directions"]:
 name=direction["name"];fixture=load(direction["fixture"]);recipe_path=RECIPES[name]
 inventory_direction=next(item for item in inventory["fixtures"]if item["name"]==name)
 assert inventory_direction["fixture"]==direction["fixture"]and inventory_direction["fixture_sha256"]==direction["fixture_sha256"]
 refs[direction["fixture"]]=sha(direction["fixture"]);refs[recipe_path]=sha(recipe_path)
 assert refs[direction["fixture"]]==direction["fixture_sha256"]
 original=load(recipe_path);base=next(iter(original["scene"]["views"].values()))
 palette={key:original["scene"]["palette"][key]for key in("ink","wood_dark","wood_mid","wood_light")}
 for tier,colors in MATERIALS.items():palette.update({tier+"_"+key:value for key,value in colors.items()})
 slot=[48,64]if name=="N"else[40,56];views={};contracts=[]
 source_path=fixture["equipment"][fixture["clip"]["frames"][0]["tool"]["view_id"]]["path"]
 source=np.array(Image.open(local(source_path)).convert("RGBA"));refs[source_path]=sha(source_path)
 for path,pin in fixture["source_hashes"].items():assert sha(path)==pin;refs[path]=pin
 for tier in MATERIALS:
  view=name.lower()+"-"+tier+"02";poses={}
  for pose,value in base["poses"].items():
   poses[pose]={"tool":{"draw":color_core(value["tool"]["draw"],tier)},"collar":{"draw":collar_ops(name,tier,pose)}}
  first=base["frames"][0]
  views[view]={"parts":{},"nodes":{"tool":{"layer":"tool","at":[0,0],"draw":poses[first]["tool"]["draw"]},"collar":{"layer":"collar","at":[0,0],"draw":poses[first]["collar"]["draw"]}},"poses":poses,"frames":deepcopy(base["frames"])}
  for key,pose in enumerate(base["frames"]):
   guard=direction["keys"][key];eq=guard["equipment_literal"];x,y,w,h=eq["rect"]
   expected_equipment=fixture["equipment"][fixture["clip"]["frames"][key]["tool"]["view_id"]]
   assert eq==expected_equipment and guard["body_tool_transform_literal"]==fixture["clip"]["frames"][key]["tool"]
   assert guard["body_sockets_literal"]==fixture["clip"]["frames"][key]["sockets"]
   crop=source[y:y+h,x:x+w];mask=mask_for(poses[pose]["collar"]["draw"],slot)
   fail=errors(mask,crop,eq,guard["proposed_new_alpha_envelope_local_exclusive"],guard["N_contact_settle_no_alpha_expansion"])
   if fail:raise AssertionError((name,tier,key,fail,[(int(px),int(py))for py,px in np.argwhere(mask&~(crop[:,:,3]>0))]))
   alpha=crop[:,:,3]>0;extra=mask&~alpha
   common={rgba(value)for value in palette.values()if value in("#242a2a","#593b29","#8b5b34","#bd8a4e")}
   for anchor in("grip_primary","grip_secondary","working_edge"):
    ax,ay=eq[anchor];assert tuple(crop[ay,ax])in common
   model={"direction":name,"tier":tier,"key":key,"pose":pose,"new_alpha_pixels_model":int(extra.sum()),"collar_mask_pixels_model":int(mask.sum()),"new_alpha_coordinates_model":[[int(px),int(py)]for py,px in np.argwhere(extra)],"envelope":guard["proposed_new_alpha_envelope_local_exclusive"],"errors":fail,"operations":poses[pose]["collar"]["draw"],"actual_native_RGBA_pending":True}
   models.append(model)
   literal=deepcopy(inventory_direction["keys"][key])
   assert literal["key"]==key and literal["equipment_dataset_id"]==eq["dataset_id"]
   for field in("rect","grip_primary","grip_secondary","working_edge","scale_height"):
    assert literal[field]==eq[field]
   assert literal["segments_present"]==("segments"in eq)and literal["segments_literal"]==eq.get("segments")
   contracts.append({"tier":tier,"revision":2,"material_dataset_id":"BL01105_pilot_"+name+"_"+tier+"02","key":key,"native_view_id":view,"pose":pose,"starter_equipment_literal":literal,"body_frame_literal":deepcopy(fixture["clip"]["frames"][key]),"guard":guard,"collar_operations":poses[pose]["collar"]["draw"],"mask_model":model})
   if name=="N"and key==2 and tier=="iron":
    bad=mask.copy();bad[49,30]=True
    rejected=errors(bad,crop,eq,None,True);assert"N_contact_extra_alpha"in rejected
    negative.append({"case":"N_K2_new_alpha","actual_mask_model_errors":rejected,"required_rejection":"N_contact_extra_alpha"})
   if name=="E"and key==0 and tier=="iron":
    ay,ax=np.where(alpha);px,py=eq["grip_primary"];ex,ey=eq["working_edge"];vx,vy=ex-px,ey-py
    at=int(np.argmax((ax-px)*vx+(ay-py)*vy));nx=int(ax[at]);ny=int(ay[at]);ny+=1 if vy>0 else-1
    bad=mask.copy();bad[ny,nx]=True
    rejected=errors(bad,crop,eq,guard["proposed_new_alpha_envelope_local_exclusive"],False)
    assert"reach_dot_advance"in rejected
    negative.append({"case":"new_pixel_beyond_existing_dot_P_to_edge","point":[nx,ny],"actual_mask_model_errors":rejected,"required_rejection":"reach_dot_advance","not_claimed_to_pass_other_guards":True})
    for label,point,required in [("outside_collar_envelope",[24,16],"envelope"),
                                 ("wood_overlap",[14,24],"wood"),
                                 ("primary_guard2",[12,32],"grip_primary_guard2"),
                                 ("secondary_guard2",[12,24],"grip_secondary_guard2"),
                                 ("working_edge",list(eq["working_edge"]),"working_edge_guard1")]:
     bad=mask.copy();bad[point[1],point[0]]=True
     rejected=errors(bad,crop,eq,guard["proposed_new_alpha_envelope_local_exclusive"],False)
     assert required in rejected
     negative.append({"case":label,"point":point,"actual_mask_model_errors":rejected,"required_rejection":required,"not_claimed_to_pass_other_guards":True})
    for field in ("rect","grip_primary","working_edge","segments"):
     bad=deepcopy(eq)
     if field=="segments":bad[field][0]["depth_offset"]+=1
     else:bad[field][0]+=1
     assert bad!=expected_equipment
     negative.append({"case":"descriptor_"+field,"guard":"Literal descriptor equality","rejected_by_data_equality":True,"native_or_renderer_test":False})
   if name=="S"and key==0 and tier=="iron":
    bad=mask.copy();bad[18,19]=True
    rejected=errors(bad,crop,eq,guard["proposed_new_alpha_envelope_local_exclusive"],False)
    assert"normal_distance_over2"in rejected
    negative.append({"case":"normal_distance3_inside_envelope","point":[19,18],"actual_mask_model_errors":rejected,"required_rejection":"normal_distance_over2"})
   if name=="N"and key==2 and tier=="iron":
    bad=deepcopy(eq);bad["segments"]=[{"rect":[0,0,48,64],"depth_offset":0}]
    assert bad!=expected_equipment
    negative.append({"case":"N_segments_added","guard":"Literal descriptor equality including absence","rejected_by_data_equality":True,"native_or_renderer_test":False})
  assert poses[base["frames"][2]]==poses[base["frames"][3]]
 request={"job":{"canvas":slot,"frame_count":5,"columns":5,"durations_ms":[100,40,40,220,80],"views":[{"id":view,"offset":[0,0]}for view in views],"source_bookends_exact":False,"body_palette_exact":False,"body_prefix":"Tool","require_clear_border":True,"overview_scale":5},
  "scene":{"version":1,"template":"layered-drawing-v1","palette":palette,"layers":[{"id":"tool","name":"Tool - own core material planes"},{"id":"collar","name":"Tool - tier-specific constructed collar"}],"views":views}}
 call={"argv":["draw","--recipe",json.dumps(request,separators=(",",":"))],"mode":"low","notes":"Prepared bounded iron/lunar material revision02 only. Two own native views, five slots each, no AI. Retained tier01 and copper/starters protected. Native tool-only core vectors plus constructed step/angled collar; no whole-tool scaling or reach/anchor/wood/rect/segment/body/clock edits. Ncontact/settle has zero extra alpha and remains genuinely occluded. Source masks are in-memory preparation only; actual native output must be checked against allowed shape deltas and body composition at47px without labels. Root must review pinned requests and source QA before native call; no automatic retry or publication."}
 contract={"direction":direction["direction"],"direction_name":name,"fixture":direction["fixture"],"fixture_sha256":direction["fixture_sha256"],"revision":2,"source_refs":refs.copy(),"slot":slot,"atlas_each_view":[slot[0]*5,slot[1]],"views":list(views),"tiers":["iron","lunar"],"keys":contracts,"native_transport_ms":[100,40,40,220,80],"gameplay_duration_contact_ms":[475,190 if name=="S" else 140],"palette":palette,"allowed_changes":"Material planes and bounded constructed collar only; no geometry descriptor changes","mask_implementation":"Pillow1bit in memory, no RGBA tool raster or saved mask PNG","model_not_native_output":True,"postraster_and_artistic_QA_pending":True,"publication":False}
 prepared.append((JOBS[name],request,call,contract))

# Protect every previous starter/copper/pilot source mentioned by the earlier handoff.
handoff=load("assets/art/action_v6/mining_lunavale_tier_pilots01/production_handoff01.json")
for reference in handoff["refs"]:
 assert sha(reference["path"])==reference["sha256"];refs[reference["path"]]=reference["sha256"]
for folder,request,call,contract in prepared:
 out=HERE/folder;out.mkdir(exist_ok=False)
 write(out/"request01.json",request);write(out/"service_call01.json",call);write(out/"contract01.json",contract)
 jobs.append({"folder":folder,"request01_sha256":sha(out/"request01.json"),"service_call01_sha256":sha(out/"service_call01.json"),"contract01_sha256":sha(out/"contract01.json")})
for path,pin in refs.items():assert sha(path)==pin
write(HERE/"preflight01.json",{"scope":"Prepared native commands and in-memory1bit masks only; not raster/art acceptance","source_refs_stable_before_after":refs,"jobs":jobs,"models":models,"negative_mask_model_cases":negative,"negative_Godot_or_native_cases_executed":False,"native_operations_planned":3,"native_operations_executed":0,"AI_calls":0,"USD_expected":0,"USD_actual":0,"PNG_written":0,"engine_calls":0,"publication":False})
print(json.dumps({"jobs":jobs,"preflight01_sha256":sha(HERE/"preflight01.json"),"new_alpha_model":[[model["direction"],model["tier"],model["key"],model["new_alpha_pixels_model"]]for model in models]},indent=2))
