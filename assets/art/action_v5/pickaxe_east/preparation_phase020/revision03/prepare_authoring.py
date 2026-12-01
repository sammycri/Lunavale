"""Guarded Workbench decisions for ONE retracted-shoulder E.20 pose.

Does not write, paint or rescale a working PNG. Pixel changes are applied by
the free PixelLab Workbench to a new independent arm-layer derivative.
"""
from pathlib import Path
import hashlib, json
from PIL import Image

HERE=Path(__file__).resolve().parent
BASE=HERE.parent
old=json.loads((BASE/'recipe.json').read_text(encoding='utf8'))
study=json.loads((BASE/'revision03_proposal/study.json').read_text(encoding='utf8'))
source_path=BASE/'rear_arms.png'
source=Image.open(source_path).convert('RGBA')
ops=[op for op in old['operations'] if op['name'].startswith('far_')]

def op(name,poly,color,grip=False):
    ops.append({'layer':'rear_arms','name':name,'polygon':poly,'rgba':color,'grip_foreground':grip})

# Retracted shoulder32,30 -> opposite elbow25.961,26.426. Rounded sleeve
# volume extends to the left/below the literal hair; it is not a moved block.
op('near_upper_outline',[[31,33],[34,31],[31,28],[28,24],[25,23],[23,25],[23,28],[27,31]],'#0c1418ff')
op('near_upper_cloth',[[31,31],[32,30],[29,28],[27,25],[25,25],[25,27],[28,30]],'#1c4949ff')
op('near_upper_light',[[25,25],[26,25],[28,27],[30,29],[32,30],[31,31],[28,29],[25,27]],'#255650ff')
op('near_elbow_volume',[[24,25],[26,24],[28,26],[27,28],[25,29],[24,28]],'#143337ff')
op('near_elbow_light',[[24,26],[25,25],[26,26],[26,28],[25,28],[24,27]],'#1e5151ff')
# The forearm rises from the visible elbow and naturally disappears behind
# the head towards the unchanged primary palm. No forearm is drawn over hair.
op('near_forearm_outline',[[23,27],[27,28],[30,21],[31,18],[29,15],[26,15],[24,20],[23,25]],'#0c1418ff',True)
op('near_forearm_cloth',[[25,26],[26,26],[28,21],[29,18],[27,17],[26,20],[24,25]],'#1e5151ff',True)
op('near_forearm_light',[[25,25],[26,23],[27,20],[28,18],[27,18],[25,22],[24,25]],'#255650ff',True)
op('near_cuff_outline',[[24,20],[26,18],[29,19],[30,21],[28,23],[25,23]],'#7e572eff',True)
op('near_cuff',[[25,20],[27,19],[28,20],[28,22],[26,22],[25,21]],'#b9994cff',True)
op('near_cuff_cream',[[25,20],[28,20],[28,21],[25,21]],'#edcfa4ff',True)
# The literal old primary-palm pixel decisions are retained at the same
# grip, rather than inventing a loose skin pixel to satisfy the socket.
for previous in old['operations']:
    if previous['name'].startswith(('near_palm_','near_knuckles','near_grip_palm','near_thumb')):
        ops.append(previous.copy())

def inside(x,y,poly):
    px,py=x+.5,y+.5; hit=False
    for i,(ax,ay) in enumerate(poly):
        bx,by=poly[(i+1)%len(poly)]
        if (ay>py)!=(by>py) and px<(bx-ax)*(py-ay)/(by-ay)+ax:hit=not hit
    return hit

pixels={};grip_coords=set()
for operation in ops:
    color=tuple(bytes.fromhex(operation['rgba'][1:]))
    for y in range(64):
        for x in range(64):
            if inside(x,y,operation['polygon']):
                assert 13<=y<=33
                pixels[x,y]=color
                if operation['grip_foreground']:grip_coords.add((x,y))
palette=set(Image.open(BASE/'source_body11.png').convert('RGBA').get_flattened_data())
assert set(pixels.values())<=palette
assert pixels[28,17]==pixels[36,17]==(250,200,145,255)
def code(c):return '#'+''.join(f'{n:02x}' for n in c)
erase=[[x,y,code(source.getpixel((x,y))),'#00000000'] for y in range(64) for x in range(64) if source.getpixel((x,y))[3]]
patch=[[x,y,'#00000000',code(color)] for (x,y),color in sorted(pixels.items(),key=lambda item:(item[0][1],item[0][0]))]
changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'Independent new revision03 arm layer only; source01/02 remain untouched.'},
 {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':erase,'reason':'Clear only this independent derivative, never the literal head/torso source.'},
 {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':patch,'reason':'Author a rounded visible elbow with shoulder32,30, unchanged fixed palms and exact source palette. No block scaling or registration.'}]
(HERE/'rear_arms_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf8')
(HERE/'rear_grip_coordinates.json').write_text(json.dumps({'pixels':sorted([list(p) for p in grip_coords],key=lambda p:(p[1],p[0])),'scope':'Exact forearm/cuff/palm subset from the new arm source, still behind literal head.'},indent=2)+'\n',encoding='utf8')
recipe={'source_workbench_id':'be9f8874-eba8-4c2f-87a2-717706b4e5ed','source_sha256':hashlib.sha256(source_path.read_bytes()).hexdigest(),
 'phase':.2,'tip':old['tip'],'rotation_degrees':old['rotation_degrees'],'primary':old['primary'],'secondary':old['secondary'],'secondary_active':True,
 'near_chain':[study['primary_cases']['phase20_proposed_scapular_retraction'][name] for name in ['shoulder','elbow','hand']],
 'far_chain':old['far_chain'],'canvas':[64,64],'pivot':[32,60],'scale':47/56,
 'unchanged_head_torso':'../revision02/head.png + ../revision02/torso_legs.png; both literally recompose body_base01',
 'depths':{'torso_legs':-40,'rear_arms':-30,'whole_original_tool':-20,'rear_grips':-10,'literal_head':0},
 'operations':ops,'included_cost':0,'usd':0,
 'scope':'ONE authorized revision03 E.20 still. Retracted shoulder/visible elbow only; no temporal branch-change or cycle approval.'}
(HERE/'recipe.json').write_text(json.dumps(recipe,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
(HERE/'request.json').write_text(json.dumps({'service':'PixelLab Workbench free exact edit','source_id':recipe['source_workbench_id'],'changes':'rear_arms_changes.json','included_cost':0,'usd':0,'source_erase_pixels':len(erase),'authored_arm_pixels':len(patch),'no_other_pose_authorized':True},indent=2)+'\n',encoding='utf8')
print(json.dumps({'erase':len(erase),'authored_arm_pixels':len(patch),'grip_subset_coordinates':len(grip_coords),'source_palette_only':True,'primary_secondary_actual_palm_rgba':pixels[28,17]}))
