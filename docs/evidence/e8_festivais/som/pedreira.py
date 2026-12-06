"""A pedra rachada. Three steps, two knocks. In the last stanza
the mallets leave the circle and the winds finish the sentence."""
from tessitura import Score,c,midi

A=[
 ('Dm','^D4/1.5 A4/0.5 F4 - D4'),
 ('C/D','E4 G4/2 ~C4/1.5 ~D4/0.5'),
 ('G/D','G4/1.5 F4/0.5 D4 ^B3/2'),
 ('Dm','D4/3 -/2'),
 ('F/D','^D4/1.5 A4/0.5 C5 A4/1.5 ~G4/0.5'),
 ('C','G4 E4 C4 ^E4/2'),
 ('G','D4/1.5 B3/0.5 D4 G4 A4'),
 ('Dm','F4/2 D4 -/2'),
]
B=[
 ('Bb','F4/2 D4 A4/1.5 G4/0.5'),
 ('F','^A4 C5/2 A4/2'), ('C','G4/1.5 E4/0.5 C4 G4/2'),
 ('G','B4/2 A4 G4 -'),
 ('Bb','^D5/1.5 C5/0.5 A#4 F4/2'),
 ('F','A4/1.5 F4/0.5 C5 A4 G4'),
 ('C/D','G4/2 E4 C5/2'),
 ('Dm','A4/2 F4 D4 -'),
]
REST=[
 ('Dm','-/1 D4/2 -/2'), ('G/D','-/3 B3 D4'),
 ('C/D','G4/2 -/1 E4/2'), ('Dm','-/2 F4 D4/2'),
 ('G','D4 G4/2 -/2'), ('Ds','A4/2 G4 -/2'),
]
TAIL=[
 ('Dm','D4/1.5 A4/0.5 F4 - D4'),
 ('C/D','E4/1.5 G4/0.5 C5 G4/2'),
 ('G/D','^B4/1.5 A4/0.5 G4 D4/2'),
 ('Dm','F4/2 D4 -/2'),
 ('G/D','G4/1.5 F4/0.5 D4 B3/2'),
 ('D6','F#4/2 D4 -/2'),
]
SCORE=A+B+REST+TAIL

def stones(bank):
    feel=[1.019,.986,.983,1.053,.997,.973,.981,1.037,
          1.021,1.005,.975,1.032,.987,.974,.995,1.067,
          1.074,1.061,1.059,1.051,1.018,1.026,
          .991,.983,.982,1.014,1.034,1.065]
    m=Score(bank,116,5,feel,937,1.45)
    for i,label in [(0,'Chamada na rocha'),(8,'A roda responde'),(16,'Há lugar para uma pausa'),
                    (22,'Outra voz')]: m.entry(i,label)
    for i,(ch,line) in enumerate(SCORE):
        lo,one,two,three=c(ch)
        air=8<=i<16
        rest=16<=i<22
        tail=i>=22
        phrase=[1.,.89,.96,.84,1.05,.96,1.,.81][i%8]
        if i<8:
            m.line(i,line,'bala',.54*phrase,.12)
            m.line(i,['-/3 A3 D4','-/3 G3/2','-/3 B3/2','-/3 A3/1.5 D4/0.5',
                      '-/3 F3/2','-/3 G3/2','-/3 B3/2','-/3 D4/2'][i],'clarinet',.24,-.22)
        elif air:
            m.line(i,line,'clarinet',.41*phrase,-.12)
            m.line(i,['A#3/3 -/2','C4/3 A3/2','G3/3 -/2','G3/3 D4/2',
                      'A#3/3 D4/2','F4/2 C4 A3/2','E4/2 D4 C4/2','D4/3 -/2'][i-8],
                      'cello',.22,.23)
        elif rest:
            m.line(i,line,'stone',.38,-.12)
            if i in (16,18,20):m.hit(i,3.02,'bala',two,1.45,.25,.36)
            if i==21:m.line(i,'-/3 A3 C4','clarinet',.26,.17)
        else:
            m.line(i,line,'clarinet',.36*phrase,-.1)
            m.line(i,['A3/2 F3 D3/2','G3/2 C4 E4/2','G4/2 D4 B3/2',
                      'A3/2 F3 D3/2','B3/3 G3/2','A3/2 F#3 D3/2'][i-22],
                      'cello',.21,.15)
        # Two sides of the ring. The second answer is absent during the rests.
        if not rest:
            m.hit(i,0,'pizz',lo,2.26,.36,-.045)
            m.hit(i,3.01,'marimba',one,1.28,.28,-.22)
            if i%2==1:m.hit(i,1.03,'stone',two,.78,.20,.31)
            else:m.hit(i,2.04,'stone',three,.81,.16,.33)
            if air or tail:
                m.hit(i,1.52,'bala',two,.68,.22,.24)
                if i not in (15,25,27):m.hit(i,4.01,'bala',three,.68,.22,.22)
            if i not in (3,7,15,25,27):
                m.hit(i,0,'log',0,.56,.085,-.27)
                m.hit(i,3.02,'drum',0,.41,.105,.19)
                if i%2==0:m.hit(i,4.53,'log',0,.18,.045,-.25)
        else:
            m.hit(i,0,'marimba',lo,2.7,.28,-.08)
            if i in (16,17,20,21):m.hit(i,1.54,'stone',one,.84,.16,.25)
            if i%2==0:m.hit(i,2.05,'log',0,.29,.032,.1)
    return m

