"""Read-only CPU replay of ActorMotionCatalog overlay resolution, N only."""
from pathlib import Path
from PIL import Image,ImageDraw
import copy,hashlib,json
ROOT=Path.cwd();B=Path(__file__).resolve().parent
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not(B/'resolved.json').exists(),'Preserve diagnostic output.'
catalogs=['assets/art/motion_v3/catalog.json','assets/art/motion_v3/actions.json','assets/art/motion_v4/catalog.json','assets/art/motion_v5/catalog.json']
paths=catalogs+['scripts/actor_motion_catalog.gd']
before={p:sha(ROOT/p)for p in paths}
data=json.loads((ROOT/catalogs[0]).read_text(encoding='utf-8-sig'))['actors']
owner={}
for state,views in data['hero']['states'].items():
    if 'up'in views:owner[state]=catalogs[0]
for path in catalogs[1:]:
    overlay=json.loads((ROOT/path).read_text(encoding='utf-8-sig'))
    for actor_id,addition in overlay.get('actors',{}).items():
        if actor_id not in data:
            data[actor_id]=copy.deepcopy(addition);continue
        actor=data[actor_id];actor.setdefault('states',{})
        for state,views in addition.get('states',{}).items():
            actor['states'].setdefault(state,{})
            for direction,clip in views.items():
                actor['states'][state][direction]=copy.deepcopy(clip)
                if actor_id=='hero'and direction=='up':owner[state]=path
hero=data['hero'];states={};inventory=[]
for state in('idle','run','walk','dash'):
    clip=copy.deepcopy(hero['states'][state]['up']);states[state]=clip
    count=len(clip['frames']);cols=min(8,count);rows=(count+cols-1)//cols
    sheet=Image.new('RGB',(cols*96,rows*128),'#1b3029');draw=ImageDraw.Draw(sheet)
    for n,frame in enumerate(clip['frames']):
        path=frame.get('path',clip.get('path'));src=ROOT/path.removeprefix('res://')
        rect=frame.get('rect',[0,0,64,64]);pivot=frame.get('pivot',hero.get('pivot',[32,60]));reg=frame.get('registration_offset',[0,0])
        im=Image.open(src).convert('RGBA');crop=im.crop((rect[0],rect[1],rect[0]+rect[2],rect[1]+rect[3]))
        left=n%cols*96;top=n//cols*128;feet=(left+48,top+108)
        sheet.paste(crop,(int(feet[0]-pivot[0]+reg[0]),int(feet[1]-pivot[1]+reg[1])),crop)
        draw.line((left+3,feet[1],left+92,feet[1]),fill='#426049')
        draw.text((left+3,top+2),f'{state} {n} reg{reg}',fill='#ead7a8')
        draw.text((left+3,top+14),f'p{pivot} {rect[2]}x{rect[3]}',fill='#b9c9ad')
        inventory.append(dict(state=state,index=n,path=path,sha256=sha(src),rect=rect,pivot=pivot,registration_offset=reg,frame_literal=frame))
    sheet.save(B/f'{state}_1x.png');sheet.resize((sheet.width*3,sheet.height*3),Image.Resampling.NEAREST).save(B/f'{state}_3x.png')
assert before=={p:sha(ROOT/p)for p in paths}
for row in inventory:assert sha(ROOT/row['path'].removeprefix('res://'))==row['sha256']
report=dict(scope='CPU diagnostics only; replicates literal ActorMotionCatalog full-clip replacement order v3/actions/v4/v5. No Godot, runtime freeze, pixel edit, generation or acceptance inherited across actions.',actor={k:v for k,v in hero.items()if k!='states'},direction='up',states=states,clip_owner=owner,inventory=inventory,resolution_source_hashes=before,source_bytes_unchanged_during_read=True)
(B/'resolved.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print(json.dumps(dict(states={s:len(c['frames'])for s,c in states.items()},owners={s:owner[s]for s in states},sources=len({r['path']for r in inventory})),indent=2))
