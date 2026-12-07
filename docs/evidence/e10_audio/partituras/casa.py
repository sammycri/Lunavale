"""Sob o mesmo teto. The doorway motif at the pace of a conversation."""
from tessitura import Score, c

SECTIONS = (
    ("A mesa posta", "piano", """
D6 | D4/0.95 A4/0.8 F#4/1.25
G6 | E4/1.15 G4/0.55 B4/1.3
D/F | ^A4/1.6 F#4/1 -/0.4
Bm | F#4/1.5 D4/0.95 -/0.55
G7 | B3/0.9 D4/0.8 G4/1.3
Em9 | E4/1.35 F#4/0.9 G4/0.75
As | A4/1.7 E4/0.9 -/0.4
A/C | -/0.3 C#4/1.75 -/0.95
"""),
    ("O momento de escutar", "cello", """
Bm | D4/1.15 A3/0.85 F#3/1
G/D | B3/1.65 G3/1.1 -/0.25
D/F | A3/1.14 D4/1.27 F#4/0.59
F#m | E4/1.5 C#4/1.3 -/0.2
Em9 | B3/1.25 G3/0.75 E3/1
Gm | A#3/1.4 G3/1 D4/0.6
D/A | F#4/1.62 E4/0.65 D4/0.73
As | E4/1.9 -/1.1
"""),
    ("Recolher as xícaras", "piano", """
D9 | -/0.55 D4/0.85 A4/0.7 F#4/0.9
G/B | B4/1.5 A4/0.7 G4/0.8
Em9 | F#4/1.25 E4/0.85 B4/0.9
Bm | D5/1.8 C#5/0.4 A4/0.8
D/F | F#4/1.4 A4/0.7 E4/0.9
Gm | G4/0.95 A#4/0.7 D4/1.35
A7 | A3/0.85 E4/0.85 C#4/1.3
D6 | D4/1.5 -/1.5
""")
)
REPLIES = {
    1: ("harp", "-/1 D4/1.35 -/0.65"),
    4: ("cello", "G3/1.5 D3/1.15 -/0.35"),
    6: ("harp", "-/1.2 A3/1.5 -/0.3"),
    9: ("piano", "-/1.2 A3/1.3 -/0.5"),
    11: ("piano", "F#4/1.32 -/1.68"),
    12: ("harp", "-/1.65 B3/1.12 -/0.23"),
    14: ("harp", "D4/1.14 A4/1.3 -/0.56"),
    17: ("cello", "-/0.75 E3/1.35 B3/0.9"),
    18: ("harp", "-/1.5 E4/0.75 G4/0.75"),
    19: ("cello", "B3/1.2 F#3/1.2 -/0.6"),
    22: ("cello", "E3/1.38 A3/0.88 -/0.74"),
}
FEEL = [
    1.015, 1.007, 1.028, 1.064, .990, .988, 1.037, 1.091,
    1.035, 1.026, .997, 1.049, 1.010, 1.028, 1.004, 1.112,
    1.022, .993, .999, 1.035, .982, 1.048, 1.071, 1.127
]

def compose(bank):
    score = Score(bank, 68, 3, FEEL, 7230, .61)
    bar = 0
    for title, player, page in SECTIONS:
        score.entry(bar, title)
        for line in page.strip().splitlines():
            harmony, phrase = (part.strip() for part in line.split("|"))
            bass, left, inner, right = c(harmony)
            weight = [1.0,.9,.95,.75,.96,.84,.85,.66][bar % 8]
            score.line(bar, phrase, player, .48 * weight, .03)
            if bar in REPLIES:
                instrument, answer = REPLIES[bar]
                score.line(bar, answer, instrument, .24, -.23)
            if bar in (0,2,3,4,5,6,8,10,12,13,15,16,18,19,20,22,23):
                score.hit(bar, .06, "piano", bass, 2.26 if bar != 23 else 1.43, .27, -.16)
            if bar in (0,2,5,8,9,11,13,16,17,20,21):
                score.group(bar, 1.27, "piano", [left, inner], 1.31, .16, -.12, roll=.094)
            if bar in (3,6,10,12,15,18,22):
                score.hit(bar, 1.82, "harp", right, .89, .17, .27)
            if bar in (7,14,21):
                score.hit(bar, .48, "cello", left, 1.74, .19, -.13)
            bar += 1
    return score
