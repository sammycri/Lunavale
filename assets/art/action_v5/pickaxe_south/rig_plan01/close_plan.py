"""Local document/index closure only; never invokes Godot or reads runtime."""
from pathlib import Path
import json,hashlib
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE/'index.json').exists(),'Preserve closed study'
base=ROOT/'docs/evidence/e1_pickaxe_remaining_views_inventory_20261021'
index=base/'index.json';expected='ad0a99a1fbd6184897f97b3b064a22e173501e69250cc4a91ce660340396e7ed'
assert sha(index)==expected
records=json.loads(index.read_text(encoding='utf-8'))['files']
changed=[x['path'] for x in records if sha(base/x['path'])!=x['sha256']]
proposal=json.loads((HERE/'proposal.json').read_text(encoding='utf-8'))
refs=proposal['source_hashes'];ref_changes=[p for p,h in refs.items() if sha(ROOT/p)!=h]
assert not changed and not ref_changes
out={'scope':'document/art-reference byte preservation only; no runtime/import baseline or tests',
     'inventory_index':str(index.relative_to(ROOT)).replace('\\','/'),'inventory_index_sha256':sha(index),
     'inventory_files_checked':len(records),'inventory_changed':changed,'art_reference_changed':ref_changes,
     'new_game_pixels':0,'jobs':0,'included_cost':0,'USD':0,'Workbench_Godot_tests_GPU_API_or_normal_profile_edits':False}
(HERE/'preservation.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
files=[{'path':str(p.relative_to(HERE)).replace('\\','/'),'sha256':sha(p),'bytes':p.stat().st_size} for p in sorted(HERE.rglob('*')) if p.is_file() and p.name!='index.json' and p.suffix!='.pyc' and '__pycache__' not in p.parts]
(HERE/'index.json').write_text(json.dumps({'scope':'S design/projection/rig proposal only, no sprite or profile approval','files':files},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'files':len(files),'index_sha256':sha(HERE/'index.json'),'inventory23_preserved':not changed,'runtime_read':False}))
