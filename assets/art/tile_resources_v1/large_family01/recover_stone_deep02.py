"""Recover a known exact free take02 id and read original RGBA/NPZ only."""
from pathlib import Path
from PIL import Image
import numpy as np,hashlib,json,urllib.request
R=Path(__file__).resolve().parent;P=R.parents[3];F=R/'stone_1x2/take02';identifier='d7829a2e-f561-47f0-9309-81e50b9a4877'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(P).as_posix()
ledgerp=R/'rectangular_ledger02.json';ledger=json.loads(ledgerp.read_text(encoding='utf-8'));op={'kind':'own_native_exact_draw_retake','resource':'stone_1x2_take02','drawing_id':identifier,'request':res(F/'executed_request02.json'),'request_sha256':sha(F/'executed_request02.json'),'receipt':res(F/'receipt02.json'),'receipt_sha256':sha(F/'receipt02.json'),'AI':0,'usd':0}
prior=[x for x in ledger['operations']if x['kind']==op['kind']]
if prior:assert prior==[op]
else:ledger['operations'].append(op)
assert len(ledger['operations'])<=16;ledgerp.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8');files={}
for file,route in [('source.png','assets/south/full.png'),('layers.npz','assets/south/layers.npz'),('recipe_server.json','recipe.json')]:
 p=F/file;url='https://api.pixellab.ai/mcp/pixel-tools/'+identifier+'/'+route
 if not p.exists():
  temp=p.with_suffix(p.suffix+'.download');urllib.request.urlretrieve(url,temp);temp.replace(p)
 files[file]={'path':res(p),'sha256':sha(p),'url':url}
im=Image.open(F/'source.png').convert('RGBA');a=np.asarray(im);assert im.size==(40,80)and set(np.unique(a[:,:,3]))=={0,255};composite=np.zeros_like(a);stats=[]
with np.load(F/'layers.npz',allow_pickle=False)as npz:
 assert npz.files==['host','front','top','fracture']
 for n in npz.files:
  l=npz[n][0];assert l.shape==a.shape and set(np.unique(l[:,:,3])).issubset({0,255});composite[l[:,:,3]>0]=l[l[:,:,3]>0];stats.append({'layer':n,'opaque':int(np.count_nonzero(l[:,:,3]))})
 assert np.array_equal(composite,a)
todo=set(map(tuple,np.argwhere(a[:,:,3]>0)));components=[]
while todo:
 stack=[todo.pop()];n=0
 while stack:
  y,x=stack.pop();n+=1
  for q in [(y-1,x),(y+1,x),(y,x-1),(y,x+1)]:
   if q in todo:todo.remove(q);stack.append(q)
 components.append(n)
assert len(components)==1
plan=json.loads((F/'art_direction02.json').read_text(encoding='utf-8'))
for p in plan['protected_refs']:assert sha(P/p['path'][6:])==p['sha256'],p
snap=F/'ledger_source02.json'
if not snap.exists():snap.write_bytes(ledgerp.read_bytes())
d={'drawing_id':identifier,'source_canvas':[40,80],'files':files,'source_RGBA_sha256':hashlib.sha256(a.tobytes()).hexdigest(),'alpha_bounds_native_exclusive':list(im.getbbox()),'opaque_pixels':components[0],'components_4way':components,'alpha_only0_255':True,'NPZ_allRGBA_composite_exact':True,'layers':stats,'all_protected_take01_and_context_refs_unchanged':True,'ledger_snapshot':{'path':res(snap),'sha256':sha(snap)},'native_QA_approved':False,'geometry_pending':True,'Main_pending':True,'AI':0,'usd':0}
q=F/'source_freeze02.json'
if q.exists():assert json.loads(q.read_text(encoding='utf-8'))==d
else:q.write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'source_sha256':sha(F/'source.png'),'freeze_sha256':sha(q),'bounds':d['alpha_bounds_native_exclusive'],'opaque':components[0],'free_calls':len(ledger['operations'])}))
