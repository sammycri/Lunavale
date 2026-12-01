"""Draw the three Aurora residents as native-resolution directional sprites.

Coordinates are in world pixels: forward, right and height above the floor.
Each species is posed around its feet before sampling the eight camera angles.
"""

from math import cos, pi, sin
from pathlib import Path

import numpy as np
from PIL import Image, ImageColor, ImageFilter


CELL = 64
ANCHOR = (32, 45)
POSES = 16
ROOT = Path(__file__).parent
INK = (27, 25, 36)
Y, X = np.mgrid[0:CELL, 0:CELL]
FUR = "422f38 61414a 825654 a66552 bc8062 ca9b76 d9b18e"
MASK = "282c35 3b3842 504049 674a52 87595c a6726c b5877e"
CLAW = "54444a 735760 907171 aa8c86 ccac95 e0c7a5 f6deb4"
COPPER = "4d3541 724345 9a5750 bc7054 d18c61 e5a76e f9c686"
SKIN = "243840 344851 3a5c60 4a7370 6a9080 89a58a a4bd96"
FIN = "343655 49456a 555a86 6573a0 8699bc b0c7da e1e3db"
CRYSTAL = "25394e 344c68 3b6b84 4a8fa7 6ab7c0 98d8d5 c7f4de"
SLATE = "292d41 3b4053 4d5368 626c80 7e8c9b 9da9b0 bac3bc"
BRASS = "503c3f 72513f 946344 ab8152 c79d64 e7c28a f7dfa4"
CORE = "473349 693e55 8b4b60 ad6373 d18d80 eaaa91 f8d0aa"
SOIL = "352b37 4e3a41 68504d 876555 9e7b62 ba9679 d6b690"
EYE = "171728 1b1b2b 262334 302939 392d3d 463645 56404a"
RAMPS = {r: np.array([ImageColor.getrgb("#" + c) for c in r.split()], dtype=np.uint8)
         for r in (FUR, MASK, CLAW, COPPER, SKIN, FIN, CRYSTAL, SLATE, BRASS, CORE, SOIL, EYE)}


def unit(v):
    v = np.asarray(v, dtype=float)
    return v / max(np.linalg.norm(v), 1e-9)


