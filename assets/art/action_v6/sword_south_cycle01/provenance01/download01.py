from pathlib import Path
import json,urllib.request,hashlib,concurrent.futures
P=Path(__file__).parent;tasks=[]
for ident,recipe in [('8ca21edb-01ba-4172-8401-5f3111a9979f','body_recipe01.json'),('20bebbe8-9a1e-4549-ac6b-b57877364276','equipment_recipe01.json')]:
 tasks.append((f'https://api.pixellab.ai/mcp/pixel-tools/{ident}/recipe.json',P/'raw01'/ident/'recipe.json'))
 for v in json.loads((P/recipe).read_text())['job']['views']:
  for n in ['full.png','layers.npz','animation.gif']:tasks.append((f'https://api.pixellab.ai/mcp/pixel-tools/{ident}/assets/{v["id"]}/{n}',P/'raw01'/ident/v['id']/n))
def fetch(t):
 url,p=t;p.parent.mkdir(parents=True,exist_ok=True)
 try:
  with urllib.request.urlopen(url,timeout=40)as f:data=f.read()
  with p.open('xb')as f:f.write(data)
  return dict(url=url,path=str(p.relative_to(P)),sha256=hashlib.sha256(data).hexdigest(),bytes=len(data),ok=True)
 except Exception as e:return dict(url=url,path=str(p.relative_to(P)),ok=False,error=repr(e))
with concurrent.futures.ThreadPoolExecutor(max_workers=4)as pool:r=list(pool.map(fetch,tasks))
report=dict(schema='lv_sword_S_cycle_download01',records=r,failed=sum(not x['ok'] for x in r),manual_free_jobs=2,paid_jobs=0)
with (P/'download_receipt01.json').open('x')as f:json.dump(report,f,indent=2)
print(json.dumps(dict(files=len(r),failed=report['failed'])))
raise SystemExit(bool(report['failed']))
