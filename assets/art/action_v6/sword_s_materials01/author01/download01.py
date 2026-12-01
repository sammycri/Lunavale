from pathlib import Path
import json,urllib.request,hashlib,concurrent.futures
P=Path(__file__).parent;tasks=[]
for ident,recipe in [('dc8ee355-d3e1-4fe4-b271-a7fc828a373e','recipe01.json'),('2d8e40e4-cac4-4e9c-b296-0ae40691dda1','recipe02.json')]:
 tasks.append((f'https://api.pixellab.ai/mcp/pixel-tools/{ident}/recipe.json',P/'raw01'/ident/'recipe.json'))
 for v in json.loads((P/recipe).read_text())['job']['views']:
  for n in ['full.png','layers.npz','animation.gif']:tasks.append((f'https://api.pixellab.ai/mcp/pixel-tools/{ident}/assets/{v["id"]}/{n}',P/'raw01'/ident/v['id']/n))
def fetch(t):
 url,p=t;p.parent.mkdir(parents=True,exist_ok=True)
 try:
  with urllib.request.urlopen(url,timeout=40)as f:data=f.read()
  with p.open('xb')as f:f.write(data)
  return dict(url=url,path=str(p.relative_to(P)),sha256=hashlib.sha256(data).hexdigest(),bytes=len(data),ok=True)
 except Exception as e:return dict(url=url,path=str(p.relative_to(P)),error=repr(e),ok=False)
with concurrent.futures.ThreadPoolExecutor(max_workers=4)as pool:records=list(pool.map(fetch,tasks))
report=dict(schema='lv_sword_S_material_download01',records=records,failed=sum(not x['ok']for x in records),manual_free_jobs=2,paid_jobs=0)
with(P/'download_receipt01.json').open('x')as f:json.dump(report,f,indent=2)
print(json.dumps(dict(files=len(records),failed=report['failed'])))
raise SystemExit(bool(report['failed']))
