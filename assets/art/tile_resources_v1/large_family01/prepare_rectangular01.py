"""Prepare native recipes/metadata only; no raster creation and no engine use."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
ledgerpath=ROOT/'rectangular_ledger01.json'
assert not ledgerpath.exists(),'Recover existing ledger/jobs instead of starting again'
hist={}
for s in ['stone_2x2/take02/source.png','stone_2x2/take02/layers.npz','stone_2x2/take02/variant_pending02.json','stone_2x1/recipe_authored01.json','stone_2x1/geometry_design01.json','stone_1x2/recipe_authored01.json','stone_1x2/geometry_design01.json']:
 p=ROOT/s;hist['res://'+p.relative_to(PROJECT).as_posix()]=sha(p)
ledger={'authorization':'ROOT_20261022_POST_BL01105_CLOSED_FREE_RECTANGULAR_STONE_2x1_THEN_1x2','free_operation_limit':16,'AI_generation_limit':0,'included_AI_spent':0,'usd_spent':0,'paid_fallback':False,'historical_sources_before':hist,'operations':[{'kind':'documentation_read','argv':['describe','start'],'image_operation':False,'AI':0,'usd':0},{'kind':'documentation_read','argv':['describe','draw'],'image_operation':False,'AI':0,'usd':0}],'stage':'prepared_requests_no_image_operation_yet'}
ledgerpath.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
requests={}
for name in ['stone_2x1','stone_1x2']:
 folder=ROOT/name/'take01';assert not folder.exists();folder.mkdir()
 src=ROOT/name/'recipe_authored01.json';(folder/'recipe_authored01.json').write_bytes(src.read_bytes())
 recipe=json.loads(src.read_text(encoding='utf-8'))
 request={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),'--sources','{}'],'mode':'low','notes':'Original Lunavale '+name+' source from own open asymmetric planes and single connected contour, zero input pixels. Native exact free Workbench only0AI/0USD. Rectangular footprint, no rotated/stretched/repeated stone or closed medallion. Pending nativeQA and actual Main per-cell review.','authorization':ledger['authorization'],'AI':0,'usd':0}
 (folder/'executed_request01.json').write_text(json.dumps(request,indent=2)+'\n',encoding='utf-8')
 requests[name]={k:request[k]for k in ['argv','mode','notes']}
print(json.dumps({'requests':requests,'ledger':str(ledgerpath),'operations_consumed_conservatively':2}))
