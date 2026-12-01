"""Preserve known comparison results and native body handoff; no raster edits."""
from pathlib import Path
from PIL import Image
import base64,hashlib,json,urllib.request,numpy as np
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else:p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
def fetch(folder,name,identifier,route):
    p=folder/name;url='https://api.pixellab.ai/mcp/pixel-tools/'+identifier+'/'+route
    if not p.exists():
        temp=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,temp);temp.replace(p)
    return {'path':res(p),'sha256':sha(p),'url':url}
for r in json.loads((ROOT/'comparison_inspect_payload01.json').read_text(encoding='utf-8')):
    p=ROOT/'body'/r['direction']/'settle03/comparison_6x01.png';b=base64.b64decode(r['image']['data'])
    if p.exists():assert p.read_bytes()==b
    else:p.write_bytes(b)
ledger_path=ROOT/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'));rows=[]
for direction,rawfolder,joinid,inspectid in [('right','assets/art/action_v6/mining_east_pilot01/raw02','014072c5-2f66-47a3-9148-7b554d59fc9b','014072c5-2f66-47a3-9148-7b554d59fc9b'),('left','assets/art/action_v6/mining_family01/body/left/raw01','7788b241-2e74-4cf4-bcc4-8654001bfcfa','f8ad7a39-f1f8-42fd-9ffc-05cb4704dd01')]:
    folder=ROOT/'body'/direction/'settle03';raw=PROJECT/rawfolder
    inputs=[raw/'03.png',folder/'candidate01.png',raw/'04.png']
    refs=['data:image/png;base64,'+base64.b64encode(p.read_bytes()).decode()for p in inputs]
    save(folder/'comparison_join_request01.json',{'argv':['join']+refs+['--as','sheet','--columns','3'],'mode':'low','source_hashes':[{'path':res(p),'sha256':sha(p)}for p in inputs],'AI':0,'usd':0})
    join=fetch(folder,'comparison_packet01.png',joinid,'image.png')
    reference_id=joinid if direction=='right'else'29f51f9b-4262-42b7-bdee-10d51d6e46f3'
    native=fetch(folder,'comparison_native01.png',reference_id,'image.png'if direction=='right'else'assets/south/full.png')
    expected=np.concatenate([np.asarray(Image.open(p).convert('RGBA'))for p in inputs],axis=1)
    assert np.array_equal(expected,np.asarray(Image.open(folder/'comparison_packet01.png').convert('RGBA')))
    if direction=='left':expected[35,58]=[0,0,0,0]
    assert np.array_equal(expected,np.asarray(Image.open(folder/'comparison_native01.png').convert('RGBA')))
    z=np.asarray(Image.open(folder/'comparison_6x01.png').convert('RGBA'));e=expected.repeat(6,0).repeat(6,1)
    assert z.shape==(402,1152,4)and np.array_equal(z[18:][e[:,:,3]>0],e[e[:,:,3]>0])
    save(folder/'comparison_inspect_request01.json',{'argv':['inspect',reference_id,'--region','0,0,191,63','--scale','6'],'mode':'low','read_only':True,'AI':0,'usd':0})
    ops=[{'kind':'literal_native_body_join','id':joinid,'direction':direction,'request':res(folder/'comparison_join_request01.json'),'receipt':res(folder/'comparison_join_receipt01.json'),'output':join}]
    if direction=='left':
        recipe=json.loads((folder/'comparison_reference_recipe01.json').read_text(encoding='utf-8'))
        save(folder/'comparison_reference_request01.json',{'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),'--sources',json.dumps({'south':joinid},separators=(',',':'))],'mode':'low','AI':0,'usd':0})
        ops.append({'kind':'literal_current_Wcontrol_orphan_exclusion','id':reference_id,'direction':direction,'request':res(folder/'comparison_reference_request01.json'),'receipt':res(folder/'comparison_reference_receipt01.json'),'output':native})
    ops.append({'kind':'readonly_native_body_comparison6x','id':inspectid,'direction':direction,'request':res(folder/'comparison_inspect_request01.json'),'receipt':res(folder/'comparison_inspect_receipt01.json'),'output':{'path':res(folder/'comparison_6x01.png'),'sha256':sha(folder/'comparison_6x01.png'),'server_title18_and_matte':True}})
    for op in ops:
        op['request_sha256']=sha(PROJECT/op['request'][6:]);op['receipt_sha256']=sha(PROJECT/op['receipt'][6:]);op['AI']=0;op['usd']=0
        old=[x for x in ledger['operations']if x['kind']==op['kind']and x.get('direction')==direction]
        if old:assert old==[op]
        else:ledger['operations'].append(op)
    save(folder/'comparison_guard01.json',{'order':['currentK2bodyoldK3','newK3settle','literalK4'],'currentK2_metadata_E90_or_Wliteral_not_rendered_here':True,'canvas':[192,64],'native_visible_RGBA_and_alpha_exact':True,'unscaled_source_pixels':True,'Wrawhistorical58_35_only_excluded_to_match_currentapproved':direction=='left','original_control_sources_unchanged':True,'inspect6x_visible_RGBA_exact_under18pixel_title':True,'not_animation_or_tool_composition':True,'AI':0,'usd':0})
    files=['candidate01.png','layers01.npz','recipe_authored01.json','executed_request01.json','receipt01.json','recipe_server01.json','anatomy_masks01.json','body_witness01.json','comparison_native01.png','comparison_6x01.png','comparison_guard01.json']
    rows.append({'direction':direction,'files':[{'path':res(folder/name),'sha256':sha(folder/name)}for name in files]})
ledger['stage']='native_body_sources_and_comparisons_frozen_pending_bodyQA_before_partitions'
ledger_path.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
snapshot=ROOT/'ledger_native_body01.json'
if snapshot.exists():assert snapshot.read_bytes()==ledger_path.read_bytes()
else:snapshot.write_bytes(ledger_path.read_bytes())
handoff={'kind':'newK3_EW_native_body_source_handoff','directions':rows,'immutable_ledger_snapshot':{'path':res(snapshot),'sha256':sha(snapshot),'operations':len(ledger['operations']),'AI':0,'usd':0},'body_profile_a071_unchanged':sha(PROJECT/'assets/art/action_v6/mining_tile_contact01/profile_pending02.json')=='a07158b4d2f99616b7927813706bf73de323761fd7fb76954c3c311a55594241','scope':'OriginalnewK3E/Wonly, rigidheadfacehair+1/upperbody+1, forearmscuffsrealpalms+2 with17proximalpalettebridges perview, lowerbodyfeetfixed andwholeWbagmoveswithtorso. Sources/comparisons for independentnativebodyQA; no partitions or profile/runtime integration yet.','native_QA_approved':False,'new_cycle_or_Main_approved':False,'AI':0,'usd':0}
save(ROOT/'native_body_handoff01.json',handoff)
print(json.dumps({'handoff_sha256':sha(ROOT/'native_body_handoff01.json'),'ledger_snapshot_sha256':sha(snapshot),'operations':len(ledger['operations']),'comparisons':[{'direction':r['direction'],'native':r['files'][8],'zoom':r['files'][9]}for r in rows],'AI':0,'usd':0}))
