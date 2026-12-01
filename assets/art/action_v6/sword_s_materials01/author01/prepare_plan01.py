"""Material-only Workbench recipes. No local PNG painting or body redraw."""
from pathlib import Path
import json,hashlib,copy
E=Path(__file__).parent;X=E.parent;R=Path('C:/Users/Sammy/Documents/ChatGPT/Lunavale Game')
load=lambda p:json.loads(p.read_text(encoding='utf-8-sig'));sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
write=lambda n,x:(E/n).write_text(json.dumps(x,indent=2)+'\n',encoding='utf-8')
approved=load(X/'sword_s_stills02/equipment_recipe02.json');cycle=load(X/'sword_s_cycle01/equipment_recipe01.json');styles=load(R/'assets/art/action_v6/sword_e_materials01/author01/plan01.json')['styles']
definitions={name:copy.deepcopy(approved['scene']['views']['sword-s-'+name+'-tool02'])for name in ['prepare','impact']}
definitions.update({name:copy.deepcopy(cycle['scene']['views']['sword-s-cycle-'+name+'-tool01'])for name in ['draw','brake','recover']})
basepalette=approved['scene']['palette'];assert basepalette==cycle['scene']['palette']
palette={}
for tier,style in styles.items():
 assert set(style)==set(basepalette)-{'ink'}
 palette.update({tier+'_'+name:style.get(name,color)for name,color in basepalette.items()})
def mapped(x,tier):
 if isinstance(x,dict):return {k:mapped(v,tier)for k,v in x.items()}
 if isinstance(x,list):return [mapped(v,tier)for v in x]
 if isinstance(x,str)and x in basepalette:return tier+'_'+x
 return x
allviews=[]
for tier in ['copper','iron','lunar']:
 for name in ['prepare','impact','draw','brake','recover']:
  vid='sword-s-'+tier+'-'+name+'01';view=mapped(definitions[name],tier)
  # Inverse palette references restore EVERY source command/coordinate/layer.
  def inv(x):
   if isinstance(x,dict):return {k:inv(v)for k,v in x.items()}
   if isinstance(x,list):return [inv(v)for v in x]
   return x[len(tier)+1:]if isinstance(x,str)and x.startswith(tier+'_')else x
  assert inv(view)==definitions[name]
  allviews.append((vid,view,tier,name))
for i,subset in enumerate([allviews[:8],allviews[8:]],1):
 recipe=dict(job=dict(canvas=[40,40],frame_count=1,durations_ms=[100],views=[dict(id=v,offset=[0,0])for v,_,_,_ in subset],source_bookends_exact=False,require_clear_border=True,overview_scale=4,columns=4),scene=dict(palette=palette,layers=[dict(id='sword',name='Own S rigid projection - official material finish')],views={v:view for v,view,_,_ in subset}))
 write('recipe0'+str(i)+'.json',recipe)
fixture=load(R/'assets/art/action_v6/sword_south_cycle01/fixture_source01.json');indices=dict(prepare=2,impact=4,draw=1,brake=6,recover=7)
plan=dict(schema='lv_sword_S_four_material_source_plan01',status='SOURCE_ONLY_PENDING_WORKBENCH_NATIVE_AND_FAMILY_REVIEW',base_fixture='res://assets/art/action_v6/sword_south_cycle01/fixture_source01.json',base_fixture_sha256=sha(R/'assets/art/action_v6/sword_south_cycle01/fixture_source01.json'),styles=styles,base_palette=basepalette,views=[dict(id=v,tier=tier,projection=name,starter_path=fixture['rows'][indices[name]]['pose']['gear_path'])for v,_,tier,name in allviews],shared_body_and_clock=True,body_redraws=0,new_projection_geometry=0,projections=5,new_material_images=15,free_manual_jobs_planned=2,job_view_counts=[8,7],paid_jobs=0,scope='Material-only official E ramps for five own S projections. Every coordinate/alpha/grip/timing/body unchanged; no Main, damage, tier contact or normal publication.',source_pins={str(p):sha(p)for p in [X/'sword_s_stills02/equipment_recipe02.json',X/'sword_s_cycle01/equipment_recipe01.json',R/'assets/art/action_v6/sword_e_materials01/author01/plan01.json',R/'docs/evidence/e1_sword_E_materials_20261030/coordination_acceptance01.json',R/'docs/evidence/e1_sword_s_cycle_20261030/root_source_review01/review01.json']})
write('plan01.json',plan);print(json.dumps(dict(views=15,jobs=[8,7],body_redraws=0,geometry_changed=False)))
