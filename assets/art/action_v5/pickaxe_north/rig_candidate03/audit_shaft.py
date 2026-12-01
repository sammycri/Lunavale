"""Read actual wood source-pixel corners under the authored rigid path; no drawing."""
from pathlib import Path
from PIL import Image
import json,math,hashlib
HERE=Path(__file__).resolve().parent
tool=HERE.parent/'static_01/pickaxe_starter_north.png'
im=Image.open(tool).convert('RGBA')
wood={(89,59,41,255),(139,91,52,255),(189,138,78,255)}
points=[(x,y) for y in range(im.height) for x in range(im.width) if im.getpixel((x,y)) in wood]
path=json.loads((HERE/'trajectory.json').read_text(encoding='utf-8'))
keys=path['keys'];scale=47/56;edge=(13,11)
def pose(phase):
    for a,b in zip(keys,keys[1:]):
        if phase<=b['phase']:
            u=max(0,min(1,(phase-a['phase'])/(b['phase']-a['phase'])))
            return [a['tip'][k]*(1-u)+b['tip'][k]*u for k in (0,1)],math.radians(a['rotation_degrees']*(1-u)+b['rotation_degrees']*u)
    return keys[-1]['tip'],math.radians(keys[-1]['rotation_degrees'])
minimum=None;maximum=None
for i in range(5001):
    phase=i/10000;tip,angle=pose(phase);c,s=math.cos(angle),math.sin(angle)
    for x,y in points:
        for dx,dy in ((0,0),(1,0),(0,1),(1,1)):
            px,py=x+dx-edge[0],y+dy-edge[1]
            actual_y=tip[1]+(px*s+py*c)*scale
            row={'phase':phase,'world_y_relative_feet':actual_y,'source_pixel':[x,y],'corner':[dx,dy]}
            if minimum is None or actual_y<minimum['world_y_relative_feet']:minimum=row
            if maximum is None or actual_y>maximum['world_y_relative_feet']:maximum=row
out={'scope':'Finite dense rigid source-corner study over forward prefix0.. .5; shared return retraces prefix. Not collision, raster guarantee, body animation or gameplay approval.','scale':scale,'samples':5001,'wood_source_pixels':len(points),'source_sha256':hashlib.sha256(tool.read_bytes()).hexdigest(),'trajectory_sha256':hashlib.sha256((HERE/'trajectory.json').read_bytes()).hexdigest(),'minimum':minimum,'maximum':maximum,'clearance_before_raster_world':-maximum['world_y_relative_feet'],'limitation':'Only0.331worldpx at active-end. Fractional origins and pixel rounding can touch floor visually; this is a restricted observation, not a reason to move feet or stretch/shorten source.'}
(HERE/'shaft_audit.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
print(json.dumps(out))
