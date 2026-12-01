"""Fixed registration formula for planned native copy; no PNG/AI operation."""
from pathlib import Path
from PIL import Image
import hashlib,json
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
old=json.loads((HERE/'contract01.json').read_text(encoding='utf-8'))
for r in old['bookends']:assert sha(ROOT/r['path'])==r['sha256']
w0=Image.open(ROOT/old['bookends'][0]['path']).convert('RGBA')
assert all(w0.getpixel((x,63))==(0,0,0,0) for x in range(64))
# Bytes for comparison only; never create/save a bitmap from this buffer.
expected=bytes(v for y in range(64) for x in range(64) for v in (w0.getpixel((x,y-1)) if y else (0,0,0,0)))
assert len(expected)==16384
opaque=[];palette=set()
for y in range(64):
 for x in range(64):
  p=tuple(expected[4*(y*64+x):4*(y*64+x)+4])
  if p[3]:opaque.append((x,y));palette.add(p)
assert len(opaque)==672 and len(palette)==67
assert max(y for x,y in opaque)==59
out=dict(old)
out['scope']='Revised one-operation AI interpolation pilot, preceded by native fixed registration copy; supersedes unexecuted raw-registration route01 only.'
out['normalization_before_AI']={
 'method':'PixelLab native deterministic copy only, new derivative path; no AI or local PNG painting.',
 'source_W0_path':old['bookends'][0]['path'],'source_W0_sha256':old['bookends'][0]['sha256'],
 'native_offset_literal':[0,1],'canvas':[64,64],'pivot':[32,60],'scale_height':56,
 'formula':'out(x,y)=W0(x,y-1) for y1..63; row0 RGBA0. No scale, fit or chosen displacement.',
 'source_last_row_all_RGBA_zero_checked':True,'expected_RGBA_sha256':hashlib.sha256(expected).hexdigest(),
 'expected_opaque_pixels':672,'expected_opaque_palette_count':67,'expected_bbox_exclusive':[20,6,42,60],
 'expected_native_floor_y':59,'expected_floor_x':[27,28,29,30,31],
 'new_PNG_path_and_SHA_pending_real_native_operation':True,
 'must_compare_all4096_RGBA_before_AI':True,'keep_original_W0_and_idle_bytes_unchanged':True,
 'idle_preparation':'Use original idle native64x64 bytes directly, literal registration0,0; no copy necessary.',
 'expected_AI_generation_cost':0,'operations_executed':0}
out['request_plan_not_executable']=dict(old['request_plan_not_executable'])
out['request_plan_not_executable']['first_frame_url']='ROOT_BUILDS_DATA_URL_FROM_VERIFIED_NATIVE_REGISTERED_W0_DERIVATIVE; actual PNG hash must be pinned before job'
out['request_plan_not_executable']['action_text_path']=(HERE/'action02.txt').relative_to(ROOT).as_posix()
out['whole_sequence_for_review']=['native_registered_W0','generated1','generated2','generated3','generated4','literal_idle']
out['registrations_predeclared']=[[0,0] for i in range(6)]
out['export_index0_expected']='Native registered W0 conditioning input. Compare actual PNG SHA and RGBA; literal original W0 remains immutable and equivalence is proven by fixed registration.'
out['future_original_W0_endpoint_equivalence']='Original W0 at historical registration0,1 is RGBA-equivalent in displayed64canvas to the native registered derivative at0,0. No old metadata edit authorized.'
out['maximum_new_native_copy_operations_in_this_proposal']=1
out['maximum_new_AI_operations_in_this_proposal']=1
out['plans_superseded_only_registration_route']='contract01.json and action01.txt raw-input route; never executed, retained as history.'
out['actual_generation_cost']=0;out['actual_USD_cost']=0
assert not (HERE/'contract02.json').exists()
(HERE/'contract02.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'contract02_sha256':sha(HERE/'contract02.json'),'expected_registered_W0_RGBA_sha256':hashlib.sha256(expected).hexdigest(),'normalization_native_operations_executed':0,'AI_operations_executed':0}))
