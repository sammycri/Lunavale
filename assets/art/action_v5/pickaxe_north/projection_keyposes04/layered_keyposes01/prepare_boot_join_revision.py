"""One-row literal boot join. Same three poses; no painted raster or new rig."""
from pathlib import Path
import json
HERE=Path(__file__).resolve().parent
for ident in ['A_load','B_bridge_inert','C_drive']:
    target=HERE/ident/'revision01';target.mkdir(exist_ok=True)
    recipe=json.loads((HERE/ident/'recipe.json').read_text())
    for view in recipe['scene']['views'].values():
        view['parts']['ankle_join']={'include':[[[0,55],[64,55],[64,56],[0,56]]]}
        if 'acting_core' in view['nodes']:
            view['nodes']['acting_core']['draw'].append({'op':'copy','part':'ankle_join'})
    (target/'recipe.json').write_text(json.dumps(recipe,indent=2)+'\n')
    (target/'sources.json').write_bytes((HERE/ident/'sources.json').read_bytes())
    (target/'submission_state.json').write_text(json.dumps({'status':'prepared_before_submission','drawing_id':None,
       'scope':'Same pose; source boot row55 joins authored shaft to protected soles56..57. No wrist/torso/head/rig/source tool changes.',
       'generation_jobs':0,'included':0,'usd':0},indent=2)+'\n')
(HERE/'boot_join_finding.json').write_text(json.dumps({'initial_sources_retained':True,
 'cause':'Manual polygons with bottom corner y55 rasterize through y54; row55 empty, sole bands56..57 disconnected into13/12px components.',
 'remedy':'Add only literal source row55 as own ankle_join cut/copy in core/body; same3poses. No change to protected rows56..57 or wrists/arms/torso/head/rig.',
 'model_or_generation_job':False,'workbench_free':True},indent=2)+'\n')
print(json.dumps({'same_poses':3,'revision':'boot join row55 only','new_pose_count':0}))