class Sprite:
    def __init__(self, heading, roll):
        s, c = sin(heading), cos(heading)
        self.u = np.array([c, -s, 0])
        self.v = np.array([.55*s, .55*c, -.835])
        self.n = np.array([.835*s, .835*c, .55])
        # Fall onto the right flank around the belly, rather than into the feet.
        if roll:
            rot = np.array([[1,0,0],[0,cos(roll),-sin(roll)],[0,sin(roll),cos(roll)]])
            self.u, self.v, self.n = self.u @ rot, self.v @ rot, self.n @ rot
        self.light = unit(-.46*self.u - .72*self.v + .48*self.n)
        self.plane = ((X - ANCHOR[0])[..., None] * self.u
                      + (Y - ANCHOR[1])[..., None] * self.v)
        self.depth = np.full((CELL, CELL), -np.inf)
        self.rgb = np.zeros((CELL, CELL, 3), dtype=np.uint8)

    def paint(self, depth, mask, ramp, light):
        mask = mask & (depth >= self.depth)
        colors = RAMPS[ramp]
        level = np.clip(((light + .66) * 4.0).astype(int), 0, 6)
        self.rgb[mask] = colors[level[mask]] if level.ndim else colors[level]
        self.depth[mask] = depth[mask]

    def oval(self, center, size, ramp):
        """Use an ellipsoid's true depth so a snout, eye or pauldron can overlap."""
        relative = self.plane - center
        scale = 1.0 / np.square(size)
        a = np.sum(self.n**2 * scale)
        b = np.sum(relative*self.n*scale, axis=2)
        d = b*b - a*(np.sum(relative**2*scale, axis=2)-1)
        z = (np.sqrt(np.maximum(0, d)) - b)/a
        normal = (relative + z[..., None]*self.n)*scale
        intensity = np.sum(normal*self.light, axis=2)/np.maximum(np.linalg.norm(normal, axis=2), .001)
        self.paint(z, d >= 0, ramp, intensity)

    def face(self, polygon, ramp):
        pts = np.array(polygon, dtype=float)
        normal = unit(np.cross(pts[1]-pts[0], pts[2]-pts[0]))
        if normal @ self.n < 0:
            normal = -normal
        intensity = np.asarray(normal @ self.light)
        uvz = np.stack((pts @ self.u + ANCHOR[0], pts @ self.v + ANCHOR[1], pts @ self.n), axis=1)
        for i in range(1, len(pts)-1):
            a,b,c = uvz[[0,i,i+1]]
            area = (b[1]-c[1])*(a[0]-c[0]) + (c[0]-b[0])*(a[1]-c[1])
            if abs(area) < 1e-6:
                continue
            w1 = ((b[1]-c[1])*(X-c[0]) + (c[0]-b[0])*(Y-c[1]))/area
            w2 = ((c[1]-a[1])*(X-c[0]) + (a[0]-c[0])*(Y-c[1]))/area
            w3 = 1-w1-w2
            self.paint(a[2]*w1+b[2]*w2+c[2]*w3, (w1>=0)&(w2>=0)&(w3>=0), ramp, intensity)

    def taper(self, a, b, r1, r2, ramp, sides=6):
        """A faceted tapered segment. Rings can run in any direction."""
        a,b=np.array(a),np.array(b)
        axis=unit(b-a)
        h=unit(np.cross(axis, (0,1,0) if abs(axis[1]) < .85 else (1,0,0)))
        k=np.cross(axis,h)
        ring=[h*cos(i*2*pi/sides)+k*sin(i*2*pi/sides) for i in range(sides)]
        for i,v in enumerate(ring):
            w=ring[(i+1)%sides]
            self.face([a+r1*v, a+r1*w, b+r2*w, b+r2*v], ramp)
        if r2>.2:
            self.face([b+r2*v for v in ring],ramp)

    def finish(self):
        mask = np.isfinite(self.depth)
        alpha = Image.fromarray((mask*255).astype(np.uint8))
        padded = np.array(alpha.filter(ImageFilter.MaxFilter(3)))
        rgba = np.zeros((CELL, CELL, 4), dtype=np.uint8)
        rgba[:,:,:3] = INK
        rgba[mask,:3] = self.rgb[mask]
        rgba[:,:,3] = padded
        return Image.fromarray(rgba)


# Plant the feet throughout the warning. The four stride frames alternate support.
STRIDE = {1: 1, 12: .35, 2: -1, 13: -.35}
DEATH = {8: .35, 9: .74, 10: 1.0}
BREATH = {14: 1, 12: .4, 13: -.4}


def digger(g, p):
    """An ochre mole; the blunt rose nose sits between two ivory digging hands."""
    t=STRIDE.get(p,0)
    sink={3:3,4:8,5:-2,11:2,6:3,15:1,7:1}.get(p,0)+DEATH.get(p,0)*7
    thrust={3:-2,4:-3,5:5,11:3,6:1,7:-3}.get(p,0)
    z=10-sink+BREATH.get(p,0)*.85
    x=thrust
    g.oval((x-4,0,z), (12,7.7,7.4),FUR)
    g.taper((x-14,0,z-1), (x-21,2+t,z-4),3.2,.85,MASK)
    for side in [-1,1]:
        stride=t*side
        g.oval((x-9+stride*2,side*5.7,2), (5.1,2.8,2),MASK)
        g.oval((x+3,side*5.8,z+1),(6.4,3.0,4.3),FUR)
        paw_x= x+8+stride*2+({3:-3,4:-2,5:3,11:2}.get(p,0))
        paw_z=max(2,z-5+max(stride,0))
        g.oval((paw_x,side*7.4,paw_z),(5.2,3.1,3.2),MASK)
        for j in range(3):
            y=side*(5.6+2*j)
            g.taper((paw_x+2,y,paw_z+1.5), (paw_x+7-abs(j-1),y+side,paw_z-1.1),1.25,.22,CLAW,5)
        # Short separated copper dorsal quills catch the directional cave light.
        for j in range(3):
            xx=x-10+4*j
            g.taper((xx,side*3.3,z+5),(xx-2,side*4,z+8+int(j==1)),1.5,.25,COPPER,5)
        for j in range(3):
            xx=x-9+j*3
            g.oval((xx,side*(5.7+j%2*.35),z+3.2), (2,.9,.78),MASK)
    g.oval((x+6,0,z+1),(8.7,6.5,6.1),MASK)
    for side in [-1,1]:
        g.oval((x+3.4,side*5.1,z+5.2),(2.1,2.2,2.6),FUR)
        g.oval((x+9.6,side*4.7,z+3.8),(3.1,1.9,2.5),CLAW)
        eye=(x+10.5,side*5.9,z+4.2)
        g.oval(eye,(1.65,1.15,1.55 if p not in (9,10) else .55),EYE)
        if p not in (8,9,10):
            g.oval((eye[0]+.5,eye[1]+side*.8,eye[2]+.5),(.65,.60,.60),CLAW)
    g.oval((x+13,0,z-.15),(4.9,4.6,2.9),CLAW)
    g.oval((x+16.7,0,z+.6),(2.5,3.5,2.25),CORE)
    for side in [-1,1]:
        g.oval((x+18.5,side*1.35,z+1.45),(.8,.65,.65),EYE)
    if p in (3,4,5,11):
        # Displaced scree rises on either side rather than covering the claws.
        for side in [-1,1]:
            for j in range(3):
                g.oval((x-8+j*4,side*(7+j%2*2),1+(p==5)*j),
                       (2+j%2,1.6,1.2+j*.35),SOIL)


