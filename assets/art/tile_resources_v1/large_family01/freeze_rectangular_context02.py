"""Recover exact new proof context; immutable ledger snapshot and source handoff only."""
from pathlib import Path
from PIL import Image
import base64,hashlib,json,urllib.request,numpy as np
R=Path(__file__).resolve().parent;P=R.parents[3];C=R/'rectangular_context02';F=R/'stone_1x2/take02'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(P).as_posix()
def save(p,d):
 if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==d,p
 else:p.write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
def download(p,url):
 if not p.exists():
  tmp=p.with_suffix(p.suffix+'.download');urllib.request.urlretrieve(url,tmp);tmp.replace(p)
download(C/'comparison_native02.png','https://api.pixellab.ai/mcp/pixel-tools/0b45adb9-6747-45c4-883b-6b00e9bf51da/image.png')
payload=json.loads((C/'inspect_payload02.json').read_text(encoding='utf-8'));images=[x for x in payload['content']if x['type']=='image'];assert len(images)==1
zoom=C/'comparison_3x02.png'
if not zoom.exists():zoom.write_bytes(base64.b64decode(images[0]['data']))
native=Image.open(C/'comparison_native02.png').convert('RGBA');assert native.size==(480,112);z=Image.open(zoom).convert('RGBA');assert z.size==(1440,354);a=np.asarray(native);mask=a[:,:,3]>0
for y in range(3):
 for x in range(3):assert np.array_equal(np.asarray(z)[18+y::3,x::3][mask],a[mask])
refs=json.loads((C/'sources02.json').read_text(encoding='utf-8'));cards=[]
for i,s in enumerate(refs):
 sp=P/s['path'][6:];assert sha(sp)==s['sha256'];name=s['view'];cp=C/(name+'_native02.png');download(cp,'https://api.pixellab.ai/mcp/pixel-tools/f20c050d-1b45-4028-a3ee-0ba3045332d8/assets/'+name+'/full.png');im=Image.open(cp).convert('RGBA');assert im.size==(96,112)and native.crop((96*i,0,96*(i+1),112)).tobytes()==im.tobytes();source=np.asarray(Image.open(sp).convert('RGBA'));x,y=s['copy_at'];cut=np.asarray(im)[y:y+source.shape[0],x:x+source.shape[1]];m=source[:,:,3]>0;assert np.array_equal(cut[m],source[m]);oldexact=None
 if name!='deep':oldexact=im.tobytes()==Image.open(R/'rectangular_context01'/(name+'_native01.png')).convert('RGBA').tobytes();assert oldexact
 cards.append({'view':name,'path':res(cp),'sha256':sha(cp),'source_reference':s,'all_opaque_source_pixels_copied_exact':int(np.count_nonzero(m)),'unchanged_card_vs_context01':oldexact})
deep4=C/'deep_review4x02.png';download(deep4,'https://api.pixellab.ai/mcp/pixel-tools/f20c050d-1b45-4028-a3ee-0ba3045332d8/assets/deep/review/full-01.png');big=Image.open(deep4).convert('RGBA');small=Image.open(C/'deep_native02.png').convert('RGBA');assert big.size==(384,466);sm=np.asarray(small);m=sm[:,:,3]>0
for y in range(4):
 for x in range(4):assert np.array_equal(np.asarray(big)[18+y::4,x::4][m],sm[m])
