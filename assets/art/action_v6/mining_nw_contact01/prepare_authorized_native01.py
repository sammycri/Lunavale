"""Prepare one root-authorized exact free request; do not call the service."""
from pathlib import Path
import base64, hashlib, json

ROOT = Path(__file__).resolve().parent
PROJECT = ROOT.parents[3]
OUT = ROOT / 'body/up_left/settle03'
PLAN = OUT / 'planning01'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p): return 'res://' + p.relative_to(PROJECT).as_posix()
def write(p, value):
    text = json.dumps(value, ensure_ascii=False, indent=2) + '\n'
    if p.exists(): assert p.read_text(encoding='utf-8') == text, p
    else: p.write_text(text, encoding='utf-8')

assert sha(PLAN/'plan_manifest01.json') == 'df6d8af71fa92d2b03e76f362b0cafd837a4455f899959e9a423949f8683447b'
manifest = json.loads((PLAN/'plan_manifest01.json').read_text(encoding='utf-8'))
for entry in manifest['files']:
    assert sha(PROJECT/entry['path'][6:]) == entry['sha256']
guards = json.loads((PLAN/'source_guards01.json').read_text(encoding='utf-8'))
for path, expected in guards['source_references'].items(): assert sha(PROJECT/path[6:]) == expected
source = PROJECT/'assets/art/action_v6/mining_family01/body/up_left/raw01/03.png'
for new, old in [('recipe_authored01.json','recipe_draft01.json'), ('anatomy_masks01.json','anatomy_masks_draft01.json')]:
    if (OUT/new).exists(): assert (OUT/new).read_bytes() == (PLAN/old).read_bytes()
    else: (OUT/new).write_bytes((PLAN/old).read_bytes())
recipe = json.loads((OUT/'recipe_authored01.json').read_text(encoding='utf-8'))
request = {'argv': ['draw', '--recipe', json.dumps(recipe,separators=(',',':')),
    '--sources', json.dumps({'south':'data:image/png;base64,'+base64.b64encode(source.read_bytes()).decode()},separators=(',',':'))],
    'mode':'low',
    'notes':'User requests professional eight-direction mining with replaceable short tool. Root authorized ONE original NW newK3 after 22 GPU readbacks/11 surfaces and independent static/native-plan QA. FREE exact Workbench only,0AI/US$0. Copy the frozen own-source recipe exactly: head385/upper212/bag77+1Y, actual forearms/cuffs/palm84+2Y, legs126 literal. No new painted colors, tool, target fitting or whole-body translation. Preserve palette/identity, ground support, canvas64. Native anatomy QA required before any partition or rig. No automatic retry or paid fallback.'}
write(OUT/'executed_request01.json',request)
ledger = {'scope':'NW newK3 exact native candidate and future gated complementary partitions only',
    'authorization':'Root explicit; static892/11/22/0, QA563/0, anatomy plan1044/0; maximum10 conservative free Workbench operations',
    'stage':'prepared_before_first_operation', 'operation_limit':10, 'operations_used':0,
    'AI_included_limit':0,'AI_included_spent':0,'usd_limit':0,'usd_spent':0,'paid_fallback':False,
    'operations':[], 'submitted_draws':0,
    'prepared_draw':{'request':res(OUT/'executed_request01.json'),'request_sha256':sha(OUT/'executed_request01.json'),
        'recipe':res(OUT/'recipe_authored01.json'),'recipe_sha256':sha(OUT/'recipe_authored01.json'),
        'plan_manifest':res(PLAN/'plan_manifest01.json'),'plan_manifest_sha256':sha(PLAN/'plan_manifest01.json')},
    'profile_source':{'path':'res://assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json',
        'sha256':'ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867'},
    'partitions_authorized_now':False,'no_other_direction_or_mineral_changes':True}
if not (ROOT/'ledger.json').exists(): write(ROOT/'ledger.json',ledger)
else:
    actual=json.loads((ROOT/'ledger.json').read_text(encoding='utf-8'))
    assert actual['prepared_draw']==ledger['prepared_draw'] and actual['operation_limit']==10
print(json.dumps({'request':res(OUT/'executed_request01.json'),'request_sha256':sha(OUT/'executed_request01.json'),
    'recipe_sha256':sha(OUT/'recipe_authored01.json'),'ledger_sha256':sha(ROOT/'ledger.json'),'AI':0,'usd':0}))
