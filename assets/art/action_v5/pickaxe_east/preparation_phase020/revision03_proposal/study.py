"""Read-only rig study and exact review crops; no sprite authoring or GPU.

Diagnostic crops copy existing frozen Main pixels. They are not new poses,
interpolation, a contact-continuous sequence or a production asset.
"""
from pathlib import Path
import hashlib
import json
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
PICKAXE = HERE.parents[1]
ROOT = next(p for p in HERE.parents if (p/'project.godot').exists())

def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def elbow(shoulder, hand, side, sign):
    lengths = geometry['arm_chain_lengths_native'][side]
    a,b = lengths['upper'], lengths['forearm']
    s,h = np.asarray(shoulder, float), np.asarray(hand, float)
    d = float(np.linalg.norm(h-s))
    assert abs(a-b) <= d <= a+b
    axis = (h-s)/d
    along = (a*a-b*b+d*d)/(2*d)
    circle_height = math.sqrt(max(0, a*a-along*along))
    e = s + axis*along + sign*np.array([-axis[1],axis[0]])*circle_height
    return {'shoulder': list(shoulder), 'hand': list(hand), 'elbow': e.tolist(),
            'upper': a, 'forearm': b, 'distance': d, 'branch': sign,
            'elbow_internal_degrees': math.degrees(math.acos(max(-1,min(1,(a*a+b*b-d*d)/(2*a*b))))),
            'distance_between_planar_branches': 2*circle_height,
            'length_check': [float(np.linalg.norm(e-s)), float(np.linalg.norm(h-e))]}

geometry_path = PICKAXE/'grip_revision_02/geometry_analysis.json'
geometry = json.loads(geometry_path.read_text(encoding='utf8'))
phase0 = json.loads((PICKAXE/'preparation_phase0/recipe.json').read_text(encoding='utf8'))
phase20 = json.loads((HERE.parent/'recipe.json').read_text(encoding='utf8'))
phase35 = json.loads((PICKAXE/'near_contact_phase035/recipe.json').read_text(encoding='utf8'))
primary = phase20['primary']
cases = {
    'existing_phase0': elbow(phase0['near_chain'][0], phase0['primary'], 'LEFT', 1),
    'retained_phase20': elbow([34,31], primary, 'LEFT', 1),
    'phase20_opposite_same_shoulder': elbow([34,31], primary, 'LEFT', -1),
    'phase20_proposed_scapular_retraction': elbow([32,30], primary, 'LEFT', -1),
    'existing_phase35': elbow(phase35['near_chain'][0], phase35['primary'], 'LEFT', 1),
}
body = np.asarray(Image.open(HERE.parent/'body_base.png').convert('RGBA'))
head_rows=[]
for y in range(23,28):
    xs=np.flatnonzero(body[y,:,3])
    head_rows.append({'y':y, 'left_opaque':int(xs.min()),'right_opaque':int(xs.max())})

# Existing sources are immutable evidence. No body/tool/arm pixel is painted.
captures=[('0 - aceito',PICKAXE/'evidence/preparation_phase0/contact_clean_1x.png'),
          ('.20 r02 - retido',PICKAXE/'evidence/preparation_phase020/revision02/contact_clean_1x.png'),
          ('.35 - aceito',PICKAXE/'evidence/near_contact_phase035/contact_clean_1x.png')]
crop_box=(325,282,405,362)
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',12)
sheet=Image.new('RGB',(320,110),(32,54,43));draw=ImageDraw.Draw(sheet)
for i,(label,path) in enumerate(captures):
    draw.text((i*106+3,1),label,fill=(228,211,162),font=font)
    sheet.paste(Image.open(path).convert('RGB').crop(crop_box),(i*106+10,22))
sheet.save(HERE/'existing_poses_1x.png')
sheet.resize((1280,440),Image.Resampling.NEAREST).save(HERE/'existing_poses_4x.png')

inputs=[geometry_path,PICKAXE/'preparation_phase0/recipe.json',HERE.parent/'recipe.json',
        PICKAXE/'near_contact_phase035/recipe.json',HERE.parent/'body_base.png',
        HERE.parent/'revision02/independent_static_review.md',
        PICKAXE/'trajectory_feasibility/candidate_profile.gd',
        PICKAXE/'static_01/pickaxe_starter_east.png']+[p for _,p in captures]
report={'scope':'Proposal only: no new bitmap pose, profile, runtime, GPU or generation.',
        'primary_cases':cases,'head_rows_exact_source':head_rows,
        'same_shoulder_opposite_still_inside_head':True,
        'proposed_shoulder_change_native':[-2,-1],
        'far_chain_unchanged':phase20['far_chain'],
        'palms_tool_feet_pivot_scale_unchanged':True,
        'temporal_warning':'Opposite planar branch cannot be substituted in one frame. Existing phase0 and phase35 use + branch; future authored depth roll/foreshortening and shoulder retraction must be visually proven; no promise of contact continuity from three stills.',
        'existing_crops':{'source_rect':list(crop_box),'all_have_feet':[365.25,350.25],'scale':47/56,
                          'no_alignment_rescaling_or_interpolation_in_1x':True},
        'inputs':{str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for p in inputs},
        'included_cost':0,'usd':0,'art_authoring_authorized_by_this_report':False}
(HERE/'study.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
print(json.dumps({'cases':cases,'head_rows':head_rows},ensure_ascii=False,indent=2))