guard={'native_path':res(C/'comparison_native02.png'),'native_sha256':sha(C/'comparison_native02.png'),'context_3x_path':res(zoom),'context_3x_sha256':sha(zoom),'deep_card_returned_4x_path':res(deep4),'deep_card_returned_4x_sha256':sha(deep4),'native_and_zoom_opaque_pixels_exact':True,'four_other_cards_literal_context01':True,'cards':cards,'all_source_images_unchanged':True,'grid_native38_analysis_only_not_runtime_geometry':True,'deep_fractional_ground_not_resampled':refs[3]['ground_in_card'],'not_Main_or_contact_approval':True,'AI':0,'usd':0}
save(C/'comparison_guard02.json',guard)
ledgerp=R/'rectangular_ledger02.json';ledger=json.loads(ledgerp.read_text(encoding='utf-8'));assert len(ledger['operations'])==11 and ledger['included_AI_spent']==ledger['usd_spent']==0
snapshot=R/'rectangular_ledger02_frozen.json'
if not snapshot.exists():snapshot.write_bytes(ledgerp.read_bytes())
else:assert snapshot.read_bytes()==ledgerp.read_bytes()
child=F/'ledger_context02.json'
if not child.exists():child.write_bytes(snapshot.read_bytes())
plan=json.loads((F/'art_direction02.json').read_text(encoding='utf-8'))
for q in plan['protected_refs']:assert sha(P/q['path'][6:])==q['sha256'],q
assert sha(R/'rectangular_ledger01.json')=='249dea790c92ef4c5ffa4044ec31bf8525ebaf28b8322e6123173bcf9b54c081'
sourcefiles=[]
for name in ['source.png','layers.npz','recipe_authored02.json','recipe_server.json','receipt02.json','executed_request02.json','art_direction02.json','source_freeze02.json','variant_pending02.json','geometry_guards02.json','ledger_source02.json','ledger_context02.json']:
 q=F/name;sourcefiles.append({'path':res(q),'sha256':sha(q)})
variant=json.loads((F/'variant_pending02.json').read_text(encoding='utf-8'));sourcehandoff={'resource':'stone_1x2_take02','files':sourcefiles,'context_guard':{'path':res(C/'comparison_guard02.json'),'sha256':sha(C/'comparison_guard02.json')},'author_observation':'Native and contextual review: broad unequal blunt shoulders, disconnected oblique top lights and short broad southfront replace the upright continuous vein and pointed toe. Favorable own candidate for independent nativeQA, not approval from alpha/geometry.','new_ground_support_centroid':variant['ground_anchor_native'],'new_face_height_world':variant['face_height_world'],'geometry_not_transported_blindly_from_held_take01':True,'protected_take01_2x1_context01_refs_all_exact':True,'ledger01_restored_immutable_exact':True,'native_QA_approved':False,'Godot_compile_run':False,'Main_approved':False,'publication':False,'cost':{'AI':0,'usd':0},'free_calls_both_sources_and_retakes_including2documentation_reads':11,'free_limit':16,'immutable_ledger_snapshot':{'path':res(snapshot),'sha256':sha(snapshot)}}
save(F/'handoff02.json',sourcehandoff)
qa=P/'docs/evidence/e1_tile_alignment_20261022/qa_stone_rectangles_source01.json';assert sha(qa)=='7b8c7af07bea8dfdfa41ddd1e0887366d578c57d5b1b1933e890d7a5a50e99f6'
out={'current_candidates':[{'resource':'stone_2x1_take01','handoff':res(R/'stone_2x1/take01/handoff01.json'),'handoff_sha256':sha(R/'stone_2x1/take01/handoff01.json'),'variant':res(R/'stone_2x1/take01/variant_pending01.json'),'variant_sha256':sha(R/'stone_2x1/take01/variant_pending01.json'),'native_QA01_favorable':True},{'resource':'stone_1x2_take02','handoff':res(F/'handoff02.json'),'handoff_sha256':sha(F/'handoff02.json'),'variant':res(F/'variant_pending02.json'),'variant_sha256':sha(F/'variant_pending02.json'),'native_QA_pending':True}],'held_take01_1x2_not_runtime_candidate':True,'prior_QA':{'path':res(qa),'sha256':sha(qa)},'context_guard':{'path':res(C/'comparison_guard02.json'),'sha256':sha(C/'comparison_guard02.json')},'immutable_ledger':{'path':res(snapshot),'sha256':sha(snapshot),'free_calls':11,'limit':16,'AI':0,'usd':0},'all_protected01_refs_unchanged':True,'ledger_migration_record':res(R/'rectangular_ledger_take02_migration01.json'),'not_Main_or_publication':True}
save(R/'rectangular_sources_handoff02.json',out);print(json.dumps({'handoff02_sha256':sha(R/'rectangular_sources_handoff02.json'),'source_handoff02_sha256':sha(F/'handoff02.json'),'context_guard_sha256':sha(C/'comparison_guard02.json'),'ledger_snapshot_sha256':sha(snapshot),'free_calls':11}))
