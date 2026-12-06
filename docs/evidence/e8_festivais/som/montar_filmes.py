"""Audit the actual captured audio, then encode the illustrated panels.
Requires FFmpeg, ffprobe, NumPy, SciPy, soundfile, Pillow.
The samples are NOT placed after the fact: the Godot movie writer produced
the stereo mix and each PNG at the same simulated instant.
"""
from pathlib import Path
import argparse, hashlib, json, math, subprocess
import numpy as np
from PIL import Image
import soundfile as sf
from scipy import signal

from conferir_visita import match

ROOT=Path('assets/audio/festivals')
PREV=Path(__file__).resolve().parent.parent/'jogos'

def image(path,crop=False):
    im=Image.open(path)
    if crop:im=im.crop((90,27,794,475))
    return np.asarray(im.convert('RGB'))

def check_images(shot,r):
    previous=json.loads((PREV/r['id']/'cenas.json').read_text(encoding='utf8'))
    assert previous['frames']==r['frames'] and previous['result']==r['result']
    names=[]
    for proof in r['proofs']:
        old=PREV/r['id']/(proof['name']+'.png')
        if not old.exists():continue
        ref=image(old)
        f=proof['frame']
        choose=[]
        for i in range(max(0,f-1),f+2):
            test=image(shot/f'frame{i:08d}.png',True)
            u=float(np.mean(np.all(ref==test,axis=2)))
            choose.append((u,i))
        equal,idx=max(choose)
        # Allow isolated differences from menu focus or seasonal motion.
        assert equal>.86,(r['id'],proof['name'],equal,idx)
        names.append(dict(name=proof['name'],frame=idx,pixels_identical=round(equal,4)))
    return names

def sample_y(y,hz,take,frame,fps):
    dry,fs=sf.read(ROOT/take)
    div=math.gcd(fs,hz)
    dry=signal.resample_poly(dry,hz//div,fs//div)
    sound=y.mean(axis=1)
    # Fixed broadband windows give a reproducible test for ringing
    # stones, noisy cloth, and water droplets even under the melody.
    corr=0;lag=None
    for low in (180.,850.,2350.):
        band=signal.butter(2,[low,8650.],fs=hz,btype='bandpass',output='sos')
        cut=min(.14,len(dry)/hz)
        c,off=match(sound,dry,round(frame/fps*hz),hz,band,cut)
        if c>corr:corr,lag=c,off
    return corr,lag

def check(root,folder,encode,case):
    p=root/case
    r=json.loads((p/'cenas.json').read_text(encoding='utf8'))
    total=r['frames'];fps=r['fps']
    assert r['first']==0 and r['failed']==0
    out={
        k:r[k] for k in ('id','frames','fps','result','music','local','rate','engine','adapter','effects_volume','music_volume')
    }
    shot=p/'frames'
    out['visual_matches']=check_images(shot,r)
    y,hz=sf.read(shot/'frame.wav')
    y=y[:round(total/fps*hz)]
    assert hz==48000 and y.shape==(total*(hz//30),2)
    assert abs(y).max()<.97
    out['peak']=round(float(np.max(abs(y))),5)
    out['marks']=[]
    out['failed']=[]
    for cue in r['cues']:
        mark={**cue}
        if not cue['merged']:
            corr,lag=sample_y(y,hz,cue['take'],cue['frame'],fps)
            if corr<.285 or lag is None or abs(lag)>75:
                out['failed'].append([cue['frame'],cue['take'],corr,lag])
            mark.update(corr=corr,offset_ms=lag)
        out['marks'].append(mark)
    verified=[q for q in out['marks'] if 'corr' in q]
    out['count']=len(verified)
    out['minimum_corr']=min(t['corr'] for t in verified)
    out['offset_ms']=[min(t['offset_ms'] for t in verified),max(t['offset_ms'] for t in verified)]
    print(case,out['count'],out['offset_ms'],out['minimum_corr'],out['failed'])
    if encode:
        folder.mkdir(exist_ok=True,parents=True)
        movie=folder/(case+'.mp4')
        subprocess.run(['ffmpeg','-v','error','-y','-threads','2','-framerate',str(fps),
                        '-i',str(shot/'frame%08d.png'),'-i',str(shot/'frame.wav'),
                        '-filter_threads','1','-vf','crop=704:448:90:27:exact=1,format=yuv420p',
                        '-frames:v',str(total),'-t',str(total/fps),'-c:v','libx264','-threads','2',
                        '-preset','fast','-crf','18','-c:a','aac','-b:a','160k',
                        '-movflags','faststart',str(movie)],check=True)
        probes=json.loads(subprocess.check_output(['ffprobe','-v','error','-count_frames',
                     '-show_streams','-of','json',str(movie)]))['streams']
        vid=next(z for z in probes if z['codec_type']=='video')
        sound=next(z for z in probes if z['codec_type']=='audio')
        assert (vid['width'],vid['height'],int(vid['nb_read_frames']))==(704,448,total)
        assert sound['channels']==2 and abs(float(sound['duration'])-total/fps)<.09
        out['video']=dict(file=movie.name,bytes=movie.stat().st_size,sha256=hashlib.sha256(movie.read_bytes()).hexdigest(),
                          frames=total,resolution=[704,448],codec=vid['codec_name'],audio=sound['codec_name'])
    return out

if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('takes',type=Path)
    ap.add_argument('folder',type=Path)
    ap.add_argument('report',type=Path)
    ap.add_argument('--encode',action='store_true')
    ap.add_argument('cases',nargs='*')
    p=ap.parse_args()
    cases=p.cases or ['linen','boats','stones','broth']
    rec=[check(p.takes,p.folder,p.encode,k) for k in cases]
    p.report.write_text(json.dumps(rec,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    if any(r['failed'] for r in rec):raise SystemExit(1)

