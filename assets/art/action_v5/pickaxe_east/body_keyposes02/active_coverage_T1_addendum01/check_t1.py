"""One-target CPU addendum. Never imports coverage.py (it writes frozen data)."""
from pathlib import Path
import hashlib
import json
import math

HERE=Path(__file__).resolve().parent
FROZEN=HERE.parent/'active_coverage_study03'
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
index=json.loads((FROZEN/'freeze_index.json').read_text())
assert sha(FROZEN/'freeze_index.json')=='f22a871c7b9f2f8dc33b7924a5f44237e064ab23519c3b6031fd4f282dde4c26'
assert len(index['files'])==13
before={name:sha(FROZEN/name) for name in index['files']}
assert before==index['files']
r=json.loads((FROZEN/'result.json').read_text())
observed_before={name:sha(ROOT/name) for name in r['sources_before']}
assert observed_before==r['sources_before']
g=r['guards'];b=r['body_raster_scale'];s=r['tool_scale_real_t'];a=r['angle']
secondary=[8*math.sin(a)*s,-8*math.cos(a)*s]

def errors(palms,box):
    out=[]
    for hand,offset,guard in [(palms[0],[0,0],g['hand_error_primary_per_axis']),
                              (palms[1],secondary,g['hand_error_secondary_per_axis'])]:
        delta=[max(abs(hand[i]*b-(v+offset[i])) for v in box[i])+guard+g['analysis_double_outward'] for i in [0,1]]
        out.append(math.hypot(*delta)+g['distance_scalar_error'])
    return out

def spans(palms,cells):
    out=[]
    for c in cells:
        if max(errors(palms,c['relative_integer_box']))<=2:
            if out and out[-1][1]==c['from']:out[-1][1]=c['to']
            else:out.append([c['from'],c['to']])
    return out

original=[[28,38],[36,36]]
proposed=[[29,38],[37,36]]
modes={}
for name,mode in r['modes'].items():
    cells=mode['cells']
    # The independent evaluator must reproduce every frozen real-source span.
    for source,data in r['real_fixed_source_poses'].items():
        assert spans(data['palms'],cells)==mode['existing_certified_closed_spans'][source]
    modes[name]={'closed_domain':[cells[0]['from'],cells[-1]['to']],
                 'closed_cell_count':len(cells),
                 'original_T1_certified_spans':spans(original,cells),
                 'proposed_T1_certified_spans':spans(proposed,cells)}

cells=r['modes']['allowed_feet_shift']['cells']
schedule=[]
for row in r['common_chronology_GEOMETRIC_ONLY_NOT_ADOPTED']:
    name=row['source_or_TARGET'];left,right=row['closed_interval']
    palms=r['real_fixed_source_poses'][name]['palms'] if name in r['real_fixed_source_poses'] else row['palms_GOALS_NOT_ART']
    enclosing=[c for c in cells if c['to']>=left and c['from']<=right]
    old_max=max(max(errors(palms,c['relative_integer_box'])) for c in enclosing)
    assert old_max==row['maximum_error_bound_over_enclosing_cells']
    if name=='T1':
        assert palms==original
        palms=proposed
    maximum=max(max(errors(palms,c['relative_integer_box'])) for c in enclosing)
    schedule.append({'source_or_TARGET':name,'closed_interval':[left,right],
                     'maximum_error_bound':maximum,'sufficient_under_unchanged_model':maximum<=2,
                     'changed':name=='T1'})
assert all(x['sufficient_under_unchanged_model'] for x in schedule)
assert sum(x['changed'] for x in schedule)==1

switches=[]
for phase,names in [(.414,['C1','T1']),(.430,['T1','G0'])]:
    enclosing=[c for c in cells if c['from']<=phase<=c['to']]
    values={}
    for name in names:
        palms=proposed if name=='T1' else r['real_fixed_source_poses'][name]['palms']
        values[name]=max(max(errors(palms,c['relative_integer_box'])) for c in enclosing)
    assert all(x<=2 for x in values.values())
    switches.append({'phase':phase,'both_sides_error_bounds':values,'no_feet_dependent_selection':True})

chain=[r['real_fixed_source_poses']['C1']['palms'],proposed,r['real_fixed_source_poses']['G0']['palms']]
primary=[p[0] for p in chain];second=[p[1] for p in chain]
monotone=lambda ps:all(x[0]>=y[0] and x[1]<=y[1] for x,y in zip(ps,ps[1:]))
assert monotone(primary) and monotone(second)
after={name:sha(FROZEN/name) for name in index['files']}
observed_after={name:sha(ROOT/name) for name in r['sources_before']}
assert before==after and observed_before==observed_after
report={'scope':'Only T1 target changed, same frozen model/cells/guards/profile. No new artwork or temporal approval.',
        'verdict':'SUFFICIENT geometric replacement; fixed phase chronology can remain unchanged in this proposal.',
        'original_T1_GOALS_NOT_ART':original,'proposed_T1_GOALS_NOT_ART':proposed,
        'guards_unchanged':g,'modes':modes,'common_schedule_GEOMETRIC_ONLY_NOT_ADOPTED':schedule,
        'two_seams_both_sources_sufficient':switches,
        'C1_T1_G0_native_primary_chain':primary,'C1_T1_G0_native_secondary_chain':second,
        'native_primary_monotone_left_down':monotone(primary),'native_secondary_monotone_left_down':monotone(second),
        'additional_active_target_count_unchanged':6,'proposed_total_count_unchanged_conditional':18,
        'worst_schedule_error_bound':max(x['maximum_error_bound'] for x in schedule),
        'minimum_absolute_not_studied':True,
        'visual_tail_status':'Long-tail source remains rejected. Short-tail source is coordinated separately; anchors unchanged, no tool or hold approval here.',
        'frozen_package_before':before,'frozen_package_after':after,
        'observed_sources_before':observed_before,'observed_sources_after':observed_after,
        'sources_stable':before==after and observed_before==observed_after,
        'Godot':False,'imports':False,'GPU':False,'new_PNGs':0,'Workbench':0,'included':0,'usd':0}
(HERE/'result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['verdict','modes','two_seams_both_sources_sufficient','C1_T1_G0_native_primary_chain','C1_T1_G0_native_secondary_chain','worst_schedule_error_bound','sources_stable']},indent=2))
