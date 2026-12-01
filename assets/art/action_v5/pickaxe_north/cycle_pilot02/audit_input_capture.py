from pathlib import Path
from PIL import Image,ImageDraw
import json,hashlib
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4];OUT=HERE/'evidence/input_gpu01'
d=json.loads((OUT/'result.json').read_text());checks=[]
def check(name,value):checks.append({'name':name,'pass':bool(value)})
check('941technical_checks_zero_findings',d['checks']==941 and not d['failures'])
check('272sources_before_after_equal',len(d['sources_before'])==272 and d['sources_before']==d['sources_after'])
for path,digest in d['sources_before'].items():
    source=ROOT/path.removeprefix('res://');snapshot=OUT/'source_snapshot'/path.removeprefix('res://')
    check('source_current_snapshot_'+path,hashlib.sha256(source.read_bytes()).hexdigest()==digest==hashlib.sha256(snapshot.read_bytes()).hexdigest())
check('95native_imported_sources',len(d['native_imports'])==95 and all(r['resource_path']==r['path'] for r in d['native_imports']))
check('96continuous_sourceframes',len(d['frames'])==96 and all((OUT/'frames'/f'{i:04d}.png').is_file() and Image.open(OUT/'frames'/f'{i:04d}.png').size==(960,540) for i in range(96)))
check('twohits_oneempty',[(r['expected_hit'],len(r['effects'])) for r in d['observations'] if r['event']=='strike']==[(True,1),(True,1),(False,0)])
check('empty_noenergychange',all(r['energy_before']==r['energy_after'] for r in d['observations'] if r['event']=='strike' and not r['expected_hit']))
check('native_normal_project_preserved',d['sources_before']['res://project.godot']=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06')
for stem,start in [('second_consecutive32_47',32),('empty_consecutive64_79',64)]:
    sheet=Image.new('RGBA',(800,252),(32,54,43,255));draw=ImageDraw.Draw(sheet)
    for local,index in enumerate(range(start,start+16)):
        row=d['frames'][index];x=local%8*100;y=local//8*126;draw.text((x+2,y+2),str(index)+' '+str(round(row['motion']['phase'],4)),fill=(228,211,162,255));sheet.alpha_composite(Image.open(OUT/'native_crops'/f'{index:04d}.png').convert('RGBA'),(x+2,y+24))
    sheet.save(OUT/(stem+'_1x.png'));sheet.resize((3200,1008),Image.Resampling.NEAREST).save(OUT/(stem+'_4x.png'))
steel={(73,88,93),(120,140,143),(185,200,189)}
copper=Image.open(ROOT/'assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png').convert('RGBA');overlap=sorted(set(p[:3] for p in copper.get_flattened_data() if p[3])&steel)
check('steel_counter_no_copper_palette_conflict',not overlap)
counts=[]
for row in d['frames']:
    n=sum(p[:3] in steel for p in Image.open(OUT/'native_crops'/f"{row['frame']:04d}.png").convert('RGBA').get_flattened_data())
    counts.append({'frame':row['frame'],'case':row['case'],'state':row['motion']['state'],'phase':row['motion']['phase'],'exact_steel_palette_pixels':n,'limitation':'Diagnostic only. Does not certify toolshape, arc, anatomy, correctimpactorreadability; actual screenshots remain authority.'})
out={'scope':'Captured actualMain/input sources/media audit only; art explicitly retained. No newruntime/pose/trajectory edits.','passed':sum(r['pass'] for r in checks),'failed':sum(not r['pass'] for r in checks),'checks':checks,'steel_palette_overlap_with_copper':overlap,'visible_steel_diagnostic':counts,'personal_save_accessed':False,'included':0,'usd':0}
(OUT/'capture_audit.json').write_text(json.dumps(out,indent=2)+'\n');print(json.dumps({'audit_passed':out['passed'],'audit_failed':out['failed'],'first16steel':[(r['frame'],r['exact_steel_palette_pixels']) for r in counts[:16]]}));raise SystemExit(1 if out['failed'] else 0)
