"""Recover exact Workbench context PNGs and freeze own metadata; no raster generation."""
from pathlib import Path
from PIL import Image
import base64,hashlib,json,urllib.request,numpy as np
R=Path(__file__).resolve().parent;P=R.parents[3];C=R/'rectangular_context01'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(P).as_posix()
def save(p,d):
 if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==d,p
 else:p.write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
def download(p,url):
 if not p.exists():
  tmp=p.with_suffix(p.suffix+'.download');urllib.request.urlretrieve(url,tmp);tmp.replace(p)
ledgerp=R/'rectangular_ledger01.json';ledger=json.loads(ledgerp.read_text(encoding='utf-8'))
for kind,identifier,request,receipt in [('native_analysis_context_join','8e98358e-0742-40ba-9e0d-afb6108935f4','join_request01.json','join_receipt01.json'),('readonly_analysis_context_inspect','8e98358e-0742-40ba-9e0d-afb6108935f4','inspect_request01.json','inspect_receipt01.json')]:
 op={'kind':kind,'drawing_or_image_id':identifier,'request':res(C/request),'request_sha256':sha(C/request),'receipt':res(C/receipt),'receipt_sha256':sha(C/receipt),'AI':0,'usd':0}
 prev=[x for x in ledger['operations']if x['kind']==kind]
 if prev:assert prev==[op]
 else:ledger['operations'].append(op)
ledger['stage']='two_original_sources_and_context_frozen_pending_native_QA';assert len(ledger['operations'])<=16;ledgerp.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
download(C/'comparison_native01.png','https://api.pixellab.ai/mcp/pixel-tools/8e98358e-0742-40ba-9e0d-afb6108935f4/image.png')
payload=json.loads((C/'inspect_payload01.json').read_text(encoding='utf-8'));imgs=[x for x in payload['content']if x['type']=='image'];assert len(imgs)==1
zoom=C/'comparison_3x01.png'
if not zoom.exists():zoom.write_bytes(base64.b64decode(imgs[0]['data']))
native=Image.open(C/'comparison_native01.png').convert('RGBA');assert native.size==(480,112)
zoomim=Image.open(zoom).convert('RGBA');assert zoomim.size==(1440,354)
z=np.asarray(zoomim);n=np.asarray(native);mask=n[:,:,3]>0
for dy in range(3):
 for dx in range(3):assert np.array_equal(z[18+dy::3,dx::3][mask],n[mask])
refs=json.loads((C/'sources01.json').read_text(encoding='utf-8'));cards=[]
for i,source in enumerate(refs):
 p=P/source['path'][6:];assert sha(p)==source['sha256'];name=source['view'];cp=C/(name+'_native01.png');download(cp,'https://api.pixellab.ai/mcp/pixel-tools/9ae4d3ea-d678-4895-8b41-b8c0c29dc548/assets/'+name+'/full.png')
 card=Image.open(cp).convert('RGBA');assert card.size==(96,112)and native.crop((96*i,0,96*(i+1),112)).tobytes()==card.tobytes()
 a=np.asarray(Image.open(p).convert('RGBA'));x,y=source['copy_at'];sub=np.asarray(card)[y:y+a.shape[0],x:x+a.shape[1]];m=a[:,:,3]>0;assert np.array_equal(sub[m],a[m]);cards.append({'view':name,'path':res(cp),'sha256':sha(cp),'source':source,'opaque_source_pixels_copied_exact':int(np.count_nonzero(m))})
guard={'native_path':res(C/'comparison_native01.png'),'native_sha256':sha(C/'comparison_native01.png'),'zoom_returned_path':res(zoom),'zoom_returned_sha256':sha(zoom),'requested_scale':4,'actual_returned_scale':3,'server_scaled_to_fit_preview':True,'zoom_title_rows':18,'all_visible_native_pixels_exact_3x':True,'cards':cards,'order':['small','large','wide','deep','hero'],'source_images_unchanged':True,'grid_is_analysis38native_only_not_runtime32world_geometry':True,'not_Main_or_contact_approval':True,'AI':0,'usd':0}
save(C/'comparison_guard01.json',guard)
rows=[]
for name in ['stone_2x1','stone_1x2']:
 F=R/name/'take01';snapshot=F/'ledger_context01.json'
 if not snapshot.exists():snapshot.write_bytes(ledgerp.read_bytes())
 files=[]
 for file in ['source.png','layers.npz','recipe_authored01.json','recipe_server.json','receipt01.json','executed_request01.json','source_freeze01.json','variant_pending01.json','geometry_guards01.json','ledger_source01.json','ledger_context01.json']:
  p=F/file;files.append({'path':res(p),'sha256':sha(p)})
 h={'resource':name,'files':files,'context_guard':{'path':res(C/'comparison_guard01.json'),'sha256':sha(C/'comparison_guard01.json')},'author_context_observation':'Wide low asymmetric rock mass, favorable candidate for independent nativeQA.'if name=='stone_2x1'else'Long light central strip and tapered ends still read as an upright shard/blade in native context. Retain source for QA/root decision; no geometry-count approval or automatic redraw.','native_QA_approved':False,'Godot_compile_run':False,'Main_approved':False,'publication':False,'cost':{'AI':0,'usd':0},'total_conservative_free_calls_for_both_so_far':len(ledger['operations']),'free_limit':16}
 save(F/'handoff01.json',h);rows.append({'resource':name,'handoff':res(F/'handoff01.json'),'sha256':sha(F/'handoff01.json'),'source_sha256':sha(F/'source.png'),'variant':res(F/'variant_pending01.json'),'variant_sha256':sha(F/'variant_pending01.json')})
for s,h in ledger['historical_sources_before'].items():assert sha(P/s[6:])==h
out={'sources':rows,'context':{'path':res(C/'comparison_guard01.json'),'sha256':sha(C/'comparison_guard01.json')},'historical_refs_unchanged':True,'ledger':{'path':res(ledgerp),'sha256':sha(ledgerp),'free_calls_including2documentation_reads':len(ledger['operations']),'limit':16,'AI':0,'usd':0},'source1x2_not_accepted_by_author_context':True,'all_native_QA_and_Main_pending':True}
save(R/'rectangular_sources_handoff01.json',out);print(json.dumps({'handoff_sha256':sha(R/'rectangular_sources_handoff01.json'),'sources':rows,'context_guard_sha256':sha(C/'comparison_guard01.json'),'free_calls':len(ledger['operations']),'AI':0,'usd':0}))
