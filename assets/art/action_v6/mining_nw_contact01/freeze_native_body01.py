"""Recover comparison bytes and freeze native handoff. No painting or service call."""
from pathlib import Path
from PIL import Image
import base64,hashlib,json,urllib.request,numpy as np
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3];OUT=ROOT/'body/up_left/settle03'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    t=json.dumps(v,indent=2,ensure_ascii=False)+'\n'
    if p.exists():assert p.read_text(encoding='utf-8')==t,p
    else:p.write_text(t,encoding='utf-8')
p=OUT/'comparison_native01.png';url='https://api.pixellab.ai/mcp/pixel-tools/e0a99d33-fb1d-458f-8786-90b189b82adc/image.png'
if not p.exists():
    tmp=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,tmp);tmp.replace(p)
payload=json.loads((OUT/'comparison_inspect_payload01.json').read_text(encoding='utf-8'))
data=base64.b64decode(payload['image']['data']);zoom=OUT/'comparison_6x01.png'
if zoom.exists():assert zoom.read_bytes()==data
else:zoom.write_bytes(data)
source=PROJECT/'assets/art/action_v6/mining_family01/body/up_left/raw01'
inputs=[source/'03.png',OUT/'candidate01.png',source/'04.png']
expected=np.concatenate([np.asarray(Image.open(p).convert('RGBA'))for p in inputs],axis=1)
native=np.asarray(Image.open(OUT/'comparison_native01.png').convert('RGBA'));assert native.shape==(64,192,4)and np.array_equal(native,expected)
z=np.asarray(Image.open(zoom).convert('RGBA'));e=expected.repeat(6,0).repeat(6,1)
assert z.shape==(402,1152,4)
assert np.array_equal(z[18:][e[:,:,3]>0],e[e[:,:,3]>0])
guard={'order':['literal_oldK3_proposed_contactK2','newK3_settle_candidate','literal_K4'],
    'native_canvas':[192,64],'native_RGBA_and_alpha_exact':True,'comparison_does_not_include_tool':True,
    'zoom_scale':6,'zoom_title_pixels':18,'zoom_foreground_RGBA_exact':True,
    'zoom_matte_is_analysis_only':True,'comparison_is_source_keys_not_playback':True,
    'source_inputs':[{'path':res(p),'sha256':sha(p)}for p in inputs],
    'AI_included':0,'usd':0}
save(OUT/'comparison_guard01.json',guard)
ledger_path=ROOT/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
op={'kind':'readonly_literal_native_comparison_6x','image_id':'e0a99d33-fb1d-458f-8786-90b189b82adc',
    'request':res(OUT/'comparison_inspect_request01.json'),'request_sha256':sha(OUT/'comparison_inspect_request01.json'),
    'receipt':res(OUT/'comparison_inspect_receipt01.json'),'receipt_sha256':sha(OUT/'comparison_inspect_receipt01.json'),
    'output':res(zoom),'output_sha256':sha(zoom),'AI_included':0,'usd':0}
old=[o for o in ledger['operations']if o['kind']==op['kind']]
if old:assert old==[op]
else:ledger['operations'].append(op)
ledger['operations_used']=len(ledger['operations']);assert ledger['operations_used']==3
ledger['stage']='one_native_candidate_and_literal_comparisons_frozen_for_body_QA_server_flag_preserved'
ledger_path.write_text(json.dumps(ledger,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
snapshot=ROOT/'ledger_native_body01.json'
if snapshot.exists():assert snapshot.read_bytes()==ledger_path.read_bytes()
else:snapshot.write_bytes(ledger_path.read_bytes())
names=['candidate01.png','layers01.npz','recipe_authored01.json','recipe_server01.json','executed_request01.json',
    'receipt01.json','anatomy_masks01.json','body_witness01.json','comparison_native01.png','comparison_6x01.png',
    'comparison_guard01.json','comparison_join_request01.json','comparison_join_receipt01.json',
    'comparison_inspect_request01.json','comparison_inspect_receipt01.json']
handoff={'kind':'NW_newK3_native_body_source_handoff','direction':'up_left',
    'source_profile':{'path':'res://assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json',
        'sha256':'ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867'},
    'drawing_id':'5b95c7f5-ce1f-414d-bfad-a5b7bde2cb3c','server_state':'technical_failure',
    'server_failed_protected_checks_preserved':True,
    'local_RGBA_guard_results':{'recipe':0,'protected_row50':0,'protected_y51plus':0,'head_rigid_plus1':0,
        'npz_composite_exact':True,'actual_primary':[22,32],'actual_primary_RGBA':'#fea15bff',
        'not_substitute_for_independent_QA':True},
    'files':[{'path':res(OUT/n),'sha256':sha(OUT/n)}for n in names],
    'immutable_ledger':{'path':res(snapshot),'sha256':sha(snapshot),'operations_used':3,'operation_limit':10,
        'AI_included':0,'usd':0},
    'native_body_QA_approved':False,'partitions_not_yet_created':True,'rig_or_cycle_approved':False,
    'no_png_repainting_or_service_retry':True,'no_profile_or_runtime_change':True}
save(ROOT/'native_body_handoff01.json',handoff)
print(json.dumps({'handoff':res(ROOT/'native_body_handoff01.json'),'handoff_sha256':sha(ROOT/'native_body_handoff01.json'),
    'native':sha(OUT/'comparison_native01.png'),'zoom':sha(zoom),'snapshot':sha(snapshot),'ops':3,'AI':0,'usd':0}))
