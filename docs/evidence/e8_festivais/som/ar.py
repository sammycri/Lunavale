"""Four quiet place sounds. Independent of the score and of its loop length.
Sources are cyclic filtered noise and small physical transients from oficios_som.
"""
import argparse, hashlib, json, subprocess
from pathlib import Path
import numpy as np
from scipy import signal
import soundfile as sf
from oficios_som import Foley
from ensaio import measure
SR = 16000

class Place:
    def __init__(self,seconds,seed):
        self.n=round(seconds*SR)
        self.x=np.zeros(self.n)
        self.rng=np.random.default_rng(seed)
        self.phase=np.linspace(0,2*np.pi,self.n,endpoint=False)

    def bed(self,lo,hi,variation,amp):
        src=self.rng.standard_normal(self.n)
        period=src[-SR:]
        filtered=signal.sosfilt(signal.butter(2,(lo,hi),fs=SR,btype='bandpass',output='sos'),
                                 np.r_[period,src])[SR:]
        env=np.ones(self.n)
        for k,a,angle in variation:env+=a*np.sin(self.phase*k+angle)
        self.x+=filtered/np.std(filtered)*amp*np.clip(env,.05,1.88)

    def sound(self,at,fn,level):
        a=Foley(int(self.rng.integers(1,10**6)))
        fn(a)
        y=signal.resample_poly(a.x,1,2)
        begin=int(round(at*SR))%self.n
        split=min(len(y),self.n-begin)
        self.x[begin:begin+split]+=y[:split]*level
        if split<len(y):self.x[:len(y)-split]+=y[split:]*level

    def save(self,folder,name):
        folder.mkdir(exist_ok=True,parents=True)
        x=self.x
        x*=.49/np.max(abs(x))
        # Keep wind and water below the exposed musical phrases.
        wav=folder/(name+'.wav')
        file=folder/(name+'.ogg')
        sf.write(str(wav),x,SR,subtype='PCM_24')
        x*=10**((-33-measure(wav)['lufs'])/20)
        assert np.max(abs(x))<.8
        sf.write(str(wav),x,SR,subtype='PCM_24')
        subprocess.run(['ffmpeg','-loglevel','error','-y','-i',str(wav),'-fflags','+bitexact',
                        '-c:a','libvorbis','-q:a','1','-flags:a','+bitexact',str(file)],check=True)
        return dict(sample_rate=SR,seconds=self.n/SR,bytes=file.stat().st_size,
                    file=file.name,sha256=hashlib.sha256(file.read_bytes()).hexdigest(), **measure(file))

def grove():
    p=Place(17.3,196)
    p.bed(140,380,[(2,.34,.4),(4,.21,2)],.060)
    p.bed(1160,3780,[(2,.39,0),(5,.24,2),(7,.11,.7)],.046)
    for t in (.85,1.28,4.6,9.36,11.48,12.01,16.82):
        p.sound(t,lambda a:a.fabric(.0,.73,.31,.13,.67),.52)
        p.sound(t+.29,lambda a:a.grain(.0,.29,17,1250,5200,.29),.16)
    return p

def bank():
    p=Place(21.7,802)
    p.bed(150,530,[(9,.42,0),(6,.29,1.6)],.061)
    p.bed(680,2890,[(9,.36,1.1),(4,.26,1.1),(6,.14,1.8)],.048)
    for i,t in enumerate((.52,2.97,5.07,7.89,9.61,11.25,13.78,15.04,18.43,20.7)):
        p.sound(t,lambda a:a.water(.0,1.18,.27,801,n=152,foam=.38),
                (.57,.41,.35,.60)[i%4])
        p.sound(t+.58,lambda a:a.water(.0,.49,.24,1450,n=31,foam=.38),.37)
    return p

def hollow():
    p=Place(19.1,322)
    p.bed(115,427,[(2,.34,1.2),(5,.29,2)],.093)
    p.bed(567,825,[(1,.32,1.7),(4,.17,2.1)],.057)
    p.bed(1280,2610,[(3,.27,0),(4,.15,2.1)],.024)
    return p

def hearth():
    p=Place(16.9,390)
    p.bed(176,590,[(2,.21,1.7),(6,.13,2)],.054)
    p.bed(762,2861,[(3,.15,0),(4,.14,.7),(6,.12,1.8)],.040)
    # Soft simmer around the edge, close clusters instead of pitched drips.
    for t in np.arange(.11,16.8,.41):
        p.sound(t,lambda a:a.water(.0,.61,.28,657,39,.12),.32)
    for t in (.94,2.54,4.29,7.15,7.64,8.09,12.78,14.03,15.77):
        p.sound(t,lambda a:a.grain(.001,.27,9,825,5930,.86),.35)
    return p

BEDS={'linen':(grove,'vento_no_linho'),'boats':(bank,'agua_no_pier'),
      'stones':(hollow,'ar_da_pedreira'),'broth':(hearth,'fogo_e_fervura')}

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('folder',type=Path)
    p.add_argument('records',type=Path)
    args=p.parse_args()
    data={key:fn().save(args.folder,name) for key,(fn,name) in BEDS.items()}
    args.records.write_text(json.dumps(data,indent=2)+'\n',encoding='utf8')

