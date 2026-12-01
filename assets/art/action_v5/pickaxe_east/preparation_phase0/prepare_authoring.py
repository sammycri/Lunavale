"""One free preparation body. Emits guarded Workbench edits; no local PNG painting."""
from pathlib import Path
import hashlib,json,math,shutil
from PIL import Image

HERE=Path(__file__).resolve().parent
PICKAXE=HERE.parent
SOURCE=PICKAXE/'grip_revision_02/contact_body/source_body11.png'
HANDS=PICKAXE/'grip_revision_02/contact_body/source_hands11.png'
for source,name in ((SOURCE,'source_body11.png'),(HANDS,'source_hands11.png')):
    dest=HERE/name
    if not dest.exists():shutil.copyfile(source,dest)
    assert source.read_bytes()==dest.read_bytes()
image=Image.open(SOURCE).convert('RGBA');old_hands=Image.open(HANDS).convert('RGBA')
def rgba(h):return tuple(bytes.fromhex(h))+(255,)
def code(c):return '#'+''.join(f'{n:02x}'for n in c)
T=(0,0,0,0);E=rgba('0c1418');J0=rgba('143337');J1=rgba('1c4949');J2=rgba('1e5151');J3=rgba('255650')
SE=rgba('190a07');SS=rgba('dc6c36');SM=rgba('ffa36c');S=rgba('fdb77d');SL=rgba('fac891')
C0=rgba('7e572e');C2=rgba('b9994c');CL=rgba('edcfa4')
assert all(c in set(image.get_flattened_data())for c in (E,J0,J1,J2,J3,SE,SS,SM,S,SL,C0,C2,CL))
target={};foreground=set();operations=[]
def inside(x,y,poly):
    px,py=x+.5,y+.5;hit=False
    for i,(ax,ay)in enumerate(poly):
        bx,by=poly[(i+1)%len(poly)]
        if(ay>py)!=(by>py)and px<(bx-ax)*(py-ay)/(by-ay)+ax:hit=not hit
    return hit
def protected(x,y):return y>=41 or(x<=44 and y<=27)
def polygon(name,poly,color,front=False):
    operations.append({'name':name,'polygon':poly,'rgba':code(color),'foreground':front})
    for y in range(28,41):
        for x in range(23,55):
            if not protected(x,y)and inside(x,y,poly):
                target[x,y]=color
                if front:foreground.add((x,y))
def row(name,y,x0,x1,color,front=False):polygon(name,[(x0,y),(x1+1,y),(x1+1,y+1),(x0,y+1)],color,front)
# Remove the two old socket-independent hands; reconstruct only hidden jacket.
for y in range(28,34):
    for x in range(30,37):
        if old_hands.getpixel((x,y))[3]:target[x,y]=J0
