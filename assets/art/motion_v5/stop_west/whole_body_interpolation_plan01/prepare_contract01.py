"""Inspect only own bookends and write a non-executable service plan; no PNG."""
from pathlib import Path
from PIL import Image
import hashlib,json
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
spec=[('W0','assets/art/motion_v3/hero/walk/left/00.png','eb110ff7f3d6d0840431f346a0151c8b86b79611bfc185e017121462b081bc76',[0,1]),
 ('idle','assets/art/motion_v3/hero/idle/left/00.png','9ee1831dc84a72e2b516f56bd5394abed034eb805e9075646a754f0673681b1e',[0,0])]
refs=[];palettes=[]
for name,path,digest,reg in spec:
 p=ROOT/path;assert sha(p)==digest
 im=Image.open(p).convert('RGBA');assert im.size==(64,64)
 pts={(x,y) for y in range(64) for x in range(64) if im.getpixel((x,y))[3]}
 last=max(y for x,y in pts);pal={v for v in im.get_flattened_data() if v[3]};palettes.append(pal)
 assert last+reg[1]==59
 refs.append({'name':name,'path':path,'sha256':digest,'canvas':[64,64],'pivot':[32,60],
 'scale_height':56,'registration_offset':reg,'native_bbox_RGBA_exclusive':list(im.getbbox()),
 'native_lowest_row':last,'native_lowest_row_x':[x for x,y in sorted(pts) if y==last],
 'registered_ground_row':59,'opaque_count':len(pts),'opaque_palette_count':len(pal)})
assert [r['opaque_count'] for r in refs]==[672,898]
assert len(palettes[0]|palettes[1])==80
out={'scope':'Proposed one-operation AI interpolation pilot; not executed and not a replacement for retained B03 gates',
 'bookends':refs,'request_plan_not_executable':{
 'tool':'PixelLab animate_image','action_text_path':(HERE/'action01.txt').relative_to(ROOT).as_posix(),
 'first_frame_url':'ROOT_BUILDS_DATA_URL_FROM_PINNED_W0_BYTES_WITHOUT_PRINTING',
 'last_frame_url':'ROOT_BUILDS_DATA_URL_FROM_PINNED_IDLE_BYTES_WITHOUT_PRINTING',
 'frame_count':4,'no_background':True,'seed':23102301},
 'API_contract_source':'Exact tool description supplied by root; capability unavailable in this agent session.',
 'expected_export_count':5,'export_index0_expected':'Input W0, compare file SHA and RGBA; originals remain literal future bookends.',
 'generated_export_indices':[1,2,3,4],'last_generated_exact_idle_not_promised':True,
 'whole_sequence_for_review':['literal_W0','generated1','generated2','generated3','generated4','literal_idle'],
 'registrations_predeclared':[[0,1],[0,0],[0,0],[0,0],[0,0],[0,0]],
 'generated_ground_target_native_row':59,'generated_rows60_63_must_be_clear':True,
 'generated_support_requires_visual_foot_plant_review':True,'post_result_bbox_registration_fitting':False,
 'manual_mask1130_protected2966_or_sole_pin_claims_for_AI':False,
 'generated_layer_partition_guarantee':False,'source_opaque_palette_union':['#'+bytes(c).hex() for c in sorted(palettes[0]|palettes[1])],
 'union_palette_count':80,'palette_measurement_only_not_anatomy_approval':True,
 'any_generated_extra_colours_require_material_review_no_local_quantization':True,
 'expected_cost_generations':1,'maximum_new_AI_operations_in_this_proposal':1,
 'async_documented_seconds':[30,180],'operations_executed':0,'actual_generation_cost':0,
 'actual_USD_cost':0,'native_B_manual_render_authorization_remains_exhausted':True,
 'old_sources_gates_unchanged':True,'duration_controller_candidate':None,'coverage_added':0,'publication':False}
assert not (HERE/'contract01.json').exists()
(HERE/'contract01.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'contract_sha256':sha(HERE/'contract01.json'),'plan_sha256':sha(HERE/'PLAN.md'),'action_sha256':sha(HERE/'action01.txt'),'operations_executed':0,'expected_generation_cost':1,'source_palette_union':80}))
