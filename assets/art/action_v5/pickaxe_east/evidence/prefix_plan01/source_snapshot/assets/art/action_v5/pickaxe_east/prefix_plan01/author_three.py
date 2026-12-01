"""Guarded free Workbench decisions; no local PNG painting or body scaling."""
from pathlib import Path
import hashlib,json
from PIL import Image

HERE=Path(__file__).resolve().parent;PICKAXE=HERE.parent
SOURCE=PICKAXE/'preparation_phase020/revision03/rear_arms.png'
source=Image.open(SOURCE).convert('RGBA')
measure=json.loads((HERE/'plan_measurements.json').read_text(encoding='utf8'))
palette=set(Image.open(PICKAXE/'preparation_phase020/source_body11.png').convert('RGBA').get_flattened_data())
source_id='3a995d02-b658-4869-90ad-dbb5fcb00585'
E='#0c1418ff';J0='#143337ff';J1='#1c4949ff';J2='#1e5151ff';J3='#255650ff'
SE='#190a07ff';SS='#dc6c36ff';S='#fdb77dff';SL='#fac891ff';SM='#ffa36cff'
C0='#7e572eff';C2='#b9994cff';CL='#edcfa4ff'
def inside(x,y,poly):
    px,py=x+.5,y+.5;hit=False
    for i,(ax,ay)in enumerate(poly):
        bx,by=poly[(i+1)%len(poly)]
        if(ay>py)!=(by>py)and px<(bx-ax)*(py-ay)/(by-ay)+ax:hit=not hit
    return hit
def code(c):return '#'+''.join(f'{n:02x}'for n in c)

