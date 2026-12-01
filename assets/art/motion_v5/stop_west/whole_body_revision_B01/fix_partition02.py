"""Complete native source ownership only; preserve all drawing commands."""
from copy import deepcopy
from pathlib import Path
import hashlib
import json
from PIL import Image

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE/'request02.json').exists()
assert sha(HERE/'request01.json')=='f51df1439c8165e37d1258ce7713c94d36c1ecfeec918dbcfd83ba46c0f2ca6e'
request=json.loads((HERE/'request01.json').read_text(encoding='utf-8'))
recipe=json.loads(request['argv'][request['argv'].index('--recipe')+1])
plan=json.loads((HERE.parent/'whole_body_revision_plan02/drawing_contract02.json').read_text(encoding='utf-8'))
allowed={(x,row['y']) for row in plan['inherited_mask']['allowed_scanlines'] for lo,hi in row['x_ranges_inclusive'] for x in range(lo,hi+1)}
editable_regions=[[lo,row['y'],hi,row['y']] for row in plan['inherited_mask']['allowed_scanlines'] for lo,hi in row['x_ranges_inclusive']]
protected=set()
for x0,y0,x1,y1 in recipe['scene']['views']['west-b']['selections']['protected']['regions']:
    protected.update((x,y) for y in range(y0,y1+1) for x in range(x0,x1+1))
assert len(allowed)==1130 and len(protected)==2966
assert not allowed&protected
assert allowed|protected=={(x,y) for y in range(64) for x in range(64)}
source=ROOT/'assets/art/motion_v3/hero/walk/left/00.png'
assert sha(source)=='eb110ff7f3d6d0840431f346a0151c8b86b79611bfc185e017121462b081bc76'
im=Image.open(source).convert('RGBA')
visible={(x,y) for y in range(64) for x in range(64) if im.getpixel((x,y))[3]}
assert len(visible)==672 and len(visible&protected)==5 and len(visible&allowed)==667
new_recipe=deepcopy(recipe)
new_recipe['scene']['views']['west-b']['selections']['editable']={'regions':editable_regions}
control=deepcopy(new_recipe)
control['scene']['views']['west-b']['selections'].pop('editable')
assert control==recipe
new_request=deepcopy(request)
new_request['argv'][new_request['argv'].index('--recipe')+1]=json.dumps(new_recipe,separators=(',',':'))
new_request['notes']+=' Source partition metadata correction02: add exact editable1130 selection alongside protected2966; all4096 source pixels owned once, visible5protected+667editable. This only restores source partition required by native compiler, as used in own A03/04. No node, pixel, colour, palette guard, source, image, mask or planned output changed. Prior01 refused before render; preserve original.'
for name,value in [('recipe_authored02.json',new_recipe),('request02.json',new_request)]:
    (HERE/name).write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
receipt={'scope':'Actual source partition diagnosis and metadata correction only. No render or raster performed by agent.',
    'refusal_reported_by_root':'Source partition leaves 667 visible pixels unassigned',
    'before_source_selections':['protected'],'after_source_selections':['protected','editable'],
    'source_W0_sha256':sha(source),'visible_source_total':672,'visible_protected':5,'visible_editable_previously_unassigned':667,
    'protected_coordinates':2966,'editable_coordinates':1130,'partition_union':4096,'partition_overlap':0,
    'all_source_visible_pixels_assigned_after':True,
    'only_recipe_delta':'scene.views.west-b.selections.editable added from the existing literal1130 mask',
    'all_other_recipe_fields_exact':True,'source_arguments_byte_identical':new_request['argv'][-1]==request['argv'][-1],
    'source_palette_union_ROI_guards_unchanged':True,'body_palette_exact_still_false_declared':new_recipe['job']['body_palette_exact'] is False,
    'request01_sha256':sha(HERE/'request01.json'),'request02_sha256':sha(HERE/'request02.json'),
    'recipe02_sha256':sha(HERE/'recipe_authored02.json'),'native_renders':0,'game_PNGs_written':0,'AI_included':0,'USD':0}
(HERE/'partition02_receipt.json').write_text(json.dumps(receipt,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:receipt[k] for k in ['request02_sha256','recipe02_sha256','visible_source_total','visible_protected','visible_editable_previously_unassigned','partition_union','partition_overlap','all_other_recipe_fields_exact','game_PNGs_written']}))
