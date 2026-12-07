"""Praça de Lunavale. One player has the first word. The other gets the last."""
from tessitura import Score, c

SECTIONS = (
    ("Os balcões abrem", "clarinet", """
D6 | -/0.5 F#4/0.5 A4/1 D5/1.25 -/0.75
G6 | B4/1.5 ~G4/0.5 E4/1 G4/1
D/A | F#4/0.75 A4/0.25 D5/1.25 C#5/0.25 A4/1.5
As | -/0.5 G4/0.5 E4/1.25 C#4/0.75 -/1
Bm | F#4/1.75 D5/0.75 B4/1 -/0.5
E7 | G#4/1 B4/0.5 E5/1.5 D5/0.5 B4/0.5
Em/G | ^G4/1.25 B4/0.75 D5/1.5 -/0.5
A | C#5/1.5 A4/1 F#4/0.5 -/1
"""),
    ("Do outro lado do coreto", "marimba", """
G9 | -/1 B4/0.75 A4/0.25 D5/1.5 G5/0.5
D/F | F#5/1.5 E5/0.5 A4/1.5 -/0.5
Em9 | G4/0.75 B4/0.75 E5/1 D5/1.5
A7 | C#5/0.5 E5/0.75 C#5/0.75 ~A4/1.25 -/0.75
D7 | D5/1 A4/0.75 C5/1.25 ~A4/1
G6 | ^B4/0.75 D5/0.25 G5/1.25 E5/0.75 D5/1
Gm | A#4/1.5 A4/0.5 G4/1 -/1
A/C | A4/1.5 G4/0.5 E4/1 C#4/1
"""),
    ("Entre duas conversas", "harp", """
Bm | -/0.75 F#4/0.75 D4/0.5 B3/1.5 -/0.5
Bm/A | ~D4/1.5 F#4/0.5 B4/1.5 A4/0.5
G7 | G4/1 B4/0.75 D5/1.25 -/1
Em9 | B4/1.5 F#4/1.5 E4/0.5 -/0.5
F#m | A4/2 C#5/0.75 E5/1.25
G9 | D5/2 B4/1 A4/1
Em | ~G4/1.5 E4/0.5 B4/1.5 -/0.5
As | A4/2 -/1 E4/1
"""),
    ("A resposta volta pela praça", "clarinet", """
D9 | D4/1.5 A4/1.5 F#4/0.75 -/0.25
G6 | B4/1.5 A4/0.5 G4/1 ~E4/1
Bm | F#4/0.75 A4/0.25 D5/1.5 C#5/0.5 B4/1
D/F | A4/1.5 F#4/1 E4/0.5 -/1
Em9 | G4/0.5 B4/0.5 D5/1.25 E5/1.25 -/0.5
Gm | D5/1.5 A#4/0.5 G4/2
A7 | A4/1 G4/0.5 E4/0.5 C#4/1 -/1
D6 | D4/2.75 -/1.25
""")
)
ANSWERS = {
    0: ("marimba", "-/2 B4/1 -/1"),
    1: ("harp", "-/1 D4/0.75 G3/1.25 -/1"),
    3: ("marimba", "-/2.25 A4/0.75 E5/0.75 -/0.25"),
    5: ("harp", "D4/1.5 E4/0.75 B3/1.25 -/0.5"),
    7: ("marimba", "-/2.5 E5/1 -/0.5"),
    8: ("clarinet", "G4/2 -/2"),
    9: ("clarinet", "A4/3 -/1"),
    11: ("clarinet", "-/2 G4/1 E4/0.75 -/0.25"),
    13: ("clarinet", "G4/2 B4/1 -/1"),
    15: ("marimba", "-/2 C#5/0.75 A4/1.25"),
    17: ("clarinet", "D4/2 -/1 A4/1"),
    19: ("clarinet", "-/1 E4/1.5 G4/1 -/0.5"),
    21: ("marimba", "-/1 G4/0.75 B4/1.5 -/0.75"),
    23: ("clarinet", "D4/2.5 -/1.5"),
    24: ("marimba", "-/2 E5/1 -/1"),
    25: ("harp", "-/1 D4/1 G3/1 -/1"),
    27: ("marimba", "-/2.25 E5/0.75 F#5/0.75 -/0.25"),
    30: ("harp", "G3/1.5 E4/1 A3/1.5"),
    31: ("marimba", "-/1.5 F#4/1.5 -/1")
}
FEEL = [
    .999, .984, .987, 1.023, .981, .980, .985, 1.038,
    1.015, .971, .991, 1.030, .983, .978, 1.019, 1.040,
    1.053, 1.028, 1.018, 1.036, 1.004, 1.001, 1.011, 1.081,
    1.019, .989, .981, 1.023, .994, 1.017, 1.028, 1.064
]

def compose(bank):
    score = Score(bank, 104, 4, FEEL, 9021, .78)
    bar = 0
    for section, player, sheet in SECTIONS:
        score.entry(bar, section)
        for line in sheet.strip().splitlines():
            harmony, phrase = (part.strip() for part in line.split("|"))
            bass, mid, up, color = c(harmony)
            meaning = [1.0, .91, .99, .82, 1.03, .97, .87, .75][bar % 8]
            score.line(bar, phrase, player, (.40 if player == "clarinet" else .43) * meaning, -.12)
            if bar in ANSWERS:
                instrument, answer = ANSWERS[bar]
                score.line(bar, answer, instrument, .21 if player == "clarinet" else .25, .24)
            if 16 <= bar < 24:
                score.hit(bar, .05, "pizz", bass, 1.54, .19, -.16)
                score.group(bar, 1.42, "harp", [mid, up, color], 2.36, .20, .14, roll=.06)
            else:
                score.hit(bar, 0, "pizz", bass, 1.57, .27, -.11)
                if bar % 4 == 1:
                    score.hit(bar, 2.07, "pizz", mid, .99, .14, -.11)
                elif bar % 4 == 2:
                    score.hit(bar, 2.42, "pizz", bass, 1.14, .16, -.11)
                score.group(bar, 1.035, "harp", [mid, up], 1.36, .23, .18, roll=.037)
                if bar % 4 != 3:
                    score.hit(bar, 3.02, "harp", color, .89, .21, .24)
                if bar in (2, 4, 6, 10, 12, 14, 24, 26, 28, 30):
                    score.hit(bar, 2.96, "log", 0, .24, .076, -.34)
            bar += 1
    return score
