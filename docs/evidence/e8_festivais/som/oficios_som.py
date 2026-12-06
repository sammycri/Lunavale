"""Foley for the seasonal tables. All gestures modeled here are original.
No microphone is used. Each take is one material in motion, written once as
a compact PCM file. The game only plays files and never runs these models.
"""
import argparse, json, hashlib
from pathlib import Path
import numpy as np
from scipy import signal
from gestos import Take,RATE

class Foley(Take):
    def fabric(self,at,duration,level,stiff=.6,shape=0.61):
        n=int(RATE*duration)
        u=np.arange(n)/n
        lift=np.sin(np.pi*u**shape)
        fine=self.band(n,1400,7000)
        rough=self.band(n,170,1290)
        count=max(6,int(duration*37))
        press=np.interp(u,np.linspace(0,1,count),self.rng.uniform(.56,1.30,count))
        self.place(at, level*lift*press*(fine*(.18+.31*stiff)*(1-u*.28)+rough*.63))

    def taut(self,at,level,scale=1):
        # Canvas/linen tension releasing as the folded panel turns.
        self.click(at,level*.17,220,4700,.007)
        self.modes(at,(122,277,383,762),(.019,.019,.016,.009),(.71,.54,.31,.16),level,scale)

    def pin(self,at,level,scale=1):
        self.click(at,.38*level,1130,7400,.0028)
        self.modes(at,(422,715,1478,2736),(.012,.009,.009,.004),(.73,.68,.52,.19),level,scale)
        self.click(at+.014,level*.10,1600,6200,.003)

    def grain(self,at,duration,count,lo,hi,level):
        for t in sorted(self.rng.beta(1.3,2.3,count)):
            self.click(at+t*duration,level*self.rng.uniform(.26,1.),lo,hi,self.rng.uniform(.001,.0034))

    def creak(self,at,duration,level,voice=210,tilt=-.21):
        # A chain of irregular slips that slows as the surfaces separate.
        t=self.t[:int(duration*RATE)]
        f0=voice*(1+tilt*t/duration+.055*np.sin(16*np.pi*t))
        phase=np.cumsum(f0/RATE)
        phase+=.031*np.sin(2*np.pi*57*t)
        b=(.5+.5*np.cos(2*np.pi*phase))**6-.21
        env=np.sin(np.pi*(t/duration)**.64)**1.7
        env*=.53+.47*(np.cos(2*np.pi*17*t)+1)*.5
        self.place(at,level*env*(b+.13*self.band(len(t),380,3060)))

    def ripple(self,at,level,freq,decay=.019):
        # Oscillation of an air pocket in moving liquid, its frequency rises
        # as the pocket narrows. High droplets have shorter lives.
        t=self.t[:int(5.6*decay*RATE)]
        t0=t/decay
        angle=2*np.pi*freq*(t+.12*(t-decay*(1-np.exp(-t0))))
        phase=self.rng.uniform(-.25,.25)
        body=np.sin(angle+phase)+.15*np.sin(angle*1.9)
        self.place(at,level*body*np.exp(-t0)*(1-np.exp(-t/.0009)))

    def water(self,at,duration,level,tone=1100,n=47,foam=.38):
        # Small fragments form a broadband splash; only the last few remain
        # distinguishable as individual drops.
        for u in sorted(self.rng.beta(1.27,2.0,n)):
            hz=np.clip(self.rng.lognormal(np.log(tone),.49)*(1-.18*u),330,4750)
            amp=self.rng.uniform(.16,.85)*(1-.4*u)
            self.ripple(at+duration*u,level*amp,hz,min(.023,11/hz))
        count=int(RATE*duration)
        u=np.arange(count)/count
        noise=self.band(count,390,6400)+self.band(count,130,780)*.53
        self.place(at,level*foam*noise*np.sin(np.pi*u**.59))

    def edge(self,at,level,scale=1):
        self.click(at,.26*level,820,5900,.006)
        self.modes(at,(282,581,1522,2931,5182),(.019,.021,.013,.009,.007),
                   (.63,.74,.49,.30,.12),level,scale)

    def pan(self,at,level,scale=1):
        self.modes(at,(236,509,706,1316,2011),(.051,.061,.039,.023,.025),(.59,.53,.34,.38,.27),level,scale)
        self.click(at,level*.18,740,7100,.003)

def leaf(a,v):
    u=(.96,1.13)[v]
    a.rub(.001,.088*u,.41,'cloth',.66)
    a.grain(.003,.084*u,9,990,6750,.5)
    a.bend(.03*u,.17,1.34)
    a.fabric(.064,.059*u,.16,.28)
    return .144*u,-14.2,1.39

