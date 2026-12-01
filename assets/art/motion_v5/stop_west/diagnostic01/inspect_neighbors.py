"""Read-only comparisons of literal west sources; not game-pixel authoring."""
from pathlib import Path
import json,hashlib
from PIL import Image,ImageDraw
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
data=json.loads((HERE/'resolved.json').read_text(encoding='utf-8'))
def source(key):
    state='idle' if key=='Idle' else {'R':'run','W':'walk'}[key[0]]
    index=0 if key=='Idle' else int(key[1:])
    return data['states'][state]['frames'][index]
def bitmap(frame):
    p=ROOT/frame['path'].removeprefix('res://');r=frame['rect']
    return Image.open(p).convert('RGBA').crop((r[0],r[1],r[0]+r[2],r[1]+r[3]))
def board(keys,name,feet_crop=False):
    cw,ch=(80,96) if not feet_crop else (64,52)
    out=Image.new('RGB',(cw*len(keys),ch),'#1b3029');draw=ImageDraw.Draw(out)
    for i,key in enumerate(keys):
        frame=source(key);pivot=frame['pivot'];reg=frame.get('registration_offset',[0,0])
        im=bitmap(frame);feet=(i*cw+cw//2,ch-9)
        x=round(feet[0]-pivot[0]+reg[0]);y=round(feet[1]-pivot[1]+reg[1])
        if feet_crop:
            im=im.crop((0,44,64,64));y+=44
        out.paste(im,(x,y),im);draw.text((i*cw+2,2),key,fill='#ead7a8')
        draw.line((i*cw+2,feet[1],(i+1)*cw-3,feet[1]),fill='#426049')
    out.save(HERE/f'{name}_1x.png');out.resize((out.width*3,out.height*3),Image.Resampling.NEAREST).save(HERE/f'{name}_3x.png')
for i in range(8):
    # All neighboring run phases and both walk neutral-looking sources are
    # compared, not adopted as a shared transition automatically.
    options=[f'R{(i-1)%8}',f'R{i}',f'R{(i+1)%8}','W0','W4','Idle']
    board(options,f'source{i}_neighbors')
board([f'R{i}' for i in range(8)],'run_boots',True)
board([f'W{i}' for i in range(8)]+['Idle'],'walk_boots',True)
rows=[]
for state in ('run','walk','idle'):
    for i,f in enumerate(data['states'][state]['frames']):
        im=bitmap(f);a=im.getchannel('A');reg=f.get('registration_offset',[0,0]);pivot=f['pivot']
        # Opaque rows here diagnose drawn boot bounds only. These are not
        # physical foot/leg identities, which overlap in the side view.
        occupied=[]
        for y in range(48,64):
            xs=[x for x in range(64) if a.getpixel((x,y))>0]
            if xs: occupied.append({'y_from_feet':y-pivot[1]+reg[1],'x_from_feet_min':min(xs)-pivot[0]+reg[0],'x_from_feet_max':max(xs)-pivot[0]+reg[0]})
        rows.append({'state':state,'index':i,'lower_alpha_rows':occupied})
(HERE/'boot_bounds.json').write_text(json.dumps({'scope':'drawn alpha only; not physical planted-foot labels','rows':rows},indent=2)+'\n',encoding='utf-8')
print('8 neighbor boards and literal registered boot comparisons saved')
