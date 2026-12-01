"""Audit untouched service PNGs and prepare a restricted E/run2 reselection.
Pillow is read-only here; no bitmap repair, scaling or per-frame registration.
"""
import hashlib,json
from pathlib import Path
import numpy as np
from PIL import Image

HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4]
contract=json.loads((HERE/'reference_contract.json').read_text('utf-8'))
frames=[]
for index in range(9):
    path=HERE/'source_frames'/f'{index:02d}.png';image=Image.open(path).convert('RGBA')
    assert image.size==(64,80)
    alpha=np.array(image.getchannel('A'))
    assert not np.any(alpha[:8]) and not np.any(alpha[72:]),('Nonempty shared border',index)
    frames.append({'index':index,'path':'res://'+path.relative_to(ROOT).as_posix(),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),
                   'canvas':[64,80],'common_padding_empty':True})
references={}
for label,index in [('entry',0),('exit',8)]:
    expected=contract['references'][label];path=ROOT/expected['catalog_frame']['path'].removeprefix('res://')
    assert hashlib.sha256(path.read_bytes()).hexdigest()==expected['source_sha256']
    original=np.array(Image.open(path).convert('RGBA'))
    actual=np.array(Image.open(HERE/'source_frames'/f'{index:02d}.png').convert('RGBA').crop((0,8,64,72)))
    visible=(original[:,:,3]>0)|(actual[:,:,3]>0)
    references[label]={'source_index':index,'alpha_differences':int(np.count_nonzero(original[:,:,3]!=actual[:,:,3])),
                       'visible_RGBA_differences':int(np.count_nonzero(np.any(original!=actual,axis=2)&visible)),
                       'original_sha256':expected['source_sha256']}
entry=contract['references']['entry']['catalog_frame']
exit=contract['references']['exit']['catalog_frame']
selected=[entry]
for index in [1,2,7]:
    selected.append({'path':frames[index]['path'],'rect':[0,8,64,64],'pivot':[32,60],'registration_offset':[0,0],
                     'hand':[32,42],'hand_authored':False})
selected.append(exit)
candidate={'dataset_id':'hero_stop_east_phase2_selection01','review_status':'pending_native_temporal_review',
           'duration_seconds':0.18,'clip':{'fps':30,'frames':selected,'phase_starts':[0,0.16,0.36,0.64,0.88],
                                         'transition_from':{'state':'run','frames':[2]}},
           'scope':'Stationary E/run.source2 art candidate only. First/last reuse exact original full-frame transforms; no controller acceptance, other release phases, direction expansion or production publication.',
           'selection':{'service_frames_kept':[1,2,7],'service_frames_omitted':[0,3,4,5,6,8],
                        'reason':'Raw3-6 re-open a stride after the initial settle; all originals remain intact. Generated0/8 retained for reference audit, while candidate entry/exit use the original catalog dictionaries.'},
           'registration':'Entry original0,1; all three generated intermediates share one verified empty8px border crop, fixed pivot32,60 and registration0,0; exit original0,0. No image pixels, scale, framewise crop or registration altered.'}
(HERE/'candidate.json').write_text(json.dumps(candidate,indent=2)+'\n','utf-8')
audit={'job_id':'7649f934-3a69-4dd8-8402-57b19cebc37f','source_operation':'Unmodified downloaded PNG bytes; Pillow/NumPy measurements only',
       'common_crop':[0,8,64,64],'reference_height':56,'references':references,'frames':frames,
       'entry_original_dictionary_preserved':candidate['clip']['frames'][0]==entry,
       'exit_original_dictionary_preserved':candidate['clip']['frames'][-1]==exit,
       'raw_sequence_verdict':'Not accepted as a whole: sources3-6 introduce another stride. Reselection requires independent temporal review.'}
(HERE/'derivation_audit.json').write_text(json.dumps(audit,indent=2)+'\n','utf-8')
print(json.dumps({'references':references,'selected':[1,2,7],'canvas':[64,64],'all_padding_empty':True,'candidate':str(HERE/'candidate.json')}))
