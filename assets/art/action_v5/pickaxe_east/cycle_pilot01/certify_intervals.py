"""Continuous interval enclosure, separate from empirical Main sampling.

Uses exact h3 linear-tip/linear-angle pieces, sin/cos extrema, interval
arithmetic, and directed conservative floor/ceil bounds. Subdivision tightens
enclosures; it never treats a finite phase grid as proof between samples.
"""
from pathlib import Path
import math,json,hashlib
import numpy as np
HERE=Path(__file__).resolve().parent
fixture=json.loads((HERE/'fixture.json').read_text());clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right'];frames=clip['frames']
SCALE=47/56;BODY=54/64;ROUND_GUARD=.01;HAND_GUARD=.0001;LIMIT=2.0
KEYS=[(0,(12,-33),math.radians(30)),(.2,(16,-27),math.radians(90)),(.35,(16,-13),math.radians(150)),(.5,(25,-12),math.radians(100))]
def trig_interval(a,b,kind):
    f=math.sin if kind=='sin'else math.cos
    values=[f(a),f(b)];origin=math.pi/2 if kind=='sin'else 0
    for k in range(math.floor((a-origin)/math.pi)-1,math.ceil((b-origin)/math.pi)+2):
        t=origin+k*math.pi
        if a<=t<=b:values.append(f(t))
    return np.array([min(values),max(values)])
def multiply(interval,c):return interval*c if c>=0 else interval[::-1]*c
def minus(a,b):return np.array([a[0]-b[1],a[1]-b[0]])
def component_error(hand,relative):return max(abs(hand-relative[0]),abs(hand-relative[1]))+HAND_GUARD
def enclosure(frame,left,right,key):
    a,b=KEYS[key],KEYS[key+1]
    def pose(t):
        u=(t-a[0])/(b[0]-a[0]);return np.array(a[1])+(np.array(b[1])-a[1])*u,a[2]+(b[2]-a[2])*u
    t0,r0=pose(left);t1,r1=pose(right)
    sin=trig_interval(min(r0,r1),max(r0,r1),'sin');cos=trig_interval(min(r0,r1),max(r0,r1),'cos')
    tip=[np.array([min(t0[i],t1[i]),max(t0[i],t1[i])])for i in range(2)]
    edge=[multiply(cos,10)+multiply(sin,23),multiply(sin,10)+multiply(cos,-23)]
    primary=[minus(tip[i],edge[i]*SCALE)+[32*SCALE,60*SCALE][i]for i in range(2)]
    relative=[np.array([math.floor(p[0]-ROUND_GUARD),math.ceil(p[1]+ROUND_GUARD)])for p in primary]
    p=np.array(frame['sockets']['primary_hand'])*BODY
    ep=math.hypot(*(component_error(p[i],relative[i])for i in range(2)))
    es=0.0
    if frame['sockets']['secondary_active']:
        s=np.array(frame['sockets']['secondary_hand'])*BODY
        delta=[sin*(8*SCALE),cos*(-8*SCALE)]
        # Multiplication by a negative coefficient must reverse the range.
        delta[1]=multiply(cos,-8*SCALE)
        target=[relative[i]+delta[i]for i in range(2)]
        es=math.hypot(*(component_error(s[i],target[i])for i in range(2)))
    return ep,es
records=[];failures=[]
for i,frame in enumerate(frames):
    left=frame['start_phase'];right=frames[i+1]['start_phase']if i+1<len(frames)else.5
    cuts=sorted({left,right,*[k[0]for k in KEYS if left<k[0]<right]});stack=[]
    for a,b in zip(cuts,cuts[1:]):
        key=next(k for k in range(3)if KEYS[k][0]<= (a+b)/2<=KEYS[k+1][0]);stack.append((a,b,key,0))
    leaves=[]
    while stack:
        a,b,key,depth=stack.pop();p,s=enclosure(frame,a,b,key)
        if max(p,s)<LIMIT:
            leaves.append({'from_inclusive':a,'to_inclusive':b,'primary_bound':p,'active_secondary_bound':s});continue
        if depth>=32 or b-a<1e-12:
            failures.append({'frame':i,'from':a,'to':b,'primary_bound':p,'secondary_bound':s});break
        mid=(a+b)/2;stack.extend([(a,mid,key,depth+1),(mid,b,key,depth+1)])
    records.append({'frame':i,'selection_interval':{'from_inclusive':left,'to_exclusive':right,'last_endpoint_inclusive':i==len(frames)-1},'proof_endpoint_policy':'Closed enclosures are stronger than each half-open selection interval; last includes .50.','certified_subintervals':leaves,'worst_primary_bound':max([x['primary_bound']for x in leaves],default=0),'worst_secondary_bound':max([x['active_secondary_bound']for x in leaves],default=0)})
okay=not failures
report={'scope':'CONTINUOUS real-fixed-socket mathematical enclosure, separate from dense empirical Main checks. Every interval is partitioned into exact h3 pieces and conservatively enclosed with sin/cos extrema, outward raster floor/ceil bounds; no grid extrapolation.','okay':okay,'body_cells':len(frames),'fixture_sha256':hashlib.sha256((HERE/'fixture.json').read_bytes()).hexdigest(),'h3_keys':KEYS,'all_fractional_actor_x_y':True,'declared_float_domain':{'max_absolute_world_feet_coordinate':8192,'geometric_rounding_guard_pixels':ROUND_GUARD,'hand_coordinate_guard_pixels':HAND_GUARD,'note':'Conservative .01pixel guard exceeds accumulated float32 source/rigid-transform cancellation error in this stated world domain. Does not assert unbounded-world or arbitrary shader transforms.'},'limit':LIMIT,'worst_primary_bound':max(r['worst_primary_bound']for r in records),'worst_active_secondary_bound':max(r['worst_secondary_bound']for r in records),'certified_leaf_intervals':sum(len(r['certified_subintervals'])for r in records),'intervals':records,'failures':failures,'not_anatomy_or_temporal_acceptance':True,'normal_publication':False,'included_cost':0,'usd':0}
(HERE/'continuous_interval_certificate.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
print(json.dumps({k:v for k,v in report.items()if k not in ['intervals','h3_keys']}))
raise SystemExit(0 if okay else 1)
