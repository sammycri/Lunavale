"""Select a finite authorship schedule before drawing, from actual h3 samples.

This is target planning only, not a claim that future PNG palms exist. Final
interval validation must call the real Main/binder/renderer on recovered art.
"""
from pathlib import Path
import json,hashlib
import numpy as np

HERE=Path(__file__).resolve().parent
data=json.loads((HERE/'stroke_samples.json').read_text())
rows=data['samples'];t=np.array([p['phase']for p in rows]);p=np.array([r['primary']for r in rows]);s=np.array([r['secondary_grip']for r in rows])
scale=data['scale'];body_factor=54/64
primary_rigid=p*scale;secondary_delta=(s-p)*scale
lower=np.floor(primary_rigid);upper=np.ceil(primary_rigid)
limit=1.85

def err(index):
    # For any actor fractional x/y, rounded body_origin minus rounded tool
    # origin can take floor(-P*s) or ceil(-P*s), independently per axis.
    # This exactly bounds the ordinary full64canvas->54destination rule.
    h=p[index]*body_factor
    e=np.maximum(np.abs(h-lower),np.abs(h-upper))
    ep=np.linalg.norm(e,axis=1)
    h2=s[index]*body_factor-secondary_delta
    es=np.linalg.norm(np.maximum(np.abs(h2-lower),np.abs(h2-upper)),axis=1)
    result=np.maximum(ep,es)if t[index]>=.2 else ep
    result=result.copy()
    result[(t<.2)!=(t[index]<.2)]=np.inf
    return result

anchors={round(x/.00025)for x in[0,.08,.16,.18,.2,.323,.35,.5]}
cache={i:err(i)for i in anchors}
def chronological_path(order,error):
    # Minimax dynamic programming prevents rounding-induced nearest-pose
    # reversals. Every authored phase must visit its own cell; states only
    # stay or advance one cell. No clock change or per-frame socket movement.
    n=len(order);cost=np.full((len(rows),n),np.inf);parent=np.zeros((len(rows),n),dtype=np.int8)
    cost[0,0]=error[0,0];required={index:rank for rank,index in enumerate(order)}
    for k in range(1,len(rows)):
        for i in range(n):
            if k in required and required[k]!=i:continue
            stay=cost[k-1,i];advance=cost[k-1,i-1]if i else np.inf
            if advance<stay:previous=advance;parent[k,i]=1
            else:previous=stay
            cost[k,i]=max(previous,error[i,k])
    choice=np.empty(len(rows),dtype=int);i=n-1
    for k in range(len(rows)-1,-1,-1):choice[k]=i;i-=int(parent[k,i])
    return choice,error[choice,np.arange(len(rows))]
while True:
    order=sorted(anchors);error=np.stack([cache[i]for i in order]);choice,best=chronological_path(order,error)
    worst=int(np.argmax(best))
    if best[worst]<=limit:break
    if len(anchors)>=40:raise RuntimeError('Cannot fit target schedule in40body cells; do not author beyond cap.')
    assert worst not in anchors
    anchors.add(worst);cache[worst]=err(worst)
order=sorted(anchors)
error=np.stack([cache[i]for i in order]);choice,best=chronological_path(order,error)
assert np.all(np.diff(choice)>=0),'Nearest target schedule would reverse frame order; needs an explicit chronological solution.'
starts=[0.0]
for rank in range(1,len(order)):
    selected=np.flatnonzero(choice==rank);assert len(selected)>0
    starts.append(float(t[selected[0]]))
existing={0:'preparation_phase0',.08:'prefix_plan01/phase008',.16:'prefix_plan01/phase016',.18:'prefix_plan01/phase018',.2:'preparation_phase020/revision03',.35:'near_contact_phase035',.5:'grip_revision_02/contact_body'}
cells=[]
for rank,index in enumerate(order):
    phase=float(t[index]);selected=choice==rank
    cells.append({'index':rank,'phase':phase,'start_phase':starts[rank],
        'end_phase_exclusive':starts[rank+1]if rank+1<len(starts)else.5000001,
        'h3_time':float(rows[index]['elapsed']),'existing_source':existing.get(phase),
        'new_authorship':phase not in existing,'primary_target':p[index].tolist(),'secondary_grip_target':s[index].tolist(),
        'secondary_active':phase>=.2,'rotation':rows[index]['rotation'],'tip':rows[index]['tip'],
        'worst_target_grip_error_all_fractional_origins_sampled_phases':float(best[selected].max())})
new=sum(c['new_authorship']for c in cells)
out={'scope':'Planning targets only before any new cycle art. Existing seven poses preserved; missing bodies not claimed authored or tested. Dense Main/binder/raster validation still required after recovery.',
    'profile_revision':data['revision'],'sampled_phases':len(rows),'phase_step':.00025,'body_cell_limit':40,
    'total_body_cells':len(cells),'existing_body_cells':len(cells)-new,'new_body_cells':new,
    'new_raster_layers_if_two_per_cell':new*2,'unique_body_pngs_if_existing_layers_reused':len(cells)*2+2,
    'counting_note':'Counts both body cells and unique PNG layers explicitly; head/torso are shared. Cap wording must be reconciled if40means PNG layers rather than body cells; no cap evasion by atlas packing.',
    'phase_limit':.5,'target_grip_limit':limit,'worst_target_grip_bound':float(best.max()),
    'rounding_bound':'At every sampled h3 phase, allow all independent fractional actor x/y origins. Full64canvas destination rounds to54x54; exact extrema floor/ceil of primary native*s. No increased2pxrenderer tolerance; .15pxguard for planning/sampling.',
    'selection_monotonic':True,'near_first_contact_anchor':.323,'cells':cells,
    'gpu':False,'new_art_started':False,'included_cost':0,'usd':0,
    'source_sha256':hashlib.sha256((HERE/'stroke_samples.json').read_bytes()).hexdigest()}
(HERE/'schedule.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf8')
print(json.dumps({k:out[k]for k in['total_body_cells','existing_body_cells','new_body_cells','new_raster_layers_if_two_per_cell','unique_body_pngs_if_existing_layers_reused','worst_target_grip_bound']},indent=2))
print('phases:',','.join(f'{cell["phase"]:.5f}'for cell in cells))
