"""Offline polygon authorship decisions for the approved E-only schedule.

No bitmap is warped, translated or painted locally. Each new arm is redrawn
with its own joint/volume/cuff/hand polygons; actual raster edits are applied
by the free PixelLab Workbench. Existing accepted PNGs remain immutable.
"""
from pathlib import Path
import hashlib,json,math
import numpy as np
from PIL import Image

HERE=Path(__file__).resolve().parent;PICKAXE=HERE.parent
plan=json.loads((HERE/'plan/schedule.json').read_text())
source_path=PICKAXE/'preparation_phase020/revision03/rear_arms.png'
source=Image.open(source_path).convert('RGBA')
head=Image.open(PICKAXE/'preparation_phase020/revision02/head.png').convert('RGBA')
palette=set(Image.open(PICKAXE/'preparation_phase020/source_body11.png').convert('RGBA').get_flattened_data())
geometry=json.loads((PICKAXE/'grip_revision_02/geometry_analysis.json').read_text())
waypoints=json.loads((PICKAXE/'prefix_plan01/plan_measurements.json').read_text())['secondary_free_waypoints']
E='#0c1418ff';J0='#143337ff';J1='#1c4949ff';J2='#1e5151ff';J3='#255650ff'
SE='#190a07ff';SS='#dc6c36ff';S='#fdb77dff';SL='#fac891ff';SM='#ffa36cff'
C0='#7e572eff';C2='#b9994cff';CL='#edcfa4ff'
def vector(x):return np.asarray(x,float)
def lerp(a,b,u):return vector(a)*(1-u)+vector(b)*u
def ease(u):u=max(0,min(1,u));return u*u*(3-2*u)
def unit(x):x=vector(x);return x/max(1e-9,float(np.linalg.norm(x)))
def perpendicular(x):return np.array([-x[1],x[0]])
def joint(shoulder,hand,side,phi):
    a,b=[geometry['arm_chain_lengths_native'][side][key]for key in['upper','forearm']]
    shoulder,hand=vector(shoulder),vector(hand);d=float(np.linalg.norm(hand-shoulder))
    assert abs(a-b)<=d<=a+b
    axis=(hand-shoulder)/d;along=(a*a-b*b+d*d)/(2*d);height=math.sqrt(max(0,a*a-along*along))
    elbow=shoulder+axis*along+perpendicular(axis)*height*math.cos(phi)
    return shoulder,elbow,hand
def anatomy(cell):
    phase=cell['phase'];primary=vector(cell['primary_target'])
    if phase<=.2:
        u=ease(phase/.2);near_sh=lerp([34,31],[32,30],u);far_sh=vector([35,32]);phi=math.pi*u
    elif phase<=.35:
        u=ease((phase-.2)/.15);near_sh=lerp([32,30],[37.5,30.5],u);far_sh=lerp([35,32],[38.5,31.5],u);phi=math.pi*(1-u)
    else:
        u=ease((phase-.35)/.15);near_sh=lerp([37.5,30.5],[34,31],u);far_sh=lerp([38.5,31.5],[35,32],u);phi=0
    secondary=vector(cell['secondary_grip_target'])
    if phase<.2:
        for left,right in zip(waypoints,waypoints[1:]):
            if phase<=right['phase']:
                secondary=lerp(left['hand'],right['hand'],(phase-left['phase'])/(right['phase']-left['phase']));break
    return joint(near_sh,primary,'LEFT',phi),joint(far_sh,secondary,'RIGHT',0),phi
def inside(x,y,poly):
    px,py=x+.5,y+.5;hit=False
    for i,(ax,ay)in enumerate(poly):
        bx,by=poly[(i+1)%len(poly)]
        if(ay>py)!=(by>py)and px<(bx-ax)*(py-ay)/(by-ay)+ax:hit=not hit
    return hit
def code(c):return '#'+''.join(f'{n:02x}'for n in c)

