"""Read-only closure checks for this CPU study; no Godot/import/art writes."""
from pathlib import Path
import hashlib
import json

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
r=json.loads((HERE/'result.json').read_text())
checks=[]
def check(name,valid):
    checks.append({'name':name,'pass':bool(valid)})
    assert valid,name

check('observed sources exact at closure',all(sha(ROOT/p)==digest for p,digest in r['sources_before'].items()))
check('source before equals after',r['sources_before']==r['sources_after'])
check('project.godot literal',sha(ROOT/'project.godot')=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06')
check('G0 frozen index unchanged',sha(HERE.parent/'G0/revision01/handoff_index.json')=='f2f6b6498ea731c7ccdb283cd50fffb01a18458fb9c1cf2c3d8b599b42f9e291')
check('active endpoints literal',[k['phase'] for k in r['active_keys_real_float32']]==[.4,.5,.7])
for mode,data in r['modes'].items():
    cells=data['cells']
    check(mode+' closed domain',cells[0]['from']==.4 and cells[-1]['to']==.7)
    check(mode+' no gap in whole-interval partition',all(a['to']==b['from'] for a,b in zip(cells,cells[1:])))
    check(mode+' positive-width cells',all(c['from']<c['to'] for c in cells))
    check(mode+' existing sources not certified',not data['all_existing_certified'])
check('four separate necessary witness phases',r['necessary_additional_fixed_sources_under_declared_arithmetic_guards']==4)
check('all necessary witnesses force every existing source to fail somewhere',all(all(w['each_existing_source_has_a_forced_failure'].values()) for w in r['constructive_witnesses']))
check('all six witness pairs incompatible',len(r['pairwise_incompatibility'])==6 and all(p['one_fixed_primary_cannot_cover_both'] for p in r['pairwise_incompatibility']))
check('six sufficient planned sources only',r['target_pool']['minimum_additional_targets_in_this_pool_and_enclosure']==6)
schedule=r['common_chronology_GEOMETRIC_ONLY_NOT_ADOPTED']
check('common schedule complete',schedule[0]['closed_interval'][0]==.4 and schedule[-1]['closed_interval'][1]==.7)
check('common schedule adjacent without world selector',all(a['closed_interval'][1]==b['closed_interval'][0] for a,b in zip(schedule,schedule[1:])))
check('whole-cell error bounds unchanged tolerance2',all(s['maximum_error_bound_over_enclosing_cells']<=2 for s in schedule))
check('old14 not silently changed',r['plan_count']['old_study_limit']==14 and not r['plan_count']['old_limit_silently_changed'])
check('proposed18 explicit',r['plan_count']['projected_if_preparation_kept']==18)
check('no engine or new artwork',not any(r[k] for k in ['Godot_executed','imports','GPU','new_PNGs','Workbench_calls','included','usd']))
report={'checks':checks,'passed':len(checks),'failed':0,
        'scope':'Integrity/model audit only. Does not elevate engineering arithmetic bounds to a compiler/binary proof.',
        'frozen_source_count':len(r['sources_before']),'worst_proposed_schedule_bound':max(s['maximum_error_bound_over_enclosing_cells'] for s in schedule),
        'tool_tail_rejected':r['visual_tail_status'],'Godot_executed':False}
(HERE/'audit.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:v for k,v in report.items() if k!='checks'},indent=2))
