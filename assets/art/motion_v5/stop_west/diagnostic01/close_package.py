"""Focused integrity audit and local CPU index; no engine or asset mutation."""
from pathlib import Path
from copy import deepcopy
import json,hashlib
from PIL import Image
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda p,x:p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
assert not (HERE/'index.json').exists(),'Frozen package must not be replaced'
d=json.loads((HERE/'resolved.json').read_text(encoding='utf-8'));checks=[]
def check(label,ok):checks.append({'label':label,'pass':bool(ok)})
for p,h in d['resolution_source_hashes'].items():check('resolution source still exact: '+p,sha(ROOT/p)==h)
for row in d['inventory']:
    p=ROOT/row['path'].removeprefix('res://')
    check('source bytes '+row['state']+str(row['index']),sha(p)==row['sha256'])
    with Image.open(p) as im:check('canvas '+row['state']+str(row['index']),im.size==(64,64))
    check('pivot '+row['state']+str(row['index']),row['pivot']==[32,60])
    check('rect '+row['state']+str(row['index']),row['rect']==[0,0,64,64])
    check('west own view '+row['state']+str(row['index']),'/left/' in row['path'])
proposals=[]
for n in range(8):
    path=HERE/f'source{n}_proposal01/candidate.json';c=json.loads(path.read_text(encoding='utf-8'));clip=c['clip'];sel=c['selection']
    check(f'O{n} own input',clip['transition_from']=={'state':'run','frames':[n]})
    check(f'O{n} own first bitmap and metadata',clip['frames'][0]==d['states']['run']['frames'][n])
    check(f'O{n} exact terminal idle',clip['frames'][-1]==d['states']['idle']['frames'][0])
    check(f'O{n} literal selected metadata',all(f==d['states'][k['state']]['frames'][k['index']] for f,k in zip(clip['frames'],sel['source_keys'])))
    check(f'O{n} times cover all keys',len(sel['holds_ms'])==len(clip['frames'])==len(clip['phase_starts']))
    check(f'O{n} duration',abs(sum(sel['holds_ms'])/1000-c['duration_seconds'])<1e-12)
    starts=clip['phase_starts'];check(f'O{n} ordered finite phases',starts[0]==0 and all(0<=a<b<1 for a,b in zip(starts,starts[1:])))
    check(f'O{n} no new game pixels/job/registration/flip',sel['new_game_pixels']==sel['new_jobs']==sel['registration_changes']==0 and sel['flipped'] is False)
    check(f'O{n} open visual gate',bool(sel['open_visual_gate']) and not sel['approval_inherited'])
    for label in ('keys','timeline30hz','selection_comparison'):
        p=HERE/f'source{n}_{label}_1x.png';q=HERE/f'source{n}_{label}_3x.png'
        a=Image.open(p).convert('RGB');b=Image.open(q).convert('RGB')
        check(f'O{n} {label} exact nearest3x',b.size==(a.width*3,a.height*3) and b.tobytes()==a.resize(b.size,Image.Resampling.NEAREST).tobytes())
    proposals.append({'source_frame':n,'candidate':str(path.relative_to(HERE)).replace('\\','/'),'sha256':sha(path),'route':sel['route'],'holds_ms':sel['holds_ms']})
preserved=[]
for folder,filename,expected in [
    ('assets/art/action_v5/pickaxe_east/body_keyposes02/late_preparation_main_hold01','handoff_freeze.json','474e99712dae47c8fa2ce0001ea4f43667097b4fbcd7adf6f5a84a0edf2a6cc7'),
    ('assets/art/motion_v5/stop_north/remaining_cpu_proposals01','index.json','3f06586574b65411ed30ec1060beba6b4ff1ebd45765d1d6f92b0c127f297190')]:
    base=ROOT/folder;index=base/filename;check('prior index preserved: '+folder,sha(index)==expected)
    records=json.loads(index.read_text(encoding='utf-8'))['files'];mismatches=[]
    for r in records:
        p=base/r['path']
        if not p.is_file() or sha(p)!=r['sha256']:mismatches.append(r['path'])
    check('prior indexed packet preserved: '+folder,not mismatches)
    preserved.append({'path':folder+'/'+filename,'sha256':sha(index),'files_checked':len(records),'mismatches':mismatches})
project=ROOT/'project.godot';check('user project unchanged',sha(project)=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06')
failures=[x for x in checks if not x['pass']]
audit={'scope':'CPU source/metadata/package integrity only; not artistic, controller or timing acceptance','checks':len(checks),'passes':len(checks)-len(failures),'failures':failures,
       'details':checks,'proposals':proposals,'preserved_packets':preserved,'project_sha256':sha(project),'source_records':len(d['inventory']),
       'new_game_pixels':0,'new_jobs':0,'cost_USD':0,'Godot_or_GPU_or_import':False,'normal_catalog_launcher_runtime_edits':False,
       'visual_verdict':'Eight proposals open for independent CPU review. O0/O4/O5 landing/retraction and common walk→idle head/view discontinuity remain explicit.'}
dump(HERE/'audit.json',audit)
assert not failures,failures
dump(HERE/'preflight_notes.json',{'scope':'diagnostic script only','attempt01':'build_proposals.py had one unmatched string quote; Python failed parsing before executing any statement or creating candidates. The quote was corrected; attempt02 produced the eight proposals. No game source changed.','not_a_gameplay_or_asset_failure':True})
files=[]
for p in sorted(HERE.rglob('*')):
    if not p.is_file() or p.name=='index.json' or p.suffix=='.pyc' or '__pycache__' in p.parts or p.suffix=='.import':continue
    files.append({'path':str(p.relative_to(HERE)).replace('\\','/'),'sha256':sha(p),'bytes':p.stat().st_size})
dump(HERE/'index.json',{'scope':'Eight west stop proposals, literal CPU diagnostics only; no runtime freeze','files':files})
print(json.dumps({'integrity_checks':len(checks),'failures':len(failures),'indexed_files':len(files),'index_sha256':sha(HERE/'index.json'),'prior_packets_verified':preserved},ensure_ascii=False))
