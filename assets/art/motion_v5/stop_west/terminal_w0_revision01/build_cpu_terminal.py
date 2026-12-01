"""Sample only the authorized three literal images. Diagnostic output, not game art."""
from pathlib import Path
from fractions import Fraction
import hashlib,json,math,shutil
import numpy as np
from PIL import Image,ImageDraw,ImageFont

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
WEST=HERE.parent;REV=WEST/'bridge_w0_revision01'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda n,x:(HERE/n).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
FONT=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',11)
BG=(33,42,39,255)
assert not (HERE/'samples.json').exists(),'Keep completed CPU observations immutable'
resolved=json.loads((WEST/'diagnostic01/resolved.json').read_text(encoding='utf-8'))
states=resolved['states'];w0meta=states['walk']['frames'][0];idlemeta=states['idle']['frames'][0]
assert w0meta['registration_offset']==[0,1] and idlemeta['registration_offset']==[0,0]
assert w0meta['pivot']==idlemeta['pivot']==[32,60]
assert sha(REV/'index.json')=='83d580233bebce9440546c965f4bf3c96f4e8cb4911df069e77de16fa8fa72a4'
specs=[('W0',ROOT/w0meta['path'].removeprefix('res://'),w0meta,45),
       ('revision',REV/'revision_original.png',w0meta,45),
       ('idle',ROOT/idlemeta['path'].removeprefix('res://'),idlemeta,75)]
sources=[];images={}
for name,path,meta,ms in specs:
    local=HERE/(name+'_literal.png');shutil.copyfile(path,local)
    im=Image.open(path).convert('RGBA');assert im.size==(64,64);images[name]=im
    sources.append(dict(key=name,source=str(path.relative_to(ROOT)).replace('\\','/'),source_sha256=sha(path),local_literal=local.name,local_sha256=sha(local),duration_ms=ms,canvas=[64,64],pivot=meta['pivot'],registration_offset=meta['registration_offset'],scale_height=resolved['actor']['scale_height'],rect=meta['rect'],metadata_note='Revision inherits only the exact W0 canvas/pivot/registration. It is not selected from or installed into a runtime catalog.'))
dump('sources_and_metadata.json',dict(scope='CPU-only terminal of three keys. No W4/prefix/candidate run_stop.',resolved_metadata_source='assets/art/motion_v5/stop_west/diagnostic01/resolved.json',resolved_metadata_sha256=sha(WEST/'diagnostic01/resolved.json'),keys=sources,duration_ms=165,boundaries_ms=[0,45,90,165],interpolation='None; exact step selection; no per-frame offset',native_calibration=dict(feet=[48,100],cell=[96,112],scale=1),CPU47_calibration=dict(feet=[48.25,100.25],cell=[96,112],scale=47/56),sampling='Inverse pixel-centre nearest sample using native=(output+.5-feet)/scale+pivot-registration. Native integer calibration preserves literal pixel arrays. CPU47 is a labelled software reference, not Godot/Main raster certification.'))

def render(name,scale):
    info=next(x for x in sources if x['key']==name);im=images[name];array=np.array(im)
    yy,xx=np.mgrid[0:112,0:96];feet=[48,100] if scale==1 else [48.25,100.25]
    sx=np.floor((xx+.5-feet[0])/scale+32-info['registration_offset'][0]).astype(int)
    sy=np.floor((yy+.5-feet[1])/scale+60-info['registration_offset'][1]).astype(int)
    good=(sx>=0)&(sx<64)&(sy>=0)&(sy<64)
    out=np.zeros((112,96,4),dtype=np.uint8);out[good]=array[sy[good],sx[good]]
    return Image.fromarray(out)

panels={name:render(name,1) for name,_,_,_ in specs}
cpu_panels={name:render(name,47/56) for name,_,_,_ in specs}

def cell(panel,label):
    canvas=Image.new('RGBA',(96,128),BG);canvas.alpha_composite(panel,(0,16))
    ImageDraw.Draw(canvas).text((3,2),label,font=FONT,fill=(239,224,187))
    return canvas

