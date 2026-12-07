"""Margens serenas. A boat present as a small offbeat felt under the melody."""
from tessitura import Score, c

SECTIONS = (
    ("Caminho até o píer", "recorder", """
G9 | G4/1 D5/1.25 B4/0.75
D/F | A4/1.5 F#4/0.5 -/1
Em9 | B4/0.75 G4/0.75 E4/1 -/0.5
C/D | D4/1.25 G4/0.75 E4/1
G/B | B4/0.75 D5/1.5 G5/0.75
Em | E5/1.75 B4/0.75 -/0.5
Am | ^C5/1.25 A4/0.75 E4/1
As | D4/1.75 -/1.25
"""),
    ("Reflexo interrompido", "harp", """
Em9 | -/0.5 E4/1 B4/0.75 D5/0.75
G7 | F#5/0.75 D5/0.5 B4/1.5 -/0.25
Am | C5/1.5 E5/0.75 A4/0.75
C/D | G4/1.25 E4/0.75 C4/1
G6 | ^B4/0.6 D5/0.65 E5/1.25 -/0.5
D/F | A4/1.5 F#4/0.5 D4/1
C | E4/1.25 G4/0.75 D4/1
As | D4/1.5 A3/0.75 -/0.75
"""),
    ("A outra margem", "cello", """
Am | -/0.5 A3/1.5 C4/1
Em/G | B3/1.75 G3/1 -/0.25
D/F | A3/1.25 D4/0.75 E4/1
G9 | ^G4/1.75 D4/0.75 -/0.5
Gm | A#3/1.5 G3/0.75 D4/0.75
F | C4/1.5 F4/1.25 -/0.25
C/D | G4/0.75 E4/1.5 C4/0.75
As | D4/1.5 -/1.5
"""),
    ("Boia parada", "recorder", """
G/D | G4/1.25 D5/0.75 B4/1
G7 | A4/1.5 F#4/0.75 -/0.75
Em9 | E4/0.75 G4/0.75 B4/1.5
C | ^C5/1 G4/0.75 E4/1.25
G/B | B4/0.75 D5/0.75 G5/1.5
Am | E5/1.5 C5/0.75 A4/0.75
As | D5/1.25 G4/1 A4/0.75
G6 | G4/1.75 -/1.25
"""),
)
REPLIES = {
    1: ("harp", "-/1.7 D5/0.9 -/0.4"),
    4: ("cello", "G3/1 D4/1.5 -/0.5"),
    7: ("harp", "-/1.45 A4/1.55"),
    8: ("recorder", "G4/1.75 -/1.25"),
    9: ("recorder", "D5/1 -/0.25 B4/1.5 -/0.25"),
    11: ("cello", "E3/1.5 G3/1.3 -/0.2"),
    15: ("recorder", "E4/1 D4/1 -/1"),
    16: ("harp", "-/1.75 A4/0.75 E5/0.5"),
    18: ("harp", "F#4/1 A4/1.2 -/0.8"),
    20: ("recorder", "-/1 D5/1.4 -/0.6"),
    22: ("recorder", "C5/1 E5/1.5 -/0.5"),
    25: ("cello", "-/0.5 B3/1.5 -/1"),
    28: ("cello", "D4/1.6 G3/1.1 -/0.3"),
    30: ("harp", "D4/1.75 E4/0.7 -/0.55")
}
FEEL = [
    1.04, 1.008,.993,1.014,.987,.994,.993,1.052,
    1.015,.998,.989,1.023,.985,.991,1.025,1.045,
    1.058,1.026,1.013,1.046,1.008,1.039,.999,1.068,
    1.014,.995,.990,1.016,.979,.991,1.024,1.081,
]

def compose(bank):
    score = Score(bank, 82, 3, FEEL, 8317, 1.21)
    bar = 0
    for title, player, sheet in SECTIONS:
        score.entry(bar, title)
        for line in sheet.strip().splitlines():
            harmony, phrase = (part.strip() for part in line.split("|"))
            bass, left, inner, right = c(harmony)
            weight = [1.0,.86,.91,.83,1.03,.90,.84,.72][bar % 8]
            score.line(bar, phrase, player, .44 * weight, -.12)
            if bar in REPLIES:
                instrument, answer = REPLIES[bar]
                score.line(bar, answer, instrument, .25, .23)
            if bar < 16 or bar >= 24:
                score.hit(bar, 0, "harp", bass, 2.48, .33, -.16)
                if bar % 4 != 3:
                    score.hit(bar, .67, "harp", left, 1.5, .14, .17)
                    score.hit(bar, 1.57, "harp", inner, 1.29, .18, .30)
                if bar in (2, 4, 6, 10, 12, 14, 24, 27, 29):
                    score.hit(bar, 2.32, "harp", right, 1.11, .14, .23)
            else:
                score.hit(bar, 0, "piano", bass, 2.61, .26, -.15)
                if bar % 3 != 2:
                    score.group(bar, 1.05, "piano", [left, inner, right], 1.83, .14, .11, roll=.09)
            if bar == 31:
                score.hit(bar, 2.35, "harp", "D4", .85, .12, .28)
            bar += 1
    return score