row('restore_collar_light',29,32,34,J2);row('restore_collar_fabric',30,31,34,J3);row('restore_collar_shadow',31,31,35,J1)
polygon('remove_original_far_palm_and_protrusion',[(38,28),(51,28),(52,40),(38,40)],T)
# Primary chain is on the rear/left side. The literal protected head genuinely
# occludes its raised elbow; a new connected sleeve emerges below it.
polygon('near_upper_outline',[(33,29),(36,30),(35,33),(31,33),(27,30),(26,27),(29,26)],E)
polygon('near_upper_cloth',[(33,30),(34,31),(33,32),(31,31),(28,29),(28,28),(30,28)],J1)
row('near_upper_light',29,29,32,J3)
polygon('near_forearm_outline',[(26,27),(30,28),(30,31),(28,35),(26,38),(23,36),(24,32)],E)
polygon('near_forearm_cloth',[(27,28),(29,29),(29,31),(27,34),(25,35),(24,34),(25,31)],J2)
polygon('near_forearm_light',[(27,29),(28,29),(28,31),(26,33),(25,33),(26,30)],J3)
polygon('near_cuff_outline',[(24,31),(28,32),(29,34),(27,36),(24,35),(23,33)],C0,True)
polygon('near_cuff',[(25,32),(27,33),(28,34),(26,35),(24,34)],C2,True)
row('near_cuff_cream',32,25,26,CL,True)
polygon('near_primary_palm_outline',[(24,33),(27,33),(29,35),(28,38),(25,39),(23,37),(23,35)],SE,True)
polygon('near_primary_shadow',[(25,34),(27,34),(28,35),(27,37),(25,38),(24,36)],SS,True)
polygon('near_primary_skin',[(25,34),(27,35),(27,37),(25,37),(24,36)],S,True)
row('near_primary_knuckles',35,25,27,SL,True)
row('near_primary_palm',36,25,27,S,True)
row('near_primary_thumb',37,25,26,SM,True)
# Free far arm hangs to a bent elbow at the waist, then returns right/up to an
# open palm. It is not constrained to the unused second shaft grip.
polygon('far_upper_outline',[(33,30),(37,31),(38,35),(37,40),(33,41),(31,37),(31,33)],E)
polygon('far_upper_cloth',[(34,32),(36,32),(36,36),(35,39),(33,39),(32,36),(32,33)],J1)
row('far_upper_light',33,34,35,J3)
polygon('far_forearm_outline',[(33,38),(37,37),(41,35),(44,36),(45,39),(40,41),(35,41),(32,40)],E,True)
polygon('far_forearm_cloth',[(34,39),(37,38),(41,37),(43,37),(43,39),(39,40),(35,40)],J2,True)
row('far_forearm_light',38,36,39,J3,True)
polygon('far_cuff_outline',[(39,36),(42,35),(44,37),(43,40),(40,41),(38,39)],C0,True)
polygon('far_cuff',[(40,37),(42,36),(43,38),(42,39),(40,40),(39,39)],C2,True)
row('far_cuff_cream',37,40,41,CL,True)
polygon('far_free_palm_outline',[(42,35),(44,36),(46,37),(46,39),(44,41),(41,40),(40,38)],SE,True)
polygon('far_free_palm_shadow',[(42,36),(44,37),(45,38),(44,40),(42,40),(41,38)],SS,True)
polygon('far_free_palm_skin',[(42,36),(44,37),(44,39),(42,40),(41,38)],S,True)
row('far_free_upper_fingers',37,42,44,SL,True)
row('far_free_palm',38,42,44,S,True)
row('far_free_lower_fingers',39,42,44,SL,True)
row('far_free_thumb',40,42,43,SM,True)
patches=[[x,y,code(image.getpixel((x,y))),code(c)]for(x,y),c in sorted(target.items(),key=lambda q:(q[0][1],q[0][0]))if image.getpixel((x,y))!=c]
assert all(not protected(x,y)for x,y,_,_ in patches)
changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'allowed_arms','selector':{'kind':'rectangle','region':[23,28,54,40]},'reason':'Only arm/sleeve rectangle below literal protected head, above immutable legs.'},
    {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'allowed_arms','pixels':patches,'reason':'One connected preparation body. One palm holds the rear shaft; other is visibly free. No tool, pixel-block scale, pose shift or automatic background edit.'}]
(HERE/'body_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf-8')
(HERE/'foreground_coordinates.json').write_text(json.dumps({'pixels':sorted([list(q)for q in foreground],key=lambda q:(q[1],q[0])),'scope':'Exact visible primary cuff/palm and free far forearm/cuff/open palm subset; not full body or hidden upper primary arm.'},indent=2)+'\n',encoding='utf-8')
scale=47/56;a=math.radians(30);tip=(32+12/scale,60-33/scale)
p=(tip[0]-10*math.cos(a)-23*math.sin(a),tip[1]-10*math.sin(a)+23*math.cos(a))
g=json.loads((PICKAXE/'grip_revision_02/geometry_analysis.json').read_text())
def elbow(shoulder,hand,side):
    aa=g['arm_chain_lengths_native'][side]['upper'];bb=g['arm_chain_lengths_native'][side]['forearm'];d=math.dist(shoulder,hand)
    along=(aa*aa-bb*bb+d*d)/(2*d);height=math.sqrt(aa*aa-along*along);ux=(hand[0]-shoulder[0])/d;uy=(hand[1]-shoulder[1])/d
    return[shoulder[0]+ux*along-uy*height,shoulder[1]+uy*along+ux*height]
recipe={'source':'Literal original E11, not modified M25 or near.35 body','source_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest(),'source_workbench_id':'8687c517-1df9-4cf4-88b4-9da3583bcf48',
    'intended_phase':0,'rig_tip':[12,-33],'rotation_degrees':30,'primary':p,'secondary_free':[43,38],'secondary_active':False,'tool_grips_fixed':[[14,32],[14,24]],
    'near_chain':[[34,31],elbow((34,31),p,'LEFT'),p],'far_chain':[[35,32],elbow((35,32),(43,38),'RIGHT'),[43,38]],
    'protected_rects':[[0,0,45,28],[0,41,64,23]],'canvas':[64,64],'pivot':[32,60],'density':scale,'new_colors':0,'included_cost':0,'usd':0,
    'operations':operations,'scope':'One free E03preparation0 pose only. Far hand stays visibly free; cannot borrow this static pose through the rest of preparation or cycle. No new included/payed generation authorized.'}
(HERE/'recipe.json').write_text(json.dumps(recipe,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
(HERE/'request.json').write_text(json.dumps({'tool':'PixelLab Workbench edit','image_id':recipe['source_workbench_id'],'changes_file':'body_changes.json','mode':'low','included_cost':0,'usd':0},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'patch_pixels':len(patches),'primary':p,'free_secondary':[43,38],'chains':[recipe['near_chain'],recipe['far_chain']],'protected_head_legs':True}))
