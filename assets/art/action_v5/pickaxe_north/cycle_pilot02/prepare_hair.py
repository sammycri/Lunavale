"""Map the authorized same hair decisions to existing articulated heads. No PNG writes."""
from pathlib import Path
from PIL import Image
import json,hashlib
HERE=Path(__file__).resolve().parent;BASE=HERE.parent
source=json.loads((BASE/'hair_identity_revision01/changes.json').read_text())[0]['pixels']
specs=[('phase020','286d9b4a-db57-43e3-b261-dd725dd2ad4d'),('phase028945','23376a82-199b-4f3f-b5c2-f2c8b75f86b8')]
for label,drawing in specs:
    folder=HERE/'hair_revisions'/label;folder.mkdir(parents=True,exist_ok=True)
    if (folder/'receipt.json').exists():raise RuntimeError('preserve existing receipt')
    im=Image.open(BASE/'cycle_pilot01/poses'/label/'contact_base.png').convert('RGBA')
    pixels=[];mismatches=[];already=[]
    for x,y,old,new in source:
        yy=y+2 if label=='phase020' else y+1+(x>=40)
        actual='#'+''.join(f'{v:02x}' for v in im.getpixel((x,yy)))
        if actual==new:already.append([x,yy,actual]);continue
        if label=='phase028945' and (x,yy) in [(40,14),(40,25)]:
            # Manually reviewed pitch seam: overlapping real hair commands use
            # warm-mid at40,14 and shadow at40,25. Both remain hair, not ears/neck.
            expected={(40,14):'#62321fff',(40,25):'#3d1e17ff'}[(x,yy)]
            if actual!=expected:raise RuntimeError('authored exception source drift')
            pixels.append([x,yy,actual,new]);continue
        if actual!=old:mismatches.append([x,yy,old,actual,new])
        else:pixels.append([x,yy,old,new])
    if mismatches:raise RuntimeError(json.dumps({'label':label,'mismatches':mismatches}))
    changes=[{'operation':'patch_pixels','view':label+suffix,'layer':'Body - acted north core and fixed lower body','frames':[1],'pixels':pixels,'reason':'Same restricted accepted.08 crown/tufts/broken curved highlight decisions following this authored head pitch; no torso/neck/ear/arm/tool/socket changes.'} for suffix in ['-body','-base']]
    (folder/'changes.json').write_text(json.dumps(changes,indent=2)+'\n')
    (folder/'already_target_color.json').write_text(json.dumps(already,indent=2)+'\n')
    (folder/'request.json').write_text(json.dumps({'source_id':drawing,'phase':.2 if label=='phase020' else .28945,'status':'prepared_not_sent','cost':{'included':0,'usd':0},'same_patch_points':len(pixels),'head_mapping':'dy+2 from.08' if label=='phase020' else 'dy+1 left,dy+2 x>=40 from.08','shared_debit':'Root Sretry846->845 independent'},indent=2)+'\n')
    print(label,len(pixels),'guarded decisions; no PNG written')
