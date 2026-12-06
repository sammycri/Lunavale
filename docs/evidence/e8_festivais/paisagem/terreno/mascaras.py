"""Geometry for painted surfaces, in source pixels. No collision edits."""
from PIL import Image,ImageDraw
import numpy as np
import math

PAD=192
WIDTH=1600
HEIGHT=1088
SIZE=(WIDTH+PAD*2,HEIGHT+PAD*2)
WELL=(832,624)

def bezier_lane(points):
    p=np.asarray(points,dtype=float)
    if len(p)<3:return list(map(tuple,p))
    out=[p[0]]
    for i in range(len(p)-1):
        a,b,c,d=(p[k] for k in (max(0,i-1),i,i+1,min(i+2,len(p)-1)))
        # Limit control length on short porch spurs. A long, adjoining
        # thoroughfare cannot pull a bend past a doorway.
        length=np.linalg.norm(c-b)
        begin=b+(c-a)*min(1/6,length*.38/max(.01,np.linalg.norm(c-a)))
        end=c-(d-b)*min(1/6,length*.38/max(.01,np.linalg.norm(d-b)))
        for t in np.linspace(0,1,max(2,math.ceil(length/8)))[1:]:
            s=1-t
            out.append(s**3*b + 3*s*s*t*begin + 3*s*t*t*end +t**3*c)
    return list(map(tuple,out))

def coords(points):
    return [(round(x)+PAD,round(y)+PAD) for x,y in points]

def border(pt):
    x,y=pt
    if x < 1:return (-PAD-32,y)
    if x > WIDTH-1:return (WIDTH+PAD+32,y)
    if y < 1:return (x,-PAD-32)
    if y > HEIGHT-1:return (x,HEIGHT+PAD+32)
    return None

def road(draw,points,width,material,curve=True):
    p=list(points)
    if border(points[0]):p.insert(0,border(points[0]))
    if border(points[-1]):p.append(border(points[-1]))
    if curve:p=bezier_lane(p)
    xy=coords(p)
    w=round(width)
    draw.line(xy,fill=material,width=w,joint='curve')
    for x,y in xy:
        r=w/2.
        draw.ellipse((int(x-r),int(y-r),int(x+r),int(y+r)),fill=material)

def polygon(draw,points,ink):
    draw.polygon(coords(points),fill=ink)

def ellipse(draw,x,y,rx,ry,ink):
    draw.ellipse((PAD+x-rx,PAD+y-ry,PAD+x+rx,PAD+y+ry),fill=ink)

def porch(draw,x,y,dx,dy,left=0,ink=2):
    a=x+left-dx/2;b=a+dx
    polygon(draw,[(a,y-17),(b,y-17),(b,y+dy-7),(b-8,y+dy),(a+7,y+dy),(a,y+dy-8)],ink)

PORCHES={
    'nilo_shop':(148,26,0),'dora_kitchen':(144,32,-4),
    'amelia_archive':(146,29,0),'amelia_home':(145,25,1),
    'lunavale_post':(121,30,0),'community_school':(149,27,0),
    'celia_house':(164,36,15),'bento_workshop':(135,32,0),
}

def town(draw,area):
    for i,p in enumerate(area['layout']['paths']):
        points=p['points']
        if i==1:
            # Landing from Pedra Clara is (800,96), south of the trigger.
            # Begin the westward bend below the arrival pair.
            points=[[800,0],[800,74],[790,106],[747,144],[681,199],[623,311],[712,530]]
        if i==4:points=[[800,347],[804,387],[835,416],[866,442],[870,507]]
        if i==7:points=[[915,624],[957,649],[1022,686],[1096,701]]
        road(draw,points,p['width']*(1.0 if i<=2 else .97),2)
    # Goods run between the west noticeboard and Célia's harvest table.
    # A clipped forecourt leaves the planted areas at its shoulders.
    polygon(draw,[(610,542),(644,496),(708,491),(716,473),(816,473),
                  (854,493),(955,500),(980,539),(982,576),(934,595),
                  (905,618),(743,642),(712,619),(628,605)],2)
    ellipse(draw,*WELL,101,78,2)
    for door in area['portals']:
        x,y,w,h=door['trigger']
        porch(draw,x+w/2,y+h*.42,*PORCHES[door['target']])
    # Access to the two service courts from the edge of the fountain.
    road(draw,[(909,632),(929,653),(946,690)],35,2)
    road(draw,[(792,638),(783,668)],43,2)

