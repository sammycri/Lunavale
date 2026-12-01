"""Render a geometry diagram, not sprite artwork or a generated-frame edit."""
from pathlib import Path
import json
from PIL import Image, ImageDraw

ROOT=Path(__file__).parent
plan=json.loads((ROOT/'plan.json').read_text('utf-8'))
image=Image.new('RGB',(1020,620),'#20332d')
draw=ImageDraw.Draw(image)
scale=4
for column,name in enumerate(['south','north']):
    data=plan['views'][name]
    ox,oy=38+column*510,80
    def point(p):return (round(ox+p[0]*scale),round(oy+p[1]*scale))
    def line(a,b,fill,width=1):draw.line([point(a),point(b)],fill=fill,width=width*scale)
    def polygon(points,fill):draw.polygon([point(p) for p in points],fill=fill)
    draw.text((ox,18),'S / frontal' if name=='south' else 'N / costas, abertura pela direita',fill='#e4d3a8')
    draw.text((ox,38),'DIAGRAMA, sem arte aprovada',fill='#e4d3a8')
    for x in range(0,97,8):line((x,0),(x,112),'#294038')
    for y in range(0,113,8):line((0,y),(96,y),'#294038')
    line((0,72),(96,72),'#9a9b75')
    tool=data['tool'];primary=data['contact_primary_hand']
    def toolpoint(p):return [primary[a]+p[a]-tool['grip_primary'][a] for a in (0,1)]
    def tool_all():
        if name=='south':
            line(toolpoint((24,8)),toolpoint((24,69)),'#bd8a4e',2)
            polygon([toolpoint(p) for p in [(13,65),(34,65),(35,69),(31,74),(17,74),(12,69)]],'#788c8f')
        else:
            line(toolpoint((5,43)),toolpoint((28,20)),'#bd8a4e',2)
            polygon([toolpoint(p) for p in [(10,10),(30,10),(34,14),(31,19),(15,19),(9,15)]],'#788c8f')
    tool_all()
    joints=data['joints']
    polygon([joints[s] for s in ['LEFT SHOULDER','RIGHT SHOULDER','RIGHT HIP','LEFT HIP']],'#1e5151')
    hx,hy=joints['HEAD']
    draw.ellipse([point((hx-11,hy-12)),point((hx+11,hy+12))],fill='#624127',outline='#a6834f',width=2)
    for side in ['LEFT','RIGHT']:
        for a,b in [('SHOULDER','ELBOW'),('ELBOW','ARM'),('HIP','KNEE'),('KNEE','LEG')]:
            line(joints[side+' '+a],joints[side+' '+b],'#66a08a' if a in ['SHOULDER','ELBOW'] else '#8b5b34',2)
        foot=joints[side+' LEG'];line((foot[0]-2,foot[1]),(foot[0]+2,foot[1]),'#d5b363',2)
    if name=='south':
        line(toolpoint((24,24)),toolpoint((24,69)),'#bd8a4e',2)
        polygon([toolpoint(p) for p in [(13,65),(34,65),(35,69),(31,74),(17,74),(12,69)]],'#788c8f')
    for key in ['contact_primary_hand','contact_secondary_hand']:
        x,y=data[key];draw.rectangle([point((x-2,y-2)),point((x+2,y+2))],fill='#fdb77d',outline='#190a07',width=2)
    q=data['work_point_native'];qx,qy=point(q)
    draw.ellipse((qx-9,qy-9,qx+9,qy+9),outline='#f1db7e',width=2)
    draw.text((qx+12,qy-10),'Q25',fill='#f1db7e')
    draw.text((ox,550),'Canvas96x112 / pivot48,72 / densidade56->47',fill='#e4d3a8')
    draw.text((ox,572),'Grips e aresta rigidos; pernas sem translacao',fill='#e4d3a8')
image.save(ROOT/'contact_diagram.png')
print('Saved geometry diagram; no source sprite or production pixels changed')