def make(cell):
    name=f'cell_{cell["index"]:02d}';folder=HERE/name;folder.mkdir(exist_ok=True)
    if abs(cell['phase']-.1995)<1e-8:
        record={'index':cell['index'],'phase':cell['phase'],'reuse':'preparation_phase020/revision03','reason':'Last pre-grasp cell reuses literal20rev03pixels and real unchanged palm sockets; secondary flag staysfalse until.20. Rigid clock still advances; actual interval requires preflight.','included_cost':0,'usd':0}
        (folder/'reuse.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf8');return record
    near,far,phi=anatomy(cell);ops=[]
    def poly(label,points,color,grip=False):
        pts=[[float(v)for v in q]for q in points]
        ops.append({'name':label,'polygon':pts,'rgba':color,'grip_foreground':grip})
    def oval(label,center,axis,rx,ry,color,grip=False):
        axis=unit(axis);normal=perpendicular(axis)
        poly(label,[vector(center)+axis*(rx*math.cos(math.tau*i/12))+normal*(ry*math.sin(math.tau*i/12))for i in range(12)],color,grip)
    def band(label,a,b,wa,wb,color,grip=False):
        a,b=vector(a),vector(b);direction=unit(b-a);normal=perpendicular(direction)
        poly(label,[a-normal*wa,a-direction*.8-normal*wa*.65,a-direction*.8+normal*wa*.65,a+normal*wa,b+normal*wb,b+direction*.65+normal*wb*.55,b+direction*.65-normal*wb*.55,b-normal*wb],color,grip)
    def arm(side,chain,free):
        shoulder,elbow,palm=chain;forward=unit(palm-elbow);wrist=unit(elbow-palm);normal=perpendicular(forward)
        if np.dot(normal,[-1,-1])<0:normal=-normal
        # Separate fresh polygons for projected segment volumes. Constant
        # source widths; projected lengths arise from the authored depth roll.
        band(side+'_upper_outline',shoulder,elbow,2.7,2.5,E)
        band(side+'_upper_fabric',shoulder,elbow,1.7,1.7,J1)
        light=perpendicular(unit(elbow-shoulder))
        if np.dot(light,[-1,-1])<0:light=-light
        band(side+'_upper_light',shoulder+light*.8,elbow+light*.7,.65,.65,J3)
        oval(side+'_elbow_fold',elbow,forward,2.0,2.0,J0)
        cuff=palm+wrist*3.0
        band(side+'_forearm_outline',elbow,cuff,2.45,2.45,E,True)
        band(side+'_forearm_fabric',elbow+forward*.3,cuff,1.6,1.55,J2,True)
        band(side+'_forearm_light',elbow+normal*.8,cuff+normal*.8,.55,.55,J3,True)
        oval(side+'_cuff_outline',cuff,forward,1.6,2.65,C0,True)
        oval(side+'_cuff_fabric',cuff-forward*.1,forward,1.0,2.0,C2,True)
        band(side+'_cuff_cream',cuff-forward*.55-normal*1.5,cuff-forward*.55+normal*1.5,.42,.42,CL,True)
        # Grip palm orientation follows the rigid wood, while a free hand
        # reaches along its own forearm. Neither uses a mathematical skin dot.
        hand_axis=forward if free else vector([-math.sin(cell['rotation']),math.cos(cell['rotation'])])
        oval(side+'_palm_outline',palm,hand_axis,2.65,2.6,SE,True)
        oval(side+'_palm_shadow',palm,hand_axis,2.1,2.1,SS,True)
        oval(side+'_palm_skin',palm+vector([-.15,-.1]),hand_axis,1.8,1.8,S,True)
        oval(side+'_knuckles',palm+vector([-.15,-.45]),hand_axis,1.45,1.6,SL,True)
        thumb=palm+perpendicular(hand_axis)*1.5+hand_axis*.4
        oval(side+'_thumb',thumb,hand_axis,1.0,1.0,SM,True)
    arm('far',far,cell['phase']<.2);arm('near',near,False)
    pixels={};grips=set()
    for operation in ops:
        color=tuple(bytes.fromhex(operation['rgba'][1:]));assert color in palette
        for y in range(64):
            for x in range(64):
                if inside(x,y,operation['polygon']):
                    assert y<45,'Arm must not reach lower legs/feet'
                    pixels[x,y]=color
                    if operation['grip_foreground']:grips.add((x,y))
    skin=[tuple(bytes.fromhex(c[1:]))for c in[SS,S,SL,SM]]
    for chain in[near,far]:
        hand=chain[2]
        for x,y in[(int(hand[0]),int(hand[1])),(round(hand[0]),round(hand[1]))]:
            assert pixels.get((x,y))in skin,(name,hand,pixels.get((x,y)))
        # Actual opaque connectivity from both palms back into sleeves.
        seed=(round(hand[0]),round(hand[1]));seen={seed};queue=[seed]
        while queue:
            x,y=queue.pop()
            for dx,dy in[(-1,0),(1,0),(0,-1),(0,1),(-1,-1),(-1,1),(1,-1),(1,1)]:
                n=(x+dx,y+dy)
                if n in pixels and n not in seen:seen.add(n);queue.append(n)
        assert any(np.linalg.norm(vector(point)-chain[0])<2 for point in seen),(name,'disconnected hand')
    erase=[[x,y,code(source.getpixel((x,y))),'#00000000']for y in range(64)for x in range(64)if source.getpixel((x,y))[3]]
    changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'Independent new E h3 arm cell; protect all original accepted sources and literal head/feet.'},
        {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':erase,'reason':'Clear only this new independent derivative, never a body/head source.'},
        {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':[[x,y,'#00000000',code(c)]for(x,y),c in sorted(pixels.items(),key=lambda q:(q[0][1],q[0][0]))],'reason':'Redraw connected upper/forearm volumes, cuffs and real palms at this authored phase. No bitmap interpolation, scaling, socket movement or actor offset.'}]
    (folder/'rear_arms_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf8')
    front={point for point in grips if not head.getpixel(point)[3]}if cell['phase']>=.3 else set()
    (folder/'subset_coordinates.json').write_text(json.dumps({'rear_grips':sorted([list(p)for p in grips],key=lambda p:(p[1],p[0])),'front_grips':sorted([list(p)for p in front],key=lambda p:(p[1],p[0])),'front_rule':'Exact forearm/cuff/palm pixels outside literal head alpha only; real hidden hand stays intact in rear source. No added skin on hair.'},indent=2)+'\n',encoding='utf8')
    recipe={'cell':cell,'source_workbench_id':'3a995d02-b658-4869-90ad-dbb5fcb00585','source_sha256':hashlib.sha256(source_path.read_bytes()).hexdigest(),
        'canvas':[64,64],'pivot':[32,60],'scale':47/56,'near_chain':[p.tolist()for p in near],'far_chain':[p.tolist()for p in far],'near_plane_roll_degrees':math.degrees(phi),
        'body_head_feet_sources_unchanged':True,'sockets_fixed_per_cell':True,'operations':ops,'included_cost':0,'usd':0,
        'scope':'One authorized E-only body cell, not yet recovered or approved; requires actual-source interval preflight and temporal review.'}
    (folder/'recipe.json').write_text(json.dumps(recipe,indent=2)+'\n',encoding='utf8')
    (folder/'request.json').write_text(json.dumps({'service':'PixelLab Workbench free edit','source_id':recipe['source_workbench_id'],'changes':'rear_arms_changes.json','pose_cell':cell['index'],'phase':cell['phase'],'included_cost':0,'usd':0,'authored_pixels':len(pixels)},indent=2)+'\n',encoding='utf8')
    return {'cell':cell['index'],'phase':cell['phase'],'arm_pixels':len(pixels),'rear_grip_pixels':len(grips),'front_grip_pixels':len(front)}

if __name__=='__main__':
    summary=[make(cell)for cell in plan['cells']if cell['new_authorship']]
    (HERE/'authoring_requests.json').write_text(json.dumps({'pose_cells':29,'new_drawings':21,'additional_reused_cell':.1995,'requests':summary,'included_cost':0,'usd':0,'original_PNGs_modified':False},indent=2)+'\n',encoding='utf8')
    print(json.dumps(summary,indent=2))
