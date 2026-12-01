"""Focused source/permission audit and labelled reference boards, not gameplay."""
from pathlib import Path
import json,hashlib,math
import numpy as np
from PIL import Image,ImageDraw
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
OLD=HERE.parent/'bridge_w0_pilot01';MASK=HERE.parent/'bridge_mask_w0_plan01'
assert not (HERE/'source_audit.json').exists(),'Preserve each completed observation'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda n,x:(HERE/n).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
c=json.loads((MASK/'mask_contract.json').read_text(encoding='utf-8'))
images={n:Image.open(HERE/p).convert('RGBA') for n,p in [('W0','source_W0.png'),('retained','source_retained.png'),('revision','revision_original.png'),('idle','reference_idle.png')]}
arrays={n:np.array(im) for n,im in images.items()};w0=arrays['W0'];old=arrays['retained'];rev=arrays['revision'];mask=np.zeros((64,64),bool)
for x,y in c['allowed_pixels']:mask[y,x]=True
diff=np.any(old!=rev,axis=2);overall=np.any(w0!=rev,axis=2)
patch=[p for op in json.loads((HERE/'changes.json').read_text(encoding='utf-8')) for p in op['pixels']]
expected={(x,y):(before,after) for x,y,before,after in patch};actual={(int(x),int(y)) for y,x in np.argwhere(diff)};issues=[]
if set(expected)!=actual:issues.append('guarded_recipe_delta_mismatch')
for x,y in actual:
    a,b=expected[(x,y)]
    if a!='#'+bytes(old[y,x]).hex() or b!='#'+bytes(rev[y,x]).hex():issues.append('RGBA_guard_mismatch')
if np.any(overall & ~mask):issues.append('protected_W0_changed')
palette={tuple(p) for p in c['palette_reference_RGBA_union_W0_idle']}
if any(tuple(p) not in palette for row in rev for p in row):issues.append('outside_palette')
if images['revision'].size!=(64,64):issues.append('wrong_canvas')
def stats(before,after):
    dd=np.any(before!=after,axis=2)
    return {'RGBA_changed':int(dd.sum()),'alpha_added':int(((before[:,:,3]==0)&(after[:,:,3]>0)).sum()),
        'alpha_removed':int(((before[:,:,3]>0)&(after[:,:,3]==0)).sum()),'opaque_recolored':int((dd&(before[:,:,3]>0)&(after[:,:,3]>0)).sum())}
for name,before in [('retained',old),('W0',w0)]:
    dd=np.any(before!=rev,axis=2);dump('delta_to_'+name+'.json',[{'xy':[int(x),int(y)],'before':before[y,x].tolist(),'after':rev[y,x].tolist()} for y,x in np.argwhere(dd)])
preserved=[]
for folder,h in [(OLD,'746fa4197c869c52140c3bab02dfdce0ef445c4801fdf57d01c5cebd7da7c1c1'),(MASK,'6f53652ba7d799c6141246c291d0f14ba46c4fef1c64f57e6d7d87b1ba940935')]:
    idx=folder/'index.json';data=json.loads(idx.read_text(encoding='utf-8'));changed=[r['path'] for r in data['files'] if sha(folder/r['path'])!=r['sha256']]
    ok=sha(idx)==h and not changed;preserved.append({'path':str(idx.relative_to(ROOT)).replace('\\','/'),'index_sha256':sha(idx),'files_checked':len(data['files']),'changes':changed,'expected_index_matches':sha(idx)==h})
    if not ok:issues.append('closed_packet_changed')
for info,copy in [(c['source'],'source_W0.png'),(c['reference_idle'],'reference_idle.png'),(c['comparison_W4'],'reference_W4.png')]:
    if sha(ROOT/info['path'])!=info['sha256'] or sha(HERE/copy)!=info['sha256']:issues.append('literal_reference_changed')
protected_digest=hashlib.sha256(bytes(v for y in range(64) for x in range(64) if not mask[y,x] for v in rev[y,x])).hexdigest()
if protected_digest!=c['protected_current_RGBA_sha256']:issues.append('protected_RGBA_digest_mismatch')
report={'scope':'source/guarded-delta/palette/protection integrity only; not artistic/temporal/Main approval','canvas':[64,64],'pivot':[32,60],'registration':[0,1],'scale_height':56,
    'delta_to_retained':stats(old,rev),'delta_to_W0':stats(w0,rev),'allowed558':int(mask.sum()),'protected3538_RGBA_exact':not bool(np.any(overall & ~mask)),
    'outside_mask_changed':int((overall&~mask).sum()),'lower_y41_to63_RGBA_exact':bool(np.array_equal(w0[41:],rev[41:])),
    'all_palette_contracted':not any(tuple(p) not in palette for row in rev for p in row),'closed_packets':preserved,
    'bboxes':{n:list(im.getbbox()) for n,im in images.items()},'issues':issues,
    'CPU47_limit':'inverse software pixel-centre sampling,47/56, feet48.25/88.25. Not Godot/Main/GPU or engine-raster equivalence.',
    'Godot_import_GPU_controller_W4_or_normal_edits':False}
dump('source_audit.json',report);assert not issues,issues
items=[('W0',images['W0'],1),('revisao',images['revision'],1),('idle',images['idle'],0)]
def native(rows,name):
    out=Image.new('RGB',(96*len(rows),112),'#1b3029');d=ImageDraw.Draw(out)
    for i,(label,im,reg) in enumerate(rows):
        out.paste(im,(i*96+16,100-60+reg),im);d.text((i*96+2,3),label,fill='#ead7a8');d.line((i*96+2,100,(i+1)*96-3,100),fill='#426049')
    out.save(HERE/(name+'_1x.png'));out.resize((out.width*3,out.height*3),Image.Resampling.NEAREST).save(HERE/(name+'_3x.png'))
native(items,'W0_revision_idle_native')
native([('retido',images['retained'],1),items[1],items[2]],'retained_revision_idle_native')
def cpu(im,reg):
    out=Image.new('RGBA',(96,104),(0,0,0,0));s=47/56
    for y in range(104):
        sy=math.floor((y+.5-88.25)/s+60-reg)
        if not 0<=sy<64:continue
        for x in range(96):
            sx=math.floor((x+.5-48.25)/s+32)
            if 0<=sx<64:out.putpixel((x,y),im.getpixel((sx,sy)))
    return out
out=Image.new('RGB',(288,122),'#1b3029');d=ImageDraw.Draw(out)
for i,(label,im,reg) in enumerate(items):
    part=cpu(im,reg);out.paste(part,(i*96,18),part);d.text((i*96+2,2),label+' CPU47',fill='#ead7a8')
out.save(HERE/'W0_revision_idle_CPU47_1x.png');out.resize((864,366),Image.Resampling.NEAREST).save(HERE/'W0_revision_idle_CPU47_3x.png')
out=Image.new('RGB',(4*252,210),'#1b3029');d=ImageDraw.Draw(out)
for i,(name,label) in enumerate([('W0','W0'),('retained','retido'),('revision','revisao'),('idle','idle')]):
    out.paste(images[name].crop((21,14,41,28)).resize((240,168),Image.Resampling.NEAREST),(i*252+6,30));d.text((i*252+4,4),label+' x21..40 y14..27',fill='#ead7a8')
out.save(HERE/'face_literal_references_12x.png')
print(json.dumps({'delta_to_retained':report['delta_to_retained'],'delta_to_W0':report['delta_to_W0'],'protected':report['protected3538_RGBA_exact'],'issues':issues}))
