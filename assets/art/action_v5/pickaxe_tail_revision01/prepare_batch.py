"""Compile explicit guarded tail edits; PixelLab alone writes revised game PNGs."""
from pathlib import Path
from PIL import Image
import json, hashlib, shutil

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
PLAN=HERE.parent/'pickaxe_tail_plan01'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda p,x:p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
assert sha(PLAN/'index.json')=='811e032f951eaf03047b78b1b7484b82d54fe76070b81cd7cfdb7d537e23eb05'
assert not (HERE/'ledger.json').exists(),'Never replace a submitted batch ledger'

# Hand-authored terminal clusters. Everything else in the cap is left literal.
# No PNG is painted here. Compile into expected-RGBA guarded Workbench pixels.
CAPS={
    'east':[(12,37,'clear'),(13,37,'ink'),(14,37,'wood_dark'),(15,37,'ink'),(16,37,'clear')],
    'north_long':[(14,39,'clear'),(17,39,'wood_dark'),(18,40,'ink'),(19,40,'clear')],
    'north_middle':[(14,33,'ink'),(15,33,'wood_dark'),(16,34,'ink')],
    'north_short':[(11,25,'wood_dark'),(11,26,'ink'),(12,26,'ink')],
}
COLORS={'clear':'#00000000','ink':'#242a2aff','wood_dark':'#593b29ff'}
views=[]
for id,decision in CAPS.items():
    folder=HERE/id;folder.mkdir(exist_ok=False)
    mask=json.loads((PLAN/(id+'_mask.json')).read_text(encoding='utf-8'))
    source=ROOT/mask['source'];im=Image.open(source).convert('RGBA')
    assert sha(source)==mask['source_sha256']
    shutil.copyfile(source,folder/'source_literal.png')
    shutil.copyfile(PLAN/(id+'_mask.json'),folder/'approved_mask_literal.json')
    cap_allowed={(p['x'],p['y']) for p in mask['planned_mask']['cap_pixels']}
    allowed_erase={(p['x'],p['y']) for p in mask['planned_mask']['erase_only_pixels']}
    def pixel(x,y,color):
        old='#'+''.join(f'{c:02x}' for c in im.getpixel((x,y)))
        assert old!=color
        return [x,y,old,color]
    erase=[pixel(p['x'],p['y'],COLORS['clear']) for p in mask['planned_mask']['erase_only_pixels']]
    finish=[]
    for x,y,color in decision:
        assert (x,y) in cap_allowed and (x,y) not in allowed_erase
        finish.append(pixel(x,y,COLORS[color]))
    operations=[dict(operation='patch_pixels',layer='image',frames=[1],pixels=erase,reason='Erase only the exact approved distal-tail alpha beyond 5 native px from the primary grip.'),
        dict(operation='patch_pixels',layer='image',frames=[1],pixels=finish,reason='Close the new wooden butt in the approved 4..5px cap, with small dark end grain and bevel; no added alpha.')]
    assert len({(p[0],p[1]) for op in operations for p in op['pixels']})==len(erase)+len(finish)
    dump(folder/'changes.json',operations)
    dump(folder/'manual_recipe.json',dict(authorship='Explicit manual pixel decisions, rendered only by free PixelLab Workbench. No Python raster writer for tool art.',source=mask['source'],source_sha256=mask['source_sha256'],approved_plan_index_sha256=sha(PLAN/'index.json'),butt_cap_decisions=decision,palette_used=COLORS,mandatory_erases=len(erase),cap_changes=len(finish),no_alpha_addition=True,unchanged_metadata=mask['immutable_metadata']))
    request=dict(status='prepared_not_sent',tool='PixelLab pixelart_workbench exact edit',source_image_id=None,result_image_id=None,changes='changes.json',included_cap=0,USD_cap=0,no_retry=True,approved_plan_index_sha256=sha(PLAN/'index.json'))
    dump(folder/'request_prepared_original.json',request);dump(folder/'request.json',request)
    views.append(dict(id=id,status='prepared_not_sent',source_sha256=mask['source_sha256'],mandatory_erases=len(erase),cap_changes=len(finish),included=0,usd=0))
dump(HERE/'ledger.json',dict(scope='One approved four-view tail-only batch; no new body/rig/curve/runtime/import/controller.',approved_plan_index_sha256=sha(PLAN/'index.json'),included_budget=0,USD_budget=0,views=views))
print(json.dumps(dict(views=views,total_mandatory_erases=sum(v['mandatory_erases'] for v in views),total_cap_changes=sum(v['cap_changes'] for v in views)),indent=2))
