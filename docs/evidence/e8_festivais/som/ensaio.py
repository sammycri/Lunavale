"""Original festival score rehearsal. All synthesis/mixing happens offline.
All names and pitches here belong to the new composition; the note samples
are independent CC0 instruments. Never reads the SNES recording.
"""
from __future__ import annotations
from pathlib import Path
from functools import lru_cache
import argparse, hashlib, json, math, re, subprocess
import numpy as np
import soundfile as sf
from scipy import signal
SR=32000
ROOT=Path(__file__).resolve().parent
SCALE=dict(C=0,D=2,E=4,F=5,G=7,A=9,B=11)
DRUMS={'claves','drum','shake'}
LOWPASS={'harp':7700,'brecorder':5700,'recorder':4900,'claves':2600,'shake':6100,
         'gaita':4200,'kalimba':5800,'bala':5600,'piano':6500,'strum':5800}
TAIL={'harp':0.36,'brecorder':0.085,'recorder':0.095,'claves':0.07,'gaita':0.09,'piano':0.34}
AIR={'brecorder','recorder','gaita','ocarina'}

def midi(name):
    return SCALE[name[0]]+12*(int(name[-1])+1)+(1 if '#' in name else 0)

def hz(key):
    return 440*2**((key-69)/12)

def tune(mono,rate,key):
    # Correct measured intonation of the source, keeping vibrato intact.
    n=min(len(mono),int(rate*0.70))
    x=mono[:n]*np.hanning(n)
    size=rate*4
    spectrum=np.abs(np.fft.rfft(x,size))
    f=np.fft.rfftfreq(size,1/rate)
    cents=np.arange(-40,41)
    grid=hz(key)*2**(cents/1200)
    votes=sum(np.interp(grid*q,f,spectrum)/q for q in range(1,6))
    return key+cents[np.argmax(votes)]/100.

class Bank:
    def __init__(self,folder):
        self.folder=folder
        self.notes={}
        self.used={}
        self.meta=json.loads((folder/'notes.json').read_text())
        for row in self.meta['notes']:
            if 'sha256' not in row:continue
            name=row['inst']
            # The VCSL source calls middle C "C3".
            pitch=None if row['symbol']=='*' else midi(row['symbol'])+12
            self.notes.setdefault(name,[]).append((pitch,row))
    @lru_cache(maxsize=64)
    def wave(self,name,key):
        _,entry=min(self.notes[name],key=lambda x:(abs(x[0]-key),x[0]) if key else (0,0))
        f=self.folder/entry['local']
        if hashlib.sha256(f.read_bytes()).hexdigest()!=entry['sha256']:
            raise ValueError('Sample hash mismatch '+str(f))
        x,rate=sf.read(f,always_2d=True)
        x=x[:round(4.0*rate)].mean(axis=1)
        pitch=tune(x,rate,_) if key else 0
        if np.max(abs(x))<=1e-7: raise ValueError(f)
        trim=max(0,np.argmax(abs(x)>np.max(abs(x))*.020)-round(.008*rate))
        x=x[trim:]
        # Normalize at note scale, retaining the natural attack and decay.
        x=signal.sosfilt(signal.butter(2,40,fs=rate,btype='highpass',output='sos'),x)
        x=signal.sosfilt(signal.butter(2,LOWPASS.get(name,7100),fs=rate,output='sos'),x)
        body=x[:round(.22*rate)]
        gain=max(0.10*max(abs(x)),float(np.sqrt(np.mean(body**2))))
        self.used[entry['local']]=entry
        return x/gain,rate,pitch
    def part(self,name,key,duration,velocity):
        x,rate,freq=self.wave(name,key)
        speed=(rate/SR)*2**((key-freq)/12) if key else rate/SR
        release=TAIL.get(name,.17)
        limit=min(round((duration+release)*SR),int((len(x)-1)/speed))
        t=np.arange(limit)/SR
        buf=np.interp(np.arange(limit)*speed,np.arange(len(x)),x)
        tail=0.5+0.5*np.cos(np.pi*np.clip((t-duration)/release,0,1))
        kick=np.minimum(1,t/.0035)
        if name in AIR:
            # Longer notes settle at their end, as a player spends their breath.
            tail*=.93+.14*np.sin(np.pi*np.clip(t/duration,0,1))-.11*t/max(duration,0.3)
        return buf*(velocity*tail*kick)
    def receipt(self):
        d=dict(self.meta)
        d['notes']=sorted(self.used.values(),key=lambda r:r['local'])
        return d

