"""Two finite CPU proposals, literal existing pixels/metadata only."""
from pathlib import Path
from PIL import Image,ImageDraw
import copy,hashlib,json
ROOT=Path.cwd();B=Path(__file__).resolve().parent
data=json.loads((B/'resolved.json').read_text(encoding='utf-8'))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
def frame(state,index):return copy.deepcopy(data['states'][state]['frames'][index])
def render(definitions,labels,filename,times=None):
    cols=min(8,len(labels));rows=(len(labels)+cols-1)//cols
    board=Image.new('RGB',(96*cols,128*rows),'#1b3029');d=ImageDraw.Draw(board)
    for n,(f,label)in enumerate(zip(definitions,labels)):
        p=ROOT/f['path'].removeprefix('res://');r=f.get('rect',[0,0,64,64]);pivot=f.get('pivot',data['actor']['pivot']);reg=f.get('registration_offset',[0,0])
        im=Image.open(p).convert('RGBA').crop((r[0],r[1],r[0]+r[2],r[1]+r[3]))
        x=n%cols*96;y=n//cols*128;feet=(x+48,y+108)
        board.paste(im,(int(feet[0]-pivot[0]+reg[0]),int(feet[1]-pivot[1]+reg[1])),im)
        d.text((x+3,y+2),label,fill='#ead7a8');d.text((x+3,y+14),f'reg{reg}',fill='#b9c9ad')
        d.line((x+3,feet[1],x+92,feet[1]),fill='#426049')
    board.save(B/f'{filename}_1x.png');board.resize((board.width*3,board.height*3),Image.Resampling.NEAREST).save(B/f'{filename}_3x.png')
render([frame(s,i)for s,i in [('run',3),('run',4),('walk',4),('dash',4),('idle',0),('run',7),('run',0)]],['R3','R4','W4','D4 recovery','idle','R7','R0'],'shortlist')
for source,adjacent in[(3,4),(7,0)]:
    folder=B/f'source{source}_proposal01';assert not folder.exists();folder.mkdir()
    frames=[frame('run',source),frame('run',adjacent),frame('walk',4),frame('idle',0)]
    holds=[40,40,80,60];duration=sum(holds)/1000;starts=[sum(holds[:i])/sum(holds)for i in range(4)]
    candidate=dict(schema_version=1,dataset_id=f'hero_north_source{source}_cpu_proposal01',direction='up',duration_seconds=duration,source_frame=source,clip=dict(fps=30,frames=frames,phase_starts=starts),selection=dict(route=[f'R{source}',f'R{adjacent}','W4','idle'],holds_ms=holds,scope='CPU literal-source hypothesis only. No overlay or Godot/controller approval.',new_pixels=0,new_jobs=0,registration_changes=0,approval_inherited=False))
    (folder/'candidate.json').write_text(json.dumps(candidate,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    # All placements use each original pivot/crop/registration; none from alpha bbox.
    render(frames,[f'R{source} /40ms',f'R{adjacent} /40ms','W4 /80ms','idle /60ms'],f'source{source}_keys')
    times=[i/30 for i in range(12)];indices=[max(i for i,s in enumerate(starts)if s<=min(t/duration,.999999))for t in times]
    render([frames[i]for i in indices],[f'{t*1000:.1f}ms /{i}'for t,i in zip(times,indices)],f'source{source}_timeline30hz')
    literal=[]
    for f in frames:
        p=ROOT/f['path'].removeprefix('res://');literal.append(dict(path=f['path'],sha256=sha(p),metadata=f))
    (folder/'provenance.json').write_text(json.dumps(dict(scope='No runtime source freeze. These bytes were read for this CPU proposal only.',sources=literal,registration_rule='Literal originals: run(0,2), walk4(0,4), idle(0,2). No adjustment permitted to make contact/identity fit.'),indent=2)+'\n',encoding='utf-8')
print('Two CPU proposals ready. No body edit, Godot, GPU, job or publication.')
