"""Offline editorial of the RGB frames and corresponding PCM of one played year.
Usage: python montar.py YEAR_DIR HOME_DIR OUT [--stills] [--preview]
Requires FFmpeg/ffprobe, Pillow, SciPy, NumPy, SoundFile and Palatino Linotype.
In-game footage is only resized, cut, and dissolved. The titles live on a
separate transparent plate. Each player's action stays at recorded speed.
"""
from pathlib import Path
import argparse, hashlib, json, math, os, re, subprocess, sys, tempfile
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.signal import resample_poly
import soundfile as sf
from roteiro import PLATES,SONGS,EDITS,QUIETER
from legendas import sidecar,chapters

ROOT=Path(__file__).resolve().parents[5]
ASSETS=ROOT/'assets'/'audio'/'festivals'
W,H=960,540
FW,FH=1280,720
FPS=30
HZ=48000
SPF=HZ//FPS
CHUNK=W*H*3
FONT=Path(os.getenv('FILM_FONT_DIR','C:/Windows/Fonts'))
PALETTE=['#fde4a6','#ffd19a','#e9edbe','#c6e8ed','#edcc9e','#ffdd9f','#ffe0a9','#ffd99d']
def digest(file):
    with file.open('rb') as f:
        h=hashlib.sha256()
        for buf in iter(lambda:f.read(4<<20),b''):h.update(buf)
    return h.hexdigest()

def command(*args):
    return subprocess.run(list(map(str,args)),capture_output=True,check=True)

def bounds(expr,marks):
    name,inc=re.fullmatch(r'([a-z0-9_]+)([+-]\d+)?',expr).groups()
    return marks[name]+int(inc or 0)

def receive(base,identify):
    r=json.loads((base/'benchmark.json').read_text(encoding='utf8'))
    assert r['status']=='ok' and not r['dropped'] and len(r['screen_points'])==r['total'], (r['status'],len(r['dropped']))
    f=(base/'cor.rgb').open('rb')
    assert (base/'cor.rgb').stat().st_size==r['total']*CHUNK
    avi=base/'frames/frame.avi'
    pcm=base/'origem.wav'
    if not pcm.exists():
        command('ffmpeg','-hide_banner','-loglevel','warning','-y','-i',avi,'-vn','-c:a','copy',pcm)
    meta=sf.info(pcm)
    assert (meta.samplerate,meta.channels)==(HZ,2) and meta.frames>=r['total']*SPF
    return dict(report=r,file=f,base=base,pcm=pcm,avi=avi,kind=identify,offset=0)

def color(group,k):
    f=group['file']
    f.seek(k*CHUNK)
    return Image.frombytes('RGB',(W,H),f.read(CHUNK))

def align(group,key):
    """Align the RGB assembly to the muxed PCM by a region/panel change.
    The movie maker generates an initial blank before our first frame."""
    i=group['report']['marks'][key]
    refs=[np.asarray(color(group,j).resize((60,34),Image.Resampling.BILINEAR),dtype=np.float32) for j in [i-1,i]]
    proc=command('ffmpeg','-v','error','-threads','1','-i',group['avi'],'-filter_threads','1',
        '-vf',f"select=between(n\\,{i-7}\\,{i+8}),scale=60:34:flags=area",'-frames:v','16',
        '-fps_mode','passthrough','-f','rawvideo','-pix_fmt','rgb24','-')
    prev=np.frombuffer(proc.stdout,dtype=np.uint8).reshape(-1,34,60,3).astype(np.float32)
    error=np.mean(abs(prev[:-1]-refs[0])+abs(prev[1:]-refs[1]),axis=(1,2,3))
    off=int(np.argmin(error))-6
    assert abs(off)<=5 and error.min()<18, (key,off,error.min())
    group['offset']=off
    return dict(cut=key,offset=off,rgb_proxy_error=round(float(error.min()/2),3))