class Music:
    def __init__(self,bank,bpm,meters,feel,seed,room=0.95):
        self.bank=bank
        self.bpm=bpm
        self.meters=meters
        self.rng=np.random.default_rng(seed)
        self.beat=60./bpm*np.array(feel)
        self.bars=np.r_[0,np.cumsum(meters*self.beat)]
        self.sound=np.zeros((round(SR*self.bars[-1]),2))
        self.room=room
        self.count=0
    def play(self,bar,pos,inst,note,length,velocity,pan=0,delay=0,swing=0):
        key=midi(note) if isinstance(note,str) else note
        buf=self.bank.part(inst,key,length*self.beat[bar],velocity)
        start=round((self.bars[bar]+self.beat[bar]*pos+delay)*SR)
        start%=len(self.sound)
        angle=.25*np.pi*(1+pan)
        pair=buf[:,None]*[math.cos(angle),math.sin(angle)]
        split=min(len(buf),len(self.sound)-start)
        self.sound[start:start+split]+=pair[:split]
        if split<len(buf):self.sound[:len(buf)-split]+=pair[split:]
        self.count+=1
    def voice(self,bar,line,inst,level,pan):
        p=0.
        tokens=line.split()
        # Uneven breath and phrase shape are specified at composition time.
        for count,token in enumerate(tokens):
            note,dur=token.split('/')
            length=float(dur)
            if note!='-':
                loud=level*(1.02 if count==0 else .91 if p%1 else .98)
                loud*=.93 if count==len(tokens)-1 else 1.
                delay=[.017,.003,.014,-.008,.011,.004][count%6]
                gate=length*(.82 if count==len(tokens)-1 else .89)
                if inst not in AIR:gate*=1.16
                self.play(bar,p,inst,note,gate,loud,pan,delay)
            p+=length
        assert abs(p-self.meters)<1e-5,(bar,p,self.meters)
    def finish(self):
        # Stereo room applied as a periodic convolution, allowing decays from
        # the last line to flow into the first. No runtime reverb bus required.
        t=np.arange(round(SR*self.room))/SR
        mono=self.sound.mean(axis=1)
        for ch in (0,1):
            v=self.rng.standard_normal(len(t))
            v=signal.sosfilt(signal.butter(2,(130,4450),btype='bandpass',fs=SR,output='sos'),v)
            v*=np.exp(-6.9*t/self.room)*np.minimum(1,t/.048)
            v[:round(.025*SR)]=0
            v*=.115/np.linalg.norm(v)
            for delay,level in [(.025+.004*ch,.090),(.046-.006*ch,.057),(.077+.009*ch,.040)]:
                v[round(SR*delay)]+=level
            wet=signal.fftconvolve(mono,v)
            self.sound[:,ch]+=wet[:len(mono)]
            rest=wet[len(mono):]
            self.sound[:len(rest),ch]+=rest
        return self.sound

POST=[
 # chord (bass, then inner voices), melody with beat lengths. A footstep, a
 # short answer, then a gap for the stamp. B hands the melody to the harp.
 ('D3 A3 F#4 E4','D4/1.5 A4/0.5 F#4/1 -/1'),
 ('G2 D4 B3 F#4','E4/0.5 D4/0.5 B3/1 D4/1.5 E4/0.5'),
 ('B2 F#3 D4 A3','F#4/1.5 B4/0.5 A4/0.5 F#4/1.5'),
 ('A2 E4 G3 C#4','E4/2.5 -/1 A3/0.5'),
 ('F#2 D4 A3 E4','D4/1.5 A4/0.5 D5/1 C#5/0.5 A4/0.5'),
 ('G2 B3 D4 F#4','B4/1.5 A4/0.5 F#4/1.5 E4/0.5'),
 ('E3 G3 B3 D4','E4/1 G4/0.5 B4/0.5 A4/1.5 G4/0.5'),
 ('A2 E4 G3 C#4','E4/2 C#4/1 -/1'),
 ('B2 F#3 D4 A3','-/0.5 D5/1 F#5/0.5 B4/1.5 A4/0.5'),
 ('G2 D3 F#3 B3','G4/1 B4/0.5 D5/0.5 E5/1 -/1'),
 ('E3 B3 G3 D4','-/0.5 B4/0.5 A4/1 G4/1.5 B4/0.5'),
 ('A2 G3 E4 C#4','A4/1.5 E4/0.5 F#4/1 -/1'),
 # The return addresses the same figure to another person. The last
 # response lands on a lower note and leaves room for the paper to fold.
 ('D3 A3 F#4 E4','-/1 D4/1 A4/0.5 F#4/1.5'),
 ('G2 B3 D4 A3','G4/1 F#4/0.5 D4/0.5 B3/1.5 D4/0.5'),
 ('F#2 A3 D4 B3','A3/1 D4/0.5 F#4/0.5 B4/1.5 A4/0.5'),
 ('B2 F#3 D4 A3','F#4/2.5 -/1 D4/0.5'),
 ('G2 D4 B3 A3','E4/1.5 B4/0.5 A4/1 F#4/0.5 E4/0.5'),
 ('E3 G3 B3 D4','G4/1.5 D4/0.5 B3/1 -/1'),
 ('A2 E3 G3 C#4','A3/1.5 E4/0.5 C#4/1.5 E4/0.5'),
 ('D3 A3 F#4 E4','D4/2.5 -/1.5')]

