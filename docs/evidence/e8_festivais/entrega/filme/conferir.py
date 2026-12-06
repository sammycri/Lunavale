"""Independently decode the finished video and test the sampled shots and cues.
Run with the same three directories that were passed to montar.py.
"""
from pathlib import Path
import argparse,hashlib,json,math,re,subprocess,sys
from functools import lru_cache
import numpy as np
from PIL import Image
from scipy import signal,ndimage
from montar import ROOT,ASSETS,FW,FH,HZ,SPF,digest,receive,shade,grab,command,sf
from roteiro import PLATES
sys.path.insert(0,str(ROOT/'docs/evidence/e8_festivais/som'))
from conferir_visita import match
BANDS=[signal.butter(2,[cut,10000],fs=HZ,btype='bandpass',output='sos') for cut in (165.,730.,1560.,3100.)]

def ssim(a,b):
    mean=lambda im:ndimage.uniform_filter(im,size=9)
    ma,mb=mean(a),mean(b)
    ca=mean(a*a)-ma*ma
    cb=mean(b*b)-mb*mb
    cov=mean(a*b)-ma*mb
    result=((2*ma*mb+6.5025)*(2*cov+58.5225))/((ma*ma+mb*mb+6.5025)*(ca+cb+58.5225))
    return round(float(result.mean()),6)

def screen(prev,v,pts):
    # RGB compare after compression and 4:2:0 color subsampling. Also
    # evaluate SSIM locally at 640x360, an ordinary viewing size.
    wh=(640,360)
    ours=Image.frombytes('RGB',(FW,FH),v)
    a,b=[np.asarray(im.convert('L').resize(wh,Image.Resampling.BOX)).astype(np.float32) for im in (ours,prev)]
    mae=float(np.mean(abs(np.asarray(ours,dtype=np.int16)-np.asarray(prev,dtype=np.int16))))
    return dict(frame=pts,source_sha256=hashlib.sha256(prev.tobytes()).hexdigest(),mae=round(mae,4),ssim=ssim(a,b))

def images(movie,edits,groups):
    targets=[]
    for s in edits:
        a=s['first'];n=s['last']-a
        targets.extend((a+n//5,a+n//2,a+(4*n//5)))
    frames=sorted(set(targets))
    centers={(e['first']+(e['last']-e['first'])//2):e['plate']-1 for e in edits if e['plate'] in (1,2,3,4,5,6)}
    panel=Image.new('RGB',(1024,864))
    members='+'.join(f'eq(n\\,{i})' for i in frames)
    args=['ffmpeg','-v','error','-threads','2','-i',str(movie),'-filter_threads','1','-vf',
          f'select={members},scale=in_color_matrix=bt709','-fps_mode','passthrough','-f','rawvideo','-pix_fmt','rgb24','-']
    p=subprocess.Popen(args,stdout=subprocess.PIPE)
    sha=[shade(n) for n in range(len(PLATES))]
    results=[]
    full=FW*FH*3
    for ix in frames:
        data=p.stdout.read(full)
        assert len(data)==full
        im=grab(edits,groups,ix,sha)
        results.append(screen(im,data,ix))
        if ix in centers:
            copy=Image.frombytes('RGB',(FW,FH),data).resize((512,288),Image.Resampling.LANCZOS)
            n=centers[ix]
            panel.paste(copy,(n%2*512,n//2*288))
    p.stdout.close()
    assert p.wait()==0
    panel.save(movie.parent/"lugares.webp",quality=93,method=4)
    return results

@lru_cache(maxsize=None)
def dry(file):
    y,fs=sf.read(file)
    if y.ndim==2:y=y.mean(axis=1)
    return signal.resample_poly(y,HZ//math.gcd(HZ,fs),fs//math.gcd(HZ,fs))

def sources():
    book=(ROOT/'scripts/festivals/materials.gd').read_text(encoding='utf8')
    blocks=re.findall(r'"(\w+)": \[([^\]]+)\]',book)
    return {key:re.findall(r'festivals/(\w+\.wav)',values) for key,values in blocks}

def acoustic_hit(pcm,at,key,options):
    candidates=[]
    for take in options[key]:
        y=dry(ASSETS/take)
        for band in BANDS:
            cut=min(.125,len(y)/HZ)
            co,lag=match(pcm,y,at*SPF,HZ,band,cut)
            candidates.append((co,lag,take))
    co,lag,take=max(candidates)
    return dict(key=key,frame=at,source=take,correlation=float(co),lag_ms=lag)

def listen(movie,edits):
    options=sources()
    p=command('ffmpeg','-v','error','-i',movie,'-vn','-sn','-ar',HZ,'-ac','1','-f','f32le','-')
    y=np.frombuffer(p.stdout,dtype=np.float32)
    marks=[]
    for s in edits:
        for at,key in s['cues']:
            if key in options:marks.append(acoustic_hit(y,at,key,options))
    return marks

def main():
    q=argparse.ArgumentParser()
    for d in ['year','home','out']:q.add_argument(d,type=Path)
    a=q.parse_args()
    movie=a.out/'um-ano-de-festas.mp4'
    r=json.loads((a.out/'registro.json').read_text(encoding='utf8'))
    assert digest(movie)==r['sha256']
    info=json.loads(command('ffprobe','-v','error','-show_streams','-show_format','-show_chapters','-of','json',movie).stdout)
    video,audio=info['streams'][:2]
    assert video['codec_name']=='h264' and (video['width'],video['height'])==(FW,FH)
    assert int(video['nb_frames'])==r['frames'] and video['avg_frame_rate']=='30/1'
    assert audio['codec_name']=='aac' and int(audio['sample_rate'])==HZ and audio['channels']==2
    assert abs(float(video['duration'])-float(audio['duration']))<1/30
    layers={'year':receive(a.year,'year'),'home':receive(a.home,'home')}
    shots=images(movie,r['edits'],layers)
    marks=listen(movie,r['edits'])
    low=min(s['ssim'] for s in shots)
    hits=[m for m in marks if abs(m['lag_ms'])<=75 and m['correlation']>=.285]
    missing=sorted({m['key'] for m in marks}-{m['key'] for m in hits})
    salient={'post_stamp','post_write','linen_open','boats_gate','stones_2','stones_bell','broth_seat','broth_pour'}
    issues=[]
    if low<.97:issues.append(f'Frame SSIM {low} < .97')
    for m in sorted(salient - {hit['key'] for hit in hits}):
        issues.append('Missing audible '+m)
    assert -18.1<=float(r['loudness']['input_i'])<=-16.0
    assert float(r['loudness']['input_tp'])<-1.0
    proof=dict(sha256=r['sha256'],duration_s=float(video['duration']),chapters=[s['tags']['title'] for s in info['chapters']],
               size_bytes=movie.stat().st_size,frames=int(video['nb_frames']),video=video['codec_name'],audio=audio['codec_name'],
               shots=shots,ssim_min=low,marks=marks,audible=len(hits),unconfirmed_types=missing,issues=issues)
    (a.out/'prova.json').write_text(json.dumps(proof,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    print('SSIM',low,'ESPECTROS',len(hits),'/',len(marks),'SEM SINAL CONFIRMADO',missing)
    if issues:raise ValueError(issues)
if __name__=='__main__':main()

