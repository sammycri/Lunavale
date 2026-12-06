"""A última concha. A waltz for an extra chair at the table.
The two-bar space in the piano line is finally taken by the cello."""
from tessitura import Score,c,midi

A=[
 ('D9','D4/1.5 A4/0.5 F#4'),('D/F','E4/2 ~D4'),
 ('G7','B3/1.5 D4/0.5 G4'),('A7','E4/2 -'),
 ('Bm','^F#4/1.5 A4/0.5 D5'),('Bm/A','B4/2 A4'),
 ('G6','G4/1.5 F#4/0.5 E4'),('As','D4 C#4 -'),
]
B=[
 ('G','B4/2 G4'), ('D/F','A4/1.5 F#4/0.5 D4'),
 ('Em','^G4/2 B4'),('A7','C#5/2 ~E4'),
 ('F#7','A#4/1.5 B4/0.5 C#5'), ('Bm','^D5/2 F#4'),
 ('Gm','G4/1.5 A#4/0.5 D5'), ('D/A','C#5/2 ~A4'),
]
C=[
 ('Bm','D4/2 -'),('G6','-/1 B3 D4'),
 ('Em','E4/1.5 G4/0.5 -'),('A7','-/1 E4 C#4'),
 ('D/F','D4/1.5 F#4/0.5 A4'),('G','B4/2 D5'),
 ('Em/G','^E5/1.5 D5/0.5 B4'),('A7','C#5/2 -'),
]
TAIL=[
 ('D','D4/1.5 A4/0.5 F#4'),('D/F','E4/2 ~D4'),
 ('G','B3/1.5 D4/0.5 G4'),('Gm','A#3/1.5 D4/0.5 G4'),
 ('D/A','A4/1.5 F#4/0.5 D4'),('Em/G','G4/1.5 E4/0.5 B3'),
 ('A7','C#4/1.5 E4/0.5 A3'),('D6','D4/2 -'),
]
SCORE=A+B+C+TAIL

def broth(bank):
    feel=[1.02,.99,.995,1.046,.986,.975,.994,1.076,
          .988,.980,.973,1.035,1.008,1.026,1.081,1.06,
          1.07,1.043,1.042,1.062,1.008,.984,.989,1.078,
          1.029,.998,1.016,1.060,.999,1.015,1.040,1.101]
    m=Score(bank,84,3,feel,832,1.12)
    for i,label in [(0,'Contar as canecas'),(8,'Quem serve fica de pé'),
                    (16,'Um lugar vago'),(24,'Puxar o banco')]:m.entry(i,label)
    for i,(ch,line) in enumerate(SCORE):
        lo,left,inner,top=c(ch)
        second=8<=i<16
        aside=16<=i<24
        last=i>=24
        phrase=[1.0,.86,.96,.79,1.06,.96,.92,.82][i%8]
        if i<8:
            m.line(i,line,'piano',.56*phrase,.12)
            if i in (1,3,5,7):
                reply={1:'-/1 A3/2',3:'-/1 A3 C#4',5:'-/1 D4/2',7:'-/1 E4/2'}[i]
                m.line(i,reply,'clarinet',.19,-.23)
        elif second:
            m.line(i,line,'clarinet',.35*phrase,-.12)
            m.line(i,['D4/2 B3','A3/3','B3/2 G3','A3/2 -',
                      'C#4/2 A#3','B3/3','A#3/2 G3','F#3/2 E3'][i-8],
                      'cello',.19,.22)
        elif aside:
            m.line(i,line,'cello' if i in (17,19,20,21,22,23) else 'piano',
                   .39*phrase,-.10,octave=-1 if i in (20,21,22,23) else 0)
            if i in (17,19):m.hit(i,0,'rim',midi(inner)+12,1.19,.094,.29)
            if i in (16,18):m.hit(i,2,'cello',left,.86,.19,-.19)
            if i==23:m.line(i,'-/2 E4/0.5 F#4/0.5','clarinet',.22,.20)
        else:
            m.line(i,line,'piano',.45*phrase,.13)
            counter=['A3/2 F#3','D3/2 A3','G3/2 B3','A#3/2 G3',
                     'F#3/1.5 A3/0.5 D4','B3/2 G3','A3/2 E3','F#3/1.5 D3/1.5']
            m.line(i,counter[i-24],'cello',.24,-.18)
        # An asymmetric waltz: bass, chord delayed by a breath, then a
        # soft upper note. When Joana sits there is space on beat three.
        m.hit(i,0,'piano',lo,2.39,.37 if second or last else .295,-.12)
        if not aside:
            m.group(i,1.065 if i%2==0 else 1.01,'piano',[left,inner],1.23,.12,.08,roll=.030)
        elif i<20:
            m.hit(i,1.04,'harp',left,1.47,.14,.28)
        else:
            m.group(i,1.045,'piano',[inner,top],1.4,.16,.13)
        if i not in (3,7,16,18,23,27,31):
            m.hit(i,2.015,'harp' if second or aside else 'piano',top,.84,.14,.31)
        if second and i in (8,10,12,14):
            m.hit(i,0,'pizz',lo,1.2,.19,-.18)
        if i in (0,5,10,15,26,30):
            m.hit(i,2.02,'rim',midi(inner)+12,.66,.056,.28)
        if i==31:
            m.hit(i,2.54,'harp','A3',.76,.13,-.14)
    return m

