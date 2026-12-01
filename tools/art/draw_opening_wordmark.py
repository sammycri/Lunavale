"""Hand-lettered title in its native pixel grid."""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter


OUTPUT = Path(__file__).resolve().parents[2] / "assets/art/opening/valley_wordmark.png"
SIZE = (185, 44)
# First L is a taller initial; the last L is a small capital.
OUTLINES = {
    "L": [(0,1),(3,1),(4,0),(14,0),(12,2),(10,3),(10,22),(17,22),
          (20,21),(23,16),(23,24),(22,25),(0,25),(0,24),(4,22),(4,3),(0,2)],
    "U": [(0,0),(11,0),(10,1),(8,2),(8,14),(9,16),(11,17),(14,17),
          (16,15),(16,2),(13,1),(13,0),(20,0),(20,1),(18,2),(18,15),
          (17,17),(15,19),(12,20),(8,20),(5,19),(3,17),(2,15),(2,2),(0,1)],
    "N": [(0,0),(7,0),(16,13),(16,2),(13,1),(13,0),(21,0),(21,1),
          (19,2),(19,20),(16,20),(4,4),(4,17),(7,19),(7,20),(0,20),
          (0,19),(2,17),(2,3),(0,1)],
    "A": [(0,19),(3,17),(11,0),(14,0),(21,17),(24,19),(24,20),(12,20),
          (12,19),(15,18),(13,14),(7,14),(5,18),(8,19),(8,20),(0,20)],
    "V": [(0,0),(12,0),(12,1),(9,2),(14,14),(19,2),(16,1),(16,0),
          (24,0),(24,1),(22,2),(13,20),(10,20),(3,2),(0,1)],
    "l": [(0,0),(12,0),(12,1),(9,2),(9,17),(15,17),(19,12),(19,19),
          (18,20),(0,20),(0,19),(3,17),(3,2),(0,1)],
    "E": [(0,0),(19,0),(19,6),(18,6),(15,2),(9,2),(9,8),(14,8),
          (16,5),(17,5),(17,13),(16,13),(14,11),(9,11),(9,18),(16,18),
          (21,12),(21,20),(0,20),(0,19),(3,17),(3,2),(0,1)],
}


def shifted(mask, dx, dy):
    moved = Image.new("L", SIZE)
    moved.paste(mask, (dx, dy))
    return moved


def main():
    mask = Image.new("L", SIZE)
    draw = ImageDraw.Draw(mask)
    for char, x in zip("LUNAVAlE", (4, 29, 51, 71, 93, 114, 139, 159)):
        y = 8 if char == "L" else 13
        draw.polygon([(x + u, y + v) for u, v in OUTLINES[char]], fill=255)
        if char == "A":
            draw.polygon([(x + 8, y + 11), (x + 10, y + 6), (x + 12, y + 11)], fill=0)
    draw.line([(13,9),(17,5),(21,5),(26,1)], fill=255)
    draw.polygon([(16,6),(12,5),(10,2),(13,2),(16,4)], fill=255)
    draw.polygon([(20,5),(21,2),(27,0),(25,3),(23,4)], fill=255)
    panel = Image.new("RGBA", SIZE)
    def paint(stencil, color):
        panel.paste(color, (0, 0, *SIZE), stencil)
    rim = mask.filter(ImageFilter.MaxFilter(3))
    edge = rim.filter(ImageFilter.MaxFilter(3))
    paint(shifted(edge, 1, 3), "#192936")
    paint(edge, "#243333")
    paint(shifted(rim, 1, 2), "#784936")
    paint(shifted(rim, 0, 1), "#a26942")
    paint(rim, "#644136")
    for y in range(SIZE[1]):
        tint = "#fff6d1" if y < 15 else "#ffe4a5" if y < 23 else "#f5ce84" if y < 29 else "#e6b76f"
        row = Image.new("L", SIZE)
        row.paste(mask.crop((0, y, SIZE[0], y+1)), (0, y))
        paint(row, tint)
    paint(ImageChops.subtract(mask, shifted(mask, 1, 1)), "#fff9d7")
    paint(ImageChops.subtract(mask, shifted(mask, 0, -1)), "#cc955f")
    panel.crop(panel.getbbox()).save(OUTPUT)


if __name__ == "__main__":
    main()
