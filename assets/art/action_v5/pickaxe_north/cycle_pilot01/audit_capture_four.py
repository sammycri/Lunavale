"""Actual captures and exact crops only. Does not certify anatomy or a cycle."""
from pathlib import Path
from PIL import Image
from hashlib import sha256
import json
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4]
OUT=HERE.parent/'evidence/cycle_pilot01_four'
result=json.loads((OUT/'result.json').read_text(encoding='utf-8'))
checks=[]
def check(n,v):checks.append({'name':n,'pass':bool(v)})
hashfile=lambda p:sha256(p.read_bytes()).hexdigest()
check('before_after_sources_equal',result['sources_before']==result['sources_after'])
for path,digest in result['sources_before'].items():
    current=ROOT/path.removeprefix('res://');snapshot=OUT/'source_snapshot'/path.removeprefix('res://')
    check('snapshot_current_'+path,hashfile(current)==hashfile(snapshot)==digest)
image=Image.open(OUT/'four_clean_1x.png').convert('RGBA')
metal={(73,88,93,255),(120,140,143,255),(185,200,189,255)}
steel=lambda im:sum(p in metal for p in im.get_flattened_data())
records=[];bottoms=[]
for i,name in enumerate(['phase000','phase008','phase020','phase028945']):
    x=110+220*i
    main_rect=[x-40,137,x+40,217];context_rect=[x-40,247,x+40,327]
    crop=image.crop(main_rect);crop.save(OUT/(name+'_main_1x.png'));crop.resize((320,320),Image.Resampling.NEAREST).save(OUT/(name+'_main_4x.png'))
    context=image.crop(context_rect);context.save(OUT/(name+'_context_1x.png'));context.resize((320,320),Image.Resampling.NEAREST).save(OUT/(name+'_context_4x.png'))
    arms=Image.open(HERE/'poses'/name/'contact_rear_arms.png').convert('RGBA')
    arms.resize((256,256),Image.Resampling.NEAREST).save(OUT/(name+'_arms_4x.png'))
    bottoms.append(crop.crop((0,57,80,80)).tobytes())
    check(name+'_body_no_confounding_metal',steel(Image.open(HERE/'poses'/name/'contact_body.png').convert('RGBA'))==0)
    records.append({'id':name,'main_crop':main_rect,'context_crop':context_rect,'main_visible_metal_pixels':steel(crop),'context_visible_metal_pixels':steel(context),'source_sha256':hashfile(OUT/'four_clean_1x.png'),'crop_method':'Exact viewport crop;4x/arms4x nearest only, no repaint/actor changes'})
check('protected_lower_rendered_regions_equal',all(v==bottoms[0] for v in bottoms))
frames=sorted((OUT/'hold_frames').glob('*.png'))
check('holds56actual_png_frames',len(frames)==56)
for hold in range(7):
    group=frames[hold*8:(hold+1)*8]
    check('hold_'+str(hold)+'_same_exact_image',len({hashfile(p) for p in group})==1)
for a,b in [(0,48),(8,40),(16,32)]:check('reverse_same_pose_'+str(a),hashfile(frames[a])==hashfile(frames[b]))
check('hold_metadata_describes_sparse_presentation',len(result['hold_presentation'])==56 and all(v['presentation_only_not_actual_action_time'] for v in result['hold_presentation']))
out={'scope':'Four source milestones and explicit diagnostic holds. No actual0.42s bodycycle or intermediate anatomy/coverage/temporal-readability acceptance.','checks':checks,'passed':sum(c['pass'] for c in checks),'failed':sum(not c['pass'] for c in checks),'fields':records,'frames':[{'file':p.relative_to(OUT).as_posix(),'sha256':hashfile(p)} for p in frames],'overhead_phase016_drawn':False,'visual_review':'visual_review.md','included':0,'usd':0}
(OUT/'audit.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'passed':out['passed'],'failed':out['failed'],'sources':len(result['sources_before']),'fields':records}))
raise SystemExit(1 if out['failed'] else 0)
