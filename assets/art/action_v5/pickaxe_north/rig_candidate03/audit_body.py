"""Read-only audit of the single revised rear-arm pose, not anatomy approval."""
from pathlib import Path
from PIL import Image
import numpy as np
import json, math, hashlib

HERE=Path(__file__).resolve().parent
OLD=HERE.parent/'contact_phase045'
ROOT=HERE.parents[4]
load=lambda name: Image.open(HERE/name).convert('RGBA')
core=load('source_core.png');base=load('contact_base.png');body=load('contact_body.png');arms=load('contact_rear_arms.png')
previous=load('source_body_previous.png')
idle=Image.open(ROOT/'assets/art/motion_v3/hero/idle/up/00.png').convert('RGBA')
sample=json.loads((HERE/'pose_sample.json').read_text(encoding='utf-8'))
checks=[]
def check(name,value): checks.append({'name':name,'pass':bool(value)})
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
names=['contact_body.png','contact_base.png','contact_rear_arms.png','primary_arm.png','secondary_arm.png']
check('five_canvas64_exports',all(load(n).size==(64,64) for n in names))
check('literal_old_core_rgba_exact',core.tobytes()==base.tobytes())
check('literal_old_core_source_bytes_exact',sha(HERE/'source_core.png')==sha(OLD/'contact_base.png')=='3b5f0aa2bd849e99a911cd8ebe1630b25528b02f9c335e95475253a3c5a93428')
check('previous_body_source_bytes_exact',sha(HERE/'source_body_previous.png')==sha(OLD/'contact_body.png')=='070a24ddfcb25c67e6f8b5add3f4d735cc7d1db66280ec7d23931cd3119aa40e')
check('body_equals_reararms_then_exact_core',Image.alpha_composite(arms,base).tobytes()==body.tobytes())
left,right=load('primary_arm.png'),load('secondary_arm.png')
check('arms_equal_two_source_parts',Image.alpha_composite(left,right).tobytes()==arms.tobytes())
check('lower_visible_body_and_alpha_unchanged',all(body.getpixel((x,y))==previous.getpixel((x,y)) for y in range(44,64) for x in range(64)))
check('all_visible_colors_from_N_idle_family',{p for p in body.getdata() if p[3]}<={p for p in idle.getdata() if p[3]})
layers=np.load(HERE/'layers_original.npz')
for key,name in [('rear_left','primary_arm.png'),('rear_right','secondary_arm.png'),('base','contact_base.png')]:
    check('npz_'+key+'_equals_png',np.array_equal(layers[key][0],np.asarray(load(name))))
skin={(173,90,44,255),(243,144,80,255),(253,183,125,255),(248,193,125,255),(227,122,64,255)}
palms={}
for name,key in [('primary','primary_native'),('secondary','secondary_native')]:
    im=load(name+'_arm.png');point=sample[key]
    floor=tuple(math.floor(v) for v in point);rounded=tuple(round(v) for v in point)
    palms[name]={'socket':point,'floor':floor,'rounded':rounded,'floor_rgba':im.getpixel(floor),'round_rgba':im.getpixel(rounded),'core_rgba_floor':core.getpixel(floor),'skin_pixels_in_part':sum(p in skin for p in im.getdata())}
    check(name+'_actual_skin_at_socket_floor_and_round',im.getpixel(floor) in skin and im.getpixel(rounded) in skin)
    check(name+'_palm_behind_opaque_torso',core.getpixel(floor)[3]==255)
    check(name+'_real_palm_volume',palms[name]['skin_pixels_in_part']>=10)
check('original_tool_unchanged',sha(HERE.parent/'static_01/pickaxe_starter_north.png')=='2a50f9d80daa2f573dae891c0884040ef7b446e605ec4e3fc9e4f8bfd26381b4')
out={'scope':'ONE revised N.45 rear-arm/palm pose with unchanged existing leaning core. No cycle/anatomy/World/input/publication approval.','checks':checks,'passed':sum(x['pass'] for x in checks),'failed':sum(not x['pass'] for x in checks),'palms':palms,'sha256':{n:sha(HERE/n) for n in names},'palette_note':'Manually declared existing family colors; subset verified against original N idle. Color quantity is not visual acceptance.','cost':{'included':0,'usd':0}}
(HERE/'body_audit.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'passed':out['passed'],'failed':out['failed'],'palms':palms}))
raise SystemExit(1 if out['failed'] else 0)