def farm(draw,area):
    paths=area['layout']['paths']
    # Gravel cut into a stony yard under the farmhouse. The orchard has a
    # short, narrow trail. Its far end stays open where roots surface.
    road(draw,paths[0]['points'],45,7)
    road(draw,[(1043,519),(991,557),(944,634)],27,9)
    road(draw,[(1144,525),(1161,555),(1184,626)],21,7)
    road(draw,paths[3]['points'],30,7)
    road(draw,paths[4]['points'][:-1],24,9)
    road(draw,paths[5]['points'],22,9)
    polygon(draw,[(698,414),(891,413),(905,443),(875,482),(830,512),
                  (778,514),(739,491),(690,475),(676,454)],7)
    polygon(draw,[(1045,397),(1062,385),(1234,385),(1257,403),(1255,467),
                  (1241,480),(1047,479),(1032,462)],8)
    ellipse(draw,944,643,63,29,7)
    ellipse(draw,1184,629,31,23,9)

def forest(draw,area):
    paths=area['layout']['paths']
    # The paired forks circle the fig and Sol's low stone threshold.
    # The north trail crosses the centre of the arch at (800, 312).
    road(draw,paths[0]['points'],44,7)
    road(draw,paths[1]['points'],30,9)
    road(draw,[(610,578),(549,525),(571,483),(626,465)],19,9)
    road(draw,[(1025,553),(1072,622),(1030,712),(959,759),(796,753)],22,9)
    road(draw,paths[4]['points'],32,7)
    road(draw,paths[5]['points'],29,9)
    ellipse(draw,747,549,63,29,7)
    porch(draw,1061,467,92,23,ink=7)
    porch(draw,771,712,92,21,ink=7)

def lake(draw,area):
    widths=[48,34,37,35,33,25,32,32]
    for i,p in enumerate(area['layout']['paths']):
        points=p['points']
        if i==3:points=points+[[1316,508]]
        if i==5:points=points+[[673,589]]
        road(draw,points,widths[i],2)
    for d in area['portals']:
        x,y,w,h=d['trigger']
        if d['target']=='water_shrine':
            ellipse(draw,x+w/2,y+h,63,37,2)
            road(draw,[(x+w/2,y+h),(1291,502)],37,2)
        else:
            porch(draw,x+w/2,y+h/2,100,26)
    # Broader landing at the bend. The beach gives way to paving only
    # by the foot of the pier and the shuttered threshold above it.
    polygon(draw,[(715,592),(740,555),(809,556),(832,573),(848,607),
                  (881,627),(860,665),(771,663),(712,624)],2)
    ellipse(draw,1075,660,49,31,2)

def board_routes(area,region):
    routes=[]
    if region=='marsh':
        paths=area['layout']['paths']
        # Secondary boards meet the main lane under a full cross plank.
        for i in [1,2,3,5,6,4,0]:
            path=paths[i]
            points=list(path['points'])
            width=[53,29,33,31,41,31,31][i]
            if i==0:points.insert(0,[-PAD-10,544])
            if i==1:points[-1]=[455,389]
            if i==2:points[0]=[737,529]
            if i==5:points[0]=[1026,524]
            if i==6:points[0]=[1147,469]
            routes.append((points,width,i in (0,4),False))
    for x,y,w,h in area['decks']:
        routes.append(([(x,y+h/2),(x+w-1,y+h/2)],h,True,True))
    return routes

def marsh(draw,area):
    for points,width,_,pier in board_routes(area,'marsh'):
        if not pier:road(draw,points,width,3,curve=False)

