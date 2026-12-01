"""Own sprite authoring decisions as exact guarded Workbench patches.

Pillow reads sources only. This program never writes or renders a PNG.
The copied identity/boots and authored garment joins are reviewed as pixels.
"""
from pathlib import Path
from PIL import Image
import json
import hashlib
import math

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[3]
SOURCE = PROJECT / 'assets/art/action_v6/mining_family01/body/down/raw01/03.png'
BASE = PROJECT / 'assets/art/action_v6/mining_family01/profile_approved04.json'

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    encoded = json.dumps(value, indent=2) + '\n'
    if path.exists():
        assert path.read_text(encoding='utf-8') == encoded, str(path)
    else:
        path.write_text(encoded, encoding='utf-8')

def rgba(text):
    return tuple(bytes.fromhex(text.lstrip('#')))

source_image = Image.open(SOURCE).convert('RGBA')
assert source_image.size == (64, 64)
src = {(x,y):source_image.getpixel((x,y)) for y in range(64) for x in range(64)}
opaque = {p:c for p,c in src.items() if c[3]}
head = {p for p in opaque if p[1] <= 29 or (p[1] == 30 and 24 <= p[0] <= 37) or (p[1] == 31 and 28 <= p[0] <= 36)}
# Both boot silhouettes are fixed source pixels. Left knee/shin above53 is
# cloth, permitted to be occluded by the real near hand. The lifted right
# boot at50..54 deliberately occludes a small part of the far cuff/arm.
boots = {p for p in opaque if (p[1] >= 53 and p[0] <= 30) or (p[1] >= 50 and p[0] >= 36)}
near_rows = {38:(23,30),39:(22,31),40:(21,31),41:(21,31),42:(21,31),43:(22,30),44:(23,25)}
far_rows = {42:(32,37),43:(32,38),44:(32,38),45:(30,36),46:(29,36),47:(29,35),48:(30,35),49:(30,34),50:(30,33)}
near = {p for p in opaque if p[1] in near_rows and near_rows[p[1]][0] <= p[0] <= near_rows[p[1]][1]}
far = {p for p in opaque if p[1] in far_rows and far_rows[p[1]][0] <= p[0] <= far_rows[p[1]][1]}
assert not near & far
near_map = [(31,37),(32,38),(33,39),(34,40),(34,41),(35,42),(35,43),(36,44),(36,45),(37,46)]
far_map = [(31,37),(32,38),(33,39),(34,40),(35,41),(36,42),(37,43),(38,44),(38,45),(39,46),(40,47),(40,48),(41,49),(41,50)]
palette = set(opaque.values())
plans = []
for key in [2,3]:
    settle = key-2
    head_dy, hand_dy = 5+settle, 9+settle
    dst = {(x,y):(0,0,0,0) for y in range(64) for x in range(64)}
    owner = {}
    collisions = []
    def put(point,color,part):
        assert 0 <= point[0] < 64 and 0 <= point[1] < 64
        assert color in palette or color[3] == 0
        if dst[point][3] and dst[point] != color:
            collisions.append({'at':list(point),'old_part':owner[point],'new_part':part,'old_rgba':'#'+bytes(dst[point]).hex(),'new_rgba':'#'+bytes(color).hex()})
        dst[point] = color
        owner[point] = part
    # Keep pelvis, legs and satchel. Remove only the old moved hand/cuff area;
    # its former overlap on the pants gets declared palette-only underpainting.
    for p,c in opaque.items():
        if p[1] >= 43 and p not in near|far:
            put(p,c,'fixed_lower_body')
        if 41 <= p[0] <= 44 and 38 <= p[1] <= 47:
            put(p,c,'fixed_satchel')
    pants = ['#754f2aff','#624127ff','#4f291eff','#3d1e17ff']
    for y in range(43,51):
        for x in range(22,41):
            p=(x,y)
            if p in near|far:
                color = pants[0 if x <= 27 else 2 if x <= 30 else 1 if x <= 37 else 3]
                put(p,rgba(color),'authored_pants_under_old_hand')
    # The bow foreshortens the chest; seven original torso rows become the
    # compact37..43 band. Arm lengths use declared integer stitches, not a
    # runtime transform or a disembodied9px shift of hands only.
    for y in range(31,38):
        for x in range(18,43):
            p=(x,y)
            if p in opaque and p not in head:
                put((x,y+6+settle),src[p],'lowered_shoulders_chest')
    for sy,ty in near_map:
        for x in range(18,26):
            if (x,sy) in opaque:
                put((x,ty+settle),src[x,sy],'near_extended_upper_forearm')
    for sy,ty in far_map:
        for x in range(35,42):
            if (x,sy) in opaque:
                put((x,ty+settle),src[x,sy],'far_extended_upper_forearm')
    # Explicit collar/throat join, between the unchanged chin and lowered
    # jacket; source colors only, no new light or face paint.
    for x in range(30,35):
        put((x,37+settle),src[x,32],'authored_neck_join')
    hem = ['#141e1fff','#1b3e3eff','#1c4949ff','#2e4f40ff','#1c4949ff','#1b3e3eff','#141e1fff','#62321fff','#754f2aff','#62321fff','#34251cff','#1c4949ff','#2e4f40ff','#2e4f40ff','#1c4949ff','#1b3e3eff','#141e1fff']
    for offset,c in enumerate(hem):
        put((22+offset,44+settle),rgba(c),'authored_jacket_hem_and_strap_join')
    # Central hip/crotch fabric seam reconnects the bowed jacket to both
    # original thighs; it never moves a knee or boot anchor.
    for y in range(45+settle,51):
        put((29,y),rgba('#2b1a13ff'),'authored_hip_fold')
        put((30,y),rgba('#3d1e17ff'),'authored_hip_fold')
    for p in sorted(head,key=lambda q:(q[1],q[0])):
        put((p[0],p[1]+head_dy),src[p],'rigid_identity_head')
    for name,part in [('near',near),('far',far)]:
        for p in sorted(part,key=lambda q:(q[1],q[0])):
            put((p[0],p[1]+hand_dy),src[p],name+'_literal_palm_cuff')
    boot_overlaps=[]
    for p in sorted(boots,key=lambda q:(q[1],q[0])):
        if dst[p] != src[p] and dst[p][3]:
            boot_overlaps.append({'at':list(p),'occluded_part':owner[p],'occluded_rgba':'#'+bytes(dst[p]).hex(),'boot_rgba':'#'+bytes(src[p]).hex()})
        put(p,src[p],'literal_protected_boot')
    assert all(dst[x,y+head_dy] == src[x,y] for x,y in head)
    assert all(dst[p] == src[p] for p in boots)
    primary,secondary = [28,49+settle],[33,56+settle]
    assert dst[tuple(primary)] == src[28,40]
    assert dst[tuple(secondary)] == src[33,47]
    patches = [[x,y,'#'+bytes(src[x,y]).hex(),'#'+bytes(dst[x,y]).hex()] for y in range(64) for x in range(64) if dst[x,y] != src[x,y]]
    angle = 2.5213431676069717
    edge = [primary[0]+10*math.cos(angle)+23*math.sin(angle),primary[1]+10*math.sin(angle)-23*math.cos(angle)]
    row = {'status':'authored_patch_candidate_not_anatomy_approval','pose':key,'source':'res://'+SOURCE.relative_to(PROJECT).as_posix(),'source_sha256':sha(SOURCE),'canvas':[64,64],'pivot':[32,60],'registration':[0,0],'head_translation':[0,head_dy],'hand_cuff_translation':[0,hand_dy],'head_source_pixels':[[x,y] for x,y in sorted(head,key=lambda q:(q[1],q[0]))],'protected_boot_pixels':[[x,y] for x,y in sorted(boots,key=lambda q:(q[1],q[0]))],'near_hand_source_rows':near_rows,'far_hand_source_rows':far_rows,'near_arm_authored_integer_stitches_source_y_destination_y':near_map,'far_arm_authored_integer_stitches_source_y_destination_y':far_map,'boot_occlusion':boot_overlaps,'all_nonidentical_authored_overlap':collisions,'primary':primary,'secondary':secondary,'secondary_active':True,'primary_rgba':'#'+bytes(dst[tuple(primary)]).hex(),'secondary_rgba':'#'+bytes(dst[tuple(secondary)]).hex(),'tool':{'view':'canonical_east','origin':primary,'rotation':angle,'grip_primary':[14,32],'grip_secondary':[14,24],'working_edge':[24,9],'edge_native':edge,'edge_relative_to_feet47':[(edge[0]-32)*47/56,(edge[1]-60)*47/56]},'palette_is_original_source_only':True,'boot_pixels_exact':True,'head_identity_pixels_rigid_exact':True,'pixel_changes':len(patches),'new_silhouette_opaque':sum(c[3]>0 for c in dst.values()),'timing_ms':{'duration':475,'contact':190,'starts':[0,150,190,230,400]},'pixels_not_anatomy_certificate':True}
    folder=HERE/'body/down'/('contact02' if key==2 else 'settle03')
    write(folder/'plan.json',row)
    write(folder/'patch.json',[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':patches,'reason':'Own authored bowed torso contact/settle. Rigid head identity and literal palms/cuffs are connected by source-palette neck, shoulder, cloth and hip joins; fixed original boots occlude listed arm edges. No tool change, runtime fit, new light, target/actor move, or retiming.'}])
    plans.append({k:row[k] for k in ['pose','pixel_changes','new_silhouette_opaque','primary','secondary','boot_occlusion','tool']})
write(HERE/'design_south01.json',{'scope':'Own south contact2 and settle3 prototype only, visual QA before Main.0/1/4 untouched; no SE/SW expansion yet.','base_profile':{'path':'res://'+BASE.relative_to(PROJECT).as_posix(),'sha256':sha(BASE)},'source':{'path':'res://'+SOURCE.relative_to(PROJECT).as_posix(),'sha256':sha(SOURCE)},'poses':plans,'included_generations_limit':0,'included_generations_spent':0,'usd':0,'paid_fallback':False})
write(HERE/'ledger.json',{'stage':'mining_tile_contact01_south_authored_free','ai_generation_limit':0,'included_generations_spent':0,'usd_spent':0,'paid_fallback':False,'workbench_operations':[],'scope':'Own free source edits only; previous approved mining budgets and files remain immutable.'})
print(json.dumps(plans))
