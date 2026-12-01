"""Close the retained four-source attempt, preserving original media/proofs."""
from pathlib import Path
from hashlib import sha256
import json,shutil
HERE=Path(__file__).resolve().parent
OUT=HERE.parent/'evidence/cycle_pilot01_four'
read=lambda p:json.loads(p.read_text(encoding='utf-8'))
def write(p,v):p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
old=HERE/'authoring_plan_historical_51.json'
if not old.exists():shutil.copyfile(HERE/'authoring_plan.json',old)
poses=read(HERE/'poses/ledger.json')
for entry in poses['entries']:entry['status']='retained_hair_identity_no_cycle_acceptance'
poses['status']='four_original_milestones_retained';poses['review']='../../evidence/cycle_pilot01_four/visual_review.md'
write(HERE/'poses/ledger.json',poses)
plan=read(HERE/'authoring_plan.json')
plan.update({'status':'four_authored_milestones_retained_hair_identity','drawing_ids':[e['drawing_id'] for e in poses['entries']],'poses_proposed':4,'actual_phases':[0,.08,.20,.28945],'historical_body_cell_estimate':51,'batch51_authorized':False,'overhead_phase016_drawn':False,'receipt':'poses/<phase>/receipt.json','actual_sources':'poses/<phase>/contact_body.png with separate base/arms/palms','body_frames':'Four independent static fixtures only; no continuous interval/bodycycle coverage','binding':'Actual shared Main.semantic_action_pose/draw_semantic_action -> MiningPose.bind, API released for source bench','fullcycle_art_executed':False,'awaits':'One small identity correction proposal; no correction/newphase/cycle automatically authorized','preflight_checks':514,'gpu_checks':572,'source_checks':60,'capture_audit_checks':80,'observed_sources':62,'review':'../evidence/cycle_pilot01_four/visual_review.md'})
write(HERE/'authoring_plan.json',plan)
ledger={'status':'four_milestones_retained_by_QA_and_coordination_hair_identity','included_charged':0,'included_reserved':0,'usd_spent':0,'balance_before':847,'balance_after':847,'pending_remote_outcome':False,'remote_requests':poses['entries'],'new_art_sources':['poses/'+e['path']+'/contact_body.png' for e in poses['entries']],'gpu_captures':['../evidence/cycle_pilot01_four/four_clean_1x.png','../evidence/cycle_pilot01_four/four_guided_1x.png','../evidence/cycle_pilot01_four/four_holds_review.mp4'],'hold_frames':56,'hold_fps':30,'fullcycle_art_executed':False,'overhead_phase016_drawn':False,'normal_publication':False,'retention':'Neutral irregular tufts and curved strand pattern change to rounded mass/lateralpattern in inclined poses; technical checks do not compensate.','separate_open_gate':'Metal nearlyhidden.20.. .28945 remains continuous-gesture readability gate; hairfix cannot approve impact.','handoff':'README.md','review':'../evidence/cycle_pilot01_four/visual_review.md','limits':['primary neutral extension0.3006native','primary deepfold0.2483native','shaft-end floor clearance0.331world','no bodyinterval coverage or complete preparation/retreat','no51posebatch authorized']}
write(HERE/'ledger.json',ledger)
def index(folder,name,scope):
    paths=sorted(p for p in folder.rglob('*') if p.is_file() and p!=folder/name and '__pycache__' not in p.parts and p.suffix not in ['.uid','.import'])
    write(folder/name,{'scope':scope,'count':len(paths),'files':[{'path':p.relative_to(folder).as_posix(),'sha256':sha256(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size} for p in paths]})
index(OUT,'index.json','Final retained fourmilestone media/snapshots; no continuouscycle, anatomy or gameplay approval. Frozen original sources unchanged.')
index(HERE,'source_index.json','Fourmilestone authorship/receipts/current handoff plus preserved prior proposals and harnessfailures. Retained for identity; no normalpublication.')
print(json.dumps({'status':ledger['status'],'media_index_files':read(OUT/'index.json')['count'],'source_index_files':read(HERE/'source_index.json')['count'],'mp4_sha256':sha256((OUT/'four_holds_review.mp4').read_bytes()).hexdigest()}))
