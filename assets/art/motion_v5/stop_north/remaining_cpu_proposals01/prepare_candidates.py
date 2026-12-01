"""Six finite CPU hypotheses from literal prior sprites; no game-art writes."""
from pathlib import Path
from copy import deepcopy
import hashlib,json,math
from PIL import Image,ImageDraw
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
data=json.loads((HERE/'resolved_reference.json').read_text(encoding='utf-8'))
inspection=json.loads((HERE/'inspection.json').read_text(encoding='utf-8'))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
routes={
 0:{'keys':[('run',0),('walk',0),('idle',0)],'holds_ms':[40,60,70],
    'reason':'Right image boot stays at59; left image boot lowers54 ->56 ->59. R1 would retain the same raised foot and raised counter-arm without settling; no extra run step selected.',
    'rejected_adjacent':'Previous R7 is the other loading side; next R1 does not reduce the free-foot lift.'},
 1:{'keys':[('run',1),('walk',1),('walk',0),('idle',0)],'holds_ms':[35,35,55,75],
    'reason':'Raised counter-arm and same right-side support. W1 then W0 lowers the left free boot54 ->55 ->56 before idle59. This short W1 ->W0 reversal is deliberate settling, not the normal walk order.',
    'rejected_adjacent':'R2 lifts the current right support from59 to57 and leads toward an opposite step; not chosen just for adjacency.'},
 2:{'keys':[('run',2),('walk',0),('idle',0)],'holds_ms':[35,65,70],
    'reason':'R2 registered halves55/57 are between steps. W0 lands the right image boot at59 and lowers left to56, then idle lowers only the remaining left boot3px.',
    'rejected_adjacent':'R3 would raise the right image boot to53 while changing support; it prolongs running rather than ending this entry.'},
 4:{'keys':[('run',4),('walk',5),('idle',0)],'holds_ms':[40,65,75],
    'reason':'Left image boot already at59; W5 keeps that side down and brings right54 ->56 ->59. No additional R5 push selected.',
    'rejected_adjacent':'R3 reverses to a lifted support, while R5 lifts both registered lower bounds by1px after R4.'},
 5:{'keys':[('run',5),('walk',5),('idle',0)],'holds_ms':[35,70,75],
    'reason':'Left loading side58 ->59 and right free boot53 ->56 ->59. W5 gives a lower-arm settling source instead of the further R6 recoil.',
    'rejected_adjacent':'R4 is a previous run contact pose and R6 raises the left support another pixel; neither is inserted automatically.'},
 6:{'keys':[('run',6),('walk',7),('idle',0)],'holds_ms':[45,70,75],
    'reason':'Both registered halves are high57/53. W7 lowers them to59/56 without transferring to the opposite running step; idle completes right landing. W7 was compared with W5 for arm/boot silhouette, not mirrored from another entry.',
    'rejected_adjacent':'R7 changes support to right and raises the left boot to53. Passing through it would continue the next stride.'},
}
def frame(state,index):return deepcopy(data['states'][state]['frames'][index])
def short(state,index):return ('R' if state=='run' else 'W' if state=='walk' else 'Idle')+(str(index) if state!='idle' else '')
def render(frames,labels,name):
    cols=min(7,len(frames));rows=math.ceil(len(frames)/cols)
    out=Image.new('RGB',(96*cols,128*rows),'#1b3029');d=ImageDraw.Draw(out)
    for n,(f,label) in enumerate(zip(frames,labels)):
        rect=f.get('rect',[0,0,64,64]);pivot=f.get('pivot',data['actor']['pivot']);reg=f.get('registration_offset',[0,0])
        im=Image.open(ROOT/f['path'].removeprefix('res://')).convert('RGBA').crop((rect[0],rect[1],rect[0]+rect[2],rect[1]+rect[3]))
        x=n%cols*96;y=n//cols*128;feet=(x+48,y+108)
        out.paste(im,(int(feet[0]-pivot[0]+reg[0]),int(feet[1]-pivot[1]+reg[1])),im)
        d.text((x+3,y+2),label,fill='#ead7a8');d.text((x+3,y+16),f'reg{reg}',fill='#b9c9ad')
        d.line((x+3,feet[1],x+92,feet[1]),fill='#426049')
    out.save(HERE/(name+'_1x.png'));out.resize((out.width*3,out.height*3),Image.Resampling.NEAREST).save(HERE/(name+'_3x.png'))
