"""Small ensemble for the seasonal scores. All rendering happens in the studio.

TIMES ARE IN BEATS. Leave spaces at the ends of wind phrases and mark a lift
with ^ or a softer reply with ~. The pitches and timelines are explicit.
"""
from functools import lru_cache
import json, math
import numpy as np
from scipy import signal
import ensaio

SR=ensaio.SR
midi=ensaio.midi
AIR={'recorder','ocarina','clarinet','brecorder','gaita','fiddle','cello'}
# release, filtered top at full pressure, expressive advance for slow attacks
ART = {
 'kalimba':(.22,5300,0), 'recorder':(.088,4200,-.016), 'brecorder':(.105,4100,-.014),
 'ocarina':(.078,4900,-.014), 'clarinet':(.109,3500,-.024), 'cello':(.143,4600,-.049),
 'fiddle':(.116,4800,-.035), 'gaita':(.093,2340,-.020), 'bala':(.22,3900,0),
 'marimba':(.19,6200,-.004), 'bass':(.083,4200,-.013), 'pizz':(.098,4700,-.006),
 'piano':(.35,5900,-.005), 'strum':(.14,5750,0), 'harp':(.37,6500,0),
 'drum':(.12,3200,0), 'log':(.12,2850,0), 'bongo':(.085,4130,0),
 'cajon':(.11,3600,-.006), 'shake':(.030,4750,-.008), 'claves':(.070,2800,0),
 'stone':(.16,5200,0), 'rim':(.14,5600,0),
}

def struck(key,metal,duration):
    # Inharmonic bars, with a whisper of porous noise after the mallet.
    freq=ensaio.hz(key)
    t=np.arange(round(SR*duration))/SR
    ratios=[1.,1.009,2.265,3.787,5.548] if metal else [1.,1.016,2.643,4.96,7.21]
    partial=[1,.31,.38,.24,.19] if metal else [1.,.21,.48,.38,.17]
    times=[.22,.20,.124,.091,.052] if metal else [.15,.12,.115,.061,.028]
    y=sum(a*np.exp(-t/d)*np.sin(2*np.pi*freq*f*t) for a,d,f in zip(partial,times,ratios))
    return y*2.18*(1-np.exp(-t/.001))

class Ensemble(ensaio.Bank):
    def __init__(self,folder):
        super().__init__(folder)
        # This solo violin uses concert pitch labels. The other archives
        # label middle C as C3.
        self.notes['fiddle']=[(k-12,row) for k,row in self.notes.get('fiddle',[])]
        self.usage={}
        self.source_keys={}
    @lru_cache(maxsize=192)
    def prepare(self,name,key):
        x,rate,f0=self.wave(name,key)
        speed=rate/SR*2**((key-f0)/12) if key else rate/SR
        buf=np.interp(np.arange(int((len(x)-1)/speed))*speed,np.arange(len(x)),x)
        tone=ART[name][1]
        buf=signal.sosfilt(signal.butter(2,tone,fs=SR,output='sos'),buf)
        # Shape each mouth and bow as a source, preserving its breath.
        ref=buf[:int(SR*(.43 if name in AIR else .20))]
        gain=max(np.sqrt(np.mean(ref**2)),np.max(abs(buf))*.14)
        if name in AIR:
            # A steady musical line, with the original attack kept intact.
            gain=max(gain,np.sqrt(np.mean(buf[:SR]**2))*.87)
        buf/=gain
        self.source_keys[f'{name} {key}']=round(float(f0),2)
        return buf
    def part(self,name,key,duration,velocity):
        release=ART[name][0]
        end=duration+release
        self.usage[name]=1+self.usage.get(name,0)
        if name in ('stone','rim'):
            src=struck(key,name=='rim',end)
        else:
            src=self.prepare(name,key)
        buf=src[:min(len(src),int(end*SR))]
        t=np.arange(len(buf))/SR
        amp=.5+.5*np.cos(np.pi*np.clip((t-duration)/release,0,1))
        amp*=np.clip(t/.0024,0,1)
        if name in AIR:
            at=np.minimum(1,t/max(.22,duration))
            amp*=.91+.12*np.sin(np.pi*at)-.095*at
            if name in ('cello','fiddle'):
                amp*=.77+.23*np.minimum(1,t/.13)
        if len(buf) and len(buf)<end*SR-20:
            n=min(len(buf),int(.033*SR))
            amp[-n:]*=np.linspace(1,0,n)
        return buf*amp*velocity

