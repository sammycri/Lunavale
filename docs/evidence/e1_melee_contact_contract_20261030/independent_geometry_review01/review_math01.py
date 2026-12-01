"""Independent exact rational convex minimization + explicit F32 model. No engine."""
from pathlib import Path
from fractions import Fraction as Q
import hashlib,json,random
import numpy as np
R=Path(__file__).resolve().parents[4];O=Path(__file__).resolve().parent
F=np.float32
def v(a):return np.array(a,dtype=F)
def dot(a,b):return F(F(a[0]*b[0])+F(a[1]*b[1]))
def rational(x):return Q(float(x))
def exact_distance(a,b,lo,hi):
 # Independent oracle: minimize convex squared distance from p(t) to the box.
 # Split t where p(t) crosses a slab; solve the resulting quadratic per interval.
 a=list(map(rational,a));b=list(map(rational,b));lo=list(map(rational,lo));hi=list(map(rational,hi))
 d=[b[i]-a[i]for i in range(2)];cuts={Q(0),Q(1)}
 for i in range(2):
  if d[i]:
   for bound in [lo[i],hi[i]]:
    t=(bound-a[i])/d[i]
    if 0<t<1:cuts.add(t)
 cuts=sorted(cuts)
 def dist(t):
  p=[a[i]+d[i]*t for i in range(2)]
  return sum((max(lo[i]-p[i],Q(0),p[i]-hi[i]))**2 for i in range(2))
 candidates=list(cuts)
 for left,right in zip(cuts,cuts[1:]):
  mid=(left+right)/2;alpha=Q(0);beta=Q(0)
  for i in range(2):
   p=a[i]+d[i]*mid
   if p<lo[i]:k=a[i]-lo[i]
   elif p>hi[i]:k=a[i]-hi[i]
   else:continue
   alpha+=d[i]**2;beta+=2*k*d[i]
  if alpha:candidates.append(max(left,min(right,-beta/(2*alpha))))
 return min(dist(t)for t in candidates)

def projected(p,a,b):
 d=b-a;n=dot(d,d)
 if n==0:return a.copy()
 t=F(max(0,min(1,float(dot(p-a,d))/float(n))))
 return a+d*t
def f32_model(a,b,lo,hi):
 # Deliberately a MODEL of the supplied code, not the independent oracle.
 d=b-a;enter=0.;leave=1.;intersects=True
 for axis in [0,1]:
  if d[axis]==0:
   if a[axis]<lo[axis]or a[axis]>hi[axis]:intersects=False
  else:
   t0=(float(lo[axis])-float(a[axis]))/float(d[axis]);t1=(float(hi[axis])-float(a[axis]))/float(d[axis])
   enter=max(enter,min(t0,t1));leave=min(leave,max(t0,t1))
 if intersects and enter<=leave:
  p=np.minimum(np.maximum(a+d*F(enter),lo),hi);return 0.,p,p
 best=(float('inf'),None,None)
 for endpoint in [a,b]:
  target=np.minimum(np.maximum(endpoint,lo),hi);dist=float(dot(endpoint-target,endpoint-target))
  if dist<best[0]:best=(dist,endpoint,target)
 for corner in [lo,v([hi[0],lo[1]]),hi,v([lo[0],hi[1]])]:
  near=projected(corner,a,b);dist=float(dot(near-corner,near-corner))
  if dist<best[0]:best=(dist,near,corner)
 return best

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
paths=['scripts/review/melee_contact_e01.gd','tests/test_melee_contact_e_geometry01.gd','docs/evidence/e1_melee_contact_contract_20261030/proposal01/proposal01.json','docs/evidence/e1_melee_contact_contract_20261030/pilot01/decision01.json','test-results/e1_melee_contact_contract_20261030/geometry01/native/report01.json','test-results/e1_melee_contact_contract_20261030/geometry01/run_record01.json']
pins={p:sha(R/p)for p in paths};A=v([17,-18]);B=v([33,-6]);off=v([-10,-18]);size=v([20,16])
records=[];mismatch=[]
def observe(label,a,b,lo,hi,expected=None):
 exact=exact_distance(a,b,lo,hi);model,p,t=f32_model(a,b,lo,hi)
 row={'label':label,'a':a.tolist(),'b':b.tolist(),'rect_min':lo.tolist(),'rect_max':hi.tolist(),'exact_d2_fraction':str(exact),'exact_d2':float(exact),'F32_model_d2':model,'exact_hit':exact<=9,'F32_model_hit':model<=9}
 if expected is not None:assert exact==Q(expected),(label,exact,expected)
 records.append(row)
 if (exact<=9)!=(model<=9):mismatch.append(row)
 return row