def grove(draw,area):
    paths=area['layout']['paths']
    # The old craft path rises to the glass house. The medicinal beds
    # retain a narrow weeded verge with stepping stones along its edge.
    road(draw,paths[0]['points'],44,2)
    road(draw,[(804,548),(768,495),(740,432),(734,409)],25,2)
    road(draw,[(1029,621),(1054,650),(1052,690)],18,9)
    road(draw,[(641,594),(506,617),(479,604),(480,552)],29,2)
    road(draw,[(856,560),(896,543),(906,503)],41,2)
    # Honey is drawn from the south face of the hives, away from the
    # busier front door. The thin spur enters that clearing from below.
    road(draw,[(1216,639),(1211,612),(1208,580)],24,2)
    road(draw,paths[6]['points'],33,2)
    for d in area['portals']:
        if d['target']=='leaves_shrine':continue
        x,y,w,h=d['trigger']
        porch(draw,x+w*.5,y+h*.42,112,22)
    ellipse(draw,383,716,62,45,2)
    polygon(draw,[(355,709),(352,681),(410,674),(415,706)],2)
    for x,y in [(647,423),(647,466),(1016,720)]:
        polygon(draw,[(x-3,y),(x+75,y),(x+75,y+29),(x-3,y+29)],8)

def stone(draw,area):
    paths=area['layout']['paths']
    for i,path in enumerate(paths):
        points=path['points']
        if i==4:continue
        width=[57,47,46,39,49,46,39,47,45][i]
        road(draw,points,width,2)
    # A common apron under the hoist. Workshops open directly onto it.
    polygon(draw,[(440,364),(556,369),(611,390),(763,396),
                  (845,411),(933,409),(992,377),(1126,374),
                  (1193,345),(1214,361),(1162,417),(1086,463),
                  (1013,488),(925,500),(874,535),(729,533),(636,506),
                  (593,476),(482,460)],2)
    polygon(draw,[(1107,238),(1172,222),(1270,235),(1362,229),
                  (1481,233),(1499,282),(1441,330),(1325,349),
                  (1200,405),(1083,390)],2)
    # The echo well is sited on a smaller oval of pieced limestone.
    ellipse(draw,384,766,78,62,2)
    for d in area['portals']:
        if d['target'] in ['mine','echo_shrine']:continue
        x,y,w,h=d['trigger']
        porch(draw,x+w*.5,y+h*.42,116,25)
    # The stone zones in the earlier plan were broad fill rectangles.
    # The terrain itself fits the new cliff at the north of the square.
    from pedreira import SKYLINE
    polygon(draw,[(SKYLINE[0][0],-PAD),(WIDTH+PAD,-PAD)]+list(reversed(SKYLINE)),5)

def paint_map(region,area):
    # 0 meadow, 1 packed dirt, 2 paving, 3 boardwalk, 4 pebble shore,
    # 5 slate, 6 water. Mark secondary colors on top of this map later.
    marks=Image.new('L',SIZE)
    draw=ImageDraw.Draw(marks)
    if region=='town':
        town(draw,area)
    elif region=='farm':
        farm(draw,area)
    elif region=='forest':
        forest(draw,area)
    elif region=='lake':
        lake(draw,area)
    elif region=='marsh':
        marsh(draw,area)
    elif region=='stone':
        stone(draw,area)
    elif region=='grove':
        grove(draw,area)
    else:
        for p in area['layout']['paths']:
            key={'earth':1,'stone':2,'rock':5,'boardwalk':3,'sand':4}.get(p['material'],1)
            road(draw,p['points'],p['width'],key,curve=key!=3)
        for z in area['layout']['zones']:
            key={'earth':1,'stone':2,'plaza':2,'yard':1,'rock':5,'sand':4,'shrine':2}.get(z['material'])
            if key:polygon(draw,z['points'],key)
    if area['water']:
        p=[]
        for x,y in area['water']:
            p.append((x,y))
            if x==WIDTH and y<HEIGHT:p.append((WIDTH+PAD,y))
            if x==WIDTH and y==HEIGHT:
                p.pop()
                p.append((WIDTH+PAD,HEIGHT+PAD))
            if x<WIDTH and y==HEIGHT:
                p.insert(len(p)-1,(x,HEIGHT+PAD))
        polygon(draw,p,6)
    return np.array(marks)
