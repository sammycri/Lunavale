"""Avesso da folha. 6/8, a duet between someone hanging a newly
printed cloth and the person watching from the far side."""
from tessitura import Score, c, midi

# The fold follows A, B, D. Its reply runs D, B, A on the opposite side.
A=[
 ('D6','^D4/2 A4 F#4/2 ~E4'), ('G9','D4/3 -/3'),
 ('D/F','^A4 B4 D5 C#5/2 A4'), ('G6','B4/3 -/2 ~D4'),
 ('Bm','F#4/2 A4 B4/2 D5'), ('G7','^D5 B4 A4 G4/2 ~F#4'),
 ('Em','E4 G4 B4 ^A4/2 G4'),('As','E4/3 -/3'),
]
B=[
 ('G6','B4/2 A4 G4/2 D5'),('D/F','^C#5/3 A4/2 F#4'),
 ('Em','G4/2 E4 B4/2 D5'),('A7','C#5/3 -/2 ~A4'),
 ('Bm','^B4/2 F#4 D5/3'),('G6','^E5/2 D5 B4/2 A4'),
 ('Em/G','G4 B4 A4 G4/2 ~F#4'),('A','E4/2 C#4 E4/2 -'),
]
C=[
 ('G/D','D5/3 B4/2 A4'),('D','F#4/3 -/3'),
 ('G/D','D5 B4 A4 G4/2 F#4'),('D6','B4/2 F#4 D4/3'),
 ('D7','F#4/2 A4 C5/2 A4'),('G','B4/3 G4/2 ~D4'),
 ('Gm','A#4/2 A4 G4/2 E4'),('D/A','F#4/2 E4 D4/3'),
]
TAIL=[('Em','E4/2 F#4 G4/2 B4'),('As','A4/2 G4 E4/2 ~A3'),
      ('D9','D4/4 -/2'),('D6','-/3 ~F#4 ~E4 ~A3')]
SCORE = A+B+C + A[:4] + [
 ('Bm','F#4/2 A4 B4/2 ~C#5'), ('G7','^D5/2 B4 A4/2 F#4'),
 ('D/F','A4 B4 D5 ^F#5/3'), ('G6','^E5/2 D5 B4/2 -'),
]+TAIL

def linen(bank):
    feel=[1.02,.992,.984,1.017, .997,.989,.98,1.042,
          .990,.975,.97,1.024, .982,.969,.978,1.061,
          1.045,1.027,1.019,1.045, 1.02,.996,1.076,1.081,
          .998,.989,.974,1.019, .992,.978,.971,1.022,
          1.039,1.062,1.081,1.002]
    m=Score(bank,214,6,feel,713,1.06)
    for bar,label in [(0,"O primeiro galho"),(8,"Alguém segura a outra ponta"),
                      (16,"Do outro lado"),(24,"Desdobrar"),(32,"Dois pregadores")]:
        m.entry(bar,label)
    for i,(ch,line) in enumerate(SCORE):
        lo,l,mid,h=c(ch)
        fold=16<=i<=23
        returning=24<=i<=31
        shape=[.86,.78,.94,.88,1.0,.91,.96,.79][i%8]
        flute= .42*shape
        if fold:
            m.line(i,line,'kalimba',.53*shape,-.19)
            if i<22:
                replies=['-/3 D4/3','A3/3 F#3/3','-/3 B3/3','A3/6',
                         '-/3 C4/3','D4/3 G3/3']
                m.line(i,replies[i-16],'clarinet',.25,.19)
            else:
                m.line(i,'A#3/3 -/3' if i==22 else '-/3 A3/3','clarinet',.23,.19)
        elif i<8 or returning or i>=32:
            m.line(i,line,'recorder',flute,.16)
            if i in (1,3,7,25,27,31):
                reply={1:'-/3 ~D5 ~B4 ~A4',3:'-/3 G4 B4 D5',
                       7:'-/3 A4 ~G4 ~E4',25:'-/3 ~D5 ~B4 ~A4',
                       27:'-/3 ~D5 ~B4 ~A4',31:'-/3 B4 G4 D5'}[i]
                m.line(i,reply,'kalimba',.46,-.30)
            if returning:
                counters=['-/3 A3/3','B3/3 -/3','F#3/3 A3/3','G3/3 B3/3',
                          'D4/3 F#4/3','G4/2 F#4 D4/3','F#4/3 A4/3','G4/3 ~D4/3']
                m.line(i,counters[i-24],'clarinet',.17,-.27)
        else:
            m.line(i,line,'kalimba',.58,-.23)
            counter=['D4/3 G4/3','F#4/3 -/3','E4/2 F#4 G4/3','A4/3 -/3',
                     'F#4/2 D4 A4/3','G4/3 B4/3','B4/2 G4 E4/3','C#4/3 -/3']
            m.line(i,counter[i-8],'recorder',.28,.18)
        m.hit(i,0,'pizz' if not fold else 'harp',lo,2.72,.42,-.04)
        if i%2==0 and i<33:
            m.hit(i,3.08,'harp',l,2.4,.20,-.15)
            m.hit(i,4.08,'harp',mid,1.76,.18,-.27)
        else:
            m.hit(i,1.03,'harp',mid,1.89,.17,-.1)
            m.hit(i,2.06,'harp',h,2.51,.14,.25)
        if i in (2,6,11,13,19,25,26,29,31):
            m.hit(i,5.03,'harp',l,1.16,.17,.32)
        if 4<=i<16 or returning:
            m.hit(i,3.02,'shake',0,.21,.037,-.46)
            if i%3==1:m.hit(i,5,'shake',0,.17,.025,.37)
        if not fold and i in (0,5,26,28,32,34):
            m.hit(i,1.99,'kalimba',midi(h)+12,2.64,.13,-.33)
    return m

