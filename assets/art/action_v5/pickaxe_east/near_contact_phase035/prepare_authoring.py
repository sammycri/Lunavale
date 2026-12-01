"""Guarded authorial decisions for free Workbench; never paints a local PNG."""
from pathlib import Path
import hashlib
import json
import shutil
from PIL import Image

HERE=Path(__file__).resolve().parent
PICKAXE=HERE.parent
SOURCE=PICKAXE/"grip_revision_02/contact_body/source_body11.png"
HANDS=PICKAXE/"grip_revision_02/contact_body/source_hands11.png"
for source,name in ((SOURCE,"source_body11.png"),(HANDS,"source_hands11.png")):
    target=HERE/name
    if not target.exists():shutil.copyfile(source,target)
    assert target.read_bytes()==source.read_bytes()
image=Image.open(SOURCE).convert("RGBA")
old_hands=Image.open(HANDS).convert("RGBA")


def rgba(h):return tuple(bytes.fromhex(h))+(255,)
def code(c):return "#"+"".join(f"{n:02x}" for n in c)


T=(0,0,0,0);E=rgba("0c1418");J0=rgba("143337");J1=rgba("1c4949");J2=rgba("1e5151");J3=rgba("255650")
SE=rgba("190a07");SS=rgba("dc6c36");SM=rgba("ffa36c");S=rgba("fdb77d");SL=rgba("fac891")
C0=rgba("7e572e");C2=rgba("b9994c");CL=rgba("edcfa4")
assert all(c in set(image.get_flattened_data()) for c in (E,J0,J1,J2,J3,SE,SS,SM,S,SL,C0,C2,CL))
target={};foreground=set();operations=[]


def inside(x,y,poly):
    px,py=x+.5,y+.5;hit=False
    for i,(ax,ay) in enumerate(poly):
        bx,by=poly[(i+1)%len(poly)]
        if (ay>py)!=(by>py) and px<(bx-ax)*(py-ay)/(by-ay)+ax:hit=not hit
    return hit


def protected(x,y):return y>=41 or (x<=44 and y<=27)


def polygon(name,poly,color,front=False):
    operations.append({"name":name,"polygon":poly,"rgba":code(color),"foreground":front})
    for y in range(17,41):
        for x in range(24,56):
            if not protected(x,y) and inside(x,y,poly):
                target[x,y]=color
                if front:foreground.add((x,y))


def row(name,y,x0,x1,color,front=False):
    polygon(name,[(x0,y),(x1+1,y),(x1+1,y+1),(x0,y+1)],color,front)


# Reconstruct only cloth hidden by the original palm. The entire literal head
# rectangle through x44/y27 and all legs below y40 remain immutable.
for y in range(28,34):
    for x in range(30,37):
        if old_hands.getpixel((x,y))[3]:target[x,y]=J0
row("restore_collar_light",29,32,34,J2)
row("restore_collar_fabric",30,31,34,J3)
row("restore_collar_shadow",31,31,35,J1)
polygon("remove_original_far_palm_and_protruding_arm",[(38,28),(51,28),(52,40),(38,40)],T)
# Far chain: shoulder38.5,31.5 -> elbow46.552,31.101 -> hand52.224,26.520.
polygon("far_sleeve_outline",[(34,30),(38,29),(47,29),(49,31),(47,34),(40,35),(35,34)],E)
polygon("far_sleeve_cloth",[(35,31),(39,30),(46,30),(47,31),(46,33),(40,33),(36,33)],J1)
row("far_sleeve_upper_light",30,39,45,J3)
polygon("far_forearm_outline",[(45,30),(48,27),(51,24),(54,26),(53,30),(48,34),(45,34)],E,True)
polygon("far_forearm_cloth",[(46,30),(49,27),(51,26),(52,27),(51,29),(48,32),(46,32)],J2,True)
polygon("far_forearm_light",[(47,30),(50,27),(51,27),(50,29),(48,31),(47,31)],J3,True)
polygon("far_cuff_outline",[(48,26),(50,25),(53,27),(52,30),(50,31),(47,29)],C0,True)
polygon("far_cuff",[(49,27),(50,26),(52,28),(51,29),(49,30),(48,29)],C2,True)
row("far_cuff_cream",27,49,51,CL,True)
polygon("far_palm_outline",[(51,24),(53,24),(55,26),(54,29),(51,29),(49,27)],SE,True)
polygon("far_palm_shadow",[(51,25),(53,25),(54,26),(53,28),(51,28),(50,27)],SS,True)
polygon("far_palm_skin",[(51,25),(53,26),(53,27),(51,28),(50,27)],S,True)
row("far_knuckles",25,51,52,SL,True)
row("far_grip_palm",26,51,53,SL,True)
row("far_thumb",27,51,52,SM,True)
# Near chain: shoulder37.5,30.5 -> elbow43.689,27.191 -> hand48.224,19.592.
# It is drawn continuously in front of the far upper sleeve; new pixels above
# y27 are allowed only to the right of the untouched head rectangle.
polygon("near_upper_outline",[(33,29),(36,28),(39,28),(44,25),(46,27),(44,31),(39,34),(35,34),(32,32)],E,True)
polygon("near_upper_cloth",[(34,30),(36,29),(39,29),(43,26),(44,27),(43,30),(39,32),(36,33),(34,32)],J1,True)
polygon("near_upper_light",[(35,30),(38,29),(40,29),(42,28),(43,28),(41,30),(38,31),(35,32)],J3,True)
polygon("near_forearm_outline",[(41,26),(44,22),(46,19),(49,18),(51,20),(49,24),(46,29),(43,30),(41,28)],E,True)
polygon("near_forearm_cloth",[(43,26),(45,22),(47,20),(49,21),(47,24),(45,28),(43,29)],J2,True)
polygon("near_forearm_light",[(44,26),(46,22),(47,21),(48,22),(46,25),(45,27)],J3,True)
polygon("near_cuff_outline",[(45,21),(46,20),(49,21),(49,23),(47,25),(45,24)],C0,True)
polygon("near_cuff",[(46,21),(48,22),(48,23),(47,24),(46,23)],C2,True)
row("near_cuff_cream",22,46,48,CL,True)
polygon("near_palm_outline",[(47,17),(49,18),(51,20),(50,22),(47,23),(45,21),(46,19)],SE,True)
polygon("near_palm_shadow",[(47,18),(49,19),(50,20),(49,22),(47,22),(46,20)],SS,True)
polygon("near_palm_skin",[(47,19),(49,19),(49,21),(47,22),(46,20)],S,True)
row("near_knuckles",19,47,49,SL,True)
row("near_grip_palm",20,47,49,SL,True)
row("near_thumb",21,47,48,SM,True)

