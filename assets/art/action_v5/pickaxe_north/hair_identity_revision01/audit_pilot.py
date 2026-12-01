"""Check exactly the authorized head patch; no identity approval by metrics."""
from pathlib import Path
from PIL import Image
from hashlib import sha256
import numpy as np
import json,math
HERE=Path(__file__).resolve().parent
OLD=HERE.parent/'cycle_pilot01/poses/phase008'
load=lambda p:Image.open(p).convert('RGBA')
old=load(OLD/'contact_base.png');new=load(HERE/'contact_base.png')
body=load(HERE/'contact_body.png');arms=load(HERE/'contact_rear_arms.png')
changes=json.loads((HERE/'changes.json').read_text(encoding='utf-8'))[0]['pixels']
expected={(x,y):(tuple(bytes.fromhex(before[1:])),tuple(bytes.fromhex(after[1:]))) for x,y,before,after in changes}
checks=[]
def check(n,v):checks.append({'name':n,'pass':bool(v)})
actual={(x,y):(old.getpixel((x,y)),new.getpixel((x,y))) for y in range(64) for x in range(64) if old.getpixel((x,y))!=new.getpixel((x,y))}
check('actual_core_changes_equal_exact_guarded_patch',actual==expected)
check('all_nonpatch_rgba_exact',all(old.getpixel((x,y))==new.getpixel((x,y)) for y in range(64) for x in range(64) if (x,y) not in expected))
for name in ['contact_rear_arms.png','primary_arm.png','secondary_arm.png']:
    check(name+'_original_RGBA_exact',load(HERE/name).tobytes()==load(OLD/name).tobytes())
check('fullbody_is_original_arms_then_revised_core',Image.alpha_composite(arms,new).tobytes()==body.tobytes())
check('all_export_canvases64',all(load(HERE/n).size==(64,64) for n in ['contact_body.png','contact_base.png','contact_rear_arms.png','primary_arm.png','secondary_arm.png']))
check('protected_neck_shirt_ears_below_patch_exact',all(old.getpixel((x,y))==new.getpixel((x,y)) for y in range(26,64) for x in range(64)))
for label,rect in [('left_ear',(26,16,31,23)),('right_ear',(48,17,52,24))]:check(label+'_literal',old.crop(rect).tobytes()==new.crop(rect).tobytes())
alpha=[(x,y,a[3],b[3]) for (x,y),(a,b) in actual.items() if a[3]!=b[3]]
check('exact_five_authored_contour_points',set((x,y) for x,y,_,_ in alpha)=={(36,3),(35,3),(25,11),(26,12),(51,13)})
for x,y,a,b in alpha:
    opposite=lambda xx,yy:0<=xx<64 and 0<=yy<64 and (old.getpixel((xx,yy))[3]>0 if b>0 else old.getpixel((xx,yy))[3]==0)
    check('contour1native_'+str((x,y)),any(opposite(x+dx,y+dy) for dx,dy in [(1,0),(-1,0),(0,1),(0,-1)]))
idle=load(OLD/'source_idle.png')
check('all_visible_colors_original_N_family',{p for p in body.get_flattened_data() if p[3]}<={p for p in idle.get_flattened_data() if p[3]})
layers=np.load(HERE/'layers_original.npz')
for key,name in [('rear_left','primary_arm.png'),('rear_right','secondary_arm.png'),('base','contact_base.png')]:check('npz_'+key+'_exact',np.array_equal(layers[key][0],np.asarray(load(HERE/name))))
check('original_tool_hash',sha256((HERE.parent/'static_01/pickaxe_starter_north.png').read_bytes()).hexdigest()=='2a50f9d80daa2f573dae891c0884040ef7b446e605ec4e3fc9e4f8bfd26381b4')
out={'scope':'Only phase.08 hair-identity pilot. Exact technical limits, not visual or gesture approval.','checks':checks,'passed':sum(c['pass'] for c in checks),'failed':sum(not c['pass'] for c in checks),'changed_core_pixels':len(actual),'alpha_microcontour':alpha,'unchanged_other_phases':True,'original_body_sha256':sha256((OLD/'contact_body.png').read_bytes()).hexdigest(),'revised_body_sha256':sha256((HERE/'contact_body.png').read_bytes()).hexdigest(),'included':0,'usd':0,'open_gates':['Visual identity0vsinclined at1x/4x','Metal.20/.28945 remains uncorrected','No newoverhead.16/bodycycle or publication']}
(HERE/'source_audit.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'passed':out['passed'],'failed':out['failed'],'changed_core_pixels':len(actual),'alpha_points':len(alpha)}))
raise SystemExit(1 if out['failed'] else 0)
