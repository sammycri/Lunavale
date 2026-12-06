"""Hand-set clusters for the short meadow layer. They are deliberately
asymmetric so different stamps carry the eye through a patch."""
from functools import lru_cache
from PIL import Image
from pigmentos import ink

BRUSH=[
["....5.....4",
 "..5.4...54.",
 "4.4.3.54...",
 ".43.234...3",
 "..3212..34.",
 "..112123...",
 "....111...."],
[".......54..",
 ".5....54..4",
 ".42..43.43.",
 "..42.3242..",
 "4..19221...",
 ".4221..1...",
 "..11111...."],
["........4....",
 "...54..43....",
 ".4..4..2..54.",
 "4.32.....431.",
 "..122..34....",
 "....11211...."],
[".....5....",
 ".4..43.5..",
 "..4.2..4.3",
 "..12.334..",
 "..1122....",
 ".....11..."],
["5...54....",
 "43.43....4",
 ".2...5..54",
 ".11.43..3.",
 "...121.21."],
["....54......",
 "4...32....54",
 "43..1....432",
 ".31...44...1",
 ".....4322..."],
[".55...54.....",
 "442..432..42.",
 ".21...11....4",
 "....44...4432",
 "....321..11.."],
["..4..5.....54.",
 ".4..4.2...432.",
 "34.112..34..14",
 "11......2..41.",
 "....333...211."],
["....54..",
 ".5.43..4",
 ".42.4.42",
 "..3231..",
 ".1121..."],
[".....5...",
 ".5..4...4",
 "43.34.42.",
 "1222.21..",
 "....112.."],
]
BRUSH[1]=[row.replace('9','3') for row in BRUSH[1]]

@lru_cache(650)
def stamp(value,which,flip):
    src=BRUSH[which]
    w=max(map(len,src));h=len(src)
    level=value/16
    levels=[0,-.205,-.115,.014,.147,.291]
    pix=bytearray(w*h)
    mask=bytearray(w*h)
    for y,row in enumerate(src):
        for x,char in enumerate(row):
            if char.isdigit():
                where=(w-1-x if flip else x)+w*y
                pix[where]=ink('leaf',level+levels[int(char)])
                mask[where]=255
    return Image.frombytes('L',(w,h),bytes(pix)),Image.frombytes('L',(w,h),bytes(mask))

def cluster(img,x,y,value,which,flip):
    glyph,alpha=stamp(value,which,flip)
    img.paste(glyph,(x-glyph.width//2,y-glyph.height//2),alpha)

def pollen(draw,x,y,t):
    draw.line((x,y,x+1,y+1),ink('grass',t-.21))
    draw.line((x-1,y-1,x,y-1),ink('leaf',.83))
    draw.point((x,y-2),ink('leaf',.95))
