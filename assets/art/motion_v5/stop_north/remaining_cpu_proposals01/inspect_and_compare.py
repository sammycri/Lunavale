"""Read-only comparison of six N stop entries, literal prior resolution only."""
from pathlib import Path
import hashlib,json,copy
import numpy as np
from PIL import Image,ImageDraw

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
REFERENCE=HERE.parent/'diagnostic01'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
protected=[p for d in (REFERENCE,HERE.parent/'controller_adapters01') for p in d.rglob('*') if p.is_file()]
before={p.relative_to(ROOT).as_posix():sha(p) for p in sorted(protected)}
data=json.loads((REFERENCE/'resolved.json').read_text(encoding='utf-8'))
for item in data['inventory']:
    assert sha(ROOT/item['path'].removeprefix('res://'))==item['sha256'],item['path']
(HERE/'resolved_reference.json').write_bytes((REFERENCE/'resolved.json').read_bytes())

def frame(state,index):return copy.deepcopy(data['states'][state]['frames'][index])
def image(f):
    r=f.get('rect',[0,0,64,64]);src=ROOT/f['path'].removeprefix('res://')
    return Image.open(src).convert('RGBA').crop((r[0],r[1],r[0]+r[2],r[1]+r[3]))
def board(items,target):
    out=Image.new('RGB',(96*len(items),128),'#1b3029');d=ImageDraw.Draw(out)
    for n,(state,index,label) in enumerate(items):
        f=frame(state,index);im=image(f);p=f.get('pivot',data['actor']['pivot']);reg=f.get('registration_offset',[0,0])
        feet=(n*96+48,108)
        out.paste(im,(int(feet[0]-p[0]+reg[0]),int(feet[1]-p[1]+reg[1])),im)
        d.text((n*96+3,2),label,fill='#ead7a8');d.text((n*96+3,16),f'reg{reg}',fill='#b9c9ad')
        d.line((n*96+3,108,n*96+92,108),fill='#426049')
    out.save(HERE/(target+'_1x.png'))
    out.resize((out.width*3,out.height*3),Image.Resampling.NEAREST).save(HERE/(target+'_3x.png'))
for entry in (0,1,2,4,5,6):
    walks=[0,1,4] if entry<3 else [5,7,4]
    items=[('run',(entry-1)%8,'Rprev '+str((entry-1)%8)),('run',entry,'ENTRY R'+str(entry)),
           ('run',(entry+1)%8,'Rnext '+str((entry+1)%8))]
    items += [('walk',i,'W'+str(i)+' option') for i in walks]
    items += [('idle',0,'Idle / endpoint')]
    board(items,f'source{entry}_neighbors')
metrics=[]
for state in ('run','walk','idle'):
    for index,f in enumerate(data['states'][state]['frames']):
        a=np.array(image(f));reg=f.get('registration_offset',[0,0]);bounds=[]
        for left,right in ((16,32),(32,47)):
            y,x=np.where(a[42:,left:right,3]>0)
            bounds.append(float(max(y)+42+reg[1]))
        metrics.append({'state':state,'index':index,'registered_lower_alpha_halves':bounds,
                        'not_bone_or_ground_contact_landmarks':True})
after={p.relative_to(ROOT).as_posix():sha(p) for p in sorted(protected)}
assert before==after
(HERE/'inspection.json').write_text(json.dumps({'scope':'CPU native read-only; no normal catalog resolution or engine executed anew',
 'resolved_reference_sha256':sha(REFERENCE/'resolved.json'),'inventory_png_records':len(data['inventory']),
 'protected_before':before,'protected_after':after,'protected_stable':before==after,'metrics':metrics,
 'Godot':False,'GPU':False,'new_art':False,'registration_changes':False,'catalog_edits':False},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'entries':6,'protected_files':len(before),'protected_stable':before==after,'source_png_records':len(data['inventory'])}))
