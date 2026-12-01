"""Author exact guarded Workbench commands. Python does not paint game pixels."""
from pathlib import Path
import hashlib
import json
from PIL import Image

HERE=Path(__file__).resolve().parent
BASE=HERE.parents[1]/'C1/body_base.png'
SOURCE_ID='e439bc75-312b-4b86-9c68-21fadaaaec9d'
PAL={'.':'#00000000','o':'#060303ff','n':'#0c1418ff','d':'#143337ff','m':'#1c4949ff','t':'#255650ff',
     's':'#df8950ff','k':'#fdb77dff','l':'#fac891ff','r':'#f39050ff','e':'#e37a40ff',
     'c':'#edcfa4ff','C':'#fae9c6ff','a':'#c59567ff','q':'#d9a876ff','G':'#9a773fff'}
arms={}
parts={}


def stamp(part,x,y,rows):
    points=parts.setdefault(part,{})
    for j,row in enumerate(rows):
        for i,c in enumerate(row):
            if c!=' ':
                p=(x+i,y+j)
                points[p]=PAL[c]
                arms[p]=PAL[c]


# Far shoulder36,33 -> elbow40,36..38 -> real hand around36,37.
stamp('far_arm',34,31,[
    '  nn',
    ' ndmn',
    'ndmttn',
    'dmtttmn',
    ' nttttmn',
    '  ntttCn',
    '   nccGn',
    '    nnn',
])
# Close complete palm with highlights and a visible right-side cream cuff.
stamp('far_arm',33,35,[
    '  ookoo',
    ' okllacn',
    ' skllqcn',
    '  okeaGn',
    '   ooGn',
])
# Cloth exposed below the old far cuff, INSIDE the approved arm mask only.
# This restores the small shirt area hidden by the previous source arm; it is
# not a new limb and does not change the literal core layer beneath it.
stamp('far_cloth_restore',36,40,['mtn','mn','n'])

# Near sleeve keeps the cap29,33, opens towards25,37 and returns to28,40.
stamp('near_arm',23,31,[
    '     nnn',
    '    ndmmn',
    '   ndmttn',
    '  ndmttmn',
    ' ndmttmdn',
    'ndmttmdn',
    'ndttmcCn',
    ' nmcccGn',
    '  ncaGn',
    '   nnn',
])
stamp('near_arm',26,38,[
    '  ooo',
    ' oklln',
    ' sklln',
    ' okren',
    '  ooo',
])

boxes={'near_arm':[22,30,33,45],'far_arm':[32,30,43,44],'far_cloth_restore':[32,30,43,44]}
for name,points in parts.items():
    l,t,r,b=boxes[name]
    assert all(l<=x<=r and t<=y<=b for x,y in points),name
im=Image.open(BASE).convert('RGBA')
hex_rgba=lambda c:'#'+bytes(c).hex()
pixels=[[*p,hex_rgba(im.getpixel(p)),color] for p,color in arms.items() if hex_rgba(im.getpixel(p))!=color]
changes=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':pixels,'reason':'One G1 static: articulated complete sleeves/cuffs/palms, literal C1 core/feet, protected masks.'}]
native=json.loads((HERE/'evidence/native_zero_result.json').read_text())
request={'status':'authorized_single_free_G1_saved_before_Workbench','source_id':SOURCE_ID,'source_path':'../../C1/body_base.png',
         'source_sha256':hashlib.sha256(BASE.read_bytes()).hexdigest(),'included':0,'usd':0,'new_unique_poses':1,
         'changes':changes,'arm_pixels':[[*p,c] for p,c in sorted(arms.items(),key=lambda v:(v[0][1],v[0][0]))],
         'part_pixels':{name:[[*p,c] for p,c in sorted(points.items())] for name,points in parts.items()},
         'approved_maximum_boxes_inclusive':boxes,'explicit_edit_mask':[[x,y] for x,y in sorted(arms)],
         'front_regions_inclusive':[[25,37,31,42],[33,35,40,39]],
         'native_tool_origin_fixed':native['native_primary_origin_fixed'],'native_geometric_secondary_NOT_measured_palm':native['native_geometric_secondary_not_palm'],
         'rotation':native['rotation'],'phase_observer':native['phase'],'tip_world_ZERO':native['working_tip'],
         'planned_skin_regions_only_not_yet_measured':{'P':[28,40],'S':[36,37]},
         'protected':['entire literal core PNG','head/jaw y0..30 in composed source','lowerbody y45..63','all pixels outside old/new arm masks','pivot32,60','registration0,0','tool bitmap/anchors/profile'],
         'scope':'One static G1. No other pose, active interval, cycle, GPU/import or publication authorized.'}
(HERE/'request.json').write_text(json.dumps(request,indent=2)+'\n')
(HERE/'changes.json').write_text(json.dumps(changes,separators=(',',':'))+'\n')
(HERE/'body_base_reference.png').write_bytes(BASE.read_bytes())
(HERE/'ledger.json').write_text(json.dumps({'status':'single_G1_request_prepared_before_free_edit','included':0,'usd':0,'generation_jobs':0,'unique_poses':1,'Workbench_executed':False,'GPU':False,'import':False,'cycle_approved':False},indent=2)+'\n')
print(json.dumps({'changed_pixels':len(pixels),'explicit_mask_points':len(arms),'maximum_boxes_preserved':True,'new_game_pixels_local':0}))
