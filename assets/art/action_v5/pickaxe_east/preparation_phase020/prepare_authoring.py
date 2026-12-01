"""Guarded Workbench recipes for one layered pose. Does not paint local PNGs."""
from pathlib import Path
import hashlib,json,math,shutil
from PIL import Image

HERE=Path(__file__).resolve().parent;PICKAXE=HERE.parent
SOURCE=PICKAXE/'grip_revision_02/contact_body/source_body11.png'
HANDS=PICKAXE/'grip_revision_02/contact_body/source_hands11.png'
for src,name in ((SOURCE,'source_body11.png'),(HANDS,'source_hands11.png')):
    dest=HERE/name
    if not dest.exists():shutil.copyfile(src,dest)
    assert src.read_bytes()==dest.read_bytes()
source=Image.open(SOURCE).convert('RGBA');old_hands=Image.open(HANDS).convert('RGBA')
def rgba(h):return tuple(bytes.fromhex(h))+(255,)
def code(c):return '#'+''.join(f'{n:02x}'for n in c)
T=(0,0,0,0);E=rgba('0c1418');J0=rgba('143337');J1=rgba('1c4949');J2=rgba('1e5151');J3=rgba('255650')
SE=rgba('190a07');SS=rgba('dc6c36');SM=rgba('ffa36c');S=rgba('fdb77d');SL=rgba('fac891')
C0=rgba('7e572e');C2=rgba('b9994c');CL=rgba('edcfa4')
palette=set(source.get_flattened_data());assert all(c in palette for c in (E,J0,J1,J2,J3,SE,SS,SM,S,SL,C0,C2,CL))
def inside(x,y,poly):
    px,py=x+.5,y+.5;hit=False
    for i,(ax,ay)in enumerate(poly):
        bx,by=poly[(i+1)%len(poly)]
        if(ay>py)!=(by>py)and px<(bx-ax)*(py-ay)/(by-ay)+ax:hit=not hit
    return hit
base={};arms={};grips=set();operations=[]
def polygon(target,name,poly,color,grip=False):
    operations.append({'layer':'base'if target is base else'rear_arms','name':name,'polygon':poly,'rgba':code(color),'grip_foreground':grip})
    for y in range(64):
        for x in range(64):
            if inside(x,y,poly):
                if target is base:assert 28<=y<=40
                else:assert 13<=y<=33
                target[x,y]=color
                if grip:grips.add((x,y))
def row(target,name,y,x0,x1,c,grip=False):polygon(target,name,[(x0,y),(x1+1,y),(x1+1,y+1),(x0,y+1)],c,grip)
# Base remains a literal protected head and feet. Only incompatible old hands
# and protruding old arms below the head are removed/restored with own cloth.
for y in range(28,34):
    for x in range(30,37):
        if old_hands.getpixel((x,y))[3]:base[x,y]=J0
