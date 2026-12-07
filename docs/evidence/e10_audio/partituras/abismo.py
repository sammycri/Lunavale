"""Sob a Aurora. Sustained harmony with room for combat cues."""
from tessitura import Score, c, midi

SECTIONS = (
    ("Onde a luz se perde", "cello", """
Dm | D3/2 -/2
F/D | -/0.6 F3/1.8 A3/1.0 -/0.6
Gm | G3/1.9 D4/1.5 -/0.6
C/D | E3/2.3 -/1.7
Bb | F3/1.65 D3/1.45 -/0.9
Am/D | -/1.6 C4/1.8 -/0.6
F/D | A3/2 F3/1.3 -/0.7
As | E3/2.45 -/1.55
"""),
    ("Fundo de água", "piano", """
Dm | D4/1.4 A4/0.85 F4/1.4 -/0.35
Gm | A#3/1.75 -/0.45 D4/1.6 -/0.20
Bb | -/0.6 F4/1.4 D4/1.2 -/0.8
C/D | E4/1.5 -/2.5
Am/D | C4/2.25 E4/1.5 -/0.25
F/D | -/0.65 F4/1.4 C5/0.7 A4/1.25
Gm | G4/1.6 A#4/0.5 D5/1.5 -/0.4
Dm | F4/1.4 D4/1.45 -/1.15
"""),
    ("Uma abertura estreita", "harp", """
Dm | -/1.1 D4/1.2 A4/0.8 -/0.9
Bb | A#4/1.7 F4/0.9 D4/1.4
Em/G | E4/1 G4/1.3 B4/1.4 -/0.3
D9 | F#4/1 A4/0.65 E4/1.35 -/1
Gm | G4/1.25 F4/1.25 D4/1.25 -/0.25
F/D | A3/1.25 F4/1.2 E4/1.05 -/0.5
As | E4/1.7 A3/1.1 -/1.2
Dm | -/2 D4/1.1 -/0.9
"""),
)
GHOSTS = {
    1: ("D3", "-/1.9 A4/0.5 -/1.6"),
    3: ("D3", "-/3.1 D4/0.8 -/0.1"),
    5: ("D3", "E4/1.3 -/2.7"),
    7: ("D3", "-/2.5 G4/0.9 -/0.6"),
    9: ("G3", "-/1.85 D5/0.7 -/1.45"),
    11: ("D3", "-/1.15 E5/0.52 -/2.33"),
    13: ("D3", "-/2.7 F5/0.8 -/0.5"),
    15: ("D3", "-/2.3 D5/0.75 -/0.95"),
    17: ("A#2", "-/2.05 F5/0.53 -/1.42"),
    19: ("D3", "-/1.2 F#5/0.75 -/2.05"),
    21: ("D3", "-/2.15 D5/0.64 -/1.21")
}
FEEL = [
    1.061,1.034,.992,1.109,1.011,1.024,1.046,1.073,
    .998,1.022,1.013,1.102,1.031,.995,1.015,1.079,
    1.053,.998,1.041,1.007,1.046,1.020,1.058,1.129,
]

def compose(bank):
    score = Score(bank, 66, 4, FEEL, 6208, 1.78)
    bar = 0
    for title, player, page in SECTIONS:
        score.entry(bar, title)
        for line in page.strip().splitlines():
            harmony, phrase = (part.strip() for part in line.split("|"))
            bass, left, inner, bright = c(harmony)
            weight = [1.0,.84,.92,.67,.95,.85,.77,.67][bar % 8]
            score.line(bar, phrase, player, .44 * weight, .07)
            if bar % 2 == 0:
                score.hit(bar, 0, "piano", bass, 3.23, .30, -.09)
            if bar in GHOSTS:
                pedal, answer = GHOSTS[bar]
                score.hit(bar, .33 if bar % 4 == 3 else .91, "cello", pedal, 2.63, .18, -.19)
                score.line(bar, answer, "harp", .15, .30, delay=.035)
            if bar in (0, 6, 10, 14, 16, 18, 20):
                score.group(bar, 1.42, "piano", [left, inner], 1.87, .145, -.28, roll=.09)
            if bar in (2, 5, 10, 14, 20):
                score.hit(bar, 2.97, "stone", midi(bright) + 12, .89, .10, .34)
            bar += 1
    return score
