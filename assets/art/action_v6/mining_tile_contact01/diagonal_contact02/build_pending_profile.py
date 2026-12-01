"""Build the one pending 8-view sibling only after explicit body/rig gates.

Only reads RGBA for source hashes/complement guards. It never writes a raster,
changes any frozen profile or publishes a pointer. Root runs the engine gate.
"""
from pathlib import Path
from PIL import Image
import argparse
import copy
import hashlib
import json
import math

HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[4]
BASE=HERE.parent/'profile_pending01.json'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p): return 'res://'+p.relative_to(PROJECT).as_posix()
def write(p,v):
    text=json.dumps(v,indent=2)+'\n'
    if p.exists(): assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else: p.write_text(text,encoding='utf-8')

parser=argparse.ArgumentParser()
parser.add_argument('--sw-observations',required=True,help='Explicit final reviewed SW observations path; never infer the newest PNG.')
parser.add_argument('--gate-reference',required=True,help='Recorded favorable raw+native-composition gates for both views; not a runtime/art-publication approval.')
args=parser.parse_args()
assert sha(BASE)=='1f3077ad408d37df7c8bd82ef3b5026d82e139ad12755b568ea932a65353080e'
handoff_path=HERE/'body/down_left/repair01/clip_patch_handoff.json'
assert sha(handoff_path)=='a106057c70a59b1d77a79c84e983c949014e5c7ce1e8d2aa780c88598ae83092'
handoff=json.loads(handoff_path.read_text(encoding='utf-8'))
sw_path=Path(args.sw_observations).resolve()
assert res(sw_path)==handoff['observations_path']
assert sha(sw_path)==handoff['observations_sha256']
se_qa=PROJECT/'docs/evidence/e1_tile_alignment_20261022/qa_se_rig02.json'
sw_qa=PROJECT/'docs/evidence/e1_tile_alignment_20261022/qa_sw_rig03.json'
assert sha(se_qa)=='ccd57d0c62acee1ea2e045cf79fa5f07bdf1401c3727c5ea833301c49ff5c97b'
assert sha(sw_qa)=='a5210f2f44b7e5d0b0afe76cbf0b619b9b036a972b58666efb3b55f76c144d45'
assert json.loads(se_qa.read_text(encoding='utf-8'))['accepted_for_SE_Main_experiment']
assert json.loads(sw_qa.read_text(encoding='utf-8'))['accepted_for_SW_Main_experiment']
base=json.loads(BASE.read_text(encoding='utf-8'))
profile=copy.deepcopy(base)
profile['family_id']='BL01105_mining_tile_contact02_south_and_diagonals'
profile['review_status']='pending'
profile['provenance']['diagonal_tile_contact02']={'base_south01_profile':res(BASE),'base_sha256':sha(BASE),'scope':'Only SE/SW keys2/3 source bodies, complementary layers and fixed palm/rig metadata changed. South01 and the other five directions, SE/SW0/1/4 and all equipment definitions remain literal.','gate_reference':args.gate_reference,'runtime_tile_contact_gate':'pending','timing_ms':{'duration':475,'contact':190,'starts':[0,150,190,230,400]},'no_world_target_fitting':True,'free_exact_workbench_only':True,'included_generations':0,'usd':0}
profile['provenance']['diagonal_tile_contact02']['native_rig_gates']=[{'path':res(p),'sha256':sha(p)}for p in [se_qa,sw_qa]]
profile['provenance']['diagonal_tile_contact02']['SW_repaired_handoff']={'path':res(handoff_path),'sha256':sha(handoff_path),'observations':res(sw_path),'observations_sha256':sha(sw_path)}
profile['provenance']['diagonal_tile_contact02']['actual_palm_observations']=[{'path':res(p),'sha256':sha(p)}for p in [HERE/'body/down_right/palm_observations02.json',sw_path]]
rows=[]
for direction,obs_path in [('down_right',HERE/'body/down_right/palm_observations02.json'),('down_left',Path(args.sw_observations).resolve())]:
    observed=json.loads(obs_path.read_text(encoding='utf-8'))
    assert sorted(r['pose']for r in observed['poses'])==[2,3]
    clip=profile['directions'][direction]['clip']
    clip['revision']=base['directions'][direction]['clip']['revision']+1
    clip['review_status']='pending'
    for palm in observed['poses']:
        key=palm['pose']
        candidate=PROJECT/palm['source'].removeprefix('res://')
        assert sha(candidate)==palm['sha256']
        folder=candidate.parent
        raw=Image.open(candidate).convert('RGBA')
        assert raw.size==(64,64)
        loaded={}
        # Explicit per-pose paths are allowed for a reviewed repair sibling.
        paths=palm.get('layer_paths',{})
        for layer in ['body_base','hands_front']:
            path=(PROJECT/paths[layer].removeprefix('res://'))if layer in paths else folder/(layer+'.png')
            im=Image.open(path).convert('RGBA');assert im.size==(64,64)
            if 'layer_sha256' in palm: assert sha(path)==palm['layer_sha256'][layer]
            loaded[layer]=(path,im)
            profile['source_hashes'][res(path)]=sha(path)
            profile['source_pixel_hashes'][res(path)]=hashlib.sha256(im.tobytes()).hexdigest()
        b=loaded['body_base'][1];h=loaded['hands_front'][1]
        counts={'source':0,'base':0,'front':0,'overlap':0,'mismatch':0}
        for y in range(64):
            for x in range(64):
                c=raw.getpixel((x,y));bc=b.getpixel((x,y));hc=h.getpixel((x,y))
                counts['source']+=bool(c[3]);counts['base']+=bool(bc[3]);counts['front']+=bool(hc[3]);counts['overlap']+=bool(bc[3]and hc[3]);counts['mismatch']+=(hc if hc[3]else bc)!=c
        assert counts['overlap']==counts['mismatch']==0
        assert counts['source']==counts['base']+counts['front']
        p=palm['primary']['pixel'];s=palm['secondary']['pixel']
        assert palm['primary']['visible'] and palm['secondary']['visible'] and palm['secondary']['active']
        assert h.getpixel(tuple(p))==tuple(bytes.fromhex(palm['primary']['rgba'][1:]))
        assert h.getpixel(tuple(s))==tuple(bytes.fromhex(palm['secondary']['rgba'][1:]))
        f=clip['frames'][key]
        f['layers']=[{'path':res(loaded['body_base'][0]),'rect':[0,0,64,64],'depth':0},{'path':res(loaded['hands_front'][0]),'rect':[0,0,64,64],'depth':20}]
        f['sockets']={'primary_hand':p,'secondary_hand':s,'secondary_active':True}
        f['tool'].update({'view_id':palm['view_id'],'visible':True,'origin':palm['tool_origin'],'rotation':palm['rotation'],'depth':palm['tool_depth']})
        if direction=='down_left':
            supplied=next(r for r in handoff['updates']if r['pose']==key)
            assert supplied['body_source']==res(candidate) and supplied['source_sha256']==sha(candidate)
            assert f['sockets']==supplied['sockets'] and f['tool']==supplied['tool']
            assert f['layers']==[{k:v for k,v in r.items()if k!='sha256'}for r in supplied['layers']]
        f['palm_provenance']=copy.deepcopy(palm)
        f['source_body']={'path':candidate.relative_to(PROJECT).as_posix(),'sha256':sha(candidate),'role':'contact'if key==2 else'settle','free_authored_derivative':True,'gate_reference':args.gate_reference}
        metadata=profile['equipment']['starter'][palm['view_id']]
        gx,gy=metadata['grip_primary'];sx,sy=metadata['grip_secondary'];ex,ey=metadata['working_edge'];a=palm['rotation'];ox,oy=palm['tool_origin']
        def transform(x,y): return [ox+(x-gx)*math.cos(a)-(y-gy)*math.sin(a),oy+(x-gx)*math.sin(a)+(y-gy)*math.cos(a)]
        predicted=transform(sx,sy);edge=transform(ex,ey)
        rows.append({'direction':direction,'pose':key,'candidate':res(candidate),'candidate_sha256':sha(candidate),'counts':counts,'palms':[p,s],'primary_rgba':palm['primary']['rgba'],'secondary_rgba':palm['secondary']['rgba'],'tool_view':palm['view_id'],'predicted_secondary_native':predicted,'secondary_native_error':math.dist(predicted,s),'edge_native':edge,'edge_relative_to_feet47':[(edge[0]-32)*47/56,(edge[1]-60)*47/56],'contact_native_legacy_decoder_value_retained':clip['contact_native'],'runtime_contact_not_approved':True})
    for i in [0,1,4]: assert clip['frames'][i]==base['directions'][direction]['clip']['frames'][i]
    assert clip['contact_native']==base['directions'][direction]['clip']['contact_native']
    assert all(clip['frames'][i]['start_phase']==base['directions'][direction]['clip']['frames'][i]['start_phase']for i in range(5))
    assert profile['directions'][direction]['duration_seconds']==0.475 and profile['directions'][direction]['contact_seconds']==0.19
    write(HERE/'body'/direction/'clip_pending02.json',clip)

assert profile['equipment']==base['equipment']
assert sum(len(t)for t in profile['equipment'].values())==64
assert all(profile['directions'][d]==base['directions'][d]for d in base['directions']if d not in ['down_right','down_left'])
for path,h in base['source_hashes'].items(): assert sha(PROJECT/path.removeprefix('res://'))==h,path
assert len(profile['source_hashes'])==44
profile_path=HERE.parent/'profile_pending02.json'
write(profile_path,profile)
write(HERE/'partition_rig_audit02.json',{'profile_sha256':sha(profile_path),'base_south01_sha256':sha(BASE),'six_unchanged_directions_deep_literal_utf8':True,'SE_SW0_1_4_literal':True,'all64_equipment_definitions_literal':True,'all_base_source_hashes_stable':True,'source_count':len(profile['source_hashes']),'rows':rows,'included_generations':0,'usd':0,'gpu_not_run':True,'review_status':'pending root GPU precision/contact/sequence gates; not publication'})
print(json.dumps({'profile':str(profile_path),'profile_sha256':sha(profile_path),'source_count':len(profile['source_hashes']),'rows':rows}))
