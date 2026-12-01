"""Audit/crop captured guide evidence only. Never edits source sprites."""
from pathlib import Path
from PIL import Image
import hashlib
import json

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[5]
result=json.loads((HERE/'result.json').read_text(encoding='utf-8'))
snapshot=json.loads((HERE/'snapshot_report.json').read_text(encoding='utf-8'))
checks=[]
def check(name,value): checks.append({'name':name,'pass':bool(value)})
def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def fields(path):
    source=Image.open(path).convert('RGBA')
    assert source.size==(960,540)
    return [source.crop((72+240*i,160,168+240*i,256)) for i in range(4)]
def sheet(paths,target):
    canvas=Image.new('RGBA',(384,96*len(paths)))
    for row,path in enumerate(paths):
        for col,field in enumerate(fields(HERE/path)): canvas.paste(field,(96*col,96*row))
    canvas.save(HERE/target)
    return {'path':target,'source_paths':paths,'columns':['empty_fullbody','near_fullbody','far_fullbody','diagnostic_rig'],
            'crop_ltrb_per_column':[[72+240*i,160,168+240*i,256] for i in range(4)],
            'scale':1,'changes':'Exact captured field crops and layout only; no source repaint or interpolation.'}

check('capture_checks_zero_failures',result['checks']==465 and not result['failures'])
check('eighteen_capture_hashes_stable',len(result['sources_before'])==18 and result['sources_before']==result['sources_after'])
check('snapshots_match_capture',len(snapshot['files'])==18 and all(sha(HERE/r['snapshot'])==r['sha256']==result['sources_before'][r['source']] for r in snapshot['files']))
check('ninety_frames_thirty_hz',len(result['frames'])==90 and all(r['frame']==i and abs(r['seconds']-i/30)<1e-10 for i,r in enumerate(result['frames'])))
check('focused_frames',all(r['focused'] for r in result['frames']))
check('exact_rendered_working_tip',all(s['tip_transform_error']<.0001 for r in result['frames'] for s in r['samples']))
check('north_registered_full_source',result['body_source_full_opaque'] and result['body_registration']==[0,2] and result['body_pivot']==[32,60])
check('no_partitions_queries_cost',result['target_queries']==0 and result['generation_cost']==0 and result['usd']==0 and result['tool_partitions']=='none; complete rigid source behind full body')
check('presets_not_actual_contact',result['preset_impacts_are_not_contacts'])
check('no_personal_save',not result['personal_save_accessed'])
check('ten_stills',len(result['stills'])==10)
log=(HERE/'capture.log').read_text(encoding='utf-8-sig')
check('capture_log_no_warning_or_error','WARNING:' not in log and 'ERROR:' not in log and 'SCRIPT ERROR:' not in log)
steel={(73,88,93),(120,140,143),(185,200,189)}
# Exact color tally is valid for the three non-diagnostic columns only: neither
# the original body nor copper has any of these steel colors. This is a pixel
# visibility observation, never an anatomy/contact proof.
reference_colors={}
for name,path in [('body','assets/art/motion_v3/hero/idle/up/00.png'),('copper','assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png')]:
    colors={p[:3] for p in Image.open(ROOT/path).convert('RGBA').get_flattened_data() if p[3]}
    reference_colors[name]=sorted(colors&steel)
check('steel_colors_distinct_from_reference_body_ore',all(not v for v in reference_colors.values()))
visibility=[]
for row in result['stills']:
    crops=fields(HERE/row['path'])
    pixels=[list(im.get_flattened_data()) for im in crops]
    visibility.append({'path':row['path'],
       'visual_phases':[s['visual_phase'] for s in row['samples']],
       'visible_steel_pixels_first_three_columns':[sum(p[:3] in steel for p in pixels[i]) for i in range(3)],
       'ore_visible_difference_pixels_static_equal_pose_only':[sum(a!=b for a,b in zip(pixels[0],pixels[i])) for i in (1,2)] if 'phase' in row else None})
dynamic=[]
for row in result['frames']:
    crops=fields(HERE/('frames/%05d.png'%row['frame']))
    counts=[sum(p[:3] in steel for p in crops[i].get_flattened_data()) for i in range(3)]
    dynamic.append({'frame':row['frame'],'seconds':row['seconds'],'phases':[s['visual_phase'] for s in row['samples']], 'visible_steel_pixels':counts})
check('head_not_entirely_hidden_in_recorded_frames',all(min(r['visible_steel_pixels'])>0 for r in dynamic))
derived=[]
derived.append(sheet([r['path'] for r in result['stills'][:6]],'key_phases_1x.png'))
derived.append(sheet([r['path'] for r in result['stills'][6:]],'withdrawal_1x.png'))
derived.append(sheet(['frames/%05d.png'%i for i in range(8,15)],'temporal_frames08_14_1x.png'))
derived.append(sheet(['frames/%05d.png'%i for i in range(15,22)],'temporal_frames15_21_1x.png'))
(HERE/'derived_provenance.json').write_text(json.dumps({'scope':'Crops/layout of existing captured PNGs only, native1x pixels. No source modifications.','sheets':derived},indent=2)+'\n',encoding='utf-8')
report={'scope':'Measured sources, capture cadence, rigid anchors and observed steel pixels only. Not accepted body, palms, leaning anatomy, contact, World/controller/input or production range.',
        'checks':checks,'passed':sum(c['pass'] for c in checks),'failed':sum(not c['pass'] for c in checks),
        'still_visibility':visibility,'frame_visibility':dynamic,
        'steel_pixel_minimum_recorded':min(min(r['visible_steel_pixels']) for r in dynamic),
        'comparison_limit':'Pixel counts do not measure3D height or prove that a visible fragment communicates a heavy strike to a human player. Preset hold clocks are not geometric/physical contacts.'}
(HERE/'audit.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'passed':report['passed'],'failed':report['failed'],'minimum_visible_steel_pixels':report['steel_pixel_minimum_recorded'],'source_snapshots':len(snapshot['files'])}))
raise SystemExit(1 if report['failed'] else 0)
