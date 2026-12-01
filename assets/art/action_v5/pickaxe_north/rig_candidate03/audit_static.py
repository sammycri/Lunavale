"""Read-only captured-pixel audit; exact crops/enlargements are evidence, not art."""
from pathlib import Path
from PIL import Image
import json,hashlib,math
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[4]
OUT=HERE.parent/'evidence/rig_candidate03'
OLD=HERE.parent/'evidence/contact_phase045'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
result=json.loads((OUT/'result.json').read_text(encoding='utf-8'))
checks=[]
def check(n,v):checks.append({'name':n,'pass':bool(v)})
check('capture_sources_before_equal_after',result['sources_before']==result['sources_after'])
for path,digest in result['sources_before'].items():
    local=ROOT/path.removeprefix('res://')
    snap=OUT/'source_snapshot'/path.removeprefix('res://')
    check('snapshot_and_current_'+path,sha(local)==sha(snap)==digest)
metal={(73,88,93,255),(120,140,143,255),(185,200,189,255)}
def steel_pixels(image):
    return [[x,y] for y in range(image.height) for x in range(image.width) if image.getpixel((x,y)) in metal]
def bbox(points):
    return [min(p[0] for p in points),min(p[1] for p in points),max(p[0] for p in points),max(p[1] for p in points)] if points else None
clean=Image.open(OUT/'contact_clean_1x.png').convert('RGBA')
check('capture_canvas960x540',clean.size==(960,540))
records={}
for name,rect in [('new_main',(305,252,385,332)),('new_context',(455,252,535,332)),('new_disarmed',(175,252,255,332))]:
    crop=clean.crop(rect);points=steel_pixels(crop)
    crop.save(OUT/(name+'_1x.png'))
    crop.resize((320,320),Image.Resampling.NEAREST).save(OUT/(name+'_4x.png'))
    records[name]={'crop_rect':rect,'steel_pixels':len(points),'steel_bbox_in_crop':bbox(points),'derived_exactly_from':'contact_clean_1x.png','source_sha256':sha(OUT/'contact_clean_1x.png')}
oldclean=Image.open(OLD/'contact_clean_1x.png').convert('RGBA')
crop=oldclean.crop((325,282,405,362));points=steel_pixels(crop)
crop.save(OUT/'old_N02_body_main_1x.png');crop.resize((320,320),Image.Resampling.NEAREST).save(OUT/'old_N02_body_main_4x.png')
records['previous_N02_body_main']={'crop_rect':[325,282,405,362],'steel_pixels':len(points),'steel_bbox_in_crop':bbox(points),'source_sha256':sha(OLD/'contact_clean_1x.png'),'different_rigid_angle_and_actual_matching_palms':True}
check('disarmed_body_has_zero_confounding_steel',records['new_disarmed']['steel_pixels']==0)
check('context_steel_equals_isolated_actor',records['new_context']['steel_pixels']==records['new_main']['steel_pixels'])
out={'scope':'Static source/renderer evidence. Steel counts describe visible pixels only; they cannot approve recognition, anatomy or temporal readability.','checks':checks,'passed':sum(c['pass'] for c in checks),'failed':sum(not c['pass'] for c in checks),'fields':records,'visible_judgment':'New lateral silver head is distinguishable to the right of shoulder and improves on old N.45; still a narrow projected edge and most shaft/palms are legitimately occluded. Restricted input for independent visual review only. No gesture acceptance.','limits':['Single phase.45 only, no authored fullbody/cycle.','Nominal-chain margins are less than1native on right; do not relax lengths.','End-active shaft clearance is only0.331worldpx, potential fractional raster touch.','N02 naturalwalk matrix is not evidence for new rotation law.','Static copper position is a preset queue example, no hit/World/input/LOS.','CanonicalM25 discrepancy is intentional; dynamictip error is separately recorded.']}
(OUT/'audit.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'passed':out['passed'],'failed':out['failed'],'fields':records}))
raise SystemExit(1 if out['failed'] else 0)
