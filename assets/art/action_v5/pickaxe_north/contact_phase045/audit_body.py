"""Read-only visible/layer audit. Transparent RGB normalization is reported."""
from pathlib import Path
from PIL import Image
import json,math,hashlib
HERE=Path(__file__).resolve().parent
old=Image.open(HERE/'source_idle.png').convert('RGBA')
body=Image.open(HERE/'contact_body.png').convert('RGBA')
base=Image.open(HERE/'contact_base.png').convert('RGBA')
arms=Image.open(HERE/'contact_rear_arms.png').convert('RGBA')
sample=json.loads((HERE/'pose_sample.json').read_text(encoding='utf-8'))
checks=[]
def check(name,value):checks.append({'name':name,'pass':bool(value)})
check('five_canvas64_exports',all(Image.open(HERE/name).size==(64,64) for name in ['contact_body.png','contact_base.png','contact_rear_arms.png','primary_arm.png','secondary_arm.png']))
visible_differences=[];alpha_differences=[];hidden_rgb_normalizations=[]
for y in range(44,64):
    for x in range(64):
        a,b,c=old.getpixel((x,y)),body.getpixel((x,y)),base.getpixel((x,y))
        if a[3]!=b[3] or b[3]!=c[3]:alpha_differences.append([x,y])
        if a[3]>0 and (a!=b or b!=c):visible_differences.append([x,y])
        if a[3]==b[3]==c[3]==0 and a!=b:hidden_rgb_normalizations.append([x,y])
check('lower_body_visible_rgba_exact',not visible_differences)
check('lower_body_alpha_exact',not alpha_differences)
check('full_rgba_equals_rear_arms_then_base',Image.alpha_composite(arms,base).tobytes()==body.tobytes())
check('all_visible_colors_from_idle',{p for p in body.get_flattened_data() if p[3]}<={p for p in old.get_flattened_data() if p[3]})
check('source_idle_bytes_unchanged',hashlib.sha256((HERE/'source_idle.png').read_bytes()).hexdigest()==hashlib.sha256((HERE.parents[4]/'assets/art/motion_v3/hero/idle/up/00.png').read_bytes()).hexdigest())
skin={(173,90,44,255),(243,144,80,255),(253,183,125,255),(248,193,125,255),(227,122,64,255)}
palms={}
for name,key in [('primary','primary_native'),('secondary','secondary_native')]:
    im=Image.open(HERE/(name+'_arm.png')).convert('RGBA');point=sample[key]
    floor=tuple(math.floor(v) for v in point);rounded=tuple(round(v) for v in point)
    values={'socket':point,'floor':floor,'floor_rgba':im.getpixel(floor),'rounded':rounded,'round_rgba':im.getpixel(rounded),'base_at_socket_rgba':base.getpixel(floor)}
    palms[name]=values
    check(name+'_palm_has_actual_skin_floor_round',values['floor_rgba'] in skin and values['round_rgba'] in skin)
    check(name+'_palm_is_behind_solid_torso',values['base_at_socket_rgba'][3]==255)
    check(name+'_arm_contains_volume_not_marker',sum(1 for p in im.get_flattened_data() if p in skin)>=10)
tool=HERE.parent/'static_01/pickaxe_starter_north.png'
check('original_rigid_tool_sha256',hashlib.sha256(tool.read_bytes()).hexdigest()=='2a50f9d80daa2f573dae891c0884040ef7b446e605ec4e3fc9e4f8bfd26381b4')
out={'scope':'One N phase.45 body/layer source only. Not accepted anatomy, cycle, first-contact timing or gameplay.',
 'checks':checks,'passed':sum(c['pass'] for c in checks),'failed':sum(not c['pass'] for c in checks),'palms':palms,
 'protected_lower_body':{'y_inclusive':[44,63],'visible_rgba_differences':visible_differences,'alpha_differences':alpha_differences,
 'transparent_rgb_normalizations_count':len(hidden_rgb_normalizations),'transparent_rgb_normalization':'Source(1,3,7,0) becomes(0,0,0,0) during source-over in server. Original source file is retained byte-for-byte; invisibleRGB changes are explicitly not claimed identical.'},
 'body_sha256':hashlib.sha256((HERE/'contact_body.png').read_bytes()).hexdigest(),'source_sha256':hashlib.sha256((HERE/'source_idle.png').read_bytes()).hexdigest(),
 'new_art_scope':'New torso/strap/collar/ears/hair and back arms/palms drawn. No source-row shift/globalbodytransform; original lower body visibleRGBA/alpha unchanged.',
 'cost':{'included':0,'usd':0}}
(HERE/'body_audit.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'passed':out['passed'],'failed':out['failed'],'invisible_rgb_normalizations_lower':len(hidden_rgb_normalizations)}))
raise SystemExit(1 if out['failed'] else 0)
