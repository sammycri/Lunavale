"""One free static body. Explicit pixel decisions sent to Workbench, no local art."""
from pathlib import Path
from PIL import Image
import json,hashlib
HERE=Path(__file__).resolve().parent;BASE=HERE.parent/'C1/body_base.png';SOURCE_ID='e439bc75-312b-4b86-9c68-21fadaaaec9d'
PAL={'.':'#00000000','o':'#060303ff','n':'#0c1418ff','d':'#143337ff','m':'#1c4949ff','t':'#255650ff','v':'#1e5151ff',
 's':'#df8950ff','k':'#fdb77dff','l':'#fac891ff','r':'#f39050ff','e':'#e37a40ff',
 'c':'#edcfa4ff','C':'#fae9c6ff','a':'#c59567ff','q':'#d9a876ff','G':'#9a773fff'}
def hx(p):return '#'+bytes(p).hex()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
arms={}
def stamp(x,y,rows):
 for j,row in enumerate(rows):
  for i,c in enumerate(row):
   if c!=' ':arms[(x+i,y+j)]=PAL[c]

# Far cap at36,33 -> lower-right elbow39,40 -> secondary34,40.
# The upper arm stays attached to the accepted cap. Its lower forearm reaches
# left across the shirt; no far arm is added beside the face.
stamp(34,31,[
 '  nn',
 ' ndmn',
 'ndmttn',
 'dmtttmn',
 ' nttttn',
 ' nmtttmn',
 '  ntttmn',
 '  nmttmn',
 '   nttmn',
 '    nmn',
 '     nn',
])
# Far wrist cuff and palm use the same orientation as C1 (same75deg grip).
# The skin is an entire connected fist volume, not one socket-colored pixel.
stamp(32,38,[
 ' ookoo',
 'okllacn',
 'skllqcn',
 ' okeaGn',
 '  ooGn',
])

# Near cap29,33 -> elbow23,38 -> primary26.259,41.996. The cream cuff is
# diagonal between the bent sleeve and closed hand, with a visible lower edge.
stamp(21,31,[
 '       nnn',
 '      ndmmn',
 '     ndmttn',
 '    ndmttmn',
 '   ndmttmdn',
 '  ndmttmdn',
 ' ndmttmdn',
 'ndmttmdn',
 'ndttmcCn',
 ' nmcccGn',
 '  ncaGn',
 '   nnn',
])
stamp(24,40,[
 ' ooo',
 'oklkn',
 'sllkn',
 'okren',
 ' ooo',
])

im=Image.open(BASE).convert('RGBA')
patch=[[*p,hx(im.getpixel(p)),v]for p,v in arms.items()if hx(im.getpixel(p))!=v]
changes=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':patch,
 'reason':'One authorized free C2 static on literal accepted C1 base. Articulate both sleeve-elbow-forearm-cuff-palm chains at real lower grips. Preserve all pixels outside exact arm mask, no tool embedded or head/body/feet translation.'}]
req={'source_id':SOURCE_ID,'source_path':'../C1/body_base.png','source_sha256':sha(BASE),
 'accepted_reference_composite':'../C1/composite.png','accepted_reference_sha256':sha(HERE.parent/'C1/composite.png'),
 'one_new_body_pose':True,'included_cost':0,'usd':0,'changes':changes,
 'arm_pixels':[[*p,c]for p,c in sorted(arms.items(),key=lambda x:(x[0][1],x[0][0]))],
 'front_regions':[[24,40,28,44],[23,38,26,41],[32,38,38,42]],
 'primary':[26.259345331560265,41.99570743404177],'secondary':[33.98675194187281,39.9251550732216],
 'rotation_deg':75,'tip_logical':[16,-12],
 'approximate_drawing_volumes':{'near_cap':[29,33],'near_elbow':[23,38],'far_cap':[36,33],'far_elbow':[39,40]},
 'scope':'Only static C2 endpoint. No curve/interval/continuity/bind/Main/cycle/publication acceptance.'}
(HERE/'request.json').write_text(json.dumps(req,indent=2),encoding='utf8')
(HERE/'changes.json').write_text(json.dumps(changes,separators=(',',':')),encoding='utf8')
(HERE/'body_base_reference.png').write_bytes(BASE.read_bytes())
print('Saved guarded free C2 request:',len(patch),'changedpixels,',len(arms),'explicitarm pixels, head/feet unchanged outside mask.')
