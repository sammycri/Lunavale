"""Read Workbench source/export and audit; render labelled CPU diagnostics only."""
from pathlib import Path
import json,hashlib,math
import numpy as np
from PIL import Image,ImageDraw
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
MASK=HERE.parent/'bridge_mask_w0_plan01'
assert not (HERE/'source_audit.json').exists(),'Preserve each completed observer output'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda n,x:(HERE/n).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
c=json.loads((MASK/'mask_contract.json').read_text(encoding='utf-8'))
src=Image.open(HERE/'source_W0.png').convert('RGBA');pilot=Image.open(HERE/'pilot_original.png').convert('RGBA');idle=Image.open(HERE/'reference_idle.png').convert('RGBA')
a=np.array(src);b=np.array(pilot);mask=np.zeros((64,64),bool)
for x,y in c['allowed_pixels']:mask[y,x]=True
delta=np.any(a!=b,axis=2);positions=np.argwhere(delta)
patch=json.loads((HERE/'changes.json').read_text(encoding='utf-8'))[0]['pixels'];expected={(x,y):(old,new) for x,y,old,new in patch}
actual={(int(x),int(y)) for y,x in positions};errors=[]
if actual!=set(expected):errors.append('source_delta_differs_from_guarded_recipe')
for x,y in actual:
    old,new=expected[(x,y)]
    if '#'+bytes(a[y,x]).hex()!=old or '#'+bytes(b[y,x]).hex()!=new:errors.append('recipe_rgba_mismatch')
if np.any(delta & ~mask):errors.append('changed_outside_mask')
palette={tuple(v) for v in c['palette_reference_RGBA_union_W0_idle']}
if any(tuple(v) not in palette for row in b for v in row):errors.append('outside_contracted_palette')
named=[]
for part in c['protected_named_regions']:
    pts={(x,s['y']) for s in part['scanlines'] for x in range(s['x_inclusive'][0],s['x_inclusive'][1]+1)}
    changed=sorted(p for p in pts if delta[p[1],p[0]])
    named.append({'id':part['id'],'pixels':len(pts),'changed':changed})
    if changed:errors.append('named_protection_changed')
refs=[]
for info,name in [(c['source'],'source_W0.png'),(c['reference_idle'],'reference_idle.png'),(c['comparison_W4'],'reference_W4.png')]:
    ok=sha(ROOT/info['path'])==info['sha256']==sha(HERE/name);refs.append({'path':info['path'],'sha256':sha(ROOT/info['path']),'matches_source_and_copy':ok})
    if not ok:errors.append('reference_changed')
mi=json.loads((MASK/'index.json').read_text(encoding='utf-8'));old_changes=[r['path'] for r in mi['files'] if sha(MASK/r['path'])!=r['sha256']]
if old_changes:errors.append('approved_mask_packet_changed')
report={'scope':'exact source/delta/palette/protection audit; not artistic, anatomical, temporal or Main acceptance','canvas':[64,64],'changed_pixels':int(delta.sum()),
    'alpha_added':int(np.logical_and(a[:,:,3]==0,b[:,:,3]>0).sum()),'alpha_removed':int(np.logical_and(a[:,:,3]>0,b[:,:,3]==0).sum()),
    'opaque_to_opaque_RGBA_changes':int(np.logical_and(delta,np.logical_and(a[:,:,3]>0,b[:,:,3]>0)).sum()),
    'allowed_pixels':int(mask.sum()),'outside_mask_changed':int(np.logical_and(delta,~mask).sum()),'protected_pixels':int((~mask).sum()),
    'protected_named_regions':named,'source_references':refs,'approved_mask_files_checked':len(mi['files']),'approved_mask_packet_changes':old_changes,
    'source_bbox':src.getbbox(),'pilot_bbox':pilot.getbbox(),'idle_bbox':idle.getbbox(),'all_alpha_binary':set(b[:,:,3].flat)<=set([0,255]),
    'errors':errors,'new_Godot_import_GPU_controller_calls':0,'native_density':1,'CPU47_density':47/56,'body_pivot':[32,60],'pilot_registration':[0,1],
    'CPU47_limit':'Diagnostic software point-sampling only, no Main/Renderer/GPU/import or engine-raster equivalence claim.'}
dump('source_audit.json',report)
dump('delta_pixels.json',[{'xy':[int(x),int(y)],'before':a[y,x].tolist(),'after':b[y,x].tolist()} for y,x in positions])
assert not errors,errors
items=[('W0',src,[0,1]),('piloto',pilot,[0,1]),('idle',idle,[0,0])]
def native_board(rows,name,crop=None):
    cw,ch=(96,112) if crop is None else (64,76)
    out=Image.new('RGB',(cw*len(rows),ch),'#1b3029');draw=ImageDraw.Draw(out)
    for i,(label,im,reg) in enumerate(rows):
        origin=(i*cw+cw//2-32,ch-12-60+reg[1])
        if crop:
            x0,y0,x1,y1=crop;im=im.crop((x0,y0,x1+1,y1+1));origin=(origin[0]+x0,origin[1]+y0)
        out.paste(im,origin,im);draw.text((i*cw+2,3),label,fill='#ead7a8')
        if crop is None:draw.line((i*cw+2,ch-12,(i+1)*cw-3,ch-12),fill='#426049')
    out.save(HERE/(name+'_1x.png'));out.resize((out.width*3,out.height*3),Image.Resampling.NEAREST).save(HERE/(name+'_3x.png'))
native_board(items,'W0_pilot_idle_native')
native_board(items,'head_collar_detail_native',(18,3,43,35))
native_board([items[0],items[1],('W4 compare',Image.open(HERE/'reference_W4.png').convert('RGBA'),[0,2])],'W0_pilot_W4_diagnostic')
def cpu47(im,reg):
    # Source pixels are cells; sample inverse transform at logical pixel centres.
    # This is a separate labelled CPU diagnostic, never a replacement renderer.
    out=Image.new('RGBA',(96,104),(0,0,0,0));s=47/56;feet=(48.25,88.25)
    for y in range(out.height):
        sy=math.floor((y+.5-feet[1])/s+60-reg[1])
        if not 0<=sy<64:continue
        for x in range(out.width):
            sx=math.floor((x+.5-feet[0])/s+32-reg[0])
            if 0<=sx<64:out.putpixel((x,y),im.getpixel((sx,sy)))
    return out
out=Image.new('RGB',(96*3,122),'#1b3029');d=ImageDraw.Draw(out)
for i,(label,im,reg) in enumerate(items):
    im=cpu47(im,reg);out.paste(im,(i*96,18),im);d.text((i*96+2,2),label+' CPU47',fill='#ead7a8')
out.save(HERE/'W0_pilot_idle_CPU47_1x.png');out.resize((out.width*3,out.height*3),Image.Resampling.NEAREST).save(HERE/'W0_pilot_idle_CPU47_3x.png')
print(json.dumps({k:report[k] for k in ['changed_pixels','alpha_added','alpha_removed','outside_mask_changed','protected_pixels','errors','source_bbox','pilot_bbox','idle_bbox']}))
