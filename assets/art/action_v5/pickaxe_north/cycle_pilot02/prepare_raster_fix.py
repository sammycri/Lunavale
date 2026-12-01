"""Correct the observed half-even head landmark row collapse, same poses only."""
from pathlib import Path
import json,re
HERE=Path(__file__).resolve().parent
src=(HERE/'prepare_cycle_recipe.py').read_text().split('new_rows=')[0]
src=src.replace("if (HERE/'body_sequence/receipt.json').exists():raise RuntimeError('Existing ID: recover; never resubmit')",'pass # read-only authoring function evaluation')
src=src.replace('return [round(xx),round(y+nod+twist)]','return [math.floor(xx+.5),y+math.floor(nod+twist+.5)]')
ns={'__file__':str(HERE/'prepare_cycle_recipe.py')};exec(compile(src,'authoring_head_raster_fix','exec'),ns)
phases={r['id']:r['pose_phase'] for r in json.loads((HERE/'coverage_plan.json').read_text())['selected']['rows']}
entries=[]
for folder in sorted((HERE/'body_sequence/batches_v2').iterdir()):
    d=json.loads((folder/'recipe.json').read_text());changes=[];affected=[]
    text='\n'.join(c.get('text','') for c in json.loads((folder/'receipt.json').read_text())['content'])
    drawing=re.search(r'drawing_id: ([0-9a-f-]+)',text).group(1)
    for index,name in enumerate(d['scene']['views']['north-body']['frames']):
        old=d['scene']['views']['north-body']['poses'][name]['acting_core']['draw'];new=ns['core_at'](phases[name])
        if old==new:continue
        affected.append({'id':name,'phase':phases[name],'frame':index+1})
        for view in ['north-body','north-base']:
            changes.append({'operation':'set_node','view':view,'node':'acting_core','frames':[index+1],'values':{'draw':new},'reason':'Observed alternating horizontal hair rows at halfpixel nod. Correct authoring coordinate rounding to one integer nod for all landmarks; no new phase/core lean/arm/tool/rig change.'})
    if not changes:continue
    out=HERE/'raster_revision01'/folder.name;out.mkdir(parents=True,exist_ok=True)
    (out/'changes.json').write_text(json.dumps(changes,separators=(',',':'))+'\n')
    rq={'source_id':drawing,'status':'prepared_not_sent','affected_existing_cells':affected,'included':0,'usd':0,'reason':'Python half-even round(y+0.5) maps alternating adjacent pixel rows to sameeven row. Use y+floor(nod+0.5) for coherent integer landmark translation; keep body/feet/palm rig unchanged.'}
    (out/'request.json').write_text(json.dumps(rq,indent=2)+'\n');entries.append({'batch':folder.name,**rq})
(HERE/'raster_revision01/plan.json').write_text(json.dumps({'scope':'Revision of existing exact47pose candidate only, no addedposes. Preserve original service sources and half-even defect. No runtime/trajectory/palm changes.','entries':entries,'included':0,'usd':0},indent=2)+'\n')
print(json.dumps({'batches':len(entries),'affected_cells':sum(len(x['affected_existing_cells']) for x in entries),'bytes':[ (x['batch'],(HERE/'raster_revision01'/x['batch']/'changes.json').stat().st_size) for x in entries]}))
