"""Exact declared 64x64 frame extraction from server's padded per-view sheets.
No painting, bbox alignment, scale or source overwrite. Originals remain intact.
"""
from pathlib import Path
from PIL import Image
import numpy as np, json, hashlib, sys
HERE=Path(__file__).resolve().parent
records=[]
revision='--revision01' in sys.argv
for ident in ['A_load','B_bridge_inert','C_drive']:
    folder=HERE/ident/('revision01' if revision else '')
    for name in ['core','left_arm','right_arm','arms','body']:
        original=folder/(name+'.png');im=Image.open(original).convert('RGBA');a=np.array(im)
        assert im.size==(320,64)
        assert not np.any(a[:,64:,3]), 'Refuse crop: nonempty pixels beyond declared frame0'
        target=folder/(name+'_frame.png');im.crop((0,0,64,64)).save(target)
        records.append({'pose':ident,'original':str(original.relative_to(HERE)).replace('\\','/'),
          'original_sha256':hashlib.sha256(original.read_bytes()).hexdigest(),
          'original_canvas':[320,64],'declared_job_canvas':[64,64],'frame_count':1,'columns':5,
          'cut_rect':[0,0,64,64],'removed_right_padding_alpha_all_zero':True,
          'derived':str(target.relative_to(HERE)).replace('\\','/'),
          'derived_sha256':hashlib.sha256(target.read_bytes()).hexdigest(),
          'repositioned':False,'rescaled':False,'painted':False})
(HERE/('native_frame_extraction_revision01.json' if revision else 'native_frame_extraction.json')).write_text(json.dumps({'scope':'Declared first frame cell, identical cut for every view; originalPNG/NPZ bytes preserved.',
 'records':records},indent=2)+'\n')
if not revision:(HERE/'audit_attempt01_sheet_padding_failure.json').write_text(json.dumps({
 'status':'invalid_audit_harness_input','failure':'Source audit initially assumed full.png per-view was64x64, but service columns5 padded it to320x64 with alpha0right256.',
 'source_art_failure':False,'fix':'Audit/evidence now use exact declared frame0 (0,0,64,64), verified no nontransparent pixels removed. Original sheets remain unchanged.',
 'no_new_art_or_requests':True},indent=2)+'\n')
print(json.dumps({'exact_cuts':len(records),'all_same_rect':True,'all_removed_padding_transparent':True,'painted':False}))
