"""Independent exact-rational fixtures; creates no sprites, helper changes or engine."""
from pathlib import Path
from fractions import Fraction as Q
import numpy as np,ast,json,hashlib
O=Path(__file__).resolve().parent
# Reuse only the already reviewed independent pure oracle functions, not the
# root helper algorithm or the old script's report-writing top-level statements.
source=O/'review_math01.py';tree=ast.parse(source.read_text())
defs=[n for n in tree.body if isinstance(n,ast.FunctionDef)and n.name in ['rational','exact_distance']]
env={'Q':Q};exec(compile(ast.Module(body=defs,type_ignores=[]),str(source),'exec'),env)
F=np.float32;v=lambda p:np.array(p,dtype=F)
A=v([17,-18]);B=v([33,-6]);size=v([20,16]);offset=v([-10,-18])
rows=[]
def append(label,a,b,lo,hi,kind,origin=None,feet=None):
 d=env['exact_distance'](a,b,lo,hi)
 row={'id':len(rows),'label':label,'kind':kind,'a':a.tolist(),'b':b.tolist(),'rect_min':lo.tolist(),'rect_size':(hi-lo).tolist(),'rect_end':hi.tolist(),'expected_closed_hit':d<=9,'exact_d2':float(d),'exact_fraction':str(d)}
 if origin is not None:row.update(origin=origin.tolist(),enemy_feet=feet.tolist())
 rows.append(row)
for origin in [v([0,0]),v([600,640]),v([1000.00018310546875,640])]:
 for x in [24,25.5,28,30.75]:
  y=(3*x-108)/4
  nominal=origin+v([x-10,y+18])
  for direction in [-1,0,1]:
   feet=nominal.copy()
   if direction:feet[1]=np.nextafter(feet[1],F(np.inf if direction>0 else -np.inf))
   lo=feet+offset;hi=lo+size
   append('slime_foot_ULP_'+str(direction),origin+A,origin+B,lo,hi,'real_slime_body_from_feet',origin,feet)
# Keep all four generic representable Rect2 controls from QA01; only some
# survive a feet->body roundtrip. The label does not pretend they all do.
prior=json.loads((O/'review01.json').read_text())
for row in prior['predicate_model_oracle_disagreements']:
 lo=v(row['rect_min']);hi=lo+size
 append('QA01_generic_representable_Rect2',A,B,lo,hi,'generic_rect_not_all_reachable_from_slime_feet')
o=v([1000.00018310546875,640]);feet=v([1046.000244140625,640]);lo=feet+offset
append('public_world_endpoint_tangent_vs_old_relative_refusal',o+A,o+B,lo,lo+size,'real_slime_body_from_feet',o,feet)
data={'schema':'lv_independent_melee_native_oracles02','semantics':'Closed Euclidean capsule of radius3 at the public F32 endpoints, versus public F32 Rect2 bounds. Oracle uses exact rational arithmetic; no added epsilon or grown shape.','oracle_source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'cases':rows,'case_count':len(rows),'real_slime_cases':sum(x['kind']=='real_slime_body_from_feet'for x in rows),'generic_rect_cases':4,'F32_native_results_not_claimed':True}
with (O/'native_cases02.json').open('x',encoding='utf-8')as f:json.dump(data,f,indent=2);f.write('\n')
print(json.dumps({'cases':len(rows),'real_slime':data['real_slime_cases'],'sha256':hashlib.sha256((O/'native_cases02.json').read_bytes()).hexdigest()}))
