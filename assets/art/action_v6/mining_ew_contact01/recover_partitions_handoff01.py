"""Recover4known exactlayer operations; inspect literal RGBA/NPZ and hand off metadata only."""
from pathlib import Path
from PIL import Image
import copy,hashlib,json,math,urllib.request,numpy as np
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else:p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
profile_path=PROJECT/'assets/art/action_v6/mining_tile_contact01/profile_pending02.json';profile=json.loads(profile_path.read_text(encoding='utf-8'))
assert sha(profile_path)=='a07158b4d2f99616b7927813706bf73de323761fd7fb76954c3c311a55594241'
ledger_path=ROOT/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'));added={};pixel_added={};patches={};rows=[]
ids={'right':{'body_base':'8a63927d-719c-485d-97bb-236522e1e844','hands_front':'cb93f494-bab3-4eee-a832-40099d735e75'},'left':{'body_base':'7add4116-ab7b-40a9-beba-2f5c325ed071','hands_front':'d9e1bf2d-9d71-4b15-a547-0b8458c075b8'}}
for direction in ['right','left']:
    folder=ROOT/'body'/direction/'settle03';parts=folder/'partitions01';files={}
    for part,identifier in ids[direction].items():
        outputs={}
        for suffix,route in [('.png','assets/south/full.png'),('_layers01.npz','assets/south/layers.npz'),('_recipe_server01.json','recipe.json')]:
            p=parts/(part+suffix);url='https://api.pixellab.ai/mcp/pixel-tools/'+identifier+'/'+route
            if not p.exists():
                staging=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,staging);staging.replace(p)
            outputs[part+suffix]={'path':res(p),'sha256':sha(p),'url':url}
        png=parts/(part+'.png');im=np.asarray(Image.open(png).convert('RGBA'));assert im.shape==(64,64,4)
        with np.load(parts/(part+'_layers01.npz'),allow_pickle=False)as data:
            assert data.files==[part]and np.array_equal(data[part][0],im)
        added[res(png)]=sha(png);pixel_added[res(png)]=hashlib.sha256(im.tobytes()).hexdigest()
        op={'kind':'free_exact_complementary_newK3_partition','direction':direction,'part':part,'drawing_id':identifier,'request':res(parts/(part+'_request01.json')),'request_sha256':sha(parts/(part+'_request01.json')),'receipt':res(parts/(part+'_receipt01.json')),'receipt_sha256':sha(parts/(part+'_receipt01.json')),'recipe':res(parts/(part+'_recipe01.json')),'recipe_sha256':sha(parts/(part+'_recipe01.json')),'files':outputs,'AI':0,'usd':0}
        prior=[x for x in ledger['operations']if x['kind']==op['kind']and x.get('direction')==direction and x.get('part')==part]
        if prior:assert prior==[op]
        else:ledger['operations'].append(op)
        files[part]=outputs
    whole=np.asarray(Image.open(folder/'candidate01.png').convert('RGBA'));base=np.asarray(Image.open(parts/'body_base.png').convert('RGBA'));front=np.asarray(Image.open(parts/'hands_front.png').convert('RGBA'))
    assert not np.any((base[:,:,3]>0)&(front[:,:,3]>0))
    composite=np.where(front[:,:,3:4]>0,front,base);assert np.array_equal(composite,whole)
    assert np.count_nonzero(base[:,:,3])+np.count_nonzero(front[:,:,3])==np.count_nonzero(whole[:,:,3])
    witness=json.loads((folder/'body_witness01.json').read_text(encoding='utf-8'));actual_palms={x['role']:x for x in witness['palms_observed']}
    for palm in actual_palms.values():
        x,y=palm['native'];assert bytes(front[y,x]).hex()==palm['actual_rgba'][1:]and base[y,x,3]==0
    layers=[{'path':res(parts/'body_base.png'),'rect':[0,0,64,64],'depth':0},{'path':res(parts/'hands_front.png'),'rect':[0,0,64,64],'depth':20}]
    contact=copy.deepcopy(profile['directions'][direction]['clip']['frames'][3]);contact['start_phase']=profile['directions'][direction]['clip']['frames'][2]['start_phase'];contact['authored_key']='contact'
    if direction=='right':
        contact['sockets']={'primary_hand':[36,40],'secondary_hand':[44,40],'secondary_active':True};contact['tool']['origin']=[36,40];contact['tool']['rotation']=math.pi/2
        raw=Image.open(PROJECT/'assets/art/action_v6/mining_east_pilot01/raw02/03.png').convert('RGBA')
    else:raw=Image.open(PROJECT/'assets/art/action_v6/mining_family01/body/left/raw01/03.png').convert('RGBA')
    contact['palm_provenance']={'role_change':'LiteraloldK3body reused at contactK2, as staticGPUgate approved; equipmentprojection/anchors/pixels unchanged.','source_frame_index':3,'witnesses':[{'role':role,'native':contact['sockets'][key],'rgba':'#'+bytes(raw.getpixel(tuple(contact['sockets'][key]))).hex(),'visible':True}for role,key in [('primary','primary_hand'),('secondary','secondary_hand')]]}
    settle=copy.deepcopy(profile['directions'][direction]['clip']['frames'][3]);settle['authored_key']='settle';settle['layers']=layers
    settle['sockets']={'primary_hand':actual_palms['primary']['native'],'secondary_hand':actual_palms['secondary']['native'],'secondary_active':True};settle['tool']['origin']=actual_palms['primary']['native']
    if direction=='right':settle['tool']['rotation']=math.pi/2
    settle['palm_provenance']={'body_source':res(folder/'candidate01.png'),'body_source_sha256':sha(folder/'candidate01.png'),'drawing_id':witness['drawing_id'],'witnesses':witness['palms_observed'],'anatomical_native_gate':'qa_ew_settle_source01; sourceonly, before rig/Maincycle','partitions_literal_complementary':True}
    obs={'direction':direction,'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,0],'scale_height':56,'observed_actual_palms':witness['palms_observed'],'frame_tool':settle['tool'],'layers':layers,'layer_sha256':{x['path']:added[x['path']]for x in layers},'whole_source':res(folder/'candidate01.png'),'whole_source_sha256':sha(folder/'candidate01.png'),'front_pixels':int(np.count_nonzero(front[:,:,3])),'base_pixels':int(np.count_nonzero(base[:,:,3])),'total_source_pixels':int(np.count_nonzero(whole[:,:,3])),'overlap_pixels':0,'loss_pixels':0,'recolored_pixels':0,'allRGBA_composite_exact':True,'allNPZ_layers_exactPNG':True,'new_toolcomposition_or_precision_not_yet_approved':True,'AI':0,'usd':0}
    save(parts/'partition_guard01.json',obs);save(folder/'palm_observations01.json',obs)
    patches[direction]={'source_clip_dataset_id_unchanged':profile['directions'][direction]['clip']['dataset_id'],'frames':{'2':contact,'3':settle},'preserve_frames_exact':[0,1,4],'preserve_clip_fields_exceptframes':True,'source_role_changes':'K2usesactualoldK3body, K3newnativecompressedbody; distinctsourcepixels, no doubledbodykey.','observed_palms':res(folder/'palm_observations01.json'),'observed_palms_sha256':sha(folder/'palm_observations01.json')}
    rows.append({'direction':direction,'parts':files,'guard':{'path':res(parts/'partition_guard01.json'),'sha256':sha(parts/'partition_guard01.json')},'palms':actual_palms,'base_pixels':obs['base_pixels'],'front_pixels':obs['front_pixels'],'total':obs['total_source_pixels']})
ledger['stage']='four_complementary_layers_and_observedrig_frozen_pending_QA_beforeintegration';assert ledger['included_AI_spent']==ledger['usd_spent']==0
ledger_path.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
snapshot=ROOT/'ledger_partitions01.json'
if snapshot.exists():assert snapshot.read_bytes()==ledger_path.read_bytes()
else:snapshot.write_bytes(ledger_path.read_bytes())
fragment={'schema':'mining_EW_contact_settle_art_fragment_v1','status':'pending_independent_partition_rigQA_then_rootprofile','profile_source':{'path':res(profile_path),'sha256':sha(profile_path)},'direction_patches':patches,'source_hashes_added':added,'source_pixel_hashes_added':pixel_added,'preserve_other_sixdirections_deep_exact':True,'preserve_all_equipment4tiers_definitions_sources_anchors_exact':True,'clock':{'duration_seconds':.475,'contact_seconds':.14,'durations_ms':[100,40,40,220,75],'not_changed':True},'preserve_pivot_registration_canvas_scale_andcontact_native':True,'source_hashes_inherited_count':len(profile['source_hashes']),'expected_profile_source_count_afteradding4':len(profile['source_hashes'])+4,'cost':{'AI':0,'usd':0},'not_normalpublication_or_new_maincycle_approval':True}
save(ROOT/'clip_patch_handoff01.json',fragment)
body_handoff=json.loads((ROOT/'native_body_handoff01.json').read_text(encoding='utf-8'))
for d in body_handoff['directions']:
    for f in d['files']:assert sha(PROJECT/f['path'][6:])==f['sha256']
assert sha(PROJECT/body_handoff['immutable_ledger_snapshot']['path'][6:])==body_handoff['immutable_ledger_snapshot']['sha256']
nativeqa=PROJECT/'docs/evidence/e1_tile_alignment_20261022/qa_ew_settle_source01.json'
assert sha(nativeqa)=='7c344a96b075b2864b7ab81b4ca0d58536852f07c974ec79f815d8cdc6eb31d0'
handoff={'kind':'E/W_newK3_complementary_source_and_observedrig_handoff','rows':rows,'clip_patch':{'path':res(ROOT/'clip_patch_handoff01.json'),'sha256':sha(ROOT/'clip_patch_handoff01.json')},'immutable_ledger_snapshot':{'path':res(snapshot),'sha256':sha(snapshot),'operations':len(ledger['operations']),'AI':0,'usd':0},'native_body_QA':{'path':res(nativeqa),'sha256':sha(nativeqa),'scope':'Onlyactualnativebodyanatomy; no rig/Maincycleapproval.'},'original_native_bodyhandoff_allfiles_and_snapshot_unchanged':True,'profilea071_unchanged':True,'K3actual_palms':{'right':[[36,42],[44,42]],'left':[[28,43],[20,43]]},'K2sourcebody_literal_oldK3':'E90realpalms36,40/44,40; Wliteral28,41/20,41','scope':'4freeexactPNGpartitions, complementary0loss/0overlap/recolor; observednativeK3rig E90/Woriginal. Root/integrationonly buildsnewpendingprofile afterindependentQA. No runtime/profile/tool/tile/timing/publicationchanges byartist.','partition_rig_QA_approved':False,'Main_cycle_approved':False,'AI':0,'usd':0}
save(ROOT/'partitions_handoff01.json',handoff)
print(json.dumps({'handoff_sha256':sha(ROOT/'partitions_handoff01.json'),'clip_patch_sha256':sha(ROOT/'clip_patch_handoff01.json'),'ledger_snapshot_sha256':sha(snapshot),'operations':len(ledger['operations']),'parts':[{'direction':r['direction'],'base':r['base_pixels'],'front':r['front_pixels'],'total':r['total']}for r in rows],'sourcecount_after4':len(profile['source_hashes'])+4,'AI':0,'usd':0}))