def spitter(g,p):
    """A glass-finned newt braces on splayed toes before its throat releases."""
    t=STRIDE.get(p,0)
    death=DEATH.get(p,0)
    pump={3:1.2,4:2.9,5:-1.0,11:-.6,6:.2,15:.5}.get(p,0)
    lift={3:1.0,4:1.8,5:.3,11:-.9,7:-1.3}.get(p,0)
    z=7.3-death*4+BREATH.get(p,0)*.6
    g.oval((-2,0,z),(10.2,6.6,5.9),SKIN)
    tail=np.array((-9,0,z))
    for end,r1,r2 in [((-16,1+t,z-1.2),4.0,2.7),((-20,4+t*2,z-3),2.7,1.6),((-23,7+t*2,z-2.5),1.6,.25)]:
        g.taper(tail,end,r1,r2,SKIN)
        tail=end
    for side in [-1,1]:
        for xx,k in [(-6,0),(-2,1),(2,0)]:
            g.oval((xx,side*5.8,z+2.1+k), (1.5,.75,.8),CRYSTAL)
        for xx in [-7,4]:
            move=t*side*(1 if xx>0 else -1)
            knee=(xx-2+move,side*8.2,z-1)
            paw=(xx+1+move*2,side*10.9,1.6+max(move,0)*1.4)
            g.taper((xx,side*4.2,z),knee,2.4,1.8,SKIN)
            g.taper(knee,paw,1.9,1.25,SKIN)
            for prong in [-1,1]:
                g.taper(paw,(paw[0]+prong*2.9,paw[1]+side*2,paw[2]-.6),.9,.32,CLAW,5)
    # The split crest has a purple fin membrane and pale glass rays.
    for xx,top in [(-9,7),(-5,12),(-1,15),(3,11)]:
        high=max(3,top*(1-death*.75)+pump)
        g.face([(xx-3,0,z+3),(xx-1,0,z+4+high),(xx+3,0,z+5)],FIN)
        g.taper((xx+1,0,z+3),(xx-1,0,z+4+high),1.15,.22,CRYSTAL,5)
    x={3:-.6,4:-1.2,5:2.9,11:1.5,7:-2}.get(p,0)
    g.oval((7+x,0,z+1+lift),(7.7,6.1,5.6),SKIN)
    g.oval((10+x,0,z-1+lift),(4.9,5.1+pump,3.8+pump*.45),CRYSTAL)
    for side in [-1,1]:
        g.oval((8+x,side*4.5,z+4+lift),(3.15,2.6,2.9),BRASS)
        g.oval((9.2+x,side*6.2,z+4.6+lift),(1.7,1.2,1.8 if p not in (9,10) else .55),EYE)
    # Hexagonal muzzle with a dark bore and a bright shard seated before release.
    muzzle=(17+x,0,z+1.5+lift)
    g.taper((11+x,0,z+1+lift),muzzle,3.8,3.6,SKIN,8)
    g.taper(muzzle,(17.5+x,0,z+1.5+lift),2.5,2.5,EYE,8)
    if p in (3,4):
        g.taper((17.5+x,0,z+1.5+lift),(19+x+p-3,0,z+1.5+lift),1.8,.15,CRYSTAL)


