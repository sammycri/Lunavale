"""Pin exact original run2 and idle images; author no bitmap changes."""
import base64,hashlib,json,math
from pathlib import Path
from PIL import Image

HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4]
v4=json.loads((ROOT/'assets/art/motion_v4/catalog.json').read_text('utf-8'))
v3=json.loads((ROOT/'assets/art/motion_v3/catalog.json').read_text('utf-8'))
entry=v4['actors']['hero']['states']['run']['right']['frames'][2]
exit=v3['actors']['hero']['states']['idle']['right']['frames'][0]
references={}
for name,frame in [('entry',entry),('exit',exit)]:
    path=ROOT/frame['path'].removeprefix('res://');image=Image.open(path).convert('RGBA')
    assert image.size==(64,64) and frame['rect']==[0,0,64,64]
    references[name]={'catalog_frame':frame,'source_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'canvas':[64,64]}
    references[name]['png_base64']=base64.b64encode(path.read_bytes()).decode('ascii')
assert entry['registration_offset']==[0,1] and exit['registration_offset']==[0,0]
request={'character_id':'51ec39a9-5a3a-4f37-b30e-6d8c43e55e34','animation_name':'run_stop_east_phase2_pilot_01',
 'mode':'v3','directions':['east'],'frame_count':8,'keep_first_frame':True,'ai_freedom':0,
 'custom_start_frame_base64':references['entry'].pop('png_base64'),'end_frame_base64':references['exit'].pop('png_base64'),
 'action_description':'ONE short EAST-facing planted settling recovery from the exact supplied running pose2 to the exact supplied compact neutral standing pose. The actor has just stopped traveling: preserve the lower boot as the supporting boot on its original ground spot, smoothly fold the already extended leg under the hips, lower the bent arms, and relax the forward lean to upright. Settle once and remain standing. Preserve the original56-pixel reference scale, head volume, brown hair, teal jacket, brown trousers and boots, and tan leather satchel. Strict screen-right facing and the same low top-down camera throughout. Empty hands and transparent canvas. Articulate knees, elbows and torso without whole-sprite travel, another running stride, foot relaunch, body shrink, color flash, trails, dust, effects, scaling or shifting the canvas.'}
(HERE/'request.json').write_text(json.dumps(request,indent=2)+'\n','utf-8')
proof={'scope':'E/run.source2 only; exact original bitmap references supplied to the server. No production overlay, Main, original image, rectangle, pivot or register edited.',
 'included_limit':1,'usd_limit':0,'expected_included':1,'expected_generated_canvas_from_same_E6_pipeline':[64,80],
 'cost_formula':'ceil(width*height*8/65536), expectedceil(64*80*8/65536)=1; receipt is authoritative, stop if it exceeds1',
 'references':references,'request_sha256':hashlib.sha256((HERE/'request.json').read_bytes()).hexdigest(),
 'entry_policy':'Candidate must reuse the full original run2 frame dictionary including0,1 register; generated reference is preserved for audit only.',
 'exit_policy':'Candidate must reuse original idle E and0,0 register. Generated final remains a preserved source, not a substitute for exact exit.',
 'intermediate_policy':'One common full64x64 crop of verified empty service padding, fixed pivot32,60 and density56. No per-frame registration or scale.'}
(HERE/'reference_contract.json').write_text(json.dumps(proof,indent=2)+'\n','utf-8')
print(json.dumps({'entry_sha':references['entry']['source_sha256'],'exit_sha':references['exit']['source_sha256'],'request_sha':proof['request_sha256'],'expected_included':1}))
