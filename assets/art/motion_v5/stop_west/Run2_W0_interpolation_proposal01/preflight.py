"""AUTHOR metadata preflight, not independent QA. No engine or PNG writes."""
from pathlib import Path
import hashlib,json,math
R=Path(__file__).resolve().parents[5];F=Path(__file__).resolve().parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
checks=[]
def ck(n,v):checks.append({'name':n,'pass':bool(v)})
c=read(F/'candidate.json');states={}
for cat in c['source_catalogs']:
 p=R/cat['path'];ck('catalog:'+cat['path'],sha(p)==cat['sha256'])
 for state,dirs in read(p).get('actors',{}).get('hero',{}).get('states',{}).items():states.setdefault(state,{}).update(dirs)
for i,state,index in [(0,'run',2),(1,'run',3),(2,'walk',0),(5,'idle',0)]:ck('literal_metadata:'+str(i),c['clip']['frames'][i]==states[state]['left']['frames'][index])
for f in c['clip']['frames']:
 p=R/f['path'].removeprefix('res://');ck('PNG:'+f['path'],sha(p)==c['source_hashes'][f['path']]);ck('no_fitting:'+f['path'],f['rect']==[0,0,64,64] and f['pivot']==[32,60] and f['hand_authored'] is False)
ck('only_Run2_origin',c['source_frame']==2 and c['direction']=='left' and c['clip']['transition_from']=={'state':'run','frames':[2]})
ck('six_unique_sources',len(c['clip']['frames'])==len(c['source_hashes'])==6)
ck('duration',c['duration_seconds']==.235 and sum(c['selection']['holds_ms'])==235)
ck('starts',c['selection']['starts_ms']==[sum(c['selection']['holds_ms'][:i]) for i in range(6)])
ck('phases',all(abs(phase-ms/235)<1e-12 for phase,ms in zip(c['clip']['phase_starts'],c['selection']['starts_ms'])))
ck('no_self_acceptance',not c['approved_controller'] and not c['independent_source_QA'] and not c['approval_inherited'] and not c['publication'] and c['coverage_added']==0)
sample={}
for rate in [30,60,144]:
 trace=[]
 for tick in range(math.ceil(.235*rate)):
  phase=(tick/rate)/.235;idx=max(i for i,s in enumerate(c['clip']['phase_starts']) if phase>=s);trace.append(idx)
 sample[str(rate)]=trace;ck('ideal_zero_origin_visits_'+str(rate),set(trace)==set(range(6)))
wrapper=R/'tests/review_west_interpolation_run2.gd';text=wrapper.read_text(encoding='utf-8-sig')
ck('wrapper_specific_path','Run2_W0_interpolation_proposal01/candidate.json' in text and 'review_west_interpolation_run2.gd' in text)
ck('wrapper_requires_independent_source2_gate','approved_for_isolated_controller_playtest' in text and 'gate.get("source_frame")!=2' in text)
ck('wrapper_six_and_235','raw.clip.frames.size()!=6' in text and 'settle_duration-0.235' in text)
ck('wrapper_entry2_and_interior3','raw.clip.frames[0]!=Motion.visual("hero").states.run.left.frames[2]' in text and 'raw.clip.frames[1]!=Motion.visual("hero").states.run.left.frames[3]' in text)
protected={'tests/review_west_interpolation_run3.gd':'6089a3a729159c02a5bcb0b9d696c4c18e33be025326cf94ab3b7b0b762a11f6','assets/art/motion_v5/stop_west/whole_body_interpolation_candidate01/candidate.json':'243e5a5ef33a0a96cbf08ced82038455424973a2412c2064af8c5f2ca2d2ee13','tests/review_run_stop.gd':'e1e1921fb8b4f6ceb01f3d3627135aaffb8551f9a0db3c6f5eada5e9532f09db','tests/playtest_animation.gd':'17b95810c49b668aeff004db229e1a687250668af11085fe78b16c96915d3f77'}
for path,pin in protected.items():ck('protected:'+path,sha(R/path)==pin)
report={'schema':'Run2_author_preflight01','role':'AUTHOR; NOT independent QA','checks':len(checks),'failures':[x for x in checks if not x['pass']],'results':checks,'candidate_sha256':sha(F/'candidate.json'),'wrapper_sha256':sha(wrapper),'ideal_grids_only':sample,'protected_hashes':protected,'engine_executed':False,'service_calls':0,'PNG_writes':0,'coverage_added':0,'publication':False}
(F/'preflight01.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8');print(json.dumps({'checks':len(checks),'failures':report['failures'],'candidate_sha256':report['candidate_sha256'],'wrapper_sha256':report['wrapper_sha256']}))