def board(items,title,path,columns=8,cpu=False):
    columns=min(columns,len(items));rows=math.ceil(len(items)/columns)
    out=Image.new('RGBA',(96*columns,26+128*rows),BG);draw=ImageDraw.Draw(out)
    draw.text((4,4),title,font=FONT,fill='white')
    for i,item in enumerate(items):
        p=(cpu_panels if cpu else panels)[item['key']]
        out.alpha_composite(cell(p,item['label']),((i%columns)*96,26+(i//columns)*128))
    out.save(HERE/(path+'_1x.png'));out.resize((out.width*3,out.height*3),Image.Resampling.NEAREST).save(HERE/(path+'_3x.png'))
    return out

keys=[dict(key='W0',label='W0 0..45ms'),dict(key='revision',label='rev 45..90ms'),dict(key='idle',label='idle 90..165ms')]
board(keys,'3 chaves literais / terminal CPU','keys_native',columns=3)
board(keys,'CPU47 separado; nao e Main','keys_CPU47',columns=3,cpu=True)
all_samples={}
for hz in [30,60,144]:
    rows=[];n=0
    while Fraction(n,hz)<Fraction(33,200):
        t=Fraction(n,hz);key='W0' if t<Fraction(9,200) else 'revision' if t<Fraction(9,100) else 'idle'
        rows.append(dict(index=n,time_seconds_numerator=t.numerator,time_seconds_denominator=t.denominator,time_ms=float(t*1000),key=key,label=f'{n}: {float(t*1000):.2f} {key}'))
        n+=1
    counts={name:sum(r['key']==name for r in rows) for name,_,_,_ in specs}
    all_samples[str(hz)]=dict(rate_hz=hz,count=len(rows),key_counts=counts,rule='Sample t=n/hz strictly before165ms; exact rational comparisons at45/90ms. No extra idle or endpoint key.',first_revision_ms=next(r['time_ms'] for r in rows if r['key']=='revision'),first_idle_ms=next(r['time_ms'] for r in rows if r['key']=='idle'),frames=rows)
    board(rows,f'CPU nativa {hz}Hz / 165ms - amostras, sem interpolacao',f'timeline_{hz}hz_native')
dump('samples.json',all_samples)

# Exact-duration three-key CPU APNG, played once. No extra idle, loop or tween.
apng_frames=[]
for row in keys:
    panel=cell(panels[row['key']],row['label'])
    out=Image.new('RGBA',(192,154),BG);ImageDraw.Draw(out).text((4,4),'CPU 165ms; 3 chaves, 1 passagem',font=FONT,fill='white');out.alpha_composite(panel,(48,26));apng_frames.append(out)
for scale in [1,3]:
    frames=[im if scale==1 else im.resize((im.width*3,im.height*3),Image.Resampling.NEAREST) for im in apng_frames]
    frames[0].save(HERE/f'terminal_exact165ms_CPU_{scale}x.apng',format='PNG',save_all=True,append_images=frames[1:],duration=[45,45,75],loop=1,disposal=0,blend=0)
    reread=Image.open(HERE/f'terminal_exact165ms_CPU_{scale}x.apng');durations=[]
    for i in range(reread.n_frames):reread.seek(i);durations.append(reread.info['duration'])
    assert durations==[45,45,75] and reread.info['loop']==1

# World-registered source differences are diagnostic facts, not artistic scores.
diffs=[]
for first,second in [('W0','revision'),('revision','idle')]:
    a=np.array(panels[first]);b=np.array(panels[second]);dd=np.any(a!=b,axis=2)
    diffs.append(dict(from_key=first,to_key=second,world_registered_changed_pixels=int(dd.sum()),not_an_art_verdict=True))
dump('integrity_observation.json',dict(sources_copied_exact=True,pivot_and_registration_literal=True,new_pose_or_offset=False,duration_ms=165,apng_durations_ms=[45,45,75],apng_plays=1,rate_counts={hz:all_samples[hz]['count'] for hz in all_samples},registered_differences=diffs,service_calls=0,included=0,USD=0,not_certified=['controller/Main/raster equivalence','entry from running/O3 or other prefixes','W4 or eight routes','temporal/art acceptance']))
print(json.dumps(dict(samples={hz:dict(count=v['count'],key_counts=v['key_counts']) for hz,v in all_samples.items()},durations_ms=[45,45,75],scope='CPU only; no engine/controller'),indent=2))
