"""Recover known free Workbench ids; inspect literal PNG/NPZ. Never paints/transforms raster."""
from pathlib import Path
from PIL import Image
import numpy as np,json,hashlib,sys,urllib.request
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
name,identifier=sys.argv[1:];F=ROOT/name/'take01';ledgerpath=ROOT/'rectangular_ledger01.json';ledger=json.loads(ledgerpath.read_text(encoding='utf-8'))
assert identifier in (F/'receipt01.json').read_text(encoding='utf-8')
op={'kind':'own_native_exact_draw','resource':name,'drawing_id':identifier,'request':res(F/'executed_request01.json'),'request_sha256':sha(F/'executed_request01.json'),'receipt':res(F/'receipt01.json'),'receipt_sha256':sha(F/'receipt01.json'),'AI':0,'usd':0}
old=[x for x in ledger['operations']if x.get('resource')==name and x['kind']==op['kind']]
if old:assert old==[op]
else:ledger['operations'].append(op)
assert len(ledger['operations'])<=16;ledgerpath.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
files={}
for filename,route in [('source.png','assets/south/full.png'),('layers.npz','assets/south/layers.npz'),('recipe_server.json','recipe.json')]:
 p=F/filename;url='https://api.pixellab.ai/mcp/pixel-tools/'+identifier+'/'+route
 if not p.exists():
  tmp=p.with_suffix(p.suffix+'.download');urllib.request.urlretrieve(url,tmp);tmp.replace(p)
 files[filename]={'path':res(p),'sha256':sha(p),'url':url}
im=Image.open(F/'source.png').convert('RGBA');a=np.asarray(im);assert set(np.unique(a[:,:,3])).issubset({0,255})
layerstats=[];composite=np.zeros_like(a)
with np.load(F/'layers.npz',allow_pickle=False)as data:
 assert data.files==['host','front','top','fracture']
 for k in data.files:
  l=data[k][0];assert l.shape==a.shape and set(np.unique(l[:,:,3])).issubset({0,255});composite[l[:,:,3]>0]=l[l[:,:,3]>0];layerstats.append({'id':k,'opaque_pixels':int(np.count_nonzero(l[:,:,3]))})
 assert np.array_equal(a,composite)
opaque=set(map(tuple,np.argwhere(a[:,:,3]>0)));components=[]
while opaque:
 first=opaque.pop();stack=[first];n=0
 while stack:
  y,x=stack.pop();n+=1
  for q in [(y-1,x),(y+1,x),(y,x-1),(y,x+1)]:
   if q in opaque:opaque.remove(q);stack.append(q)
 components.append(n)
assert len(components)==1
for s,h in ledger['historical_sources_before'].items():assert sha(PROJECT/s[6:])==h,s
snapshot=F/'ledger_source01.json'
if not snapshot.exists():snapshot.write_bytes(ledgerpath.read_bytes())
measured={'resource':name,'drawing_id':identifier,'files':files,'canvas':list(im.size),'source_RGBA_sha256':hashlib.sha256(a.tobytes()).hexdigest(),'alpha_bounds_native_exclusive':list(im.getbbox()),'alpha_values':[0,255],'opaque_pixels':components[0],'components_4way':components,'layerstats':layerstats,'NPZ_composite_allRGBA_exact':True,'opaque_palette':['#'+bytes(c).hex()for c in sorted(set(map(tuple,a[a[:,:,3]>0])))],'historical_sources_before_after_exact':True,'ledger_snapshot':{'path':res(snapshot),'sha256':sha(snapshot)},'native_art_QA':False,'geometry_pending':True,'Main_pending':True,'AI':0,'usd':0}
p=F/'source_freeze01.json'
if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==measured
else:p.write_text(json.dumps(measured,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'resource':name,'drawing_id':identifier,'source_sha256':sha(F/'source.png'),'freeze_sha256':sha(p),'bounds':measured['alpha_bounds_native_exclusive'],'opaque':components[0],'canvas':list(im.size),'ops_conservative':len(ledger['operations'])}))