patches=[[x,y,code(image.getpixel((x,y))),code(c)] for (x,y),c in sorted(target.items(),key=lambda q:(q[0][1],q[0][0])) if image.getpixel((x,y))!=c]
assert all(not protected(x,y) for x,y,_,_ in patches)
changes=[{"operation":"select_mask","layer":"image","frames":[1],"name":"allowed_arms","selector":{"kind":"rectangle","region":[24,17,55,40]},"reason":"Only the new arm/sleeve rectangle; no legs or full-body transformation."},
         {"operation":"select_mask","layer":"image","frames":[1],"name":"allowed_arms","combine":"subtract","selector":{"kind":"rectangle","region":[0,0,44,27]},"reason":"Literal protected hair/face/head rectangle, including its transparent padding."},
         {"operation":"patch_pixels","layer":"image","frames":[1],"mask":"allowed_arms","pixels":patches,"reason":"One new near-contact body, arms redrawn from shifted sleeves with two real palms; no tool, source-member scaling or canvas shift."}]
(HERE/"body_changes.json").write_text(json.dumps(changes,indent=2)+"\n",encoding="utf-8")
(HERE/"foreground_coordinates.json").write_text(json.dumps({"pixels":sorted([list(p) for p in foreground],key=lambda p:(p[1],p[0])),"scope":"Exact subset of final body: near arm and far forearm/palm. Far upper sleeve stays depth0."},indent=2)+"\n",encoding="utf-8")
recipe={"source":"Literal original E11, not the already edited M25 body","source_sha256":hashlib.sha256(SOURCE.read_bytes()).hexdigest(),"source_workbench_id":"8687c517-1df9-4cf4-88b4-9da3583bcf48",
    "intended_phase":.35,"rig_tip":[16,-13],"rotation_degrees":150,"fixed_grips":[[14,32],[14,24]],
    "primary":[48.22408382507843,19.59205401083025],"secondary":[52.22408382507843,26.52025724110576],
    "near_chain":[[37.5,30.5],[43.68881495863994,27.191137747243847],[48.22408382507843,19.59205401083025]],
    "far_chain":[[38.5,31.5],[46.55237183882776,31.100866226368183],[52.22408382507843,26.52025724110576]],
    "protected_rects":[[0,0,45,28],[0,41,64,23]],"canvas":[64,64],"pivot":[32,60],"density":47/56,
    "new_colors":0,"included_cost":0,"usd":0,"operations":operations,
    "scope":"One free static pose only. Actual near hit is aroundphase.323, requiring later authored interpolation/steps; not solved by this single frame. No prep/full-cycle/job/publication authorization."}
(HERE/"recipe.json").write_text(json.dumps(recipe,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
(HERE/"request.json").write_text(json.dumps({"tool":"PixelLab Workbench edit","image_id":recipe["source_workbench_id"],"changes_file":"body_changes.json","mode":"low","included_cost":0,"usd":0},ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
print(json.dumps({"guarded_pixels":len(patches),"protected_head_and_legs":True,"foreground_candidate_coordinates":len(foreground)}))
