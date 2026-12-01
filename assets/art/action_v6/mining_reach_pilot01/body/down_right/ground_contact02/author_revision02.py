"""Localized PixelLab revision, no local bitmap painting or paid generation.

Own idle pixels become a grid command. Manual changes to that command preserve
the narrow SE jaw, joined eye cluster and human cheek instead of the retained
source01 skin wedge. A separate near-elbow revision limits exposed forearm.
"""
from pathlib import Path
from PIL import Image
import json,hashlib

ROOT=Path('C:/Users/Sammy/Documents/ChatGPT/Lunavale Game')
OUT=Path(__file__).resolve().parent
old=OUT.parent/'ground_contact01'
idle_path=ROOT/'assets/art/motion_v3/hero/idle/down_right/00.png'
idle=Image.open(idle_path).convert('RGBA')
region=(20,5,45,28)
part=idle.crop(region)
colors=[]
for color in part.get_flattened_data():
    if color[3] and color not in colors:colors.append(color)
alphabet='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*()_+-=[]{};:<>/?'
lookup={color:alphabet[i] for i,color in enumerate(colors)}
legend={char:'#%02x%02x%02x%02x'%color for color,char in lookup.items()}
rows=[''.join(lookup.get(part.getpixel((x,y)),'.') if part.getpixel((x,y))[3] else '.' for x in range(part.width)) for y in range(part.height)]
# Authored pixels use original idle-native coordinates for traceability. These
# operate on the JSON grid only, never on a local PNG or the original image.
patches=[
 (32,21,'#171918ff','#fcf9f4ff','Upper eye white over the lowered pupil'),
 (32,22,'#fcf9f4ff','#171918ff','Lowered pupil remains joined to eye outline'),
 (32,23,'#fcf9f4ff','#3d1e17ff','Lower eye dark cluster, not an isolated dot'),
 (39,22,'#f6a164ff','#171918ff','Far eye looks down, adjacent to existing outline'),
 (34,20,'#e37a40ff','#46231bff','Small fringe overlap on forehead'),
 (35,20,'#f6a164ff','#5a2e20ff','Fringe pitch keeps forehead compact'),
 (31,21,'#f6d19dff','#32150dff','Connected brow/fringe over near eye'),
]
for sx,sy,expected,replacement,reason in patches:
    x,y=sx-region[0],sy-region[1]
    assert legend[rows[y][x]]==expected,(sx,sy,expected,legend[rows[y][x]])
    char=next((key for key,value in legend.items() if value==replacement),None)
    if char is None:
        char=alphabet[len(legend)];legend[char]=replacement
    line=list(rows[y]);line[x]=char;rows[y]=''.join(line)
head=[{'op':'grid','at':[30,23],'legend':legend,'rows':rows,'mode':'stamp'}]
def poly(points,color):return {'op':'polygon','points':points,'color':color}
near=[
 poly([[30,42],[33,43],[35,47],[37,51],[40,54],[42,58],[41,61],[38,61],[35,58],[33,54],[30,49],[28,45]],'ink'),
 poly([[30,44],[32,44],[33,48],[35,52],[38,55],[40,58],[40,60],[38,60],[36,57],[34,53],[31,49],[29,46]],'cloth'),
 poly([[30,44],[31,44],[32,48],[34,52],[36,55],[35,55],[33,52],[31,49],[29,46]],'light'),
 poly([[37,55],[40,57],[41,59],[40,61],[38,60],[36,57]],'shade'),
 poly([[38,57],[40,58],[41,60],[40,62],[38,61],[37,59]],'ink'),
 poly([[38,58],[40,59],[40,60],[39,61],[38,60]],'light'),
 poly([[40,59],[43,60],[47,62],[51,62],[53,64],[52,66],[50,67],[47,65],[43,64],[40,62],[39,61]],'strapshade'),
 poly([[40,60],[42,61],[46,63],[50,63],[52,64],[51,66],[49,65],[46,64],[43,63],[40,61]],'skinmid'),
 poly([[41,60],[44,62],[47,63],[50,63],[51,64],[49,64],[46,63],[43,62]],'skinlight'),
 poly([[41,62],[44,64],[48,65],[49,66],[47,66],[44,65]],'skinshade'),
]
changes=[]
for view in ['body-base','equipped-review']:
    changes.append({'operation':'set_node','view':view,'node':'head','frames':[1],'values':{'draw':head},'reason':'MINING-SE-GROUND01-FACE01: own human SE eye/cheek/jaw silhouette, narrow original nose and lower gaze. Replace protruding skin wedge; local head pitch only, no actor/rig changes.'})
    changes.append({'operation':'set_node','view':view,'node':'near_arm','frames':[1],'values':{'draw':near},'reason':'Secondary anatomy concern: bent near elbow and extended sleeve shorten the dominant exposed forearm; original shoulders/palms/feet and rigid tool remain fixed.'})
target=OUT/'workbench_changes02.json';assert not target.exists()
target.write_text(json.dumps(changes,indent=2)+'\n',encoding='utf-8')
receipt={'parent_drawing_id':'a0ad0970-1fd3-459c-893e-b59875f69b06','parent_recipe_sha256':hashlib.sha256((old/'workbench_recipe01.json').read_bytes()).hexdigest(),'retained_defect':'MINING-SE-GROUND01-FACE01','source_idle':str(idle_path.relative_to(ROOT)),'source_idle_sha256':hashlib.sha256(idle_path.read_bytes()).hexdigest(),'head_grid_original_region_xyxy_exclusive':list(region),'head_at':[30,23],'eye_and_fringe_authored_pixels':[{'original_point':[x,y],'expected':expected,'replacement':replacement,'reason':reason} for x,y,expected,replacement,reason in patches],'unchanged':['tool PNG/crop/grips/rotation/origin','hands pixels and both real palms','Q25 native point','canvas80x96/pivot40,60/registration0/density56','legs/pelvis/bag/torso/far_arm nodes','helpers/normal/S4/source01 and its QA'],'changed':['head draw commands, local +1Y head placement inherent in grid origin','near_arm draw commands only'],'publication':False,'AI_jobs':0,'usd':0}
(OUT/'authorship_receipt02.json').write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'changes':len(changes),'grid_pixels':25*23,'manual_eye_fringe_pixels':len(patches),'path':str(target)}))
