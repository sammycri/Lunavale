"""Mina da Aurora. The first pitch is reflected into a second chamber."""
from tessitura import Score, c, midi

SECTIONS = (
    ("O último degrau", "cello", """
Dm | D3/1.75 -/2.25
F/D | -/0.5 A3/1.25 F3/1.75 -/0.5
Bb | D4/1.75 C4/0.75 A#3/1 -/0.5
Am/D | -/2.5 A3/1.5
Dm | F3/2 D3/1.5 -/0.5
C/D | C4/1.5 E4/0.5 G4/1.5 -/0.5
Gm | A#3/1.25 G3/1 D4/1.25 -/0.5
As | -/1 E4/2.25 -/0.75
"""),
    ("Dois ecos na pedra", "piano", """
F/D | -/0.75 D4/1 A4/0.75 F4/1.5
Dm | E4/1.5 F4/0.5 C4/1.5 -/0.5
Bb | ^D4/2 A#3/1.25 -/0.75
C/D | E4/1.25 G4/0.75 C5/1.25 -/0.75
Gm | A#4/1.5 D5/0.5 G4/1.25 -/0.75
F/D | A4/1.75 C5/0.5 F4/1.25 -/0.5
Em | G4/2 -/2
As | A4/1.5 E4/1.5 -/1
"""),
    ("A luz vem de cima", "harp", """
Dm | D4/1.25 A4/0.75 F4/1.5 -/0.5
F/D | -/1 C5/1.25 A4/0.75 F4/1
D9 | ^F#4/1.75 A4/0.5 E4/1.25 -/0.5
Bb | D4/2.25 A#3/1.25 -/0.5
Gm | G4/1.5 D4/1.25 A#3/1.25
C/D | E4/1.5 G4/0.5 C5/1.25 -/0.75
As | A4/1.5 G4/0.75 E4/0.75 -/1
Dm | -/0.75 D4/1.35 -/1.90
"""),
)
ANSWERS = {
    0: ("piano", "-/1.75 A3/0.59 -/1.66"),
    2: ("harp", "-/1.45 F4/1.1 -/1.45"),
    4: ("piano", "-/1.75 A3/1.25 -/1"),
    6: ("harp", "-/2 D5/0.64 -/1.36"),
    8: ("cello", "D3/2.6 -/1.4"),
    10: ("cello", "A#2/1.65 F3/1.45 -/0.9"),
    11: ("harp", "-/2.75 G4/0.75 -/0.5"),
    13: ("cello", "F3/1.73 D3/1.77 -/0.5"),
    15: ("cello", "E3/1.5 A3/1.5 -/1"),
    17: ("cello", "D3/2 -/2"),
    18: ("piano", "-/1 A3/2 -/1"),
    20: ("cello", "A#2/2 D3/1.22 -/0.78"),
    22: ("cello", "E3/1.5 D3/1.5 -/1")
}
FEEL = [
    1.04, .997, 1.027, 1.100, .989, 1.018, 1.048, 1.129,
    1.018, .986, 1.038, .981, 1.015, 1.017, 1.092, 1.099,
    .972, 1.010, .992, 1.072, 1.016, 1.015, 1.077, 1.115
]

def compose(bank):
    score = Score(bank, 72, 4, FEEL, 2171, 1.48)
    bar = 0
    for title, player, page in SECTIONS:
        score.entry(bar, title)
        for line in page.strip().splitlines():
            harmony, phrase = (part.strip() for part in line.split("|"))
            bass, support, center, color = c(harmony)
            shape = [1.0,.79,.91,.73,.96,.85,.81,.69][bar % 8]
            score.line(bar, phrase, player, .49 * shape, -.08 if player == "cello" else .11)
            if bar not in (3, 7, 14, 23):
                score.hit(bar, 0, "piano", bass, 2.91, .24, -.19)
            if bar in ANSWERS:
                instrument, answer = ANSWERS[bar]
                score.line(bar, answer, instrument, .24, -.25)
            if bar in (0, 3, 6, 9, 11, 13, 16, 19, 21):
                score.hit(bar, 2.34, "harp", support, 1.02, .18, .31)
            if bar in (2, 5, 10, 12, 17, 18, 20, 22):
                score.group(bar, 1.63, "piano", [center, color], 1.54, .17, -.21, roll=.1)
            if bar in (1, 6, 11, 17, 21):
                score.hit(bar, 2.7, "stone", midi(center) + 12, .83, .092, .33)
            bar += 1
    return score
