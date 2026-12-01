"""Exact crops/snapshot audit of the one-hair pilot, no visual acceptance."""
from pathlib import Path
from PIL import Image
from hashlib import sha256
import json
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4]
OUT=HERE/'evidence/main_comparison'
d=json.loads((OUT/'result.json').read_text(encoding='utf-8'))
checks=[]
def check(n,v):checks.append({'name':n,'pass':bool(v)})
sha=lambda p:sha256(p.read_bytes()).hexdigest()
check('sources_before_after_equal',d['sources_before']==d['sources_after'])
for path,digest in d['sources_before'].items():check('snapshot_current_'+path,sha(ROOT/path.removeprefix('res://'))==sha(OUT/'source_snapshot'/path.removeprefix('res://'))==digest)
image=Image.open(OUT/'head_comparison_1x.png').convert('RGBA')
heads=[];records=[]
for name,x in [('neutral',155),('retained008',465),('revised008',775)]:
    main=[x-40,157,x+40,237];head=[x-18,175,x+22,215]
    crop=image.crop(main);crop.save(OUT/(name+'_main_1x.png'));crop.resize((320,320),Image.Resampling.NEAREST).save(OUT/(name+'_main_4x.png'))
    small=image.crop(head);small.save(OUT/(name+'_head_1x.png'));small.resize((160,160),Image.Resampling.NEAREST).save(OUT/(name+'_head_4x.png'));heads.append(small)
    records.append({'label':name,'main_crop_rect':main,'head_crop_rect':head,'source_png':'head_comparison_1x.png','source_sha256':sha(OUT/'head_comparison_1x.png'),'method':'Exact viewport crops,4xnearest only'})
strip=Image.new('RGBA',(120,40))
for i,crop in enumerate(heads):strip.paste(crop,(i*40,0))
strip.save(OUT/'head_strip_1x.png');strip.resize((480,160),Image.Resampling.NEAREST).save(OUT/'head_strip_4x.png')
out={'scope':'One phase.08 hair pilot and exact headcomparison. No continuous bodycycle/impact acceptance.','checks':checks,'passed':sum(v['pass'] for v in checks),'failed':sum(not v['pass'] for v in checks),'sources':len(d['sources_before']),'derived_crops':records,'strip_order':['neutral0','retained.08','revised.08'],'neutral_and_other_phases_untouched':True,'included':0,'usd':0}
(OUT/'audit.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'passed':out['passed'],'failed':out['failed'],'sources':out['sources']}))
raise SystemExit(1 if out['failed'] else 0)
