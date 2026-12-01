"""Record this one delivered candidate; never installs a normal profile or creates art."""
from pathlib import Path
from hashlib import sha256
import json
HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
OUT=ROOT/'evidence/rig_candidate03'
def read(path):return json.loads(path.read_text(encoding='utf-8'))
def write(path,value):path.write_text(json.dumps(value,indent=2)+'\n',encoding='utf-8')
body=read(HERE/'body_audit.json');capture=read(OUT/'audit.json');result=read(OUT/'result.json')
assert body['failed']==capture['failed']==0 and result['sources_stable']
ledger={'status':'delivered_one_static_pose_restricted_pending_coordination_and_independent_review','drawing_id':'6c67046e-d4e1-4b02-afdf-9a893b47b629','included_charged':0,'usd_spent':0,'scope':'One free rear-arm revision atN.45; unchanged previous torso/hair/boots, original rigidtool; no new fullcycle or normalpublication.','pending_remote_outcome':False,'recipe':'pose_recipe.json','request':'pose_request.json','receipt':'pose_receipt.json','exports':'exports_manifest.json','balance_before':847,'balance_after':847,'shared_balance_note':'Earlier848->847 predates this request; no cost attributed to this free operation.','single_pose_exports':5,'source_body_sha256':sha256((HERE/'contact_body.png').read_bytes()).hexdigest(),'source_core_sha256':sha256((HERE/'source_core.png').read_bytes()).hexdigest(),'pure_dense_samples':10001,'shared_contract_checks':7377,'source_checks':18,'capture_snapshot_checks':35,'observed_sources':len(result['sources_before']),'trajectory_accepted':False,'gesture_accepted':False,'normal_publication':False,'next_gate':'Coordination/independent static review and separate new contact matrix; no automatic new source/body/cycle authorized.'}
write(HERE/'ledger.json',ledger)
write(HERE/'handoff_summary.json',{'scope':ledger['scope'],'status':ledger['status'],'handoff':'README.md','ledger':'ledger.json','capture':'../evidence/rig_candidate03/result.json','clean':'../evidence/rig_candidate03/contact_clean_1x.png','review':'../evidence/rig_candidate03/audit.json','readability':'Lateral silverhead visible to right of shoulder in actual1x;14metalpixels vs5old is supporting evidence only, not acceptance.','limits':capture['limits'],'cost':{'included':0,'usd':0},'pending_independent_gameplay_matrix':True})
existing=read(ROOT/'ledger.json')
existing['status']='static_tool_preserved_oldN45_blocked_candidate03_static_restricted_awaiting_independent_gates'
existing['candidate03']={'handoff':'rig_candidate03/README.md','ledger':'rig_candidate03/ledger.json','drawing_id':ledger['drawing_id'],'included':0,'usd':0,'body_pose_revision_count':1,'static_source_checks':18,'capture_snapshot_checks':35,'observed_sources':31,'status':ledger['status'],'gesture_accepted':False,'normal_publication':False}
existing['current_next_gate']=ledger['next_gate']
write(ROOT/'ledger.json',existing)
readme=ROOT/'README.md'
text=readme.read_text(encoding='utf-8')
old='Estado atual21/10: a fonte isolada continua aceita apenas como insumo. A [pose corporal N0,45](contact_phase045/README.md) foi bloqueada para gesto pela leitura do cabeçote (5pixels de aço no Main). O [estudo04](rig_visibility_study04/README.md) entrega alternativas numéricas sem adotar perfil/arte: mais metal estimado, porém palmas atuais incompatíveis. Registro estático válido não equivale a gesto aprovado.'
new='Estado atual21/10: a fonte isolada continua aceita apenas como insumo. A [pose corporal N0,45 anterior](contact_phase045/README.md) permanece bloqueada para gesto pela leitura do cabeçote. A [candidata N03](rig_candidate03/README.md) entrega um giro curto proposto, prefixo/retorno numericamente viáveis e UMA revisão gratuita dos braços0,45; core/boots intactos. O cabeçote emerge lateralmente no Main1× (14pixels metálicos contra5anteriores), ainda com leitura estreita. Aguarda revisão independente da pose e nova matriz de contato; não há gesto/ciclo ou publicação aprovados.'
assert old in text
readme.write_text(text.replace(old,new),encoding='utf-8')
def index(folder,scope):
    paths=sorted(p for p in folder.rglob('*') if p.is_file() and p!=folder/'index.json' and '__pycache__' not in p.parts and p.suffix not in ('.uid','.import'))
    write(folder/'index.json',{'scope':scope,'count':len(paths),'files':[{'path':p.relative_to(folder).as_posix(),'sha256':sha256(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size} for p in paths]})
index(OUT,'Frozen staticN03 source snapshots, actual captures and exact derived crops only. No temporal/normalpublication approval.')
index(HERE,'Single N03 proposed rigid path and onefree reararm pose with oldcore exact. No fullcycle or normalpublication; snapshots elsewhere.')
index(ROOT,'North source and handoffs including preserved old failures, numericstudies and restricted candidate03. Hashes do not imply visual/gameplay acceptance.')
print(json.dumps({'candidate':ledger['status'],'source_snapshots':len(result['sources_before']),'cost':0,'root_index_files':read(ROOT/'index.json')['count']}))