def build(name,phase):
    folder=HERE/name;folder.mkdir(exist_ok=True)
    ops=[]
    def poly(label,points,color,grip=False):ops.append({'name':label,'polygon':points,'rgba':color,'grip_foreground':grip})
    def row(label,y,x0,x1,color,grip=False):poly(label,[[x0,y],[x1+1,y],[x1+1,y+1],[x0,y+1]],color,grip)
    if phase==.08:
        # Far sleeve: arm down/right, elbow42.42,35.15, forearm rising to
        # the visibly free palm41,28. Its cuff connects below the jaw.
        poly('far_upper_outline',[[33,31],[36,30],[40,32],[44,33],[45,36],[43,38],[39,37],[35,35]],E)
        poly('far_upper_cloth',[[35,32],[37,32],[40,34],[43,34],[43,36],[40,36],[37,34],[35,34]],J1)
        poly('far_upper_light',[[36,32],[39,33],[42,34],[42,35],[39,35],[36,33]],J3)
        poly('far_forearm_outline',[[40,36],[44,36],[45,33],[44,28],[42,25],[39,26],[39,30]],E,True)
        poly('far_forearm_cloth',[[41,34],[43,34],[43,31],[42,28],[40,28],[40,31]],J2,True)
        poly('far_forearm_light',[[42,33],[43,32],[42,29],[41,29],[41,32]],J3,True)
        poly('far_cuff_outline',[[39,29],[42,28],[44,30],[43,33],[40,33],[39,31]],C0,True)
        poly('far_cuff',[[40,30],[42,29],[43,30],[42,32],[40,32]],C2,True)
        row('far_cuff_cream',30,40,42,CL,True)
        poly('far_free_palm_outline',[[39,25],[42,25],[44,27],[44,30],[42,32],[39,31],[38,28]],SE,True)
        poly('far_free_palm_shadow',[[40,26],[42,26],[43,28],[43,30],[41,31],[39,29],[39,27]],SS,True)
        poly('far_free_palm_skin',[[40,26],[42,27],[42,29],[40,30],[39,28]],S,True)
        row('far_free_fingers',27,40,42,SL,True);row('far_free_palm',28,40,42,SL,True);row('far_free_thumb',29,40,41,SM,True)
        # Near upper sleeve is shorter in projection because the arm turns
        # into depth. It remains a rounded sleeve with a clear elbow/cuff.
        poly('near_upper_outline',[[32,33],[35,31],[34,28],[31,25],[28,26],[28,29],[30,32]],E)
        poly('near_upper_cloth',[[32,31],[33,30],[32,28],[30,27],[29,28],[30,30]],J1)
        poly('near_upper_light',[[31,30],[32,30],[31,28],[30,27],[29,28]],J3)
        poly('near_elbow_volume',[[28,26],[31,25],[33,27],[32,30],[30,31],[28,29]],J0)
        poly('near_forearm_outline',[[30,25],[33,28],[31,30],[27,31],[23,32],[21,30],[22,27],[27,26]],E,True)
        poly('near_forearm_cloth',[[30,27],[31,28],[29,29],[25,30],[23,29],[24,28],[28,27]],J2,True)
        poly('near_forearm_light',[[29,27],[30,28],[27,29],[24,29],[24,28]],J3,True)
        poly('near_cuff_outline',[[25,27],[27,26],[29,28],[28,30],[25,32],[23,30]],C0,True)
        poly('near_cuff',[[25,28],[27,27],[28,28],[27,30],[25,31],[24,30]],C2,True)
        row('near_cuff_cream',28,25,27,CL,True)
        poly('near_palm_outline',[[22,26],[25,26],[27,28],[26,31],[24,33],[21,31],[21,28]],SE,True)
        poly('near_palm_shadow',[[23,27],[25,27],[26,29],[25,31],[23,32],[22,30],[22,28]],SS,True)
        poly('near_palm_skin',[[23,27],[25,28],[25,30],[24,31],[22,30],[22,28]],S,True)
        row('near_grip_upper',28,22,25,SL,True);row('near_grip_palm',29,22,25,SL,True);row('near_thumb',30,23,24,SM,True)
    elif phase==.16:
        poly('far_upper_outline',[[33,32],[36,34],[39,31],[43,28],[43,25],[41,23],[38,25],[35,28]],E)
        poly('far_upper_cloth',[[35,31],[36,32],[39,29],[41,27],[41,25],[39,26],[37,29]],J1)
        poly('far_upper_light',[[36,30],[38,29],[40,27],[40,26],[39,27],[37,29]],J3)
        poly('far_forearm_outline',[[39,29],[43,27],[42,24],[38,20],[35,18],[32,20],[34,24],[37,27]],E,True)
        poly('far_forearm_cloth',[[40,27],[41,26],[40,24],[37,21],[35,20],[34,21],[36,24],[38,26]],J2,True)
        poly('far_forearm_light',[[40,25],[38,23],[36,21],[35,21],[37,24],[39,26]],J3,True)
        poly('far_cuff_outline',[[35,22],[37,20],[40,23],[39,25],[37,26],[34,24]],C0,True)
        poly('far_cuff',[[36,22],[37,22],[39,23],[38,24],[37,24],[35,23]],C2,True)
        row('far_cuff_cream',23,36,38,CL,True)
        poly('far_free_palm_outline',[[33,19],[36,19],[39,21],[38,24],[36,26],[33,24],[31,21]],SE,True)
        poly('far_free_palm_shadow',[[34,20],[36,20],[38,22],[37,24],[35,25],[33,23],[32,21]],SS,True)
        poly('far_free_palm_skin',[[34,20],[36,21],[37,22],[36,24],[34,23],[33,21]],S,True)
        row('far_free_fingers',20,34,37,SL,True);row('far_free_palm',21,34,37,SL,True);row('far_free_lower_palm',22,34,37,SL,True);row('far_free_thumb',23,35,36,SM,True)
        poly('near_upper_outline',[[32,27],[35,30],[32,33],[25,33],[22,31],[22,28],[25,27],[30,28]],E)
        poly('near_upper_cloth',[[31,29],[33,30],[31,32],[26,32],[24,30],[24,29],[27,29]],J1)
        poly('near_upper_light',[[27,28],[31,29],[32,30],[30,30],[26,30],[24,29]],J3)
        poly('near_elbow_volume',[[23,28],[26,27],[29,29],[28,32],[25,33],[23,31]],J0)
        poly('near_forearm_outline',[[23,31],[28,31],[29,27],[28,22],[26,19],[23,21],[22,27]],E,True)
        poly('near_forearm_cloth',[[24,29],[26,29],[27,26],[26,23],[25,22],[24,25],[23,28]],J2,True)
        poly('near_forearm_light',[[24,28],[25,27],[26,24],[25,23],[24,25],[23,28]],J3,True)
        poly('near_cuff_outline',[[23,24],[25,22],[28,23],[29,25],[27,27],[24,27]],C0,True)
        poly('near_cuff',[[24,24],[26,23],[27,24],[27,26],[25,26],[24,25]],C2,True)
        row('near_cuff_cream',24,24,26,CL,True)
        poly('near_palm_outline',[[24,18],[27,18],[29,20],[29,23],[27,25],[24,24],[22,21],[23,19]],SE,True)
        poly('near_palm_shadow',[[25,19],[27,19],[28,21],[28,23],[26,24],[24,23],[23,21]],SS,True)
        poly('near_palm_skin',[[25,19],[27,20],[27,22],[26,23],[24,22],[24,20]],S,True)
        row('near_grip_upper',20,24,27,SL,True);row('near_grip_palm',21,24,27,SL,True);row('near_thumb',22,25,26,SM,True)
    elif phase==.18:
        poly('far_upper_outline',[[33,32],[36,33],[40,30],[42,25],[40,22],[37,22],[35,26],[33,29]],E)
        poly('far_upper_cloth',[[35,31],[36,31],[39,28],[40,25],[39,23],[37,25],[35,29]],J1)
        poly('far_upper_light',[[36,30],[38,28],[39,25],[38,25],[36,28]],J3)
        poly('far_forearm_outline',[[37,27],[41,26],[41,23],[38,18],[36,16],[33,17],[33,20],[35,25]],E,True)
        poly('far_forearm_cloth',[[38,25],[40,24],[38,21],[37,18],[35,18],[34,19],[36,23]],J2,True)
        poly('far_forearm_light',[[38,24],[38,22],[36,19],[35,19],[36,22]],J3,True)
        poly('far_cuff_outline',[[34,20],[37,18],[40,21],[39,24],[36,24],[33,22]],C0,True)
        poly('far_cuff',[[35,20],[37,20],[38,21],[38,23],[36,23],[34,21]],C2,True)
        row('far_cuff_cream',21,35,37,CL,True)
        poly('far_free_palm_outline',[[34,16],[37,16],[39,18],[39,21],[37,23],[34,22],[32,19],[33,17]],SE,True)
        poly('far_free_palm_shadow',[[35,17],[37,17],[38,19],[38,21],[36,22],[34,21],[33,19]],SS,True)
        poly('far_free_palm_skin',[[35,17],[37,18],[37,20],[36,21],[34,20],[34,18]],S,True)
        row('far_free_upper_fingers',18,34,37,SL,True);row('far_free_palm',19,34,37,SL,True);row('far_free_thumb',20,35,36,SM,True)
        poly('near_upper_outline',[[31,33],[34,31],[32,28],[28,26],[25,25],[22,27],[22,30],[26,32]],E)
        poly('near_upper_cloth',[[31,31],[32,30],[29,29],[27,27],[25,27],[24,29],[27,31]],J1)
        poly('near_upper_light',[[25,27],[27,27],[29,28],[32,30],[31,31],[28,30],[25,29]],J3)
        poly('near_elbow_volume',[[23,27],[26,26],[29,28],[27,31],[25,32],[23,30]],J0)
        poly('near_forearm_outline',[[23,29],[27,30],[29,25],[30,20],[28,17],[25,17],[23,22],[22,27]],E,True)
        poly('near_forearm_cloth',[[24,28],[26,28],[27,24],[28,20],[26,19],[25,22],[23,27]],J2,True)
        poly('near_forearm_light',[[24,27],[25,24],[26,21],[27,20],[26,20],[24,24],[23,27]],J3,True)
        poly('near_cuff_outline',[[24,22],[26,20],[29,21],[30,23],[28,25],[25,25]],C0,True)
        poly('near_cuff',[[25,22],[27,21],[28,22],[28,24],[26,24],[25,23]],C2,True)
        row('near_cuff_cream',22,25,27,CL,True)
        poly('near_palm_outline',[[25,17],[28,17],[30,19],[30,22],[28,24],[25,23],[23,20],[24,18]],SE,True)
        poly('near_palm_shadow',[[26,18],[28,18],[29,20],[29,22],[27,23],[25,22],[24,20]],SS,True)
        poly('near_palm_skin',[[26,18],[28,19],[28,21],[27,22],[25,21],[25,19]],S,True)
        row('near_grip_upper',19,25,28,SL,True);row('near_grip_palm',20,25,28,SL,True);row('near_thumb',21,26,27,SM,True)
    else:raise ValueError(phase)
    pixels={};coords=set()
    for operation in ops:
        color=tuple(bytes.fromhex(operation['rgba'][1:]))
        assert color in palette
        for y in range(64):
            for x in range(64):
                if inside(x,y,operation['polygon']):
                    assert 15<=y<41
                    pixels[x,y]=color
                    if operation['grip_foreground']:coords.add((x,y))
    target=next(p for p in measure['selected']if abs(p['phase']-phase)<1e-7)
    for hand in [target['near']['hand'],target['far']['hand']]:
        for x,y in [(int(hand[0]),int(hand[1])),(round(hand[0]),round(hand[1]))]:
            assert pixels[x,y] in [tuple(bytes.fromhex(c[1:]))for c in [SS,S,SL,SM]],(phase,hand,pixels.get((x,y)))
    erase=[[x,y,code(source.getpixel((x,y))),'#00000000']for y in range(64)for x in range(64)if source.getpixel((x,y))[3]]
    changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'New independent arm-layer derivative; existing poses/head/feet remain untouched.'},
      {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':erase,'reason':'Clear only independent new arm derivative, never source body/head.'},
      {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':[[x,y,'#00000000',code(c)]for(x,y),c in sorted(pixels.items(),key=lambda q:(q[0][1],q[0][0]))],'reason':'Author actual connected sleeves/elbows/cuffs/palms for this one phase, including a real free secondary hand. No sprite scaling or socket interpolation.'}]
    (folder/'rear_arms_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf8')
    (folder/'rear_grip_coordinates.json').write_text(json.dumps({'pixels':sorted([list(p)for p in coords],key=lambda p:(p[1],p[0])),'scope':'Exact forearm/cuff/palm subset above same rigid tool, behind literal head.'},indent=2)+'\n',encoding='utf8')
    recipe={'source_workbench_id':source_id,'source_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest(),'phase':phase,
        'canvas':[64,64],'pivot':[32,60],'scale':47/56,'near':target['near'],'far':target['far'],
        'tip':target['tip'],'rotation_degrees':target['rotation_degrees'],'secondary_active':False,
        'head_and_torso_unchanged':'../../preparation_phase020/revision02/head.png and torso_legs.png',
        'operations':ops,'included_cost':0,'usd':0,'scope':'One of exactly three authorized initial free prefix poses. Static/partial chronology only; unfilled 2px coverage gaps persist.'}
    (folder/'recipe.json').write_text(json.dumps(recipe,indent=2)+'\n',encoding='utf8')
    (folder/'request.json').write_text(json.dumps({'service':'PixelLab Workbench free edit','source_id':source_id,'changes':'rear_arms_changes.json','included_cost':0,'usd':0,'authored_pixels':len(pixels),'phase':phase},indent=2)+'\n',encoding='utf8')
    return {'phase':phase,'source_erase_pixels':len(erase),'authored_pixels':len(pixels),'grip_subset':len(coords)}
print(json.dumps([build(name,phase)for name,phase in [('phase008',.08),('phase016',.16),('phase018',.18)]],indent=2))
