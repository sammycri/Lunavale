"""Literal CPU catalog resolution for west stops; no flip, game art or engine."""
from pathlib import Path
from copy import deepcopy
import hashlib,json
from PIL import Image,ImageDraw
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE/'resolved.json').exists(),'Preserve each diagnostic output'
catalogs=['assets/art/motion_v3/catalog.json','assets/art/motion_v3/actions.json','assets/art/motion_v4/catalog.json','assets/art/motion_v5/catalog.json']
watch=catalogs+['scripts/actor_motion_catalog.gd']
before={p:sha(ROOT/p) for p in watch}
actors=deepcopy(json.loads((ROOT/catalogs[0]).read_text(encoding='utf-8-sig'))['actors'])
owners={state:catalogs[0] for state,views in actors['hero']['states'].items() if 'left' in views}
for catalog in catalogs[1:]:
    overlay=json.loads((ROOT/catalog).read_text(encoding='utf-8-sig'))
    for actor_id,addition in overlay.get('actors',{}).items():
        if actor_id not in actors:actors[actor_id]=deepcopy(addition);continue
        actor=actors[actor_id];actor.setdefault('states',{})
        for state,views in addition.get('states',{}).items():
            actor['states'].setdefault(state,{})
            for direction,clip in views.items():
                actor['states'][state][direction]=deepcopy(clip)
                if actor_id=='hero' and direction=='left':owners[state]=catalog
hero=actors['hero'];states={};inventory=[]
for state in ('idle','run','walk'):
    clip=deepcopy(hero['states'][state]['left']);states[state]=clip
    count=len(clip['frames']);columns=min(4,count);rows=(count+columns-1)//columns
    board=Image.new('RGB',(96*columns,128*rows),'#1b3029');d=ImageDraw.Draw(board)
    for i,f in enumerate(clip['frames']):
        path=f.get('path',clip.get('path'));r=f.get('rect',[0,0,64,64]);pivot=f.get('pivot',hero.get('pivot',[32,60]));reg=f.get('registration_offset',[0,0])
        source=ROOT/path.removeprefix('res://');im=Image.open(source).convert('RGBA').crop((r[0],r[1],r[0]+r[2],r[1]+r[3]))
        x=i%columns*96;y=i//columns*128;feet=(x+48,y+108)
        board.paste(im,(int(feet[0]-pivot[0]+reg[0]),int(feet[1]-pivot[1]+reg[1])),im)
        d.text((x+3,y+2),f'{state} {i} reg{reg}',fill='#ead7a8');d.text((x+3,y+16),f'p{pivot}',fill='#b9c9ad')
        d.line((x+3,feet[1],x+92,feet[1]),fill='#426049')
        inventory.append({'state':state,'index':i,'path':path,'rect':r,'pivot':pivot,'registration_offset':reg,'sha256':sha(source),'frame_literal':f})
    board.save(HERE/f'{state}_1x.png');board.resize((board.width*3,board.height*3),Image.Resampling.NEAREST).save(HERE/f'{state}_3x.png')
after={p:sha(ROOT/p) for p in watch};assert before==after
for row in inventory:assert sha(ROOT/row['path'].removeprefix('res://'))==row['sha256']
result={'scope':'CPU resolution only: literal _merge_overlay v3/actions/v4/v5, whole state/direction clip replacement; west sprites only',
        'actor':{k:v for k,v in hero.items() if k!='states'},'direction':'left','states':states,
        'clip_owner':{state:owners[state] for state in states},'inventory':inventory,'resolution_source_hashes':before,
        'source_bytes_unchanged_during_read':True,'Godot':False,'GPU':False,'flipped_or_new_game_pixels':False,
        'normal_catalog_or_launcher_edits':False}
(HERE/'resolved.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'states':{s:len(c['frames']) for s,c in states.items()},'owners':result['clip_owner'],'PNG_records':len(inventory)}))
