"""Fetch exact Workbench layers; build pending sibling. No PNG rendering."""
from pathlib import Path
from PIL import Image
import hashlib
import json
import re
import copy
import math
import urllib.request

HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[3]
BASE=PROJECT/'assets/art/action_v6/mining_family01/profile_approved04.json'

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def res(path): return 'res://'+path.relative_to(PROJECT).as_posix()
def write(path,value):
    path.parent.mkdir(parents=True,exist_ok=True)
    text=json.dumps(value,indent=2)+'\n'
    # Preserve frozen bytes; JSON key order/escape style are not value changes.
    if path.exists(): assert json.loads(path.read_text(encoding='utf-8'))==value,path
    else: path.write_text(text,encoding='utf-8')

base=json.loads(BASE.read_text(encoding='utf-8'))
assert sha(BASE)=='ee822a15d54cf01e30424a75c871c98a262233eed058a566d5e9289af9732b55'
profile=copy.deepcopy(base)
profile['family_id']='BL01105_mining_tile_contact01_south_rig01'
profile['review_status']='pending'
profile['provenance']['south_tile_contact01']={'base_approved_profile':res(BASE),'base_sha256':sha(BASE),'scope':'Only south keys2/3 bodies and fixed own-source palms changed. Seven other views, equipment, and south0/1/4 literal. Old SE/SW gaps retained as known blockers, not publication.','body_and_composition_gate':'pending','runtime_gate':'pending','artifact_pixel_counts_are_not_art_approval':True}
clip=profile['directions']['down']['clip']
clip['revision']=2
clip['review_status']='pending'
observed=json.loads((HERE/'body/down/palm_observations01.json').read_text(encoding='utf-8'))
rows=[];operations=[]
for palm in observed['poses']:
    key=palm['pose'];name='contact02' if key==2 else 'settle03'
    folder=HERE/'body/down'/name
    for layer in ['body_base','hands_front']:
        receipt_path=folder/(layer+'_receipt.json')
        receipt=json.loads(receipt_path.read_text(encoding='utf-8'))
        assert not receipt['result'].get('isError')
        text='\n'.join(c['text']for c in receipt['result']['content']if c['type']=='text')
        image_id=re.search(r'image_id:\s*([\w-]+)',text).group(1)
        path=folder/(layer+'.png')
        url='https://api.pixellab.ai/mcp/pixel-tools/'+image_id+'/image.png'
        if not path.exists():
            data=urllib.request.urlopen(url,timeout=90).read()
            assert data.startswith(b'\x89PNG\r\n\x1a\n');path.write_bytes(data)
        operations.append({'operation':receipt['operation'],'workbench_id':image_id,'receipt':res(receipt_path),'receipt_sha256':sha(receipt_path),'path':res(path),'sha256':sha(path),'included_generations':0,'usd':0})
        image=Image.open(path).convert('RGBA')
        assert image.size==(64,64)
        profile['source_hashes'][res(path)]=sha(path)
        profile['source_pixel_hashes'][res(path)]=hashlib.sha256(image.tobytes()).hexdigest()
    body=Image.open(folder/'body_base.png').convert('RGBA')
    hands=Image.open(folder/'hands_front.png').convert('RGBA')
    raw=Image.open(folder/'candidate.png').convert('RGBA')
    mask=set();overlap=0;mismatch=0
    for y in range(64):
        for x in range(64):
            a=body.getpixel((x,y));b=hands.getpixel((x,y));c=raw.getpixel((x,y))
            overlap+=bool(a[3] and b[3]);mismatch+=(b if b[3] else a)!=c
            if b[3]: mask.add((x,y))
    assert overlap==mismatch==0
    p,s=tuple(palm['primary']['pixel']),tuple(palm['secondary']['pixel'])
    assert hands.getpixel(p)==hands.getpixel(s)==(253,183,125,255)
    frame=clip['frames'][key]
    frame['layers']=[{'path':res(folder/'body_base.png'),'rect':[0,0,64,64],'depth':0},{'path':res(folder/'hands_front.png'),'rect':[0,0,64,64],'depth':20}]
    frame['sockets']={'primary_hand':list(p),'secondary_hand':list(s),'secondary_active':True}
    frame['tool']['origin']=list(p)
    frame['tool']['rotation']=2.5213431676069717
    frame['tool']['depth']=10
    frame['tool']['visible']=True
    frame['palm_provenance']=copy.deepcopy(palm)
    angle=frame['tool']['rotation']
    predicted_s=[p[0]+8*math.sin(angle),p[1]-8*math.cos(angle)]
    edge=[p[0]+10*math.cos(angle)+23*math.sin(angle),p[1]+10*math.sin(angle)-23*math.cos(angle)]
    rows.append({'pose':key,'source':res(folder/'candidate.png'),'source_sha256':sha(folder/'candidate.png'),'front_pixels':len(mask),'base_pixels':sum(c[3] > 0 for c in body.get_flattened_data()),'overlap':overlap,'union_rgba_mismatch':mismatch,'primary_real_skin':list(p),'secondary_real_skin':list(s),'predicted_secondary_native':predicted_s,'secondary_grip_native_error':math.dist(s,predicted_s),'working_edge_native':edge,'working_edge_relative_to_feet47':[(edge[0]-32)*47/56,(edge[1]-60)*47/56],'palette_alpha_union_exact':True,'anatomy_and_world_contact_not_approved':True})
assert profile['equipment']==base['equipment']
assert all(profile['directions'][d]==base['directions'][d]for d in base['directions']if d!='down')
assert all(clip['frames'][i]==base['directions']['down']['clip']['frames'][i]for i in [0,1,4])
assert profile['directions']['down']['duration_seconds']==0.475
assert profile['directions']['down']['contact_seconds']==0.19
for i in [2,3]:
    assert clip['frames'][i]['start_phase']==base['directions']['down']['clip']['frames'][i]['start_phase']
for path,expected in base['source_hashes'].items(): assert sha(PROJECT/path.removeprefix('res://'))==expected,path
write(HERE/'body/down/clip_pending01.json',clip)
write(HERE/'profile_pending01.json',profile)
write(HERE/'partition_rig_audit01.json',{'profile_sha256':sha(HERE/'profile_pending01.json'),'base_profile_sha256':sha(BASE),'seven_other_directions_literal':True,'south0_1_4_literal':True,'all_equipment_definitions_literal':True,'equipment_view_definitions':sum(len(v) for v in base['equipment'].values()),'equipment_direction_tier_combinations':32,'all_base_source_hashes_stable':True,'only_south2_3_changed':True,'cadence190_475_literal':True,'rows':rows,'gpu_not_run':True,'review_status':'pending composition; not art/contact acceptance','known_blockers':['SE/SW remain old here and need their own later intervention','south cuff/boot spatial path must remain visible for rejection if incoherent'],'included_generations':0,'usd':0})
ledger_path=HERE/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
names={r['operation']for r in ledger['workbench_operations']}
ledger['workbench_operations'] += [r for r in operations if r['operation']not in names]
ledger_path.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'profile_sha256':sha(HERE/'profile_pending01.json'),'sources':len(profile['source_hashes']),'partition':rows,'seven_views_and_equipment_literal':True,'included_generations':0,'usd':0}))
