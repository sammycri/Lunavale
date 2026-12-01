"""Exact disjoint head/torso extraction, applied by free Workbench only."""
from pathlib import Path
import hashlib,json
from PIL import Image
HERE=Path(__file__).resolve().parent;SOURCE=HERE.parent/'body_base.png'
source=Image.open(SOURCE).convert('RGBA')
def code(c):return '#'+''.join(f'{n:02x}'for n in c)
requests={}
for name,erase_test in [('head',lambda y:y>=28),('torso_legs',lambda y:y<28)]:
    erase=[[x,y,code(source.getpixel((x,y))),'#00000000']for y in range(64)for x in range(64)if source.getpixel((x,y))[3]and erase_test(y)]
    ops=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'Extract exact source pixels; full64x64canvas/pivot retained.'},
        {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':erase,'reason':f'Keep only literal {name} source subset, no redraw, rescale or shift. Head+torso must recompose the exact capture01 body.'}]
    (HERE/(name+'_changes.json')).write_text(json.dumps(ops,indent=2)+'\n',encoding='utf-8')
    requests[name]={'source_id':'69030894-90c1-4583-8a42-fc2d23798255','erase_pixels':len(erase),'changes_file':name+'_changes.json'}
recipe={'source':'../body_base.png','source_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest(),'source_workbench_id':'69030894-90c1-4583-8a42-fc2d23798255',
    'canvas':[64,64],'pivot':[32,60],'scale':47/56,'head_rows':[0,27],'torso_leg_rows':[28,63],
    'depths':{'torso_legs':-40,'rear_arms':-30,'whole_original_tool':-20,'rear_grips':-10,'literal_head':0},
    'unchanged_sources':['../rear_arms.png','../rear_grips.png','../../static_01/pickaxe_starter_east.png'],
    'phase':.2,'tip':[16,-27],'rotation_degrees':90,'included_cost':0,'usd':0,
    'scope':'One revised composition of the same E.20pose; exact disjoint head/torso extraction only. No new arm pixels, intermediate phase, cycle, included/payed job or normal publication.'}
(HERE/'recipe.json').write_text(json.dumps(recipe,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
(HERE/'request.json').write_text(json.dumps({'requests':requests,'included_cost':0,'usd':0},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps(requests))
