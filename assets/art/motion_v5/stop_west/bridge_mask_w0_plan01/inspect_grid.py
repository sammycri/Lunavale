"""Literal pixel-coordinate reference only; no game-art or mask authoring."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
font=ImageFont.truetype('C:/Windows/Fonts/consola.ttf',14)
for name,path in [('W0','assets/art/motion_v3/hero/walk/left/00.png'),('idle','assets/art/motion_v3/hero/idle/left/00.png')]:
    source=Image.open(ROOT/path).convert('RGBA');x0,x1,y0,y1=16,46,2,47;cell=20
    board=Image.new('RGB',((x1-x0+1)*cell+60,(y1-y0+1)*cell+65),'#e5deca');d=ImageDraw.Draw(board)
    d.text((5,3),name+' — literal source coordinates, no registration applied',font=font,fill='#252c29')
    for x in range(x0,x1+1):
        d.text((48+(x-x0)*cell,25),str(x),font=font,fill='#252c29')
    for y in range(y0,y1+1):
        d.text((8,49+(y-y0)*cell),str(y),font=font,fill='#252c29')
        for x in range(x0,x1+1):
            p=source.getpixel((x,y));px=48+(x-x0)*cell;py=48+(y-y0)*cell
            if p[3]:d.rectangle((px,py,px+cell-1,py+cell-1),fill=p[:3])
            d.rectangle((px,py,px+cell-1,py+cell-1),outline='#989d8c')
    board.save(HERE/f'{name}_literal_coordinate_grid.png')
print('Two literal reference grids saved; sources untouched')
