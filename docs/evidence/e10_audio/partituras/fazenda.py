"""Fazenda do Recomeço. A melody first played with both feet still at the door."""
from tessitura import Score, c

SECTIONS = (
    ("O primeiro passo", "piano", """
D9 | D4/1.5 A4/1 F#4/0.5 -/1
G7 | E4/1.5 ~B3/1 D4/1.5
D/F | F#4/1 A4/1.5 E4/0.5 D4/1
Bm | ~F#4/1.5 D4/1 -/1.5
G9 | D4/1.5 G4/0.5 A4/1 B4/1
Em9 | ^E5/1.5 D5/0.5 B4/1 G4/1
As | A4/2 E4/1.5 -/0.5
A/C | F#4/0.5 E4/0.5 C#4/2 -/1
"""),
    ("A janela está aberta", "recorder", """
Bm | -/0.5 F#4/1 D5/1.5 B4/1
G7 | A4/0.5 G4/1 B4/1.5 -/1
D/A | -/1 A4/1 D5/0.5 E5/1.5
G/B | D5/1.5 B4/0.5 G4/1 ~E4/1
Em/G | G4/1.5 E4/0.5 B4/1 -/1
F#7 | A#4/1 C#5/0.5 E5/1.5 C#5/1
Bm | D5/1.5 C#5/0.5 B4/1 F#4/1
As | A4/1.5 D5/0.5 E5/1.5 -/0.5
"""),
    ("A tarde nos degraus", "harp", """
D6 | -/1 D4/0.75 A4/0.75 F#4/1.5
G7 | E4/1.5 F#4/0.5 D4/1.5 -/0.5
Bm | ^F#4/1 D5/0.5 C#5/0.5 B4/1.5 A4/0.5
G9 | G4/2.5 E4/1 -/0.5
D/F | F#4/1.5 A4/0.5 E4/1.5 D4/0.5
Gm | A#3/1.5 D4/0.5 G4/1.5 -/0.5
As | A4/1.5 G4/0.5 E4/1.5 C#4/0.5
D | D4/2.5 -/1.5
""")
)

REPLIES = {
    1: ("harp", "-/2 F#4/0.5 B4/1 -/0.5"),
    3: ("recorder", "-/2 A4/1 D5/0.5 -/0.5"),
    6: ("piano", "-/2 A3/0.75 D4/0.75 G4/0.5"),
    7: ("cello", "A3/2.75 -/1.25"),
    8: ("piano", "D4/1.75 -/0.75 A3/1.5"),
    9: ("cello", "G3/2.75 -/1.25"),
    11: ("piano", "-/1 D4/0.5 E4/0.5 B3/1.5 -/0.5"),
    13: ("harp", "-/1.75 E4/1.25 A#4/0.6 -/0.4"),
    14: ("cello", "F#3/1.5 D4/1.5 -/1"),
    15: ("harp", "A3/0.75 -/1.5 G4/0.75 D4/1"),
    17: ("piano", "-/1 G3/1.5 D4/1 -/0.5"),
    18: ("recorder", "-/1.5 F#4/1.5 A4/1"),
    20: ("recorder", "^D5/2 -/2"),
    21: ("cello", "G3/1.5 F3/1 E3/1.25 -/0.25"),
    22: ("cello", "A3/1 E3/2 -/1"),
    23: ("piano", "A3/1.5 F#3/1.25 -/1.25")
}
FEEL = [
    1.02, .994, .987, 1.038, .982, .980, 1.007, 1.042,
    1.016, .985, .981, 1.012, .997, .990, .990, 1.061,
    1.035,1.031,.986,1.040,.983,1.011,1.031,1.071
]
LEAD_LEVEL = {"piano": .53, "recorder": .37, "harp": .44}
REPLY_LEVEL = {"piano": .20, "recorder": .20, "harp": .23, "cello": .24}

def compose(bank):
    score = Score(bank, 80, 4, FEEL, 4512, .91)
    bar = 0
    for title, player, text in SECTIONS:
        score.entry(bar, title)
        for line in text.strip().splitlines():
            harmony, phrase = (part.strip() for part in line.split("|"))
            bass, support, center, edge = c(harmony)
            weight = [1.0, .87, .93, .77, 1.04, .93, .83, .68][bar % 8]
            score.line(bar, phrase, player, LEAD_LEVEL[player] * weight, .09)
            if bar in REPLIES:
                instrument, answer = REPLIES[bar]
                score.line(bar, answer, instrument, REPLY_LEVEL[instrument], -.23)
            if bar not in (3, 7, 11, 15, 19, 23):
                score.hit(bar, 0, "piano", bass, 3.3, .28, -.17)
            else:
                score.hit(bar, 0, "piano", bass, 1.6, .23, -.17)
            if bar < 8:
                score.hit(bar, .53 if bar % 2 else .87, "harp", support, 2.05, .18, -.23)
                if bar not in (3, 7):
                    score.group(bar, 1.93, "harp", [center, edge], 2.05, .13, .28, roll=.07)
            elif bar < 16:
                score.group(bar, .37 if bar % 2 else .70, "piano", [support, edge], 2.45, .18, -.13, roll=.05)
                if bar in (8, 10, 12, 14):
                    score.hit(bar, 2.81, "harp", center, 1.18, .16, .30)
            elif bar != 23:
                score.group(bar, .91 if bar % 2 else .67, "piano", [support, center, edge], 2.61, .14, -.18, roll=.031)
            else:
                score.hit(bar, 3.31, "harp", "A3", .92, .13, .24)
            bar += 1
    return score
