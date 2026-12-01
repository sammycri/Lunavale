"""Recover two known partition IDs and write observed rig fragments, no renderer/profile."""
from pathlib import Path
from PIL import Image
import copy,hashlib,json,urllib.request,numpy as np
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3];OUT=ROOT/'body/up_left/settle03';PART=OUT/'partitions01'
BASE=PROJECT/'assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json'
BASESHA='ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    text=json.dumps(v,indent=2,ensure_ascii=False)+'\n'
    if p.exists():assert p.read_text(encoding='utf-8')==text,p
    else:p.write_text(text,encoding='utf-8')
def pixels(im):
    rgba=bytearray(im.tobytes())
    for n in range(0,len(rgba),4):
        if rgba[n+3]==0:rgba[n:n+3]=b'\0\0\0'
    return hashlib.sha256(rgba).hexdigest()
ledger_path=ROOT/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
front_op={'kind':'free_exact_complementary_partition','part':'hands_front','drawing_id':'5b323472-9ff2-4c19-b51c-51047ca23000',
    'request':res(PART/'hands_front_request02.json'),'request_sha256':sha(PART/'hands_front_request02.json'),
    'receipt':res(PART/'hands_front_receipt02.json'),'receipt_sha256':sha(PART/'hands_front_receipt02.json'),
    'state':'needs_visual_review','AI_included':0,'usd':0}
