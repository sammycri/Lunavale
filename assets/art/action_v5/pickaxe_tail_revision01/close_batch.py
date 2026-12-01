"""Close candidates and verify only their exact references; no engine/tests/service calls."""
from pathlib import Path
import json,hashlib,re
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[3];PLAN=HERE.parent/'pickaxe_tail_plan01'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda p,x:p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')

def verify_index(folder):
    index=folder/'index.json';data=json.loads(index.read_text(encoding='utf-8'))
    errors=[x['path'] for x in data['files'] if not (folder/x['path']).is_file() or sha(folder/x['path'])!=x['sha256']]
    assert not errors,(str(folder),errors)
    return dict(path=str(folder.relative_to(ROOT)).replace('\\','/'),index_sha256=sha(index),entries=len(data['files']),exact=True)

assert sha(PLAN/'index.json')=='811e032f951eaf03047b78b1b7484b82d54fe76070b81cd7cfdb7d537e23eb05'
preserved=[verify_index(folder) for folder in [PLAN,ROOT/'assets/art/motion_v5/stop_west/bridge_w0_revision01',ROOT/'assets/art/action_v5/pickaxe_south/rig_plan01']]
audit=json.loads((HERE/'audit_summary.json').read_text(encoding='utf-8'))
assert audit['total_changed']==184 and audit['removed_alpha']==173 and audit['recolored']==11
assert audit['outside_mask']==audit['alpha_added']==0 and audit['protected_RGBA_exact']==7325
ledger=json.loads((HERE/'ledger.json').read_text(encoding='utf-8'))
observations=[]
for view in ledger['views']:
    folder=HERE/view['id'];mask=json.loads((folder/'approved_mask_literal.json').read_text(encoding='utf-8'))
    assert sha(ROOT/mask['source'])==mask['source_sha256']==sha(folder/'source_literal.png')
    assert sha(ROOT/mask['authority'])==mask['authority_sha256']
    view['status']='closed_candidate_awaiting_independent_review'
    view['revision_sha256']=sha(folder/'revision_original.png')
    request=json.loads((folder/'request.json').read_text(encoding='utf-8'));request['status']=view['status'];dump(folder/'request.json',request)
    observations.append(dict(source=mask['source'],sha256=mask['source_sha256'],source_exact=True,authority=mask['authority'],authority_sha256=mask['authority_sha256'],authority_exact=True))
fixed=json.loads((HERE/'G0_context/fixed_transform_and_sockets.json').read_text(encoding='utf-8'))
assert sha(ROOT/fixed['fixture_original'])==fixed['fixture_sha256']
for row in fixed['body_sources']:assert sha(ROOT/row['original'].removeprefix('res://'))==row['sha256']==sha(HERE/'G0_context'/row['local'])
def balance(name):
    data=json.loads((HERE/name).read_text(encoding='utf-8'));text='\n'.join(c['text'] for c in data['content'] if c['type']=='text')
    return int(re.search(r'generations_remaining:\s*(\d+)',text).group(1))
before=balance('balance_before.json');after=balance('balance_after.json');assert before==after==841
ledger.update(status='closed_candidates_awaiting_independent_review',included_consumed=0,USD_consumed=0,generations_remaining_before=before,generations_remaining_after=after,exact_art_edit_calls=4,AI_generation_jobs=0)
dump(HERE/'ledger.json',ledger)
project_sha=sha(ROOT/'project.godot')
dump(HERE/'preservation.json',dict(scope='Exact referenced file observations, not engine/gameplay certification.',closed_indices=preserved,source_observations=observations,G0_fixture_sha256=fixed['fixture_sha256'],G0_body_sources_exact=True,project_read_only_sha256=project_sha,project_matches_known_user_bytes=project_sha=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06',workbench_free_cost=dict(included=0,usd=0,balance_before=before,balance_after=after)))
files=[dict(path=p.relative_to(HERE).as_posix(),sha256=sha(p),bytes=p.stat().st_size) for p in sorted(HERE.rglob('*')) if p.is_file() and p.name!='index.json']
dump(HERE/'index.json',dict(scope='One exact free four-view tail batch and fixed G0 CPU comparisons; no engine/normal integration/cycle approval. Later reviews belong outside this freeze.',files=files))
print(json.dumps(dict(files=len(files),index_sha256=sha(HERE/'index.json'),protected_RGBA_exact=7325,balance=[before,after],cost=0,previous_indices=preserved),indent=2))
