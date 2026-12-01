"""Author S02 native recipe only. No raster preview, drawing service, engine or source edit."""
from pathlib import Path
from hashlib import sha256
import copy,json
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
OLD=HERE.parent/'tool01'
def load(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def sha(p):return sha256(p.read_bytes()).hexdigest()
def ref(p):return {'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)}
def save(name,value):
    with (HERE/name).open('x',encoding='utf-8',newline='\n')as f:json.dump(value,f,indent=2,ensure_ascii=False);f.write('\n')
baseline=OLD/'request01.json'
assert sha(baseline)=='8294d45cb4ad283dc73a630b7ef02ba2daf080795b9c2c4088ce53a134bdf3bb'
fixture_path=HERE.parent/'fixture_pending01.json';fixture=load(fixture_path)
assert sha(fixture_path)=='9227f797d4bcd67d67d431ecc3aa2b1ccaabee56131d839e7fba6391beb2cd39'
retention=ROOT/'docs/evidence/e1_closure_20261023/S_physical_cycle01_qa/review01.json'
assert sha(retention)=='97eefd2e7ffd8981fda317a0928749e2a56491f7abdc9e42cc5091b3b3280868'
request=load(baseline);original=copy.deepcopy(request)
old_view=next(iter(original['scene']['views'].values()));view=next(iter(request['scene']['views'].values()))
# The neck is a small faceted continuation of the same steel, not an erased mask.
neck=[
 {'op':'polygon','points':[[12,10],[14,9],[16,10],[16,12],[14,13],[12,12]],'color':'steel_dark','outline':'ink','stroke_width':1},
 {'op':'polygon','points':[[13,10],[15,10],[15,11],[14,12],[13,11]],'color':'steel_mid'},
 {'op':'path','points':[[12,11],[13,12],[14,12]],'color':'steel_light','stroke_width':1}
]
for pose in ['raised','advance']:view['poses'][pose]['tool']['draw'][11:14]=copy.deepcopy(neck)
# Default tool is the same raised state; every actual frame uses an explicit pose.
view['nodes']['tool']['draw']=copy.deepcopy(view['poses']['raised']['tool']['draw'])
request['scene']['views']={'south-physical02':view};request['job']['views']=[{'id':'south-physical02','offset':[0,0]}]
save('request01.json',request)
notes='One free native starter-only S02 view. Reduce the integrated eye to5x5 with dark/mid planes and a short1px bevel, no white plate/U-collar. Preserve S01 exterior curved primary/counterpoint, wood/short tail and K2/K3/K4 literal. Same body/rig/P/S/depth; no tier, AI, fallback, automatic retry, preview or artistic approval. Real output and composition must determine edges/readability.'
save('service_call01.json',{'argv':['draw','--recipe',json.dumps(request,separators=(',',':'),ensure_ascii=False)],'mode':'low','notes':notes})
checks=[]
def check(name,ok):checks.append({'name':name,'passed':bool(ok)})
check('exact7_colour_palette',request['scene']['palette']==original['scene']['palette'] and len(request['scene']['palette'])==7)
check('native_job_other_fields_literal',all(request['job'][k]==v for k,v in original['job'].items()if k!='views'))
check('frames_literal',view['frames']==old_view['frames']==['raised','advance','contact','contact','recover'])
check('K2_K3_contact_literal',view['poses']['contact']==old_view['poses']['contact'])
check('K4_recover_literal',view['poses']['recover']==old_view['poses']['recover'])
for pose in ['raised','advance']:
    a=view['poses'][pose]['tool']['draw'];b=old_view['poses'][pose]['tool']['draw']
    check(pose+':only_neck_ops11_12_13_changed',len(a)==len(b) and [i for i,(x,y)in enumerate(zip(a,b))if x!=y]==[11,12,13])
    check(pose+':wood_counterpoint_curve_literal',a[:11]==b[:11] and a[14:]==b[14:])
    check(pose+':eye5x5',max(p[0]for p in a[11]['points'])-min(p[0]for p in a[11]['points'])+1==5 and max(p[1]for p in a[11]['points'])-min(p[1]for p in a[11]['points'])+1==5)
    check(pose+':no_bright_fill_polygon',all(op.get('op')!='polygon' or op.get('color')!='steel_light' for op in a[11:14]))
    check(pose+':thin_short_bevel',a[13]['op']=='path' and a[13]['stroke_width']==1 and len(a[13]['points'])==3)
    check(pose+':new_ops_within_slot',all(0<x<39 and 0<y<55 for op in a[11:14]for x,y in op['points']))
check('default_is_explicit_raised',view['nodes']['tool']['draw']==view['poses']['raised']['tool']['draw'])
assert all(c['passed']for c in checks)
inputs=[baseline,OLD/'recipe_native01.json',OLD/'native_sources01/south-physical01/full.png',OLD/'native_sources01/south-physical01/layers.npz',fixture_path,retention,ROOT/'docs/evidence/e1_closure_20261023/Pickaxe_projection_distortion_diagnosis01/head_only_study03.md']
for path,h in fixture['source_hashes'].items():
    p=ROOT/path.removeprefix('res://');assert sha(p)==h
    if p not in inputs:inputs.append(p)
contract={
 'schema':'south_starter_native_neck_revision02_preparation',
 'scope':'One own S02 integrated neck revision on S0/S1 only, source recipe not raster/fixture/approval',
 'baseline_request':ref(baseline),'baseline_native_recipe':ref(OLD/'recipe_native01.json'),'baseline_fixture':ref(fixture_path),'retained_S01_QA':ref(retention),
 'native_view_id':'south-physical02','native_slot':[40,56],'native_atlas':[200,56],'frames_literal':view['frames'],'native_transport_ms':request['job']['durations_ms'],'gameplay_duration_contact_ms':[475,190],
 'changed_pose_operations':{'raised':[11,12,13],'advance':[11,12,13]},'default_node_matches_raised':True,
 'new_eye_operations':neck,
 'identity':'Same own Lunavale narrow curved primary and shorter counterpoint; small integrated steel eye with wood through it. Dark/mid planes, short thin bevel; no broad bright plate or U-shaped collar.',
 'literal_preservation':{'K2_K3_contact_native_ops':True,'K4_recover_native_ops':True,'S0_S1_primary_curve_and_counterpoint':True,'wood_and_short_tail':True,'body_clip_frames_sockets_rotation_depth':True,'P_S_rect_segments_density':True,'gameplay_clock_and_effects':True},
 'working_edges_are_real_only_after_native_output':True,'working_edge_historical_S01':[fixture['equipment'][fixture['clip']['frames'][k]['tool']['view_id']]['working_edge']for k in [0,1]],
 'small_neck_is_authored_polygon_not_bitmap_cut_or_mask':True,'new_fixture_created':False,'pixels_or_preview_generated':False,'native_operation_executed':False,'native_operations_planned':1,'AI_generations_planned':0,'USD_expected':0,'automatic_retry':False,'approved_artistic':False,'publication':False,
 'post_native_review':'Download original recipe/PNG/NPZ; verify K2/K3/K4 RGBA literal, actual neck/edges/palette/wood; compose with unchanged body and inspect full S0/S1 head silhouette at1x and cycle before any gate. Neck size and short bevel in recipe do not prove successful appearance.'}
save('contract01.json',contract)
save('preflight01.json',{'scope':'Source equality/geometry only, not pixels or visual approval','passed':len(checks),'failed':0,'checks':checks,'source_PNG_created':False,'service_executed':False,'engine_executed':False,'new_fixture_created':False,'publication':False})
refs=inputs+[HERE/'prepare01.py',HERE/'request01.json',HERE/'service_call01.json',HERE/'contract01.json',HERE/'preflight01.json']
save('source_handoff01.json',{'scope':notes,'native_jobs_planned':1,'native_jobs_executed':0,'AI_generations_planned':0,'USD_expected':0,'automatic_retry':False,'body_rig_untouched':True,'S01_retention_not_overridden':True,'source_preflight_passed':len(checks),'raster_and_composite_QA_pending':True,'publication':False,'refs':[ref(p)for p in refs]})
for p in inputs:assert p.exists()
print(json.dumps({name:sha(HERE/name)for name in ['request01.json','contract01.json','service_call01.json','preflight01.json','source_handoff01.json']},indent=2))