summary=[]
for entry,selection in routes.items():
    folder=HERE/f'source{entry}_proposal01';folder.mkdir(exist_ok=True)
    assert not (folder/'candidate.json').exists(),'Preserve an existing candidate; never overwrite a reviewed proposal.'
    keys=selection['keys'];frames=[frame(*key) for key in keys];holds=selection['holds_ms'];total=sum(holds)
    starts=[sum(holds[:i])/total for i in range(len(keys))]
    candidate={'schema_version':1,'dataset_id':f'hero_north_source{entry}_remaining_CPU_proposal01',
               'direction':'up','source_frame':entry,'duration_seconds':total/1000,
               'clip':{'fps':30,'frames':frames,'phase_starts':starts,'transition_from':{'state':'run','frames':[entry]}},
               'selection':{'route':[short(*key) for key in keys],'holds_ms':holds,
                            'source_keys':[{'state':s,'index':i} for s,i in keys],
                            'reason':selection['reason'],'rejected_adjacent':selection['rejected_adjacent'],
                            'scope':'CPU native literal-source proposal only; no controller, cadence or publication approval',
                            'new_pixels':0,'new_jobs':0,'registration_changes':0,'approval_inherited':False,
                            'missing_pose_conditional':'If final3px free-boot landing or head/shoulder settling snaps at native playback, request one source-specific settle pose; do not offset existing sprites.'}}
    (folder/'candidate.json').write_text(json.dumps(candidate,indent=2)+'\n',encoding='utf-8')
    provenance={'scope':'These fixed original bytes were read for a CPU proposal; no engine/runtime baseline',
                'sources':[{'path':f['path'],'sha256':sha(ROOT/f['path'].removeprefix('res://')),'metadata':f} for f in frames],
                'registration_rule':'Unchanged original per-frame values: run0,2; W0/W1 0,3; W5/W7 0,4; idle0,2. No bbox or sole alignment.'}
    (folder/'provenance.json').write_text(json.dumps(provenance,indent=2)+'\n',encoding='utf-8')
    render(frames,[f'{short(*key)} /{ms}ms' for key,ms in zip(keys,holds)],f'source{entry}_keys')
    times=[n/30 for n in range(math.ceil(total/1000*30)+3)]
    indices=[max(i for i,start in enumerate(starts) if start<=min(t/(total/1000),.999999999)) for t in times]
    labels=[f'{t*1000:.1f}ms {short(*keys[i])}'+(' end' if t>=total/1000 else '') for t,i in zip(times,indices)]
    render([frames[i] for i in indices],labels,f'source{entry}_timeline30hz')
    timeline={'source_frame':entry,'duration_ms':total,'sample_rate':30,
              'samples':[{'time_ms':t*1000,'source':short(*keys[i]),'selected_frame':i,'after_clip_end':t>=total/1000} for t,i in zip(times,indices)],
              'terminal_idle_after_end_is_diagnostic_hold_not_extra_clip_duration':True,
              'not_Main_or_runtime_sampler':True}
    (folder/'timeline_samples.json').write_text(json.dumps(timeline,indent=2)+'\n',encoding='utf-8')
    summary.append({'source':entry,'route':candidate['selection']['route'],'holds_ms':holds,'duration_ms':total,
                    'reason':selection['reason'],'rejected_adjacent':selection['rejected_adjacent']})
after={p:sha(ROOT/p) for p in inspection['protected_before']}
assert after==inspection['protected_before']
for item in data['inventory']:assert sha(ROOT/item['path'].removeprefix('res://'))==item['sha256']
(HERE/'summary.json').write_text(json.dumps({'scope':'Six CPU proposals only, not coverage acceptance','entries':summary,
 'all_prior57_files_stable':True,'Godot':False,'GPU':False,'new_art':False,'registration_changes':False,
 'catalog_launcher_changes':False,'generation_jobs':0,'included':0,'usd':0},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'proposals':len(summary),'routes':summary,'prior_files_stable':True}))
