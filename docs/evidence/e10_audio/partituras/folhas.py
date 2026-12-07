"""Entre folhas, sometimes on a downbeat and sometimes in the space after it."""
from tessitura import Score, c

SECTIONS = (
    ("A trilha se divide", "kalimba", """
D9 | D4/2 A4/1 F#4/2 -/1
Em9 | E4/1.5 G4/1.5 B4/2 -/1
G6 | D5/2 B4/1 A4/1.5 G4/1.5
D/F | F#4/2 A4/1 E4/1.25 -/1.75
Bm | D4/1.5 F#4/1.5 B4/2.25 A4/0.75
G/D | G4/1.75 A4/1.25 D5/1.5 -/1.5
Em | E5/2.5 D5/0.5 B4/2 G4/1
As | A4/2 E4/1 D4/1.5 -/1.5
"""),
    ("Sombra de Verdelume", "recorder", """
Bm | -/1.5 F#4/1.5 D5/2 B4/1
D/A | A4/1.5 E5/1.5 D5/1.5 -/1.5
Em9 | G4/2 B4/1 F#5/2 -/1
G7 | D5/2.25 B4/2.25 G4/1.5
Gm | A#4/2.75 G4/1.75 E4/1.5
F/D | F4/2 A4/1 C5/2 -/1
C/D | E5/1.5 D5/1.5 G4/2.25 -/0.75
A | F#4/2.5 E4/1.5 C#4/1 -/1
"""),
    ("A estufa fica para trás", "harp", """
G6 | B4/1 G4/1.5 E4/0.5 D4/2.25 -/0.75
D9 | D4/1.5 A4/1.5 F#4/2 -/1
Em9 | G4/2.25 E4/1.25 B4/2.5
Bm/A | F#4/1.5 B4/1.5 D5/2 A4/1
D/F | E5/2 A4/1 D5/2 -/1
Em | E5/1.5 D5/1.5 B4/2 G4/1
Gm | ^G4/2.5 A#4/1.5 D5/2
A7 | C#5/2 G4/1 E4/2 -/1
"""),
    ("Folhas sobre os degraus", "kalimba", """
D6 | -/0.5 D4/1 A4/1.5 F#4/2 E4/1
G7 | D4/1.5 B3/1.5 D4/1 G4/2
Em9 | E4/2 F#4/1 B4/2 -/1
D | D4/3 -/3
""")
)
REPLIES = {
    1: ("marimba", "-/2 F#4/1.3 E4/1.2 -/1.5"),
    4: ("harp", "-/2.9 F#4/1.8 D4/1.3"),
    6: ("harp", "-/1.5 G4/1.5 B4/1.5 -/1.5"),
    8: ("kalimba", "B3/2.25 -/1.25 F#4/1.5 -/1"),
    10: ("kalimba", "-/2 E4/1.75 B4/1.5 -/0.75"),
    12: ("harp", "D4/2.5 A#3/1.5 G3/1.5 -/0.5"),
    15: ("kalimba", "-/1 E4/1.7 A4/1.9 -/1.4"),
    17: ("recorder", "-/1 D5/2.6 E5/1.8 -/0.6"),
    19: ("kalimba", "-/2 F#4/2 B4/1 -/1"),
    21: ("recorder", "G4/2 B4/2 -/2"),
    23: ("kalimba", "-/2.5 C#5/1 E5/1.75 -/0.75"),
    25: ("harp", "-/3.75 D5/1.25 -/1")
}
FEEL = [
    1.010, .984, .978, 1.019, .985, .985, .994, 1.031,
    1.037,1.016, 1.020,1.038,1.054,1.016,1.023,1.069,
    .994,.982,.983,1.021,.987,.986,1.016,1.064,
    1.018,1.032,1.048,1.091
]

def compose(bank):
    score = Score(bank, 153, 6, FEEL, 3260, .97)
    bar = 0
    for title, player, page in SECTIONS:
        score.entry(bar, title)
        for line in page.strip().splitlines():
            harmony, phrase = (part.strip() for part in line.split("|"))
            bass, left, inner, right = c(harmony)
            weight = [1.0,.84,.97,.76,1.01,.90,.83,.69][bar % 8]
            score.line(bar, phrase, player, .45 * weight, .12)
            if bar in REPLIES:
                instrument, answer = REPLIES[bar]
                score.line(bar, answer, instrument, .22, -.25)
            if 8 <= bar < 16:
                score.hit(bar, 0, "piano", bass, 4.56, .24, -.14)
                if bar % 2 == 0:
                    score.group(bar, 2.69, "harp", [left, inner], 2.98, .19, .25, roll=.058)
            else:
                score.hit(bar, 0, "harp", bass, 3.07, .31, -.11)
                if bar not in (7, 23, 27):
                    score.hit(bar, 1.27, "harp", left, 2.48, .18, -.25)
                    score.hit(bar, 3.06, "harp", inner, 2.28, .20, .23)
                if bar in (1, 2, 5, 16, 20, 21, 25):
                    score.hit(bar, 4.38, "kalimba", right, 1.53, .16, -.27)
                if bar in (2, 5, 7, 19, 22, 25):
                    score.hit(bar, 3.04, "log", 0, .31, .058, .31)
            bar += 1
    return score