old=[o for o in ledger['operations']if o.get('drawing_id')==front_op['drawing_id']]
if old:assert old==[front_op]
else:ledger['operations'].append(front_op)
ledger['operations_used']=len(ledger['operations']);assert ledger['operations_used']==6
ledger['stage']='two_complementary_partition_IDs_saved_recovering_exports'
ledger_path.write_text(json.dumps(ledger,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
exports={};decoded={}
for part,identifier in [('body_base','3d9243fa-5474-4272-b4fd-907cba89ce0f'),('hands_front','5b323472-9ff2-4c19-b51c-51047ca23000')]:
    files={}
    for name,route in [(part+'.png','assets/south/full.png'),(part+'_layers01.npz','assets/south/layers.npz'),(part+'_recipe_server02.json','recipe.json')]:
        p=PART/name;url='https://api.pixellab.ai/mcp/pixel-tools/'+identifier+'/'+route
        if not p.exists():
            temp=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,temp);temp.replace(p)
        files[name]={'path':res(p),'sha256':sha(p),'url':url}
    im=Image.open(PART/(part+'.png')).convert('RGBA');assert im.size==(64,64)
    with np.load(PART/(part+'_layers01.npz'),allow_pickle=False)as data:
        assert len(data.files)==1
        assert np.array_equal(data[data.files[0]][0],np.asarray(im))
    decoded[part]=im;exports[part]={'drawing_id':identifier,'files':files}
raw=Image.open(OUT/'candidate01.png').convert('RGBA');r=np.asarray(raw);b=np.asarray(decoded['body_base']);f=np.asarray(decoded['hands_front'])
assert sha(OUT/'candidate01.png')=='997643bd6376af3fef39a5fb6c17f6689bbbf6ea2a6d04867dc68ca3b0a371ba'
overlap=int(np.count_nonzero((b[:,:,3]>0)&(f[:,:,3]>0)))
composite=np.where(f[:,:,3:4]>0,f,b);mismatch=int(np.count_nonzero(np.any(composite!=r,axis=2)))
assert overlap==mismatch==0
with np.load(OUT/'layers01.npz',allow_pickle=False)as data:assert np.array_equal(data['forearms_cuff_palm'][0],f)
assert tuple(r[32,22])==tuple(f[32,22])==(254,161,91,255)
assert int(np.count_nonzero(b[:,:,3]))==780 and int(np.count_nonzero(f[:,:,3]))==84
oldplan=json.loads((OUT/'planning01/source_guards01.json').read_text(encoding='utf-8'))
for p,h in oldplan['source_references'].items():assert sha(PROJECT/p[6:])==h
assert sha(ROOT/'ledger_native_body01.json')=='7a32045de1ff94dee4259bc6e4a61ff3115001f5523a5a94ec8dddd69a53d345'
assert sha(BASE)==BASESHA
profile=json.loads(BASE.read_text(encoding='utf-8'));oldclip=profile['directions']['up_left']['clip']
layers=[{'path':res(PART/(part+'.png')),'rect':[0,0,64,64],'depth':depth}for part,depth in [('body_base',0),('hands_front',20)]]
layer_hashes={v['path']:sha(PROJECT/v['path'][6:])for v in layers}
frame_tool=copy.deepcopy(oldclip['frames'][3]['tool']);frame_tool['origin']=[22,32]
primary={'role':'primary','native':[22,32],'actual_rgba':'#fea15bff','visible':True,'active':True,
    'source_pixel_translated_rigidly':[22,30],'native_source_RGBA_reobserved':True,
    'actual_front_layer_contains_same_RGBA':True}
secondary={'role':'secondary','native':None,'actual_rgba':None,'visible':False,'active':False,
    'note':'Far hand remains occluded/inactive; no invented palm or attachment.'}
observed={'direction':'up_left','canvas':[64,64],'pivot':[32,60],'registration_offset':[0,0],'scale_height':56,
    'whole_source':res(OUT/'candidate01.png'),'whole_source_sha256':sha(OUT/'candidate01.png'),
    'source_drawing_id':'5b95c7f5-ce1f-414d-bfad-a5b7bde2cb3c','source_server_state':'technical_failure',
    'source_server_state_not_reclassified':True,'independent_native_body_approved':True,
    'source_QA':{'path':'res://docs/evidence/e1_tile_alignment_20261022/qa_NW_native_body01_review.json',
        'sha256':sha(PROJECT/'docs/evidence/e1_tile_alignment_20261022/qa_NW_native_body01_review.json')},
    'observed_actual_palms':[primary,secondary],'layers':layers,'layer_sha256':layer_hashes,'frame_tool':frame_tool,
    'rig_scope':'Documentary fixed native assembly only; no composed GPU tool/body PNG, precision, Main or cycle approval yet.',
    'no_scale_or_runtime_fitting':True,'AI_included':0,'usd':0}
save(OUT/'observedpalms01.json',observed)
k2=copy.deepcopy(oldclip['frames'][2])
for key in ['layers','sockets','tool','palm_provenance']:k2[key]=copy.deepcopy(oldclip['frames'][3][key])
k3=copy.deepcopy(oldclip['frames'][3]);k3['authored_key']='settle';k3['layers']=layers
k3['sockets']['primary_hand']=[22,32];k3['tool']=frame_tool
k3['palm_provenance']={'primary':{'pixel':[22,32],'rgba':'#fea15bff','observed':True,
    'note':'Reobserved actual whole-body and front-layer skin from native newK3 PNG; source22,30 copied+2Y.'},
    'secondary':{'pixel':None,'rgba':None,'active':False,'note':'Inactive/occluded, no extra palm invented.'},
    'hidden_primary':False,'body_source':res(OUT/'candidate01.png'),'body_source_sha256':sha(OUT/'candidate01.png'),
    'drawing_id':'5b95c7f5-ce1f-414d-bfad-a5b7bde2cb3c','source_server_technical_failure_preserved':True}
guard={'source':res(OUT/'candidate01.png'),'source_sha256':sha(OUT/'candidate01.png'),
    'base_opaque_pixels':780,'front_opaque_pixels':84,'whole_opaque_pixels':864,'overlap':0,'loss_or_recolor':0,
    'npz_single_layers_RGBA_exact':True,'front_RGBA_literal_source_NPZ_forearms_cuff_palm_exact':True,
    'all_48_inherited_sources_and_ee1_profile_unchanged':True,'native_source_ledger_snapshot_unchanged':True,
    'whole_body_source_and_palette_unchanged':True,'primary_actual_skin_and_front22_32':'#fea15bff',
    'secondary_inactive':True,'toolview_rotation_depth_unchanged_except_observed_origin':True,
    'body_server_technical_failure_preserved_unknown_cause':True,'partitions_server_state':'needs_visual_review',
    'native_partition_QA_not_yet_approved':True,'new_fullcycle_or_publication_approved':False,
    'AI_included':0,'usd':0}
save(PART/'partition_guard01.json',guard)
fragment={'schema':'mining_NW_contact_settle_art_fragment_v1','status':'pending_independent_partition_rig_QA_then_root_profile',
    'profile_source':{'path':res(BASE),'sha256':BASESHA},
    'direction_patches':{'up_left':{'source_clip_dataset_id_unchanged':oldclip['dataset_id'],
        'frames':{'2':k2,'3':k3},'observed_palms':res(OUT/'observedpalms01.json'),
        'observed_palms_sha256':sha(OUT/'observedpalms01.json')}},
    'source_hashes_added':layer_hashes,
    'source_pixel_hashes_added':{v['path']:pixels(decoded[part])for v,part in zip(layers,['body_base','hands_front'])},
    'scope':'Visual oldK3 becomes K2 in original contact slot; distinct own native settle becomesK3; other7views/0,1,4/equipment/datasets/475,140 unchanged.',
    'source_service_technical_failure_not_reclassified':True,'AI_included':0,'usd':0}
save(ROOT/'clip_patch_handoff01.json',fragment)
ledger['stage']='two_complementary_partitions_and_observed_fixed_rig_frozen_for_QA'
ledger['partition_exports']=exports
ledger_path.write_text(json.dumps(ledger,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
snapshot=ROOT/'ledger_partitions01.json'
if snapshot.exists():assert snapshot.read_bytes()==ledger_path.read_bytes()
else:snapshot.write_bytes(ledger_path.read_bytes())
handoff={'kind':'NW_newK3_complementary_source_and_observed_rig_handoff','profile_source':fragment['profile_source'],
    'rows':[{'direction':'up_left','parts':exports,'layers':layers,'layer_sha256':layer_hashes,
        'guard':{'path':res(PART/'partition_guard01.json'),'sha256':sha(PART/'partition_guard01.json')},
        'palms':[primary,secondary],'base_pixels':780,'front_pixels':84,'total':864}],
    'clip_patch':{'path':res(ROOT/'clip_patch_handoff01.json'),'sha256':sha(ROOT/'clip_patch_handoff01.json')},
    'observed_palms':{'path':res(OUT/'observedpalms01.json'),'sha256':sha(OUT/'observedpalms01.json')},
    'whole_source':{'path':res(OUT/'candidate01.png'),'sha256':sha(OUT/'candidate01.png')},
    'immutable_partition_ledger':{'path':res(snapshot),'sha256':sha(snapshot),'operations_used':6,'operation_limit':10,
        'includes_unrendered_source_accounting_rejection':True,'AI_included':0,'usd':0},
    'immutable_native_source_ledger':{'path':res(ROOT/'ledger_native_body01.json'),'sha256':sha(ROOT/'ledger_native_body01.json')},
    'source_server_technical_failure_preserved':True,'source_reclassified_as_PASS':False,
    'approved_partition_and_experimental_rig':False,'profile_not_built':True,'no_Godot_or_runtime_changes':True,
    'limits':['Native body source was independently accepted; partitions/rig still need independent QA.',
        'Tool+newbody was not rendered in this handoff; precision, Main, contact/cycle and publication are separate gates.']}
save(ROOT/'partitions_handoff01.json',handoff)
print(json.dumps({'handoff_sha256':sha(ROOT/'partitions_handoff01.json'),'fragment_sha256':sha(ROOT/'clip_patch_handoff01.json'),
    'observed_sha256':sha(OUT/'observedpalms01.json'),'guard_sha256':sha(PART/'partition_guard01.json'),
    'layers':layer_hashes,'base':780,'front':84,'overlap':0,'loss_or_recolor':0,'ops':6,
    'ledger_partitions_snapshot':sha(snapshot),'native_snapshot_unchanged':True,'AI':0,'usd':0}))