def roll(a,short):
    scale=.21 if short else 1
    a.board(.0,.44,.83)
    a.fabric(.003,.41*scale,.25,.43, .72)
    a.rub(.001,.42*scale,.19,'wood',.74)
    if not short:
        a.creak(.175,.085,.20,194)
        a.board(.462,.23,.94)
        a.creak(.608,.135,.15,167)
    a.fabric(.47*scale,.47*scale,.20,.65,.92)
    a.rub(.49*scale,.37*scale,.18,'wood',.62)
    a.board(.92*scale,.31,.85)
    return .26 if short else 1.04,-15.0,1.56

def unfold(a,v):
    scale=(1,.94,.41)[v]
    a.fabric(.0,.129*scale,.33,.76)
    a.taut(.016*scale,.37,.82)
    a.fabric(.079*scale,.343*scale,.34,.30,.67)
    a.taut(.257*scale,.33,.99)
    a.fabric(.282*scale,.151*scale,.14,.29)
    return .45*scale+.025,-13.3,1.42

def pins(a,v):
    gap=.09 if v else .164
    a.pin(0,.82,1.11)
    a.fabric(.007,gap*.72,.18)
    a.pin(gap,.77,.94)
    return gap+.093,-11.6,1.4

def sail(a,_):
    a.fabric(.0,.19,.31,.79)
    a.taut(.028,.48,1.22)
    a.fabric(.094,.136,.20,.63)
    return .252,-14.0,1.42

def launch(a,_):
    a.board(.0,.47,1.12)
    a.water(.007,.24,.31,940,n=52,foam=.43)
    a.ripple(.182,.17,1737)
    a.ripple(.240,.19,873)
    return .336,-11.7,1.49

def trim(a,v):
    s=(1,.84,1.12)[v]
    a.taut(.0,.50,1.02/s)
    a.fabric(.001,.104*s,.33,.93)
    a.pin(.056*s,.18,1.23)
    return .128*s,-15.3,1.33

def gate(a,v):
    a.board(.0,.81,1.53+.11*v)
    a.modes(.002,(625,971,1584),(.047,.034,.021),(.58,.40,.25),.42,1+.055*v)
    a.water(.048,.121,.17,1421,n=16)
    a.ripple(.122,.21,1173)
    return .224,-10.9,1.39

def ground(a,_):
    a.board(.0,.48,.83)
    a.rub(.0,.259,.19,'wood',.63)
    a.creak(.051,.118,.29,151)
    a.grain(.026,.246,44,790,5200,.48)
    a.board(.229,.43,.91)
    return .34,-12.0,1.43

def release(a,_):
    a.creak(.003,.093,.48,162,.19)
    a.rub(0,.079,.26,'wood')
    a.water(.06,.201,.27,1096,n=43)
    a.ripple(.221,.34,816)
    return .321,-12.8,1.37

def dock(a,_):
    a.board(.0,.81,1.08)
    a.creak(.017,.15,.31,169)
    a.board(.111,.32,.98)
    a.water(.054,.227,.14,823,n=39)
    a.taut(.244,.22,.70)
    return .361,-11.2,1.48

def rock(a,v):
    # Three quarry pieces, D4, A4 and F4. The split piece couples two
    # nearby resonances and a small secondary contact within its first hit.
    if v==0:
        a.modes(.0,(293.67,597,816,1579,2659),(.083,.067,.049,.031,.014),
                (.88,.41,.32,.27,.21),.86)
        a.board(.0,.20,.74)
    elif v==1:
        a.modes(.0,(440,874,1313,2275,3419),(.084,.061,.055,.032,.016),
                (.80,.41,.54,.28,.12),.80)
        a.edge(.0,.14,1.32)
    else:
        a.modes(.0,(349.23,359.10,1061,1627,2425,3786),(.091,.097,.041,.032,.017,.019),
                (.82,.40,.44,.31,.24,.09),.72)
        a.modes(.021,(350,1086,2545),(.053,.028,.014),(.34,.38,.17),.47)
        a.edge(.0,.21,1.10)
    a.click(.001,.23,860,5200,.004)
    return (.432,.410,.48)[v],(-10,-10.5,-9.8)[v],1.23

def bell(a,_):
    a.modes(.0,(292.9,581,589,871,1514,2348,3255,5381),
            (.081,.135,.12,.113,.089,.057,.036,.024),
            (.18,.66,.23,.50,.42,.29,.11,.03),.75)
    a.click(.002,.13,920,6480,.002)
    return .731,-12.0,1.19

def touch(a,_):
    a.edge(.0,.56,1.26)
    a.grain(.013,.092,12,930,5150,.22)
    return .144,-13.7,1.27

def bowl(a,_):
    a.board(.0,.53,.85)
    a.ceramic(.0,.47,.72)
    a.fabric(.014,.087,.14)
    return .245,-13.9,1.42

