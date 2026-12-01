"""Refine chronological frame intervals from REAL fixed-source sockets.

The initial planning grid missed discrete raster transitions between samples.
This uses a much denser analytic path plus explicit rounding guard, then the
candidate must pass the real Main/binder/renderer again. No new art or IK.
"""
from pathlib import Path
import json,copy
import numpy as np
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4]
HISTORY=HERE/'interval_refinement01';HISTORY.mkdir(exist_ok=True)
fixture=json.loads((HERE/'fixture.json').read_text());clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right'];frames=clip['frames']
for source,dest in [(HERE/'fixture.json',HISTORY/'initial_fixture.json'),(HERE.parent/'evidence/cycle_pilot01/dense_result.json',HISTORY/'initial_dense_rejection.json')]:
    if not dest.exists():dest.write_bytes(source.read_bytes())
plan=json.loads((HERE/'fixture_provenance.json').read_text());phases=np.linspace(0,.5,100001);scale=47/56;body_scale=54/64
angle=np.where(phases<=.2,np.deg2rad(30+300*phases),np.where(phases<=.35,np.deg2rad(90+400*(phases-.2)),np.deg2rad(150-(50/.15)*(phases-.35))))
tip=np.stack([np.where(phases<=.2,12+20*phases,np.where(phases<=.35,16,16+60*(phases-.35))),np.where(phases<=.2,-33+30*phases,np.where(phases<=.35,-27+(14/.15)*(phases-.2),-13+(1/.15)*(phases-.35)))],axis=1)
rotated_edge=np.stack([10*np.cos(angle)+23*np.sin(angle),10*np.sin(angle)-23*np.cos(angle)],axis=1)*scale
primary=tip-rotated_edge+np.array([32,60])*scale
secondary_delta=np.stack([8*np.sin(angle),-8*np.cos(angle)],axis=1)*scale
guard=.0001
lower=np.floor(primary-guard);upper=np.ceil(primary+guard)
errors=[]
for i,frame in enumerate(frames):
    p=np.array(frame['sockets']['primary_hand'])*body_scale;s=np.array(frame['sockets']['secondary_hand'])*body_scale-secondary_delta
    ep=np.linalg.norm(np.maximum(abs(p-lower),abs(p-upper)),axis=1)
    es=np.linalg.norm(np.maximum(abs(s-lower),abs(s-upper)),axis=1)
    result=np.maximum(ep,es)if frame['sockets']['secondary_active']else ep
    result=result.copy();result[(phases<.2)!= (not frame['sockets']['secondary_active'])]=np.inf
    errors.append(result)
errors=np.array(errors)
n=len(frames);cost=np.full((len(phases),n),np.inf);parent=np.zeros((len(phases),n),dtype=np.int8);cost[0,0]=errors[0,0]
required={round(cell['authoring_phase']/.000005):i for i,cell in enumerate(plan['cells'])}
for k in range(1,len(phases)):
    previous=cost[k-1];advance=np.concatenate([[np.inf],previous[:-1]])
    parent[k]=advance<previous
    cost[k]=np.maximum(np.minimum(previous,advance),errors[:,k])
    if k in required:
        retain=cost[k,required[k]];cost[k]=np.inf;cost[k,required[k]]=retain
choice=np.empty(len(phases),dtype=int);i=n-1
for k in range(len(phases)-1,-1,-1):choice[k]=i;i-=int(parent[k,i])
assert i==0
worst=float(cost[-1,-1])
if worst>=1.90:
    selected_errors=errors[choice,np.arange(len(phases))];at=int(np.argmax(selected_errors))
    minimum=np.min(errors,axis=0);bad=minimum>1.90;indices=np.flatnonzero(bad);components=[]
    for group in np.split(indices,np.where(np.diff(indices)>1)[0]+1):
        if len(group):components.append({'begin':float(phases[group[0]]),'end':float(phases[group[-1]]),'worst':float(minimum[group].max()),'suggested_new_phase':float(phases[group[np.argmax(minimum[group])]])})
    (HISTORY/'uncovered_real_intervals.json').write_text(json.dumps({'worst':worst,'components':components,'no_art_changed':True,'included_cost':0,'usd':0},indent=2)+'\n')
    print(json.dumps({'reason':'existing_cells_do_not_cover_guarded_path','worst':worst,'phase':float(phases[at]),'cell':int(choice[at]),'uncovered_components':components,'min_per_phase_worst':float(minimum.max())}))
    raise RuntimeError('Real fixed-source cells do not fit guarded raster coverage; author missing cells instead of increasing2px tolerance.')
safe=[]
for i in range(n):
    anchor=round(plan['cells'][i]['authoring_phase']/.000005);left=right=anchor
    while left>0 and errors[i,left-1]<1.99:left-=1
    while right<len(phases)-1 and errors[i,right+1]<1.99:right+=1
    safe.append((float(phases[left]),float(phases[right])))
starts=[0.0];no_overlap=[]
for i in range(1,n):
    low=max(safe[i][0],plan['cells'][i-1]['authoring_phase']+.0000001)
    high=min(safe[i-1][1],plan['cells'][i]['authoring_phase'])
    if low>high and frames[i]['sockets']['secondary_active']==frames[i-1]['sockets']['secondary_active']:no_overlap.append({'next_frame':i,'previous_safe_end':high,'next_safe_begin':low,'phase':(low+high)/2})
    # Midpoint of the common safe interval leaves real time margin on BOTH
    # sides of rounding discontinuities; never extend a sampled cell to the
    # next sample's timestamp and assume the unsampled gap is still safe.
    boundary=(low+high)/2
    if frames[i]['sockets']['secondary_active']!=frames[i-1]['sockets']['secondary_active']:boundary=.2
    starts.append(boundary)
if no_overlap:
    (HISTORY/'no_overlap.json').write_text(json.dumps(no_overlap,indent=2)+'\n')
    raise RuntimeError('Need real bridging palms at finite-precision raster thresholds: '+json.dumps(no_overlap))
records=[]
for i,frame in enumerate(frames):
    start=starts[i];end=starts[i+1]if i+1<n else .5000001
    selected=np.flatnonzero((phases>=start)&(phases<end))
    frame['start_phase']=start
    records.append({'frame':i,'authoring_phase':plan['cells'][i]['authoring_phase'],'start_phase':start,'end_phase_exclusive':end,'worst_all_fractional_origins_with_guard':float(errors[i,selected].max()),'safe_component':safe[i],'sockets_unchanged':True})
clip['review_status']='full_cycle_candidate_refined_intervals_dense_preflight_pending'
(HERE/'fixture.json').write_text(json.dumps(fixture,indent=2)+'\n',encoding='utf8')
report={'scope':'Metadata-only chronological interval refinement from actual source sockets; first real Main rejection retained. Common-safe-overlap midpoint leaves margin on BOTH sides; continuous interval certificate still required. No source hand coordinates, PNG, stroke or tolerance changes. Must pass actual Main/binder dense check next.','analytical_step':.000005,'phase_samples':len(phases),'rounding_guard_logical':guard,'worst_analytical_bound':max(r['worst_all_fractional_origins_with_guard']for r in records),'cells':records,'body_cells':n,'included_cost':0,'usd':0}
(HISTORY/'refined_intervals.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
print(json.dumps({k:v for k,v in report.items()if k!='cells'}))
