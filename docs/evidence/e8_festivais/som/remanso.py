"""Vento de través. Pull the sheet, coast, then recover the pulse.
Two broad beats per bar and a shorter second phrase that anticipates the crest."""
from tessitura import Score, c, midi

A=[
 ('G6','G4/1.5 D5/0.5 B4/1.5 ~A4/0.5'),
 ('C','G4/0.5 E4/0.5 G4 ^C5/1.5 B4/0.5'),
 ('G/B','^D5/1.5 B4/0.5 A4/0.5 G4/0.5 D4'),
 ('D','F#4/1.5 A4/0.5 -/1.5 ~D4/0.5'),
 ('Em','^E4 G4/0.5 B4/1.5 G4/0.5 A4/0.5'),
 ('C7','G4/0.5 E4/0.5 C5/1.5 B4/0.5 A4'),
 ('Am','A4/1.5 C5/0.5 E5 D5/0.5 C5/0.5'),
 ('D7','A4/1.5 F#4/0.5 -/2'),
]
B=[
 ('C','-/0.5 E5/1.5 D5 C5/0.5 G4/0.5'),
 ('G/B','B4/2 G4/0.5 A4/0.5 B4'),
 ('Am','-/0.5 C5/1.5 B4/0.5 G4/0.5 E4'),
 ('D7','F#4 A4 ^D5/1.5 ~C5/0.5'),
 ('G','B4/0.5 D5/0.5 ^G5/1.5 F#5/0.5 E5'),
 ('B7','D#5/1.5 F#5/0.5 B4/1.5 ~D#5/0.5'),
 ('Em','^E5/1.5 D5/0.5 B4/0.5 A4/0.5 G4'),
 ('D7','A4/1.5 F#4/0.5 D4 -'),
]
C=[
 ('Em9','B3/2 F#4 E4'), ('Bm','D4/2.5 -/1.5'),
 ('C7','E4/1.5 G4/0.5 B4/1.5 A4/0.5'), ('G/B','G4/2 -/2'),
 ('C','G4/1.5 A4/0.5 C5 B4'), ('Am','A4/1.5 C5/0.5 E5/1.5 C5/0.5'),
 ('Ds','D5/2 A4/1.5 G4/0.5'), ('D','F#4/2 -/1.5 D4/0.5'),
]
SCORE=A+B+C+A[:4]+[
 ('Em','^E4 G4/0.5 B4/1.5 D5/0.5 E5/0.5'),
 ('C','^G5/1.5 E5/0.5 D5/0.5 C5/0.5 B4'),
 ('D7','A4/1.5 D5/0.5 C5/0.5 A4/0.5 F#4'),
 ('G6','G4/2 -/2'),
]

def boats(bank):
    feel=[1.,.986,.973,1.00, .981,.972,.965,1.016,
          .974,.969,.971,1.006, .963,.967,.976,1.04,
          1.059,1.062,1.043,1.054, 1.026,1.003,.995,1.01,
          .987,.975,.975,1.003, .971,.964,.981,1.039]
    m=Score(bank,116,4,feel,1059,.77)
    for i,name in [(0,'Puxar a escota'),(8,'Vento de través'),(16,'Entre duas rajadas'),(24,'Até o cais')]:
        m.entry(i,name)
    for i,(ch,line) in enumerate(SCORE):
        lo,n1,n2,n3=c(ch)
        lull=16<=i<21
        full=i in range(8,16) or i>=24
        inst='gaita' if i<8 or i>=24 else 'fiddle' if i<16 else 'clarinet'
        level={'gaita':.38,'fiddle':.37,'clarinet':.39}[inst]
        m.line(i,line,inst,level*[1,.90,.96,.82,1.06,.93,1.0,.86][i%8],.1)
        if i in (3,7,27,31):
            line={3:'-/2 A4/0.5 F#4/0.5 D5/1',7:'-/2 D5/0.5 C5/0.5 A4/1',
                  27:'-/2 A4/0.5 F#4/0.5 D5/1',31:'-/2 B4/0.5 A4/0.5 D4/1'}[i]
            m.line(i,line,'strum',.34,-.26)
        if 8<=i<16:
            m.line(i,['G4/1.5 E4/0.5 -/2','G4/2 -/2','A4/2 -/2','D4/2 F#4/2',
                      'G4/2 B4/2','F#4/2 D#4/2','E4/2 G4/2','F#4/2 -/2'][i-8],
                      'gaita',.15,-.17)
        if i>=24:
            shadow=['-/1 B4/0.5 D5/1.5 G5','E5/1.5 D5/0.5 C5/2',
                    'B4/2 G4/2','A4/2 -/2','-/2 G4/1.5 B4/0.5',
                    'C5/2 G4/2','A4/2 F#4/2','D5/2 -/2']
            m.line(i,shadow[i-24],'fiddle',.135,-.23)
        # Weight on the first beat, the upstroke a little earlier on each crest.
        m.hit(i,0,'bass',lo,1.63 if lull else 1.21,.43,-.04)
        if i%4!=3 or full:
            fifth=midi(lo)+7 if '/' not in ch else midi(n1)
            m.hit(i,2.02 if i%2==0 else 1.54,'bass',fifth,1.04,.32,.04)
        if i in (2,5,8,10,13,23,26,28,29):
            m.hit(i,3.53,'bass',midi(lo)+12,.38,.24,-.03)
        if lull:
            m.hit(i,.51,'strum',n1,2.25,.19,-.25)
            m.hit(i,1.02,'strum',n2,2.32,.19,-.21)
            m.hit(i,2.58,'strum',n3,1.22,.18,-.13)
            if i%2==1:m.hit(i,3.49,'harp',midi(n2)+12,.68,.13,.30)
        else:
            m.group(i,.51 if i%2==0 else 1.02,'strum',[n1,n2],.57,.21,-.26,roll=.016)
            if i%4!=3:m.hit(i,1.56,'strum',n3,.36,.18,-.12)
            if i!=31:m.group(i,2.55 if i%2==0 else 3.,'strum',[n3,n2,n1],.51,.16,-.20)
        if not lull and i!=31:
            m.hit(i,.01,'cajon',0,.35,.31,.05)
            m.hit(i,2.04,'drum',0,.26,.18,-.26)
            m.hit(i,1.02,'bongo',0,.24,.105,.37)
            if i%4!=3:m.hit(i,3.03,'bongo',0,.18,.102,.29)
            for pos in ([.53,1.51,2.54,3.53] if full else [1.52,3.52]):
                m.hit(i,pos,'shake',0,.082,.047 if pos>3 else .034,-.4)
            if i in (3,11,23,30):m.hit(i,3.75,'drum',0,.17,.077,-.18)
    return m

