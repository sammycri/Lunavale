"""Same pixels/poses recipe with corrected head rounding, without stacked edits."""
from pathlib import Path
import json
HERE=Path(__file__).resolve().parent
for label in ['batch01','batch02','batch06']:
    old=HERE/'body_sequence/batches_v2'/label;revision=HERE/'raster_revision01'/label
    recipe=json.loads((old/'recipe.json').read_text());changes=json.loads((revision/'changes.json').read_text())
    for c in changes:
        view=recipe['scene']['views'][c['view']]
        for frame in c['frames']:
            pose=view['frames'][frame-1];view['poses'][pose][c['node']]=c['values']
    out=HERE/'raster_revision01/bounded_redraw'/label;out.mkdir(parents=True,exist_ok=True)
    (out/'recipe.json').write_text(json.dumps(recipe,separators=(',',':'))+'\n')
    (out/'sources.json').write_text((old/'sources.json').read_text())
    (out/'request.json').write_text(json.dumps({'status':'prepared_not_sent','scope':'Same7existingposecells with corrected core rounding, NOT newposecount. Earlier stackedrevision explicitlyrefused beforeID/withoutpixels/cost. Fresh boundedrecipe recommendedbyservice.','source_request':str(old.relative_to(HERE)/'request.json'),'source_revision_refusal':str(revision.relative_to(HERE)/'receipt.json'),'cost':{'included':0,'usd':0}},indent=2)+'\n')
print('3 bounded existing-pose revisions prepared, no PNG edits')