def pour(a,v):
    s=(1,.88,1.08)[v]
    a.water(.001,.185*s,.27,1080*s,n=47,foam=.29)
    a.ripple(.0,.36,672/s,.027)
    a.ceramic(.009,.13,.68/s)
    a.ripple(.155*s,.25,1834*s,.012)
    a.ripple(.204*s,.22,1094/s,.013)
    return .26*s,-13.8,1.57

def back(a,_):
    a.pan(.0,.41,.88)
    a.water(.007,.226,.24,698,n=38)
    a.pan(.172,.18,.88)
    a.ripple(.209,.23,772)
    return .296,-13.6,1.43

def herbs(a,v):
    a.rub(.0,.081,.23,'sugar')
    a.grain(.0,.127,16,1140,7600,.43)
    a.water(.036,.117,.097,1915-v*269,n=14,foam=.38)
    return .177,-15.2,1.58

def serve(a,v):
    a.board(.0,.62,.83)
    a.ceramic(.003,.61,.87 if v!=1 else 1.11)
    a.rub(.019,.092,.087,'wood')
    if v==2:
        # Joana takes her seat as the last bowl clears the counter.
        a.creak(.026,.118,.64,158,-.35)
        a.board(.123,.42,.69)
        a.fabric(.109,.104,.098,.41)
    return .328,-11.4,1.38

def buy(a,scene):
    # A common purse, followed by the material the merchant hands over.
    a.rub(.0,.072,.30,'cloth')
    a.coin(.047,.61,1.07)
    a.coin(.111,.23,.92)
    if scene=='boats':
        a.fabric(.141,.127,.30,.79)
        a.taut(.225,.26,1.4)
    if scene=='linen':
        a.pin(.168,.41,.83)
        a.fabric(.138,.12,.19,.64)
    if scene=='stones':
        a.edge(.183,.45,1.09)
        a.modes(.183,(579,866,1571),(.05,.031,.027),(.85,.32,.18),.31)
    if scene=='broth':
        a.ceramic(.177,.28,.82)
        a.rub(.125,.111,.19,'cloth')
    return .32,-12.6,1.43

def receive(a,scene):
    # Bring the visitor's own work home. The album closes with a soft
    # leather contact common to all five objects.
    if scene=='linen':
        a.fabric(.0,.18,.28,.69)
        a.taut(.117,.43,1.25)
        a.pin(.07,.23)
    if scene=='boats':
        a.board(.0,.56,1.4)
        a.rub(.017,.096,.17,'wood')
        a.board(.132,.30,1.06)
    if scene=='stones':
        a.edge(.0,.45,1.17)
        a.modes(.014,(295,792,1437),(.08,.039,.019),(.92,.47,.35),.40)
    if scene=='broth':
        a.ceramic(.0,.53,.89)
        a.fabric(.023,.10,.12,.51)
    a.rub(.116,.106,.17,'cloth')
    a.board(.205,.38,.77)
    return .322,-12.3,1.31

CASES=[
 ('linen_leaf', leaf,2),('linen_roll',roll,1),('linen_roll_short',lambda a,_:roll(a,1),1),
 ('linen_open',unfold,2),('linen_open_short',lambda a,_:unfold(a,2),1),
 ('linen_pin',pins,1),('linen_pin_short',lambda a,_:pins(a,1),1),
 ('boats_launch',launch,1),('boats_sail',sail,1),('boats_trim',trim,3),
 ('boats_gate',gate,2),('boats_ground',ground,1),('boats_release',release,1),('boats_dock',dock,1),
 ('stones_1',lambda a,v:rock(a,0),1),('stones_2',lambda a,v:rock(a,1),1),
 ('stones_3',lambda a,v:rock(a,2),1),('stones_bell',bell,1),('stones_touch',touch,1),
 ('broth_bowl',bowl,1),('broth_pour',pour,3),('broth_return',back,1),('broth_topping',herbs,2),
 ('broth_serve',serve,2),('broth_seat',lambda a,_:serve(a,2),1),
]
for place in ('linen','boats','stones','broth'):
    CASES.append((place+'_purchase',lambda a,v,p=place:buy(a,p),1))
    CASES.append((place+'_receive',lambda a,v,p=place:receive(a,p),1))

def build(folder,records,items=CASES):
    folder.mkdir(exist_ok=True,parents=True)
    report={}
    for event,fn,n in items:
        takes=[]
        for v in range(n):
            name=event+('_'+str(v+1) if v else '')+'.wav'
            out=folder/name
            # Stable seed when other gestures are added.
            a=Foley(int(hashlib.sha256(name.encode()).hexdigest()[:8],16))
            entry=a.print(out,*fn(a,v))
            entry.update(file=name,sha256=hashlib.sha256(out.read_bytes()).hexdigest(),bytes=out.stat().st_size)
            takes.append(entry)
        report[event]=takes
    records.write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')

if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('folder',type=Path)
    ap.add_argument('records',type=Path)
    p=ap.parse_args()
    build(p.folder,p.records)