def shield(g, x, z, lowered):
    # Octagonal shield with a domed ridge, brass rim and double chevron.
    rim=[(-7.7,7.8),(-3.4,11.3),(3.4,11.3),(7.7,7.8),(8.9,.2),
         (6.5,-5.4),(0,-9.2),(-6.5,-5.4),(-8.9,.2)]
    def point(side,h,forward=0):
        return (x+forward+h*lowered,side,z+h)
    for j,a in enumerate(rim):
        b=rim[(j+1)%len(rim)]
        oa,ob=point(*a),point(*b)
        ia,ib=point(a[0]*.86,a[1]*.86,1),point(b[0]*.86,b[1]*.86,1)
        g.face([oa,ob,ib,ia],BRASS)
        g.face([ia,ib,point(0,1,4.2)],SLATE)
        g.face([oa,point(*a,-2.5),point(*b,-2.5),ob],MASK)
    for side in [-1,1]:
        g.face([point(side*5.9,4,2.8),point(side*5.3,1.1,3.2),
                point(0,-3.8,4),point(0,-.5,4.6)],BRASS)
    g.oval(point(0,3.4,3.7),(1.2,1.65,2.3),CRYSTAL)


def warden(g,p):
    """The shield is physically mounted in front; the ember joint is at the back."""
    t=STRIDE.get(p,0)
    death=DEATH.get(p,0)
    z=11.2-death*6.5+BREATH.get(p,0)*.48
    push={3:-1.5,4:-2.3,5:3.0,11:2.1,6:-.9,7:-2.0}.get(p,0)
    for side in [-1,1]:
        for xx in [-6,4]:
            move=t*side*(1 if xx>0 else -1)
            knee=(xx-1+move,side*7.4,z-4)
            foot=(xx+1.5+move*2,side*8.2,2.4+max(move,0)*1.5)
            g.taper((xx,side*4.5,z),knee,3.1,2.6,SLATE,5)
            g.taper(knee,foot,2.4,1.6,BRASS,5)
            g.oval(foot,(3.7,2.45,1.9),SLATE)
    g.oval((-.5+push,0,z),(10,7.2,7.8),MASK)
    # Back opening, copper collar and exposed heat core seen from the flank.
    g.oval((-7+push,0,z+2),(5.4,6.6,6.8),BRASS)
    g.oval((-10.0+push,0,z+2.6),(4.8,5.5,5.1),CORE)
    for side in [-1,1]:
        g.taper((-9+push,side*4.3,z+5),(-13+push,side*2.7,z+6.5),1.15,.5,BRASS)
        g.oval((-10+push,side*5.2,z+2.9),(2.25,1.1,1.4),CORE)
    for xx,h in [(-3,6.5),(1,8.0),(5,7.0)]:
        g.oval((xx+push,0,z+2.8),(3.7,7.3,h),SLATE)
    g.oval((6.2+push,0,z+8.3),(3.3,4.5,3.1),BRASS)
    for side in [-1,1]:
        g.oval((7.2+push,side*3.3,z+8.9),(1.8,1.25,1.3),CRYSTAL)
    sx=11+push+({3:-1,4:0,5:3,6:-1.2}.get(p,0))
    lean={3:-.20,4:-.35,5:.22,11:.12,6:-.15,7:-.3}.get(p,-.08)
    lowered={6:6.6,15:4.8,7:5.2}.get(p,0)
    shield(g,sx,z+.6-lowered,lean-death*.64-lowered*.13)


def render(name, draw):
    atlas=Image.new("RGBA",(CELL*POSES,CELL*8))
    for row in range(8):
        for frame in range(POSES):
            roll={7:-.14,8:.33,9:.78,10:1.32}.get(frame,0)
            sprite=Sprite(row*pi/4,roll)
            draw(sprite,frame)
            tile=sprite.finish()
            box=tile.getbbox()
            assert box and box[0]>0 and box[1]>0 and box[2]<CELL and box[3]<CELL,(name,row,frame,box)
            atlas.paste(tile,(CELL*frame,CELL*row))
    atlas.save(ROOT/(name+"_poses.png"),optimize=True)


if __name__=="__main__":
    for species,painter in (("seam_digger",digger),("shard_spitter",spitter),("slate_warden",warden)):
        render(species,painter)