class Score(ensaio.Music):
    def __init__(self,bank,bpm,meter,feel,seed,room):
        super().__init__(bank,bpm,meter,feel,seed,room)
        self.section=None
        self.sections=[]
        self.solo_in=None

    def finish(self):
        # Leave room for the acoustic attacks anticipated before beat one.
        # Pick a quiet cut just before that upbeat, and rotate circularly.
        src=super().finish()
        a=round(.055*SR);b=round(.12*SR)
        y=src[-b:-a]
        energy=np.convolve(np.sum(y*y,axis=1),np.ones(127),mode='valid')
        self.rotate=(b-int(np.argmin(energy))-63)
        return np.roll(src,self.rotate,axis=0)

    def entry(self,i,label):
        self.sections.append(dict(bar=i+1,start=round(self.bars[i],2),title=label))

    def hit(self,bar,pos,name,key,dur,vel,pan=0,offset=0):
        # A common player breath plus a smaller independent fluctuation.
        # The score gives the accent shape and deliberate off-beat placements.
        drift=self.rng.normal(0,.004)+.003*math.sin(bar*1.7+pos)
        if name in AIR and dur*self.beat[bar]<.18:drift-=.007
        vel*=self.rng.uniform(.962,1.038)
        self.play(bar,pos,name,key,dur,vel,pan,offset+drift+ART[name][2])

    def line(self,i,txt,name,level,pan=0,octave=0,delay=0):
        t=0
        for j,token in enumerate(txt.split()):
            if '/' in token:k,d=token.split('/');d=float(d)
            else:k=token;d=1.
            if k!='-':
                stress=1.1 if k.startswith('^') else .76 if k.startswith('~') else 1.
                k=k.lstrip('^~')
                lead=1.0 if j==0 else 0.91 if t%1 else .96
                gate=.93 if name in AIR else 1.03
                # A little air before the next bar, except on short pickups.
                if t+d==self.meters and d>=1.5:gate*=.93
                self.hit(i,t,name,midi(k)+12*octave,d*gate,stress*level*lead,pan,delay)
            t+=d
        if abs(self.meters-t)>.0001:raise ValueError((i,name,txt,t))

    def group(self,bar,pos,inst,keys,dur,vel,pan=-.10,roll=.019):
        for j,k in enumerate(keys):
            self.hit(bar,pos,inst,k,dur,vel*(1.0 if j==0 else .89),
                     pan+.09*j,roll*j)

# Open voicings. Each song uses its own positions/inversions as specified.
CHORDS = {
 'D': 'D2 A3 D4 F#4', 'D9':'D2 F#3 A3 E4', 'D/F':'F#2 A3 D4 E4',
 'D/A':'A2 A3 D4 F#4', 'D6':'D2 A3 B3 F#4',
 'D7':'D2 F#3 C4 A4','G':'G2 D3 B3 D4','G9':'G2 D3 A3 B3',
 'G6':'G2 B3 D4 E4', 'G7':'G2 D3 F#3 B3', 'G/B':'B2 G3 D4 E4',
 'G/D':'D2 G3 B3 D4','Gm':'G2 A#3 D4 E4','A':'A2 E3 A3 C#4',
 'A7':'A2 E3 G3 C#4','As':'A2 E3 G3 D4','A/C':'C#3 A3 E4 G4',
 'Bm':'B2 F#3 D4 A4','Bm/A':'A2 B3 D4 F#4','B7':'B2 F#3 A3 D#4',
 'Em':'E2 B3 D4 G4','Em/G':'G2 E3 B3 D4','Em9':'E2 G3 B3 F#4',
 'F#m':'F#2 C#3 A3 E4','F#7':'F#2 C#3 A#3 E4',
 'C':'C3 G3 E4 D4', 'C7':'C3 G3 B3 E4', 'C/D':'D2 G3 C4 E4',
 'E7':'E2 G#3 B3 D4','Am':'A2 E3 G3 C4','Am/D':'D2 A3 C4 E4',
 'Dm':'D2 A3 D4 F4','F':'F2 A3 C4 G4','F/D':'D2 F3 A3 C4',
 'Bb':'A#2 F3 A#3 D4','Ds':'D2 A3 D4 G4',
}

def c(k):
    return CHORDS[k].split()