def shot_box(mode,shot,endpoint):
    if mode=='wide':return [0,0,W,H]
    if mode in ['table','letter','album']:
        w,h=(832,468) if mode=='table' else (784,441)
        return [(W-w)//2,(H-h)//2,(W+w)//2,(H+h)//2]
    if mode=='porch':return [128,0,832,396]
    w,h=(640,360)
    x,y=endpoint
    height=247 if shot.startswith('post_walk') else 235 if shot.startswith('linen_walk') else 217
    top=max(0,min(H-h,y-height))
    left=max(0,min(W-w,x-320))
    if mode=='alcove':
        left=96
        top=36
    return [left,top,left+w,top+h]

def blueprint(year,home):
    timeline=[]
    cursor=0
    for k,(start,end,mode,plate,dissolve) in enumerate(EDITS):
        source=home if start.startswith('home') else year
        r=source['report']
        a,b=(bounds(v,r['marks']) for v in (start,end))
        assert 0<=a<b<=r['total'],(start,end)
        box=shot_box(mode,start,r['screen_points'][b-1])
        cues=[(f-a+cursor,kind) for f,kind in r['cues'] if a<=f<b and not kind.startswith('step')]
        item=dict(source=source['kind'],start=start,end=end,a=a,b=b,scope=mode,box=box,plate=plate,
                  first=cursor,last=cursor+b-a,dissolve=dissolve,cues=cues)
        timeline.append(item)
        cursor+=b-a-dissolve
    return timeline,cursor

def ease(x):
    x=max(0.,min(1.,x))
    return x*x*(3.-2.*x)

def shade(n):
    title,sub=PLATES[n]
    large=n in (0,7)
    font=ImageFont.truetype(str(FONT/'pala.ttf'), 88 if large else 52)
    small=ImageFont.truetype(str(FONT/'palab.ttf'),22 if large else 20)
    gold=PALETTE[n]
    height=242 if large else 199
    # Transparency falls off toward the right, retaining the water/landscape.
    w=min(FW,int(max(font.getlength(title),small.getlength(sub)+len(sub)*2)+210))
    y,x=np.mgrid[0:height,0:w].astype(np.float32)
    xx=np.clip((w-x)/(w*.39),0,1)
    yy=np.clip(y/(height*.47),0,1)
    xx=xx**2*(3-2*xx)
    yy=yy**2*(3-2*yy)
    alpha=(np.round(xx*yy*(191 if not large else 171))).astype(np.uint8)
    sha=Image.new('RGBA',(w,height),(18,23,31,0))
    sha.putalpha(Image.fromarray(alpha))
    ink=Image.new('RGBA',(w,height))
    d=ImageDraw.Draw(ink)
    y0=height-(126 if large else 94)
    line=height-(154 if large else 119)
    d.line([(76,line),(137,line)],fill=gold,width=1)
    d.polygon([(61,line),(65,line-4),(69,line),(65,line+4)],fill=gold)
    pos=60.
    for c in sub:
        d.text((round(pos),y0),c,fill=gold,font=small,anchor='ls')
        pos+=float(small.getlength(c))+(3.5 if large else 1.7)
    d.text((57,height-36),title,font=font,fill='#fff1d4',anchor='ls')
    return Image.alpha_composite(sha,ink)

def picture(edit,source,number,sha,include=True):
    i=number-edit['first']
    im=color(source,edit['a']+i).crop(edit['box'])
    # Render exact doubled pixels in close views. Bicubic here is reserved
    # for fractional editorial frames to protect letter widths.
    filter_=Image.Resampling.NEAREST if im.size==(640,360) else Image.Resampling.BICUBIC
    im=im.resize((FW,FH),filter_)
    if include and edit['plate']!=None:
        n=edit['plate']
        extent=edit['last']-edit['first']
        delay=min(14,extent//9)
        a=ease((i-delay)/11)
        if n!=7:a*=ease((extent-i-3)/12)
        if a>0:
            plate=sha[n]
            mask=plate.getchannel('A')
            if a<1:mask=mask.point(lambda p:p*a)
            im.paste(plate,(0,FH-plate.height),mask)
    return im

def grab(edits,groups,number,sha):
    pages=[e for e in edits if e['first']<=number<e['last']]
    a=pages[0]
    rgb=picture(a,groups[a['source']],number,sha)
    if len(pages)>1:
        b=pages[1]
        r2=picture(b,groups[b['source']],number,sha)
        rgb=Image.blend(rgb,r2,ease((number-b['first']+.5)/a['dissolve']))
    fade=ease((number+1)/10)*ease((edits[-1]['last']-number)/28)
    if fade<1:
        rgb=rgb.point(lambda a:int(a*fade))
    return rgb

def fades(x,head,tail):
    for width,flip in [(head,False),(tail,True)]:
        if width==0:continue
        gain=np.linspace(0,1,width,dtype=np.float32)
        gain=gain*gain*(3-2*gain)
        if flip:x[-width:]*=gain[::-1,None]
        else:x[:width]*=gain[:,None]
    return x

def loudness(file):
    p=command('ffmpeg','-hide_banner','-nostats','-i',file,'-vn','-af','loudnorm=I=-17:LRA=10:TP=-1.5:print_format=json','-f','null','-')
    tail=p.stderr.decode(errors='replace')
    return json.loads(tail[tail.rindex('{'):tail.rindex('}')+1])

def add_sound(edits,groups,total,tmp):
    # Every local sound is a fragment of the original game bus, aligned
    # to the picture above. Only the musical score crosses internal cuts.
    output=np.zeros((total*SPF,2),np.float32)
    tail=0
    for shot in edits:
        group=groups[shot['source']]
        frames=(shot['last']-shot['first'])*SPF
        i=(group['offset']+shot['a'])*SPF
        stereo,hz=sf.read(group['pcm'],start=max(i,0),frames=frames,dtype='float32')
        assert hz==HZ and len(stereo)==frames and abs(stereo).max()<.99
        stereo=fades(stereo,max(260,tail),max(260,shot['dissolve']*SPF))
        tail=shot['dissolve']*SPF
        shot['rms_native']=round(float(np.sqrt(np.mean(stereo*stereo))),6)
        shot['peak_native']=round(float(np.max(np.abs(stereo))),4)
        output[shot['first']*SPF:shot['last']*SPF]+=stereo*1.32
    assert abs(output).max()>.01,'Captured sound missing'
    parts=[(s['first'],SONGS[s['plate']]) for s in edits if s['plate'] in SONGS]
    starts=[i*SPF for i,_ in parts]+[len(output)]
    # Scalar envelope at film cadence interpolated to sample rate.
    target=np.ones(total,dtype=np.float32)
    for s in edits:
        key=re.match(r'[a-z0-9_]+',s['start'])[0]
        if key in QUIETER:target[s['first']:s['last']]=10**(QUIETER[key]/20.)
    kernel=np.hanning(33)
    slow=np.convolve(np.pad(target,16,mode='edge'),kernel/kernel.sum(),mode='valid')
    music=[]
    for j,(first,(track,offset)) in enumerate(parts):
        a=starts[j]
        tail=round(1.18*HZ) if j+1<len(parts) else 0
        b=starts[j+1]+tail
        file=ASSETS/(track+'.ogg')
        y,src=sf.read(file,dtype='float32')
        y=resample_poly(y,HZ//math.gcd(src,HZ),src//math.gcd(src,HZ),axis=0)
        n=round(offset*HZ)
        y=np.concatenate((y,y),axis=0)[n:n+b-a]
        rms=float(np.sqrt(np.mean(y*y)))
        y*=.052/rms
        y=fades(y,round(.75*HZ) if j else round(.24*HZ),tail)
        gain=np.interp(np.linspace(a/SPF,(b-1)/SPF,b-a),np.arange(total),slow).astype(np.float32)
        y*=gain[:,None]
        output[a:b]+=y
        music.append(dict(name=track,start=first,score_position=offset,sha256=digest(file)))
    fades(output,1600,round(1.29*HZ))
    final=tmp/'mix.wav'
    sf.write(final,output,HZ,subtype='FLOAT')
    lev=loudness(final)
    target_gain=-17-float(lev['input_i'])
    # Linear gain followed by an oversampled limiter for infrequent physical
    # transients such as the brass hand bell.
    norm=tmp/'final.wav'
    command('ffmpeg','-loglevel','error','-y','-i',final,'-af',
       f'volume={target_gain:.2f}dB,aresample=96000,alimiter=limit=0.80:level=0:attack=4:release=65:latency=true,aresample=48000',norm)
    return norm,music

def main():
    parser=argparse.ArgumentParser()
    for key in ['year','home','out']:parser.add_argument(key,type=Path)
    parser.add_argument('--stills',action='store_true')
    parser.add_argument('--preview',action='store_true')
    args=parser.parse_args()
    dest=args.out
    dest.mkdir(exist_ok=True,parents=True)
    left=receive(args.year,'year')
    right=receive(args.home,'home')
    groups={'year':left,'home':right}
    match=[align(left,'opening_wood'),align(right,'home_shelf')]
    timeline,total=blueprint(left,right)
    print('ALINHAMENTO',match,'QUADROS',total,flush=True)
    plates=[shade(i) for i in range(len(PLATES))]
    if args.stills:
        for n,edit in enumerate(timeline):
            t=(edit['first']+edit['last'])//2
            grab(timeline,groups,t,plates).save(dest/f'{n:02}.png')
        return
    title='um-ano-de-festas.mp4'
    out=dest/title
    with tempfile.TemporaryDirectory(prefix='som_',dir=args.year) as folder:
        wav,songs=add_sound(timeline,groups,total,Path(folder))
        cmd=['ffmpeg','-hide_banner','-loglevel','warning','-y',
             '-f','rawvideo','-video_size',f'{FW}x{FH}','-framerate',str(FPS),'-pixel_format','rgb24','-i','-',
             '-i',str(wav),'-f','ffmetadata','-i',str(chapters(timeline,Path(folder))),'-map_chapters','2','-map','0:v','-map','1:a','-threads','2','-filter_threads','1',
             '-vf','scale=out_color_matrix=bt709,format=yuv420p',
             '-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709',
             '-c:v','libx264','-crf','19','-preset','ultrafast' if args.preview else 'medium',
             '-c:a','aac','-b:a','192k','-movflags','+faststart',
             '-metadata','title=Lunavale · Um ano de festas',str(out)]
        p=subprocess.Popen(cmd,stdin=subprocess.PIPE)
        for i in range(total):
            pic=grab(timeline,groups,i,plates)
            if i==56:pic.save(dest/'capa.webp',quality=92)
            p.stdin.write(pic.tobytes())
            if (i+1)%600==0:print(i+1,flush=True)
        p.stdin.close()
        assert p.wait()==0
    sidecar(timeline,dest)
    sources={}
    for name,g in groups.items():
        r=g['report']
        sources[name]={k:r[k] for k in ('engine','gpu','total','marks','locations','checks','cast','origin','dropped','status')}
        sources[name]['pcm_sha256']=digest(g['pcm'])
    report=dict(movie=title,dimensions=[FW,FH],frames=total,fps=FPS,alignment=match,sha256=digest(out),
                loudness=loudness(out),original_music=songs,edits=timeline,source=sources)
    (dest/'registro.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
if __name__=='__main__':main()

