from pathlib import Path
from PIL import Image, ImageDraw
import hashlib, json, shutil

ROOT=Path(__file__).resolve().parents[7]
HERE=Path(__file__).resolve().parent
OUT=ROOT/'assets/art/motion_v5/evidence/stop_east_pose7_retake02'
data=json.loads((OUT/'result.json').read_text(encoding='utf-8'))
digest=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
sources=[]
for res, before in data['sources_before'].items():
    path=ROOT/res.removeprefix('res://')
    after=data['sources_after'][res]
    current=digest(path)
    if current!=before or before!=after:
        raise RuntimeError('Source changed before independent snapshot: '+res)
    target=OUT/'source_snapshot'/res.removeprefix('res://')
    target.parent.mkdir(parents=True,exist_ok=True)
    if target.exists() and target.read_bytes()!=path.read_bytes():
        raise RuntimeError('Refusing overwrite of differing historical source: '+res)
    if not target.exists():shutil.copyfile(path,target)
    sources.append(dict(path=res,sha256=before,snapshot_sha256=digest(target),current_sha256=current))

frames=OUT/'frames'
first=Image.open(frames/'00026.png').convert('RGB')
background=(28,48,40)
crop=(202,270,298,370)
# Actor palette from literal outgoing bitmap. Counts occupancy instead of accepting empty equal crops.
png=Image.open(ROOT/'assets/art/motion_v3/hero/dash/right/07.png').convert('RGBA')
palette={p[:3] for p in png.getdata() if p[3]>0}
edges=[]
for cut in (27,81,135):
    a=Image.open(frames/f'{cut-1:05}.png').convert('RGB').crop(crop)
    b=Image.open(frames/f'{cut:05}.png').convert('RGB').crop(crop)
    pixels_a=list(a.getdata()); pixels_b=list(b.getdata())
    occupancy=sum(p in palette for p in pixels_a)
    diff=sum(x!=y for x,y in zip(pixels_a,pixels_b))
    if occupancy<300 or diff!=0:raise RuntimeError(f'Bad occupied seam {cut}: {occupancy}/{diff}')
    edges.append(dict(outgoing=cut-1,entry=cut,crop=list(crop),actor_palette_pixels=occupancy,different_pixels=diff))

def sheet(ids,filename,scale):
    cols=6; cell_w=96*scale; cell_h=100*scale+24
    result=Image.new('RGB',(cell_w*cols,cell_h*((len(ids)+cols-1)//cols)),background)
    draw=ImageDraw.Draw(result)
    for ix,frame in enumerate(ids):
        thumb=Image.open(frames/f'{frame:05}.png').convert('RGB').crop(crop)
        if scale!=1:thumb=thumb.resize((96*scale,100*scale),Image.Resampling.NEAREST)
        x=(ix%cols)*cell_w;y=(ix//cols)*cell_h
        result.paste(thumb,(x,y+24))
        row=data['timeline'][frame]
        draw.text((x+3,y+4),f"{frame} {row['state']}:{row['source_frame']}",fill=(228,211,162))
    result.save(HERE/filename)
sheet(list(range(24,36)),'consecutive24_35_1x.png',1)
sheet(list(range(24,36)),'consecutive24_35_3x.png',3)

states=[row for row in data['timeline'] if row['state']=='settle_pose7']
summary=dict(scope='Independent readback of stationary authoring bench, no controller/import certification',
    frames=len(list(frames.glob('*.png'))),fps=data['fps'],cuts_valid=data['cuts_valid'],
    source_count=len(sources),sources=sources,occupied_seams=edges,
    candidate_pose_indices_seen=sorted({r['source_frame'] for r in states}),
    first_loop=[r for r in data['timeline'] if 24<=r['frame']<=35],
    artifacts={str(p.relative_to(ROOT)).replace('\\','/'):digest(p) for p in [OUT/'result.json',OUT/'strip_1x.png',HERE/'consecutive24_35_1x.png',HERE/'consecutive24_35_3x.png']})
(HERE/'audit.json').write_text(json.dumps(summary,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print(json.dumps({k:summary[k] for k in ['frames','fps','source_count','occupied_seams','candidate_pose_indices_seen']},ensure_ascii=False))
