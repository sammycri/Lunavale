"""Opt-in S01 + SE02 trial, keeping SW old/literal. No raster writes or engine."""
from pathlib import Path
from PIL import Image
import copy
import hashlib
import json
import math

HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[4]
BASE=HERE.parent/'profile_pending01.json'
QA=PROJECT/'docs/evidence/e1_tile_alignment_20261022/qa_se_rig02.json'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p): return 'res://'+p.relative_to(PROJECT).as_posix()
def write(p,v):
    text=json.dumps(v,indent=2)+'\n'
    if p.exists(): assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else: p.write_text(text,encoding='utf-8')

assert sha(BASE)=='1f3077ad408d37df7c8bd82ef3b5026d82e139ad12755b568ea932a65353080e'
assert sha(QA)=='ccd57d0c62acee1ea2e045cf79fa5f07bdf1401c3727c5ea833301c49ff5c97b'
assert json.loads(QA.read_text(encoding='utf-8'))['accepted_for_SE_Main_experiment']
base=json.loads(BASE.read_text(encoding='utf-8'))
profile=copy.deepcopy(base)
profile['family_id']='BL01105_tile_contact_SE_trial01_S01_SE02_SW_OLD'
profile['review_status']='pending'
profile['provenance']['SE_trial01']={'base_south01_profile':res(BASE),'base_sha256':sha(BASE),'scope':'Experimental opt-in S01 plus corrected SE02 only. SW remains old/literal and its tile contact is a known blocker. No family publication.','SE_native_rig_qa_reference':res(QA),'SE_native_rig_qa_sha256':sha(QA),'runtime_tile_contact_gate':'pending root SE30/60/144 trials; not accepted by native composition','seven_other_directions_literal':True,'SE0_1_4_literal':True,'all_equipment_definitions_literal':True,'contact_native_legacy_decoder_only':True,'no_world_target_fitting':True,'included_generations':0,'usd':0}
observed=json.loads((HERE/'body/down_right/palm_observations02.json').read_text(encoding='utf-8'))
clip=profile['directions']['down_right']['clip']
clip['revision']=base['directions']['down_right']['clip']['revision']+1
clip['review_status']='pending'
rows=[]
for palm in observed['poses']:
    key=palm['pose'];assert key in [2,3]
    candidate=PROJECT/palm['source'].removeprefix('res://');folder=candidate.parent
    assert sha(candidate)==palm['sha256']
    raw=Image.open(candidate).convert('RGBA')
    layers={name:Image.open(folder/(name+'.png')).convert('RGBA')for name in ['body_base','hands_front']}
    assert raw.size==layers['body_base'].size==layers['hands_front'].size==(64,64)
    counts={'source':0,'base':0,'front':0,'overlap':0,'mismatch':0}
    for y in range(64):
        for x in range(64):
            c=raw.getpixel((x,y));b=layers['body_base'].getpixel((x,y));h=layers['hands_front'].getpixel((x,y))
            counts['source']+=bool(c[3]);counts['base']+=bool(b[3]);counts['front']+=bool(h[3]);counts['overlap']+=bool(b[3]and h[3]);counts['mismatch']+=(h if h[3]else b)!=c
    assert counts['overlap']==counts['mismatch']==0
    assert counts['source']==counts['base']+counts['front']
    for name,im in layers.items():
        path=folder/(name+'.png')
        profile['source_hashes'][res(path)]=sha(path)
        profile['source_pixel_hashes'][res(path)]=hashlib.sha256(im.tobytes()).hexdigest()
    p=palm['primary']['pixel'];s=palm['secondary']['pixel']
    assert layers['hands_front'].getpixel(tuple(p))==tuple(bytes.fromhex(palm['primary']['rgba'][1:]))
    assert layers['hands_front'].getpixel(tuple(s))==tuple(bytes.fromhex(palm['secondary']['rgba'][1:]))
    frame=clip['frames'][key]
    frame['layers']=[{'path':res(folder/'body_base.png'),'rect':[0,0,64,64],'depth':0},{'path':res(folder/'hands_front.png'),'rect':[0,0,64,64],'depth':20}]
    frame['sockets']={'primary_hand':p,'secondary_hand':s,'secondary_active':True}
    frame['tool'].update({'view_id':palm['view_id'],'visible':True,'origin':palm['tool_origin'],'rotation':palm['rotation'],'depth':palm['tool_depth']})
    frame['palm_provenance']=copy.deepcopy(palm)
    frame['source_body']={'path':candidate.relative_to(PROJECT).as_posix(),'sha256':sha(candidate),'role':'contact'if key==2 else'settle','free_authored_derivative':True,'native_rig_qa_reference':res(QA),'native_rig_qa_sha256':sha(QA)}
    meta=profile['equipment']['starter'][palm['view_id']]
    gx,gy=meta['grip_primary'];sx,sy=meta['grip_secondary'];ex,ey=meta['working_edge'];a=palm['rotation'];ox,oy=palm['tool_origin']
    def transform(x,y): return [ox+(x-gx)*math.cos(a)-(y-gy)*math.sin(a),oy+(x-gx)*math.sin(a)+(y-gy)*math.cos(a)]
    edge=transform(ex,ey);predicted=transform(sx,sy)
    rows.append({'pose':key,'candidate_sha256':sha(candidate),'counts':counts,'palms':[p,s],'predicted_secondary_native':predicted,'secondary_native_error':math.dist(predicted,s),'edge_native':edge,'relative_edge47':[(edge[0]-32)*47/56,(edge[1]-60)*47/56],'Main_contact_not_approved':True})

assert len(rows)==2 and sorted(r['pose']for r in rows)==[2,3]
assert profile['equipment']==base['equipment']
assert sum(len(t)for t in profile['equipment'].values())==64
assert all(profile['directions'][d]==base['directions'][d]for d in base['directions']if d!='down_right')
assert all(clip['frames'][i]==base['directions']['down_right']['clip']['frames'][i]for i in [0,1,4])
assert clip['contact_native']==base['directions']['down_right']['clip']['contact_native']
assert profile['directions']['down_right']['duration_seconds']==0.475 and profile['directions']['down_right']['contact_seconds']==0.19
assert [f['start_phase']for f in clip['frames']]==[f['start_phase']for f in base['directions']['down_right']['clip']['frames']]
for path,h in base['source_hashes'].items(): assert sha(PROJECT/path.removeprefix('res://'))==h,path
assert len(profile['source_hashes'])==40
target=HERE/'profile_se_trial01.json';write(target,profile)
write(HERE/'profile_se_trial01_guards.json',{'profile_sha256':sha(target),'base_south01_sha256':sha(BASE),'source_hashes':40,'seven_other_directions_deep_literal_UTF8':True,'SW_old_literal_known_blocker':True,'SE0_1_4_literal':True,'all64_equipment_definitions_literal':True,'base_source_hashes_stable':True,'SE190_475_literal':True,'SE_contact_native_legacy_literal':True,'rows':rows,'AI_generations':0,'usd':0,'engine_executed':False,'review_status':'pending SE Main experiment; no family publication'})
print(json.dumps({'profile':str(target),'sha256':sha(target),'sources':len(profile['source_hashes']),'SE_rows':rows}))
