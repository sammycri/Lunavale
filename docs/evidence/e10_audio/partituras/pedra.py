"""Pedra Clara. Slow breaths against the fit and measure of the mason."""
from tessitura import Score, c, midi

SECTIONS = (
    ("Rua da pensão", "harp", """
D9 | -/0.75 D4/1 A4/1.25 F#4/1.5 -/0.5
G/D | G4/1.5 D4/0.5 B3/1 D4/1.5 -/0.5
Bm | F#4/1.75 A4/0.75 B4/1.75 F#4/0.75
Gm | G4/1.75 A#4/0.75 D5/1.75 -/0.75
F/D | C5/1 A4/1.25 F4/1.5 -/1.25
C/D | E4/1.25 G4/1.25 D5/1.5 C5/1
As | A4/1.75 E4/0.5 G4/1.5 -/1.25
D | F#4/2 D4/1.5 -/1.5
"""),
    ("Andar junto ao muro", "cello", """
Em9 | E3/1.5 B3/1.25 F#3/1.25 G3/1
G7 | D4/1.75 B3/1.25 G3/1.5 -/0.5
D/A | A3/1.5 F#3/1.5 D3/1.25 -/0.75
Bm | ^F#3/1.5 B3/1 A3/1 F#3/1.5
G/D | D4/1.5 E4/1.5 D4/1.5 -/0.5
Am/D | E4/2 C4/1.5 A3/1.5
F/D | F3/1.75 A3/0.75 C4/1.5 -/1
As | A3/1.75 E3/1.75 -/1.5
"""),
    ("Banco na subida", "clarinet", """
D6 | D4/2 A4/1 F#4/1.5 -/0.5
G6 | E4/1.25 G4/1.25 B4/1.5 -/1
Bm | ^F#4/1.5 B4/1.5 D5/1.5 A4/0.5
Em9 | G4/1.75 E4/1 F#4/1.25 -/1
Gm | G4/1.75 A#4/1.25 A4/1 D4/1
F/D | F4/2 C5/1.25 A4/1 -/0.75
A7 | A4/1.5 E4/1.25 C#4/1.25 -/1
D | D4/2.5 -/2.5
""")
)
REPLIES = {
    1: ("cello", "G3/2.25 D3/1.25 -/1.5"),
    3: ("piano", "-/1 A#3/1.75 -/2.25"),
    6: ("clarinet", "-/1.85 A4/1.25 -/1.9"),
    9: ("harp", "-/1.75 F#4/1.25 E4/1 -/1"),
    11: ("piano", "-/2.75 D4/1.4 -/0.85"),
    12: ("harp", "-/1 G4/1.75 D5/1.31 -/0.94"),
    13: ("harp", "-/1.5 G4/1.5 E4/1.5 -/0.5"),
    16: ("cello", "A3/1.5 F#3/1.5 -/2"),
    19: ("harp", "-/1 B4/1.8 D5/1.2 -/1"),
    20: ("cello", "D4/1.5 C4/1 A#3/1.5 -/1"),
    22: ("harp", "-/2.75 G4/1.25 E4/1")
}
FEEL = [
    1.021,.998,.984,1.034,.986,.995,1.008,1.082,
    1.018,1.035,1.020,.992,1.004,1.032,1.009,1.068,
    1.010,.980,.999,1.008,1.025,1.022,1.057,1.075,
]

def compose(bank):
    score = Score(bank, 108, 5, FEEL, 6244, .86)
    bar = 0
    for title, player, page in SECTIONS:
        score.entry(bar, title)
        for line in page.strip().splitlines():
            harmony, phrase = (part.strip() for part in line.split("|"))
            bass, left, inner, bright = c(harmony)
            weight = [1.0,.88,1.0,.79,.95,.88,.82,.72][bar % 8]
            score.line(bar, phrase, player, .45 * weight, -.11)
            if bar in REPLIES:
                instrument, answer = REPLIES[bar]
                score.line(bar, answer, instrument, .24, .28)
            score.hit(bar, 0, "piano", bass, 2.42 if bar % 4 == 3 else 3.6, .26, -.16)
            if bar not in (7, 15, 23):
                score.group(bar, 2.01 if bar % 3 == 1 else 1.34, "harp", [left, inner], 2.36, .20, .18, roll=.047)
            if bar in (1, 5, 8, 10, 13, 18, 21):
                score.hit(bar, 3.27, "stone", midi(bright) + 12, .89, .086, .31)
            if bar in (2, 4, 8, 12, 17, 21):
                score.hit(bar, 3.55, "pizz", bass, 1.25, .16, -.13)
            if bar == 23:
                score.hit(bar, 4.41, "harp", "A3", .83, .14, .13)
            bar += 1
    return score