controls=[([0,0],[10,0],[4,-1],[6,1],0),([0,0],[10,0],[4,3],[6,5],9),([0,0],[0,10],[3,4],[5,6],9),([0,0],[0,0],[3,4],[5,6],25),([0,0],[10,10],[4,4],[6,6],0),([-4,0],[0,0],[0,0],[2,2],0),([0,0],[10,0],[4,0],[4,0],0),([0,0],[10,0],[4,3],[4,3],9),([0,0],[0,0],[0,0],[0,0],0),([1,1],[1,1],[0,0],[2,2],0)]
for i,(a,b,lo,hi,d)in enumerate(controls):observe('analytic_degenerate_'+str(i),v(a),v(b),v(lo),v(hi),d)
contexts=[([12,0],True),([24,0],True),([36,0],True),([46-1/64,0],True),([46,0],True),([46+1/64,0],False),([60,0],False),([-24,0],False),([-45,0],False),([80,0],False),([24,30],False),([24,-40],False)]
for origin in [v([0,0]),v([669.8662109375,640]),v([-1024.25,815.375])]:
 for delta,hit in contexts:
  feet=origin+v(delta);lo=feet-origin+off;hi=lo+size
  row=observe('published_native_context',A,B,lo,hi)
  assert row['exact_hit']==hit
for side in [-1,1]:
 for x in [20,22.125,24,25.5,28,30.75]:
  y=(3*x-123-15*side)/4
  for yy in [np.nextafter(F(y),F(-np.inf)),F(y),np.nextafter(F(y),F(np.inf))]:
   corner=v([x,yy]);lo=corner-v([20,0])if side==-1 else corner-v([0,16]);hi=lo+size
   observe('oblique_tangent_ULP_'+str(side),A,B,lo,hi)
rng=random.Random(27000709)
for i in range(384):
 lo=v([rng.randrange(-192,577)/8,rng.randrange(-384,129)/8]);hi=lo+size
 observe('finite_grid_'+str(i),A,B,lo,hi)
# Exact easy world-witness counterexample. Both Vector2 inputs are finite.
origin=v([100,14.5]);feet=v([124,14.5+2**-20]);lo=feet-origin+off;hi=lo+size
d2,axis,target=f32_model(A,B,lo,hi);impact=origin+target;worldlo=feet+off;worldhi=worldlo+size
inside=bool(np.all(impact>=worldlo)and np.all(impact<=worldhi))
assert d2==0 and not inside
witness={'status':'F32_MODEL_COUNTEREXAMPLE_REQUIRES_ROOT_NATIVE_CONFIRMATION','origin':origin.tolist(),'enemy_feet':feet.tolist(),'relative_rect_min':lo.tolist(),'relative_rect_max':hi.tolist(),'distance_squared':d2,'impact_point':impact.tolist(),'actual_body_min':worldlo.tolist(),'actual_body_max':worldhi.tolist(),'closed_contains_impact':inside,'outside_y':float(worldlo[1]-impact[1]),'collision_itself_is_still_true':True,'cause':'Relative rectangle adds -18 at magnitude18, losing the2^-20 component before world witness recomposition; real world body adds -18 to feet at14.5 and retains it.','no_geometry_growth_recommended':True}
native=json.loads((R/paths[4]).read_text(encoding='utf-8-sig'))
assert native['checks']==78 and native['failures']==[]
assert pins=={p:sha(R/p)for p in paths}
result={'schema':'lv_independent_melee_geometry_review01','code_author':'Root','reviewer_independent_of_code_author':True,'source_hashes':pins,'native_existing':{'checks':78,'failures':0,'independently_executed_here':False},'oracle':'Exact Fraction convex piecewise quadratic minimization on actual F32 rectangle coordinates; independent of source endpoint/corner algorithm','model_limit':'NumPy explicit F32 vector/scalar operations model source arithmetic; not an execution of Godot or its compiler. All model counterexamples need native confirmation.','observations':len(records),'predicate_model_oracle_disagreements':mismatch,'records':records,'world_witness_counterexample':witness,'verdict':'GEOMETRIC_ALGORITHM_STRUCTURALLY_FAVORABLE_FOR_NORMALIZED_RECTANGLES; WORLD_WITNESS_CLAIM_RETAINED_PENDING_NATIVE_COUNTERPROOF','scope_limits':['Only E/starter/slime candidate; not other blades, bodies, Main or production.','Translation preserves exact local math, but quantization of world inputs and relative/world witness association is finite precision, not universal invariance.','Generic segment_rectangle assumes finite normalized rectangle and endpoints; evaluate supplies fixed positive slime size but extreme finite coordinate overflow is not guarded.','No alpha/texture participates in hit decision.','No engine or source/helper modification.']}
with (O/'review01.json').open('x',encoding='utf-8')as f:json.dump(result,f,indent=2);f.write('\n')
print(json.dumps({'observations':len(records),'predicate_model_disagreements':len(mismatch),'witness_counterexample':witness,'report_sha256':sha(O/'review01.json')}))