def post(bank):
    feel=[1,.99,.975,1.035, .97,.98,.98,1.05, 1.00,.98,.975,1.04,
          1.01,.99,.98,1.04, .985,.995,1.015,1.065]
    m=Music(bank,86,4,feel,471)
    shape=[.81,.87,.93,.72,.91,1,.92,.73,.87,.96,.9,.81,.76,.87,.94,.83,.90,.78,.74,.68]
    for i,(notes,line) in enumerate(POST):
        lo,n1,n2,n3=notes.split()
        bridge=8<=i<=11
        # A gently uneven bass locates the beat, never four identical attacks.
        level=.52 if bridge else .60
        m.play(i,0,'harp',lo,2.26,level,-.20)
        if i%4 in (0,2):
            m.play(i,.54,'harp',n1,1.77,.29,-.25)
            m.play(i,2.07,'harp',n2,1.31,.33,-.12)
            if i!=18: m.play(i,3.49,'harp',n3,.62,.20,.21)
        elif i%4==1:
            m.play(i,1.03,'harp',n2,1.36,.27,-.21)
            m.play(i,1.52,'harp',n1,1.65,.22,-.14)
            m.play(i,2.99,'harp',n3,.86,.23,.14)
        else:
            m.play(i,1.51,'harp',n1,1.51,.27,-.18)
            m.play(i,1.565,'harp',n2,1.62,.26,-.08)
            if i==19: m.play(i,3.50,'harp','A3',1.10,.18,.18)
        if not bridge and 2<=i<=16:
            m.play(i,1.035,'claves',0,.22,.051,-.38)
            if i%4!=3:m.play(i,3.005,'claves',0,.19,.041,-.30)
        m.voice(i,line,'harp' if bridge else 'brecorder',
                (.75 if bridge else .51)*shape[i],.14)
        if bridge:
            reply=['-/2 B3/1.5 -/0.5','-/2 D4/1.5 -/0.5',
                   '-/1.5 E4/1.5 -/1','-/1 C#4/2 A3/1'][i-8]
            m.voice(i,reply,'brecorder',.19,-.1)
        elif i in (4,7,12,15,18):
            m.play(i,2.58,'marimba',n3,1.42,.15,.35)
    return m

def measure(f):
    r=subprocess.run(['ffmpeg','-hide_banner','-nostats','-i',str(f),'-af','ebur128=peak=true','-f','null','-'],
                     capture_output=True,check=True).stderr.decode(errors='replace')
    def end(pattern):return float(re.findall(pattern,r)[-1])
    return dict(lufs=end(r'\bI:\s*(-?[.\d]+) LUFS'),lra=end(r'LRA:\s*(-?[.\d]+) LU'),
                true_peak=end(r'Peak:\s*(-?[.\d]+) dBFS'))

def export(music,folder,key):
    folder.mkdir(exist_ok=True,parents=True)
    x=music.finish()
    x*=.71/np.max(np.abs(x))
    wave=folder/(key+'.wav')
    dest=folder/(key+'.ogg')
    sf.write(str(wave),x,SR,subtype='PCM_24')
    gain=-24.7-measure(wave)['lufs']
    x*=10**(gain/20)
    if np.max(np.abs(x))>=.89:raise ValueError('Excess peak level')
    sf.write(str(wave),x,SR,subtype='PCM_24')
    subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-i',str(wave),'-fflags','+bitexact',
                    '-c:a','libvorbis','-q:a','3','-flags:a','+bitexact',str(dest)],check=True)
    dec,rate=sf.read(dest,always_2d=True)
    assert rate==SR and len(dec)==len(x)
    report=dict(seconds=round(len(dec)/SR,4),bytes=dest.stat().st_size,
                notes=music.count,tempo=music.bpm,beats_per_bar=music.meters,bars=len(music.beat),
                peak_jump_seam=float(abs(dec[0]-dec[-1]).max()),
                p95_diff=float(np.percentile(abs(np.diff(dec,axis=0)),95)),
                channels=dec.shape[1],sample_rate=rate,**measure(dest))
    report['sha256']=hashlib.sha256(dest.read_bytes()).hexdigest()
    return report

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('notes',type=Path)
    p.add_argument('scratch',type=Path)
    args=p.parse_args()
    bank=Bank(args.notes)
    report=export(post(bank),args.scratch,'dois_enderecos')
    for key,data in [('ensaio',report),('origens',bank.receipt())]:
        (args.scratch/(key+'.json')).write_text(json.dumps(data,indent=2)+'\n',encoding='utf8')
    print(report)

if __name__=='__main__':
    main()
