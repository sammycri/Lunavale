"""Concrete S03 native source: continuous asymmetric head, no local raster or service."""
from pathlib import Path
import copy,json,hashlib
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').exists());OLD=HERE.parent/'tool02'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def ref(p):return {'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)}
def save(name,data):
    with (HERE/name).open('x',encoding='utf-8',newline='\n')as f:json.dump(data,f,indent=2,ensure_ascii=False);f.write('\n')
baseline=OLD/'request01.json';assert sha(baseline)=='e02b007f8da66c369cce73788f68204e9e1601ca59414b57f4323402448551f6'
request=load(baseline);original=copy.deepcopy(request);view=next(iter(request['scene']['views'].values()));prior=next(iter(original['scene']['views'].values()))
head=[
 {'op':'polygon','points':[[13,10],[11,9],[10,7],[11,7],[13,8],[15,10]],'color':'steel_dark','outline':'ink','stroke_width':1},
 {'op':'polygon','points':[[11,8],[12,8],[13,9],[12,9]],'color':'steel_mid'},
 {'op':'path','points':[[11,8],[12,9]],'color':'steel_mid','stroke_width':1},
 {'op':'polygon','points':[[14,11],[14,9],[16,6],[18,4],[21,4],[24,5],[25,7],[27,8],[25,9],[23,8],[22,7],[20,6],[18,7],[17,9],[16,12],[14,13]],'color':'steel_dark','outline':'ink','stroke_width':1},
 {'op':'polygon','points':[[15,10],[16,8],[18,6],[20,5],[22,5],[24,6],[25,8],[23,7],[21,6],[19,6],[18,8],[17,10],[16,11]],'color':'steel_mid'},
 {'op':'path','points':[[17,6],[19,5],[21,5],[23,6]],'color':'steel_light','stroke_width':1}
]
for pose in ['raised','advance']:view['poses'][pose]['tool']['draw'][5:11]=copy.deepcopy(head)
view['nodes']['tool']['draw']=copy.deepcopy(view['poses']['raised']['tool']['draw'])
request['scene']['views']={'south-physical03':view};request['job']['views']=[{'id':'south-physical03','offset':[0,0]}]
save('request01.json',request)
notes='One free native S03 starter-only view, no retry/AI. Continuous long primary steel arc with a tapered descending end and a shorter counterpoint, dark rim/mid face/continuous thin edge bevel; keep the compact5x5 eye fromS02. Reauthor complete metal branches S0/S1, no bitmap mask. Wood/short tail/P/S/body/rig/clock and K2/K3/K4 literal. No source/GPU/composite artistic approval; edges only after real raster.'
save('service_call01.json',{'argv':['draw','--recipe',json.dumps(request,separators=(',',':'),ensure_ascii=False)],'mode':'low','notes':notes})
checks=[]
def check(name,ok):checks.append({'name':name,'passed':bool(ok)})
check('palette_literal',request['scene']['palette']==original['scene']['palette'])
check('job_fields_except_view_literal',all(request['job'][k]==v for k,v in original['job'].items()if k!='views'))
check('explicit_five_frames_literal',view['frames']==prior['frames'])
for pose in ['raised','advance']:
    a=view['poses'][pose]['tool']['draw'];b=prior['poses'][pose]['tool']['draw']
    check(pose+':only_branch_ops5_through10_change',len(a)==len(b)and [i for i,(x,y)in enumerate(zip(a,b))if x!=y]==list(range(5,11)))
    check(pose+':wood_eye_and_cap_literal',a[:5]==b[:5]and a[11:]==b[11:])
    check(pose+':bounds_inside40x56',all(0<x<39 and 0<y<55 for op in a[5:11]for x,y in op['points']))
check('contact_K2_K3_literal',view['poses']['contact']==prior['poses']['contact'])
check('recover_K4_literal',view['poses']['recover']==prior['poses']['recover'])
check('default_matches_raised',view['nodes']['tool']['draw']==view['poses']['raised']['tool']['draw'])
assert all(c['passed']for c in checks)
fixture=HERE.parent/'fixture_pending02.json';f=load(fixture);assert sha(fixture)=='e95ba3a15a9ba9d87e1b29094e647cdb3caf7e8c8b27b557659dc4e9fae644c6'
contract={
 'schema':'south_starter_continuous_head03_preparation','scope':notes,'baseline_request':ref(baseline),'baseline_fixture':ref(fixture),
 'native_view_id':'south-physical03','native_slot':[40,56],'native_atlas':[200,56],'frames':view['frames'],'native_transport_ms':request['job']['durations_ms'],'gameplay_duration_contact_ms':[475,190],
 'changed_operations':{'raised':list(range(5,11)),'advance':list(range(5,11))},'default_matches_raised':True,
 'before_branches':{p:prior['poses'][p]['tool']['draw'][5:11]for p in ['raised','advance']},'after_branches':head,
 'author_reading_S02':'Read real cycle001/010/013/015/025 at1x/4x: compact eye improves exposure, but branches remain narrow and near-symmetric, fork-like at gameplay size. Retain artistically; pixels outside hair are insufficient.',
 'solid_design':'The principal branch has a continuous curved dark boundary and broad mid plane, tapering into one terminal. The counterpoint is shorter and carries no isolated bright pixel. The small dark/mid5x5 eye stays integrated. This changes the metal silhouette rather than adding a block or clipping alpha.',
 'head_projection_same_for_S0_S1_reason':'Frozen S0/S1 use the same rigid angle and hand-vector; proposed head projection is the same solid while body origin advances. No extra drawn distortion is introduced to differentiate identical axes.',
 'drawing_guides_not_real_edges':{'S0':[27,8],'S1':[27,8]},'edge_facts_pending_native_output':True,
 'preserved':['S02 wood and short tail ops0..4 and cap14','S02 compact eye ops11..13','complete body clip.frames/P/S/rig/depth/segments','contact K2/K3 and recover K4 native operations','body/idle source pins','475ms gameplay and190ms contact'],
 'pixel_dimensions_not_approval':'Primary arc is intentionally wider/longer than the counterpoint to survive47/56. Actual connected metal, non-isolated bevel, taper, hidden junction and identity versus K2 must be read from nativeRGBA and full composed cycle.',
 'new_fixture_created':False,'native_jobs_planned':1,'native_jobs_executed':0,'AI_generations':0,'USD_expected':0,'automatic_retry':False,'artistic_approval':False,'publication':False}
save('contract01.json',contract)
save('preflight01.json',{'scope':'Source equality/bounds only; no local raster/preview or artistic approval','passed':len(checks),'failed':0,'checks':checks,'engine_executed':False,'service_executed':False,'PNG_generated':False,'publication':False})
inputs=[baseline,OLD/'recipe_native01.json',OLD/'native_sources01/south-physical02/full.png',fixture,ROOT/'docs/evidence/e1_closure_20261023/S_physical_cycle02_root/report01.json']
for p,h in f['source_hashes'].items():
    path=ROOT/p.removeprefix('res://');assert sha(path)==h
    if path not in inputs:inputs.append(path)
refs=inputs+[HERE/p for p in ['prepare01.py','request01.json','service_call01.json','contract01.json','preflight01.json']]
save('source_handoff01.json',{'scope':notes,'refs':[ref(p)for p in refs],'preflight_passed':len(checks),'body_rig_untouched':True,'S02_not_art_approved':True,'native_jobs_planned':1,'native_jobs_executed':0,'automatic_retry':False,'publication':False})
print(json.dumps({p:sha(HERE/p)for p in ['request01.json','contract01.json','service_call01.json','preflight01.json','source_handoff01.json']},indent=2))
