"""Package one authorized four-contour-pixel revision; no local game raster painting."""
from pathlib import Path
from copy import deepcopy
import json,hashlib
import numpy as np
from PIL import Image,ImageDraw
HERE=Path(__file__).resolve().parent;ORIGINAL=HERE.parent
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
frozen=json.loads((ORIGINAL/'freeze_index.json').read_text())['files']
assert all(sha(ORIGINAL/v['path'])==v['sha256'] for v in frozen)
clear=[[44,33],[45,33],[44,34],[43,35]]
for name in ('far_arm','free_palm'):
    a=Image.open(ORIGINAL/(name+'.png')).convert('RGBA')
    assert all(a.getpixel(tuple(p))==(6,3,3,255) for p in clear)
recipe=json.loads((ORIGINAL/'recipe.json').read_text())
for layer in recipe['scene']['layers']:
    layer['name']='Body - '+layer['name']
for view in recipe['scene']['views'].values():
    for node in view['nodes'].values():
        if node['layer'] in ('far_arm','free_palm'):
            node['draw'] += [{'op':'grid','at':p,'legend':{},'rows':['.']} for p in clear]
permission={'authorization':'Root allowed one free local contour correction only; preserve actual free palm45,35, cuffs/forearms/core and all other pixels.',
            'source_drawing_id':'b00aab99-9418-42b9-bc41-e5b6daae8c57','body_pose_count':1,
            'allowed_clear_pixels':[{'xy':p,'expected_RGBA':[6,3,3,255],'replacement_RGBA':[0,0,0,0]} for p in clear],
            'mask_expansion':False,'primary_native':[37,34],'free_palm_native':[45,35],
            'secondary_active':False,'geometric_tool_secondary_not_free_palm':[43.92820323027551,30],
            'metadata_only_change':'Add Body - prefix to layer display names, matching documented body-only validation; no raster effect.',
            'server_original_flag':'technical_failure preserved; omitted Body name prefix is a documented plausible cause; no original receipt changed.',
            'no_hand_translation':True,'core_RGBA_entire_literal':True,'other_source_pixels_protected':True,
            'generation_jobs':0,'included':0,'usd':0,'Main':False,'GPU':False}
(HERE/'permission_before_submission.json').write_text(json.dumps(permission,indent=2)+'\n',encoding='utf-8')
(HERE/'recipe.json').write_text(json.dumps(recipe,indent=2)+'\n',encoding='utf-8')
(HERE/'sources.json').write_bytes((ORIGINAL/'sources.json').read_bytes())
(HERE/'source_C1_core_literal.png').write_bytes((ORIGINAL/'source_C1_core_literal.png').read_bytes())
(HERE/'source_original_free_palm.png').write_bytes((ORIGINAL/'free_palm.png').read_bytes())
audit_source=(ORIGINAL/'audit_and_review.py').read_text(encoding='utf-8')
audit_source=audit_source.replace('HERE=Path(__file__).resolve().parent;BASE=HERE.parent','HERE=Path(__file__).resolve().parent;BASE=HERE.parent.parent')
audit_source=audit_source.replace("'server_flag':'technical_failure protected regions; kept verbatim in receipt.json'", "'historical_server_flag':'Original technical_failure preserved in ../receipt.json; new receipt recorded separately'")
(HERE/'audit_and_review.py').write_text(audit_source,encoding='utf-8')
(HERE/'ledger.json').write_text(json.dumps({'status':'prepared_before_submission','body_pose_count':1,'workbench_calls':0,
 'drawing_id':None,'generation_jobs':0,'included':0,'usd':0,'balance_before':841,'actual_clear_mask':clear,
 'source_original_index_sha256':sha(ORIGINAL/'freeze_index.json')},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'prepared':True,'allowed_contour_pixels':clear,'prior_files_preserved':len(frozen),
                  'core_sha256':sha(HERE/'source_C1_core_literal.png')}))
