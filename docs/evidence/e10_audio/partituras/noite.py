"""Luzes acesas. A night variation with space between the houses."""
from tessitura import Score, c

SECTIONS = (
    ("Pela última janela", "piano", """
Bm | -/0.6 D4/1.3 A4/0.7 F#4/1.4
G7 | B4/1.7 G4/0.8 F#4/1 -/0.5
Em9 | E4/1.35 G4/0.65 B4/1.5 -/0.5
Bm/A | D5/1.5 A4/1.25 F#4/0.75 -/0.5
G6 | -/1 B3/1 D4/0.5 E4/1.5
F#m | F#4/1.75 E4/0.75 C#4/1.25 -/0.25
Gm | G4/1.45 A#4/0.75 D5/1.1 -/0.7
As | A4/2.3 E4/1 -/0.7
"""),
    ("A rua fica quieta", "brecorder", """
G7 | B3/1.5 D4/0.75 F#4/1.4 -/0.35
D/F | A4/1.8 F#4/0.65 D4/1.15 -/0.4
Em9 | -/0.35 E4/1.6 G4/0.8 B4/1.25
Bm | A4/1.3 F#4/1.3 D4/1 -/0.4
F#7 | C#4/1.1 E4/0.9 A#3/1.6 -/0.4
Bm | B3/1.5 F#4/1.5 A4/1
Gm | G4/1.75 F4/0.75 D4/1.25 -/0.25
As | E4/2.2 D4/1 -/0.8
"""),
    ("Ainda há luz", "piano", """
D6 | D4/1.35 A4/0.9 F#4/1.25 -/0.5
G6 | ^B4/1.6 A4/0.65 G4/1.25 -/0.5
Em9 | G4/1.35 B4/0.65 E5/1.5 -/0.5
D/F | D5/1.6 A4/0.8 E4/0.8 F#4/0.8
Bm | F#4/1 B4/1 D5/1.3 A4/0.7
Gm | A#4/1.6 G4/0.9 D4/1 -/0.5
A/C | E4/1.75 C#4/1.25 A3/1
D | D4/2.2 -/1.8
""")
)
DISTANT = {
    1: ("brecorder", "-/2.25 D4/1.25 -/0.5"),
    3: ("harp", "-/1.6 F#4/0.8 B4/1.2 -/0.4"),
    5: ("cello", "F#3/1.35 C#3/1.85 -/0.8"),
    7: ("brecorder", "-/1.95 D4/1.55 -/0.5"),
    8: ("piano", "G3/1.4 -/0.85 D4/0.7 B3/1.05"),
    10: ("piano", "-/1 E3/1.6 G3/0.9 -/0.5"),
    13: ("harp", "-/1.25 F#4/1.15 D4/0.9 -/0.7"),
    15: ("piano", "-/1.75 A3/1.25 E4/1"),
    17: ("brecorder", "G4/1.65 -/0.6 E4/1.35 -/0.4"),
    19: ("harp", "D4/1.3 A3/0.9 F#3/1.2 -/0.6"),
    21: ("cello", "G3/1.3 A#3/0.9 D4/1.4 -/0.4"),
    22: ("brecorder", "-/1.6 G3/1.65 -/0.75"),
}
FEEL = [
    1.039,1.017,.997,1.050,1.028,1.017,1.039,1.101,
    1.004,1.011,1.016,1.034,1.022,1.002,1.047,1.109,
    1.029,1.008,.988,1.047,1.008,1.041,1.057,1.133
]

def compose(bank):
    score = Score(bank, 75, 4, FEEL, 1976, 1.12)
    bar = 0
    for title, player, page in SECTIONS:
        score.entry(bar, title)
        for line in page.strip().splitlines():
            harmony, phrase = (part.strip() for part in line.split("|"))
            bass, left, inner, right = c(harmony)
            articulation = [1.0,.88,.92,.75,.95,.91,.84,.69][bar % 8]
            score.line(bar, phrase, player, .48 * articulation, .04)
            if bar in DISTANT:
                instrument, answer = DISTANT[bar]
                score.line(bar, answer, instrument, .23, -.22)
            if bar in (0,3,4,6,8,9,12,14,16,18,19,20,23):
                score.hit(bar, .02, "piano", bass, 3.11 if bar != 23 else 1.98, .29, -.14)
            if bar in (2,5,7,11,13,17,21,22):
                score.hit(bar, .31, "cello", bass, 2.35, .20, -.16)
            if bar < 8 and bar != 7:
                score.group(bar, 1.75 if bar % 2 == 0 else 1.08, "piano", [left, inner], 1.83, .17, -.12, roll=.095)
            elif 8 <= bar < 16 and bar not in (10, 15):
                score.hit(bar, 1.38, "harp", left, 1.46, .18, .29)
                score.hit(bar, 2.81, "harp", right, 1.27, .14, .25)
            elif bar in (16,18,19,20,22):
                score.group(bar, 1.57, "piano", [left, inner, right], 1.72, .15, -.1, roll=.05)
            bar += 1
    return score
