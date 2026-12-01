"""Successor fixing the fixture's stored size; preserves every public bound/oracle."""
from pathlib import Path
import hashlib,json
import numpy as np
O=Path(__file__).resolve().parent
before=json.loads((O/'native_cases02.json').read_text())
after=json.loads(json.dumps(before));after['schema']='lv_independent_melee_native_oracles03'
changed=[]
for row in after['cases']:
 if row['rect_size']!=[20.0,16.0]:changed.append(row['id'])
 row['rect_size']=[20.0,16.0]
 end=np.array(row['rect_min'],dtype=np.float32)+np.array(row['rect_size'],dtype=np.float32)
 assert end.tolist()==row['rect_end'],row['id']
after['correction']='Stored Rect2.size is20x16, not F32(end-position). All public min/end coordinates and exact Fraction expectations remain literal02.'
with (O/'native_cases03.json').open('x',encoding='utf-8')as f:json.dump(after,f,indent=2);f.write('\n')
assert all({k:v for k,v in a.items()if k!='rect_size'}=={k:v for k,v in b.items()if k!='rect_size'}for a,b in zip(before['cases'],after['cases']))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
receipt={'schema':'lv_independent_oracle_fixture_correction03','old_fixture_sha256':sha(O/'native_cases02.json'),'new_fixture_sha256':sha(O/'native_cases03.json'),'changed_size_ids':changed,'reason':'End is a public F32 rounded value; subtracting position from it does not recover stored size. QA02 assigned20.000061 at the1024 transition; actual slime still stores20.','root_native02_diagnostics':'12 Fixture-is-actual checks fail due to this authored fixture mistake;14 CLOSED_MATH_BOUNDARY failures are separate native predicate precision observations.','public_min_end_and_exact_oracles_all_preserved':True,'root_helpers_not_changed':True,'engine_executed_here':False}
with (O/'fixture_correction03.json').open('x',encoding='utf-8')as f:json.dump(receipt,f,indent=2);f.write('\n')
print(json.dumps({'sha256':sha(O/'native_cases03.json'),'changed_ids':changed}))
