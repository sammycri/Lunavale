"""Close only the one head revision. No original evidence or art overwritten."""
from pathlib import Path
from hashlib import sha256
import json
HERE=Path(__file__).resolve().parent;OUT=HERE/'evidence/main_comparison'
read=lambda p:json.loads(p.read_text(encoding='utf-8'))
def write(p,v):p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
result=read(OUT/'result.json')
assert result['sources_stable'] and not result['failures'] and read(HERE/'source_audit.json')['failed']==0
ledger={'status':'only_phase008_revised_delivered_pending_coordination_visual_review','scope':'One head identity correction only. Otherretainedsources unchanged; no normalpublication/fullcycle.','drawing_id':'f1bb83fe-ea4b-467b-bc29-37761e5dd7c4','original_drawing_id':'a0e38011-860e-4819-b934-cd61d6347471','included_charged':0,'included_reserved':0,'usd_spent':0,'balance_before':846,'balance_after':846,'shared_budget_note':'Coordination independent stop_south1included explains prior847->846, not this free authoring.','request':'request.json','receipt':'receipt.json','recipe':'patch_recipe.json','guards':'changes.json','source':'contact_body.png','source_sha256':sha256((HERE/'contact_body.png').read_bytes()).hexdigest(),'pending_remote_outcome':False,'changed_core_pixels':260,'microcontour_alpha_points':5,'source_checks':21,'preflight_checks':66,'gpu_checks':68,'source_snapshot_checks':48,'observed_sources':47,'other_phases_corrected':False,'overhead016_drawn':False,'batch51_authorized':False,'normal_publication':False,'next_gate':'Coordination visual review of0/.08retained/.08revised before anyotherhead or phase','handoff':'README.md','evidence':'evidence/main_comparison/result.json'}
write(HERE/'ledger.json',ledger)
def index(folder,scope):
    paths=sorted(p for p in folder.rglob('*') if p.is_file() and p!=folder/'index.json' and '__pycache__' not in p.parts and p.suffix not in ['.uid','.import'])
    write(folder/'index.json',{'scope':scope,'count':len(paths),'files':[{'path':p.relative_to(folder).as_posix(),'sha256':sha256(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size} for p in paths]})
index(OUT,'Onephase.08 headpilot actual Main/bind comparison and exact1x/4xcrops. Visualreview pending, no gesture/cycle approval.')
index(HERE,'Onefree phase.08 headrevision, original4sources untouched, receipt/guards/assets and restrictedMainproofs; no otherphases or normalpublication.')
print(json.dumps({'status':ledger['status'],'sources':len(result['sources_before']),'png_sha256':ledger['source_sha256'],'index_files':read(HERE/'index.json')['count']}))
