"""Measured south palms and exact alpha partition decisions; no raster edits.

Workbench applies the two complementary patches independently to the original
320x64 sheet. Native source pixels/canvas/pivot never move or change colour.
"""
from pathlib import Path
from PIL import Image
import hashlib
import json
import math

HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[5]
P=[(25,13),(24,14),(25,33),(28,40),(18,42)]
S=[(33,11),(32,12),(31,39),(33,47),None]
# Inclusive masks of the observed palms, cuffs and their connecting outlines.
# No face/head, whole-arm cutout, limb relocation or generated pixels.
REGIONS=[[],[],
         [(19,30,29,37),(27,34,36,41)],
         [(20,37,31,44),(28,42,38,50)],
         [(15,34,24,46)]]
ROWS=[{
    8:[(31,34)],9:[(29,34)],10:[(29,35)],11:[(22,26),(29,36)],
    12:[(21,27),(30,37)],13:[(20,27),(31,38)],14:[(20,27),(32,38)],
    15:[(18,27),(33,38)],16:[(17,26),(33,38)],17:[(16,25),(34,37)],
    18:[(15,23),(34,35)],19:[(16,23)]
}, {
    10:[(30,33)],11:[(23,25),(29,34)],12:[(22,26),(29,35)],
    13:[(21,26),(29,35)],14:[(21,27),(29,36)],15:[(20,27),(30,37)],
    16:[(18,27),(31,38)],17:[(17,26),(33,38)],18:[(16,25),(33,37)],
    19:[(16,24),(33,36)],20:[(17,24),(34,35)],21:[(18,23)]
}, {}, {}, {}]
STARTS=[0,150,190,230,400]
base=[];front=[];observations=[];opaque=0;selected=0
for i in range(5):
    path=HERE/'raw01'/f'{i:02}.png'
    im=Image.open(path).convert('RGBA')
    assert im.size==(64,64)
    for xy in [P[i]]+([S[i]] if S[i] else []):
        assert im.getpixel(xy)[3]==255, (i,xy)
    count=0
    for y in range(64):
        for x in range(64):
            rgba=im.getpixel((x,y))
            if rgba[3]==0: continue
            opaque+=1
            belongs=any(x0<=x<=x1 and y0<=y<=y1 for x0,y0,x1,y1 in REGIONS[i]) or any(x0<=x<=x1 for x0,x1 in ROWS[i].get(y,[]))
            patch=[i*64+x,y,'#'+bytes(rgba).hex(),'#00000000']
            if belongs: base.append(patch);selected+=1;count+=1
            else: front.append(patch)
    angle=math.atan2(S[i][0]-P[i][0],P[i][1]-S[i][1]) if S[i] else math.radians(75)
    observations.append(dict(pose=i,source=path.relative_to(PROJECT).as_posix(),sha256=hashlib.sha256(path.read_bytes()).hexdigest(),primary=dict(pixel=P[i],rgba='#'+bytes(im.getpixel(P[i])).hex()),secondary=dict(active=S[i] is not None,pixel=S[i],rgba='#'+bytes(im.getpixel(S[i])).hex() if S[i] else None),mask_regions_inclusive=REGIONS[i],mask_row_ranges_inclusive=ROWS[i],foreground_opaque_pixels=count,rotation_radians=angle,rotation_degrees=math.degrees(angle),tool_depth=-10 if i in [0,1,4] else 10,note='S4 uses one observed left-screen palm; far resting hand remains inactive. Windup/recovery equipment is behind torso/head by authored fixed order.'))
for name,pixels,reason in [('body_base',base,'Move only the inspected real south palms/cuffs into the foreground complement; alpha removal only.'),('hands_front',front,'Retain only the inspected real south palms/cuffs; exact complementary alpha removal only.')]:
    changes=[dict(operation='patch_pixels',layer='image',frames=[1],pixels=pixels,reason=reason)]
    (HERE/(name+'_changes.json')).write_text(json.dumps(changes,separators=(',',':'))+'\n',encoding='utf-8')
report=dict(scope='Measured metadata for experimental assembly, not artistic/cycle approval',source_sheet_id='c50774fb-c329-4154-923b-0772295cdadb',coordinate_system='64x64 per body; masks inclusive; sheet320x64; fixed pivot32,60 registration0,0 scale56',source_opaque_pixels=opaque,foreground_pixels=selected,base_pixels=opaque-selected,poses=observations,contact_readability='S2 working edge can remain above soles; judge actual mine contact before accepting or publishing, never fit target/actor/tool.')
(HERE/'palm_observations.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
clip=dict(revision=1,dataset_id='BL01105_down_raw01_rig01',review_status='pending',rigid_trajectory='',contact_phase=190/475,contact_frame=2,canvas=[64,64],pivot=[32,60],registration_offset=[0,0],scale_height=56,contact_native=[32,60+13*56/47],frames=[])
for i,pose in enumerate(observations):
    prefix='res://'+(HERE/'layers01').relative_to(PROJECT).as_posix()
    clip['frames'].append(dict(start_phase=STARTS[i]/475,authored_key=['load','advance','contact','follow_through','recover'][i],layers=[dict(path=prefix+'/body_base.png',rect=[i*64,0,64,64],depth=0),dict(path=prefix+'/hands_front.png',rect=[i*64,0,64,64],depth=20)],sockets=dict(primary_hand=P[i],secondary_hand=S[i] if S[i] else P[i],secondary_active=S[i] is not None),tool=dict(view_id='canonical_east',visible=True,origin=P[i],rotation=pose['rotation_radians'],depth=pose['tool_depth']),palm_provenance=pose))
(HERE/'clip.json').write_text(json.dumps(clip,indent=2)+'\n',encoding='utf-8')
print(json.dumps(dict(opaque=opaque,foreground=selected,base=opaque-selected,poses=[dict(p=o['primary'],s=o['secondary'],angle=o['rotation_degrees']) for o in observations])))
