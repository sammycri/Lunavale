"""Read-only checks of four source milestones, never a temporal acceptance."""
from pathlib import Path
from PIL import Image
import numpy as np
import json,math,hashlib
HERE=Path(__file__).resolve().parent
skin={(173,90,44,255),(243,144,80,255),(253,183,125,255),(248,193,125,255),(227,122,64,255)}
load=lambda p:Image.open(p).convert('RGBA')
records=[]
for folder in sorted((HERE/'poses').iterdir()):
    if not folder.is_dir() or not (folder/'contract.json').exists():continue
    contract=json.loads((folder/'contract.json').read_text());old=load(folder/'source_idle.png')
    body=load(folder/'contact_body.png');core=load(folder/'contact_base.png');arms=load(folder/'contact_rear_arms.png')
    left=load(folder/'primary_arm.png');right=load(folder/'secondary_arm.png')
    checks=[]
    def check(n,v):checks.append({'name':n,'pass':bool(v)})
    check('five_source_canvases64',all(load(folder/n).size==(64,64) for n in ['contact_body.png','contact_base.png','contact_rear_arms.png','primary_arm.png','secondary_arm.png']))
    check('body_is_actual_arms_then_solid_core',Image.alpha_composite(arms,core).tobytes()==body.tobytes())
    check('arms_are_actual_two_parts',Image.alpha_composite(left,right).tobytes()==arms.tobytes())
    check('visible_colors_are_original_N_family',{p for p in body.get_flattened_data() if p[3]}<={p for p in old.get_flattened_data() if p[3]})
    loweralpha=[];lowervisible=[];hidden=[]
    for y in range(44,64):
        for x in range(64):
            a,b=old.getpixel((x,y)),body.getpixel((x,y))
            if a[3]!=b[3]:loweralpha.append([x,y])
            if a[3] and a!=b:lowervisible.append([x,y])
            if a[3]==b[3]==0 and a!=b:hidden.append([x,y])
    check('lower_visible_rgba_unchanged',not lowervisible);check('lower_alpha_unchanged',not loweralpha)
    check('original_source_bytes_exact',hashlib.sha256((folder/'source_idle.png').read_bytes()).hexdigest()==contract['source_original_sha256'])
    check('body_binary_alpha',set(body.getchannel('A').get_flattened_data())<={0,255})
    layers=np.load(folder/'layers_original.npz')
    for layer,name in [('rear_left','primary_arm.png'),('rear_right','secondary_arm.png'),('base','contact_base.png')]:check('npz_'+layer+'_exact',np.array_equal(layers[layer][0],np.asarray(load(folder/name))))
    palms={}
    for name,im,key in [('primary',left,'primary_native'),('secondary',right,'secondary_native')]:
        point=contract[key];fl=tuple(map(math.floor,point));rd=tuple(round(v) for v in point)
        palms[name]={'socket':point,'floor_rgba':im.getpixel(fl),'round_rgba':im.getpixel(rd),'core_at_floor':core.getpixel(fl),'source_skin_pixels':sum(p in skin for p in im.get_flattened_data())}
        check(name+'_actual_skin_at_socket_floor_and_round',im.getpixel(fl) in skin and im.getpixel(rd) in skin)
        check(name+'_palm_has_volume',palms[name]['source_skin_pixels']>=10)
    row={'phase':contract['phase'],'checks':checks,'passed':sum(c['pass'] for c in checks),'failed':sum(not c['pass'] for c in checks),'palms':palms,'protected_lower':{'visible_differences':lowervisible,'alpha_differences':loweralpha,'transparent_rgb_normalized':len(hidden)},'body_sha256':hashlib.sha256((folder/'contact_body.png').read_bytes()).hexdigest(),'core_sha256':hashlib.sha256((folder/'contact_base.png').read_bytes()).hexdigest(),'cost':{'included':0,'usd':0},'scope':'Static source/layers only; alpha/palette/grip-source are not anatomy/acting/temporal certification.'}
    (folder/'source_audit.json').write_text(json.dumps(row,indent=2)+'\n',encoding='utf-8');records.append(row)
out={'scope':'Only four authorized source milestones. No full cycle or interval coverage proof.','passed':sum(r['passed'] for r in records),'failed':sum(r['failed'] for r in records),'poses':records,'visual_risks':['Literal neutral hair and reconstructed leaning hair have different strand patterns; compare1x and do not approve temporal continuity from checks.','Primary extension neutral and deepfold0.28945 remain anatomy gates.','Rear palms hidden by solid core are preserved individually; no transparency opening.'],'included':0,'usd':0}
(HERE/'poses/source_audit.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'passed':out['passed'],'failed':out['failed'],'poses':[{'phase':r['phase'],'failed':r['failed'],'palms':r['palms']} for r in records]}))
raise SystemExit(1 if out['failed'] else 0)
