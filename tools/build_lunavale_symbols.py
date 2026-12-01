"""Build Lunavale's original, direction-only TrueType fallback."""
from math import cos, pi, sin
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen


DEST = Path(__file__).resolve().parents[1] / "assets/fonts/lunavale_symbols.ttf"
DIRECTIONS = {
    0x2190: 180, 0x2191: 90, 0x2192: 0, 0x2193: -90,
    0x2194: None, 0x2195: None, 0x2196: 135, 0x2197: 45, 0x2198: -45, 0x2199: -135,
}
ARROW = [(-300, -48), (85, -48), (85, -181), (310, 0), (85, 181), (85, 48), (-300, 48)]
DOUBLE = [
    (-310, 0), (-105, -163), (-105, -48), (105, -48), (105, -163), (310, 0),
    (105, 163), (105, 48), (-105, 48), (-105, 163),
]


def outline(points, degrees):
    radians = degrees * pi / 180
    scale = 0.92 if degrees % 90 == 45 else 1.0
    return [
        (round(385 + scale * (x * cos(radians) - y * sin(radians))),
         round(330 + scale * (x * sin(radians) + y * cos(radians))))
        for x, y in points
    ]


def glyph(points):
    pen = TTGlyphPen(None)
    if points:
        pen.moveTo(points[0])
        for point in points[1:]:
            pen.lineTo(point)
        pen.closePath()
    return pen.glyph()


def main():
    characters = {code: f"direction{code:04X}" for code in DIRECTIONS}
    builder = FontBuilder(1000, isTTF=True)
    builder.setupGlyphOrder([".notdef", *characters.values()])
    builder.setupCharacterMap(characters)
    paths = {".notdef": []}
    for code, degrees in DIRECTIONS.items():
        paths[characters[code]] = outline(ARROW, degrees) if degrees is not None else (
            outline(DOUBLE, 90 if code == 0x2195 else 0)
        )
    builder.setupGlyf({name: glyph(points) for name, points in paths.items()})
    builder.setupHorizontalMetrics({
        name: (770, min((x for x, _ in points), default=0)) for name, points in paths.items()
    })
    builder.setupHorizontalHeader(ascent=760, descent=-190)
    builder.setupNameTable({
        "familyName": "Lunavale Symbols", "styleName": "Regular",
        "uniqueFontIdentifier": "LunavaleSymbols-Regular-1.0",
        "fullName": "Lunavale Symbols Regular",
        "psName": "LunavaleSymbols-Regular", "version": "Version 1.0",
        "copyright": "Original directional symbols created for Lunavale.",
    })
    builder.setupOS2(sTypoAscender=760, sTypoDescender=-190, usWinAscent=760, usWinDescent=190, fsType=0)
    builder.setupPost()
    # Keep independent generations byte-for-byte comparable.
    font = builder.font
    font.recalcTimestamp = False
    font["head"].created = font["head"].modified = 3_835_814_400
    DEST.parent.mkdir(parents=True, exist_ok=True)
    builder.save(DEST)


if __name__ == "__main__":
    main()
