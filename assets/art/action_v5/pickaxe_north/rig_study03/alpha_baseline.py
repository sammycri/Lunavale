"""Read only source alpha; no hypothetical body pixels or image output."""
from pathlib import Path
from PIL import Image
import hashlib
import json
import math

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[4]
data=json.loads((HERE/'analysis.json').read_text(encoding='utf-8'))
source=Image.open(HERE.parent/'static_01/pickaxe_starter_north.png').convert('RGBA')
body=Image.open(ROOT/'assets/art/motion_v3/hero/idle/up/00.png').convert('RGBA')
steel={(73,88,93),(120,140,143),(185,200,189)}
points=[(x+.5-13,y+.5-11) for y in range(source.height) for x in range(source.width)
        if source.getpixel((x,y))[3] and source.getpixel((x,y))[:3] in steel]
scale=47/56
def spans(rows,key):
    intervals=[];start=None
    for i,row in enumerate(rows):
        flag=row[key]
        if flag and start is None:start=row['progress']
        if start is not None and (not flag or i==len(rows)-1):
            intervals.append([start,rows[i-1]['progress'] if not flag else row['progress']]);start=None
    return intervals

cases=[]
for near in [4,5,8]:
    rows=[]
    for i in range(1001):
        p=i/1000
        if p<=.5:r=25+(16.5-25)*2*p;angle=math.radians(8+(-90-8)*2*p)
        else:r=16.5+(near-16.5)*2*(p-.5);angle=math.radians(-90+(-180+90)*2*(p-.5))
        c,s=math.cos(angle),math.sin(angle)
        visible=0
        for dx,dy in points:
            world=[(dx*c-dy*s)*scale,-r-12+(dx*s+dy*c)*scale]
            x=math.floor(32+world[0]/scale)
            y=math.floor(58+world[1]/scale)
            opaque=0<=x<64 and 0<=y<64 and body.getpixel((x,y))[3]>0
            visible+=not opaque
        rows.append({'progress':p,'radius_hypothesis':r,'rotation_degrees':math.degrees(angle),
                     'visible_steel_source_centres':visible,'fully_occluded_centres':visible==0})
    cases.append({'near_hypothesis':near,'sample_count':len(rows),'min_visible_steel_source_centres':min(r['visible_steel_source_centres'] for r in rows),
                  'all_centres_hidden_progress_intervals':spans(rows,'fully_occluded_centres'),'samples':rows})
report={'scope':'Analytical SOURCE-pixel-centre projection against UNCHANGED idle N mask. Does not render pixels, infer3D depth, construct a leaned body or certify perception. Same alpha baseline for lean0/5/5.5 because no new body was painted.',
        'source_hashes':data['inputs_before'],'total_steel_source_centres':len(points),'cases':cases,
        'wrist_screen_x_order_reversal_progress':(.5*(8+math.degrees(math.atan(.75)))/98),
        'wrist_order_limit':'Primary-left passes to screen-right of secondary-right during the turn. Their rigid5native separation is preserved; actual arm crossing, palms, wrist twist and depth must be authored, not inferred from IK.',
        'no_generation_no_gpu_no_source_edits':True}
(HERE/'alpha_baseline.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'cases':[{k:v for k,v in c.items() if k!='samples'} for c in cases],'wrist_x_reversal_progress':report['wrist_screen_x_order_reversal_progress']},indent=2))
