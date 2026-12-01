"""Validate only literal CPU proposal packaging and prior-source preservation."""
from pathlib import Path
import hashlib,json
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
reference=json.loads((HERE/'resolved_reference.json').read_text())
inspection=json.loads((HERE/'inspection.json').read_text())
checks=[]
def check(label,value):checks.append({'label':label,'pass':bool(value)})
for path,digest in inspection['protected_before'].items():check('prior/'+path,sha(ROOT/path)==digest)
for item in reference['inventory']:check('PNG/'+item['path'],sha(ROOT/item['path'].removeprefix('res://'))==item['sha256'])
for entry in (0,1,2,4,5,6):
    candidate=json.loads((HERE/f'source{entry}_proposal01/candidate.json').read_text())
    keys=candidate['selection']['source_keys'];frames=candidate['clip']['frames']
    check(f'N{entry}/entry_literal',frames[0]==reference['states']['run']['frames'][entry])
    check(f'N{entry}/terminal_idle_literal',frames[-1]==reference['states']['idle']['frames'][0])
    check(f'N{entry}/own_transition_only',candidate['clip']['transition_from']=={'state':'run','frames':[entry]})
    check(f'N{entry}/every_frame_literal',all(f==reference['states'][k['state']]['frames'][k['index']] for f,k in zip(frames,keys)))
    check(f'N{entry}/positive_holds',all(v>0 for v in candidate['selection']['holds_ms']))
    check(f'N{entry}/duration_exact_ms',round(candidate['duration_seconds']*1000)==sum(candidate['selection']['holds_ms']))
    timeline=json.loads((HERE/f'source{entry}_proposal01/timeline_samples.json').read_text())
    check(f'N{entry}/all_keys_present_in_30hz_diagnostic',set(v['selected_frame'] for v in timeline['samples'])==set(range(len(frames))))
audit={'scope':'CPU packaging/source integrity only; not artistic/controller/cadence acceptance','checks':checks,
       'passed':sum(c['pass'] for c in checks),'failures':[c for c in checks if not c['pass']],
       'prior_files_preserved':len(inspection['protected_before']),'resolved_png_records':len(reference['inventory']),
       'new_game_pixels':0,'new_jobs':0,'usd':0,'Godot':False,'GPU':False,'runtime_baseline_closed':False,
       'N3_N7_proposals_and_indices_untouched':True,'L_hold_not_executed':True}
(HERE/'audit.json').write_text(json.dumps(audit,indent=2)+'\n',encoding='utf-8')
assert not audit['failures']
files=[{'path':p.relative_to(HERE).as_posix(),'sha256':sha(p),'bytes':p.stat().st_size} for p in sorted(HERE.rglob('*'))
       if p.is_file() and p.name!='index.json' and p.suffix!='.import' and '__pycache__' not in p.parts]
(HERE/'index.json').write_text(json.dumps({'scope':'Six remaining N CPU candidate outputs only; no runtime freeze',
 'files':files,'file_count':len(files),'included':0,'usd':0},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'checks':len(checks),'passed':audit['passed'],'failures':audit['failures'],'files':len(files),
                  'index_sha256':sha(HERE/'index.json')}))
