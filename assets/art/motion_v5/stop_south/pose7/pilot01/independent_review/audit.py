"""Read-only review of frozen S7 capture; writes only this review's evidence."""
from pathlib import Path
import hashlib,json
import numpy as np
from PIL import Image,ImageDraw,ImageFont

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if(p/'project.godot').exists())
E=ROOT/'assets/art/motion_v5/evidence/stop_south_pose7_pilot01_attempt02'
report=json.loads((E/'result.json').read_text(encoding='utf8'))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
sources=[]
for path,digest in report['sources_before'].items():
    rel=path.removeprefix('res://');snapshot=E/'source_snapshot'/rel;current=ROOT/rel
    sources.append({'path':path,'before':digest,'after':report['sources_after'][path],
        'snapshot':sha(snapshot),'snapshot_matches':sha(snapshot)==digest,
        'current_observed':sha(current),'current_matches_captured':sha(current)==digest})
assert all(s['before']==s['after']and s['snapshot_matches']for s in sources)
v4=json.loads((E/'source_snapshot/assets/art/motion_v4/catalog.json').read_text())
actual=v4['actors']['hero']['states']['run']['down']['frames'][7]
entry=report['candidate']['clip']['frames'][0]
rect=(210,280,290,360)
def crop(index):return Image.open(E/f'frames/{index:05d}.png').convert('RGBA').crop(rect)
cuts=[]
for previous,first in [(26,27),(80,81),(134,135)]:
    difference=int(np.any(np.asarray(crop(previous))!=np.asarray(crop(first)),axis=2).sum())
    cuts.append({'outgoing':previous,'entry':first,'occupied80x80_crop_different_pixels':difference,'same_source_path':actual['path']==entry['path'],'metadata_registration_equal':actual['registration_offset']==entry['registration_offset']})
end_differences=int(np.any(np.asarray(crop(32))!=np.asarray(crop(33)),axis=2).sum())
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',12)
sheet=Image.new('RGB',(600,110),(28,48,40));draw=ImageDraw.Draw(sheet)
for column,frame in enumerate([26,27,29,30,32,33]):
    draw.text((column*100+5,1),f'{frame}: '+report['timeline'][frame]['state'],fill=(228,211,162),font=font)
    sheet.paste(crop(frame).convert('RGB'),(column*100+10,22))
sheet.save(HERE/'cut_and_support_1x.png');sheet.resize((1800,330),Image.Resampling.NEAREST).save(HERE/'cut_and_support_3x.png')
facts=[]
for frame in report['candidate']['clip']['frames']:
    path=E/'source_snapshot'/frame['path'].removeprefix('res://');image=Image.open(path).convert('RGBA')
    bbox=image.getbbox();facts.append({'source':frame['path'],'bbox_for_diagnosis_only':bbox,'lowest_opaque_native_y':bbox[3]-1,'candidate_registration':frame['registration_offset']})
result={'verdict':'retained_entry_transform_and_support_no_controller',
    'scope':'Independent read-only review of frozen stationary art bench, not controller/physics/publication. No GPU, generation or source edits.',
    'source_count':len(sources),'frozen_sources_all_exact':True,'sources':sources,
    'actual_run7_from_captured_v4':actual,'candidate_entry':entry,'cut_crop':list(rect),'cuts':cuts,
    'run_entry_vertical_origin_delta_logical':round((350.25-60*47/56+4*47/56))-round(350.25-60*47/56),
    'raw1_opaque_support_fact':facts[1],'all_candidate_source_bounds':facts,'bbox_used_for_repositioning':False,
    'idle32_to33_differences':end_differences,
    'selection_reading':'Raw2..7 excluded from actual candidate; selected raw1 lowers arms and raw8 closes stance. No extra alternating stride in selected tail, but first entry jumps upward and raw1 is above the support line, so overall pilot is retained.',
    'source_snapshots_preserve_old_candidate_if_current_changes':True,
    'artifact_hashes':{name:sha(E/name)for name in ['result.json','audit.json','strip_1x.png','entry_to_idle_3x.png','review.mp4']}}
(HERE/'audit.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
print(json.dumps({'sources':len(sources),'snapshot_exact':True,'registration_real':actual['registration_offset'],'entry':entry['registration_offset'],'cuts':cuts,'idle_tail_difference':end_differences},indent=2))