row(base,'restore_collar_light',29,32,34,J2);row(base,'restore_collar_fabric',30,31,34,J3);row(base,'restore_collar_shadow',31,31,35,J1)
polygon(base,'remove_old_far_hand_and_protrusion',[(38,28),(51,28),(52,40),(38,40)],T)
# Far raised arm first. Every pixel is on an independent transparent rear
# layer, including the anatomically connected hands hidden by the base head.
polygon(arms,'far_upper_outline',[(33,32),(36,33),(39,30),(41,25),(40,22),(37,22),(35,25),(33,29)],E)
polygon(arms,'far_upper_cloth',[(35,31),(36,31),(38,28),(39,25),(38,23),(37,24),(35,28)],J1)
polygon(arms,'far_upper_light',[(36,30),(38,27),(38,25),(37,25),(36,28)],J3)
polygon(arms,'far_forearm_outline',[(37,26),(40,25),(40,22),(38,17),(36,15),(33,16),(33,19),(35,24)],E,True)
polygon(arms,'far_forearm_cloth',[(38,24),(39,24),(38,21),(37,18),(35,17),(34,18),(36,22)],J2,True)
polygon(arms,'far_forearm_light',[(38,23),(37,20),(36,18),(35,18),(36,21)],J3,True)
polygon(arms,'far_cuff_outline',[(34,17),(37,16),(39,19),(38,22),(35,22),(33,19)],C0,True)
polygon(arms,'far_cuff',[(35,17),(37,18),(38,20),(36,21),(34,19)],C2,True)
row(arms,'far_cuff_cream',18,35,37,CL,True)
polygon(arms,'far_palm_outline',[(34,14),(37,14),(39,16),(39,19),(37,21),(34,20),(32,18),(33,16)],SE,True)
polygon(arms,'far_palm_shadow',[(35,15),(37,15),(38,16),(38,19),(36,20),(34,19),(33,18),(34,16)],SS,True)
polygon(arms,'far_palm_skin',[(35,15),(37,16),(37,18),(36,19),(34,18),(34,16)],S,True)
row(arms,'far_knuckles',16,35,37,SL,True);row(arms,'far_grip_palm',17,35,37,SL,True);row(arms,'far_lower_palm',18,34,37,SL,True);row(arms,'far_thumb',19,35,36,SM,True)
# Near raised chain, in front of the far sleeve where the shoulders overlap.
polygon(arms,'near_upper_outline',[(32,32),(35,33),(37,29),(37,24),(35,21),(32,22),(31,27)],E)
polygon(arms,'near_upper_cloth',[(33,30),(35,31),(36,28),(36,25),(34,23),(33,24),(32,28)],J1)
polygon(arms,'near_upper_light',[(34,30),(35,28),(35,25),(34,24),(33,26),(33,29)],J3)
polygon(arms,'near_forearm_outline',[(32,25),(35,24),(35,21),(31,17),(28,15),(25,17),(26,20),(30,24)],E,True)
polygon(arms,'near_forearm_cloth',[(32,23),(34,23),(33,21),(30,18),(28,17),(27,18),(29,21)],J2,True)
polygon(arms,'near_forearm_light',[(32,22),(32,21),(30,19),(29,18),(28,18),(29,20)],J3,True)
polygon(arms,'near_cuff_outline',[(28,18),(30,17),(33,20),(32,22),(30,23),(27,20)],C0,True)
polygon(arms,'near_cuff',[(29,18),(30,19),(32,20),(31,21),(30,21),(28,20)],C2,True)
row(arms,'near_cuff_cream',19,29,30,CL,True)
polygon(arms,'near_palm_outline',[(26,15),(29,15),(31,17),(30,20),(28,21),(25,19),(25,17)],SE,True)
polygon(arms,'near_palm_shadow',[(27,16),(29,16),(30,17),(29,19),(27,20),(26,18)],SS,True)
polygon(arms,'near_palm_skin',[(27,16),(29,17),(29,19),(27,19),(26,18)],S,True)
row(arms,'near_knuckles',17,27,29,SL,True);row(arms,'near_grip_palm',18,26,29,SL,True);row(arms,'near_thumb',19,27,28,SM,True)
base_patches=[[x,y,code(source.getpixel((x,y))),code(c)]for(x,y),c in sorted(base.items(),key=lambda q:(q[0][1],q[0][0]))if source.getpixel((x,y))!=c]
erase=[[x,y,code(source.getpixel((x,y))),'#00000000']for y in range(64)for x in range(64)if source.getpixel((x,y))[3]]
arm_patches=[[x,y,'#00000000',code(c)]for(x,y),c in sorted(arms.items(),key=lambda q:(q[0][1],q[0][0]))if c[3]]
base_changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'below_head','selector':{'kind':'rectangle','region':[24,28,54,40]},'reason':'Keep literal head/canvas/feet; remove only old incompatible hands below it.'},
    {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'below_head','pixels':base_patches,'reason':'Restore original jacket under old hands; no head/leg pixel edits.'}]
arms_changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'Independent transparent rear-arm asset; base head is in a separate unchanged PNG.'},
    {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':erase,'reason':'Clear source only in this independent layer derivative, never remove the head from the protected body base.'},
    {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':arm_patches,'reason':'Draw actual two raised connected arms and palms on transparent RGBA, behind protected head in composition.'}]
for name,data in [('base_changes.json',base_changes),('rear_arms_changes.json',arms_changes)]:
    (HERE/name).write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')
(HERE/'rear_grip_coordinates.json').write_text(json.dumps({'pixels':sorted([list(q)for q in grips],key=lambda q:(q[1],q[0])),'scope':'Exact forearm/cuff/palm subset above the rear tool, still below the protected base head; no full body duplication.'},indent=2)+'\n',encoding='utf-8')
recipe={'source_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest(),'source_workbench_id':'8687c517-1df9-4cf4-88b4-9da3583bcf48',
    'phase':.2,'tip':[16,-27],'rotation_degrees':90,'primary':[28.06382978723404,17.829787234042556],'secondary':[36.06382978723404,17.829787234042556],'secondary_active':True,
    'near_chain':[[34,31],[34.41308968174989,23.9943339420986],[28.06382978723404,17.829787234042556]],
    'far_chain':[[35,32],[38.45664761104966,24.716347942616654],[36.06382978723404,17.829787234042556]],
    'depths':{'rear_arms':-30,'whole_original_tool':-20,'rear_grip_forearms_subset':-10,'base_head_trunk_legs':0},
    'protected_base_rects':[[0,0,45,28],[0,41,64,23]],'canvas':[64,64],'pivot':[32,60],'scale':47/56,
    'operations':operations,'included_cost':0,'usd':0,'scope':'One free layered pose only. Rear hands exist in separate RGBA even though base head occludes them. No preparation intermediates or full cycle authorized.'}
(HERE/'recipe.json').write_text(json.dumps(recipe,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
(HERE/'request.json').write_text(json.dumps({'tool':'PixelLab Workbench edits','source_id':recipe['source_workbench_id'],'files':['base_changes.json','rear_arms_changes.json'],'included_cost':0,'usd':0},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'base_changes':len(base_patches),'rear_source_erases':len(erase),'new_rear_arm_pixels':len(arm_patches),'grip_subset_coordinates':len(grips)}))
