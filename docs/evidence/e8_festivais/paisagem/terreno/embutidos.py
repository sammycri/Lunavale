"""Small bronze wayfinders set in weathered stone medallions."""
import numpy as np
from PIL import Image,ImageDraw
from mascaras import PAD
from pigmentos import ink

def disk(draw,x,y,heading):
    # Clipped corners leave just a little room for the inscription. Scuffed
    # copper picks up the light against a desaturated grey-green stone.
    corners=[(x-8,y-3),(x-6,y-5),(x+6,y-5),(x+8,y-3),
             (x+8,y+3),(x+6,y+5),(x-6,y+5),(x-8,y+3)]
    draw.polygon([(xx,yy+1) for xx,yy in corners],fill=ink('lime',.21))
    draw.polygon(corners,fill=ink('slate',.57))
    draw.line(corners[:4],fill=ink('lime',.82))
    draw.line(corners[4:7],fill=ink('slate',.36))
    dx,dy=heading
    def rotate(a,b):
        return round(x+(a*dx-b*dy)*1.14),round(y+(a*dy+b*dx)*.83)
    carving=[rotate(*q) for q in ((-4,-.9),(1,-.9),(0,-3.6),(4,0),(0,3.6),(.75,.75),(-4,.75))]
    draw.polygon([(xx,yy+1) for xx,yy in carving],fill=ink('slate',.21))
    draw.polygon(carving,fill=ink('lime',.81))
    draw.point(rotate(3,0),fill=ink('lime',.98))
    draw.point((x-6,y-2),ink('slate',.35))
    draw.point((x+6,y+2),ink('slate',.64))

def marks(tiles,area):
    img=Image.fromarray(tiles)
    draw=ImageDraw.Draw(img)
    for sign in area['inlays'].values():
        for x,y in sign['stones']:
            disk(draw,PAD+int(x),PAD+int(y),sign['direction'])
    return np.array(img)
