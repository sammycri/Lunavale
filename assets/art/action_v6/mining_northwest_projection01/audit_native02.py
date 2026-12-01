"""Inspect actual service NW PNG/NPZ. Only documentary boards are rasterized."""
from pathlib import Path
from copy import deepcopy
import hashlib,json,math
import numpy as np
from PIL import Image,ImageDraw,ImageFont
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
T=HERE/'tool01';sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (T/'source_receipt02.json').exists()
constraints=json.loads((HERE/'constraints01.json').read_text(encoding='utf-8'))
for r in constraints['source_refs']:assert sha(ROOT/r['path'])==r['sha256']
source=T/'source02.png'
assert sha(source)=='b17b0e62732ba2e138b5cd5afb3bfb5c9d74a0b32354094112723287984b15ed'
im=Image.open(source).convert('RGBA');assert im.size==(200,56)
assert not (T/'source01.png').exists()
r1=json.loads((T/'request01.json').read_text(encoding='utf-8'))
r2=json.loads((T/'request02.json').read_text(encoding='utf-8'))
control=deepcopy(r2);control['job']['durations_ms'][-1]=75
assert control==r1
native=json.loads((T/'recipe_native02.json').read_text(encoding='utf-8'))
assert native['scene']==r2['scene']
job=deepcopy(native['job'])
assert job.pop('version')==1 and job.pop('backend')=='python-drawing' and job.pop('name')=='drawing'
assert job['views'][0].pop('master')=='assets/northwest-lunavale/layers.npz'
assert job==r2['job']
assert r2['job']['durations_ms']==[100,40,40,220,80]
assert constraints['duration_seconds_literal']==.475 and constraints['contact_seconds_literal']==.14
refusal=json.loads((T/'service_refusal01.json').read_text(encoding='utf-8'))
assert refusal['error']=='Invalid timing' and refusal['rendered'] is False
assert refusal['included_cost']==refusal['usd_cost']==0
palette={tuple(bytes.fromhex(v[1:]))+(255,) for v in constraints['palette'].values()}
actual_palette={v for v in im.get_flattened_data() if v[3]}
assert actual_palette==palette
wood={tuple(bytes.fromhex(v[1:]))+(255,) for k,v in constraints['palette'].items() if k.startswith('wood_')}
slots=[im.crop((i*40,0,i*40+40,56)) for i in range(5)]
with np.load(T/'layers_native02.npz',allow_pickle=False) as n:
 assert n.files==['tool'] and n['tool'].shape==(5,56,40,4)
 arrays=n['tool'].copy()
 assert all(np.array_equal(arrays[i],np.asarray(slots[i])) for i in range(5))
assert np.array_equal(arrays[2],arrays[3])
assert len({a.tobytes() for a in arrays})==4

# Endpoint witnesses selected from the actual long curved branch seen in the
# real PNG, never by projecting toward the canonical contact target.
tips=[[7,5],[8,7],[20,6],[20,6],[18,6]]
rows=[]
for i,(slot,frame,tip) in enumerate(zip(slots,constraints['frames'],tips)):
 e=frame['equipment_literal'];P=e['grip_primary'];S=e['grip_secondary'];height=e['rect'][3]
 assert all(slot.getpixel((x,y))[3]==0 for y in range(height,56) for x in range(40))
 assert slot.getpixel(tuple(P)) in wood and slot.getpixel(tuple(S)) in wood
 assert slot.getpixel(tuple(tip))==(36,42,42,255)
 assert any(slot.getpixel((x,y)) in palette-{(36,42,42,255)} for x in range(tip[0]-1,tip[0]+2) for y in range(tip[1]-1,tip[1]+2))
 pts={(x,y) for y in range(56) for x in range(40) if slot.getpixel((x,y))[3]}
 remaining=set(pts);components=[]
 while remaining:
  seen={remaining.pop()};todo=list(seen)
  while todo:
   x,y=todo.pop()
   for nx in range(x-1,x+2):
    for ny in range(y-1,y+2):
     if (nx,ny) in remaining:remaining.remove((nx,ny));seen.add((nx,ny));todo.append((nx,ny))
  components.append(len(seen))
 assert len(components)==1
 assert max(y for x,y in pts)-P[1]==2
 dx,dy=P[0]-S[0],P[1]-S[1];length=math.hypot(dx,dy)
 extension_wood=max(((x-P[0])*dx+(y-P[1])*dy)/length for x,y in pts if slot.getpixel((x,y)) in wood)
 extension_rgba=max(((x-P[0])*dx+(y-P[1])*dy)/length for x,y in pts)
 rows.append({'key':i,'authored_pose':['raised','advance','contact','contact','recover'][i],
  'atlas_slot_rect':[i*40,0,40,56],'equipment_crop_rect':[i*40,0,40,height],
  'bbox_RGBA_local_exclusive':list(slot.getbbox()),'opaque_pixel_count':len(pts),
  'opaque_components_8_connected':components,
  'grip_primary':P,'grip_secondary':S,'primary_RGBA':list(slot.getpixel(tuple(P))),
  'secondary_RGBA':list(slot.getpixel(tuple(S))),'both_local_equipment_grips_in_wood':True,
  'body_secondary_active_literal':frame['frame_literal']['sockets']['secondary_active'],
  'inactive_secondary_is_not_certified_body_hand':i in [0,1,4],
  'working_edge_local_factual':tip,'working_edge_RGBA':[36,42,42,255],
  'working_edge_method':'Opaque ink endpoint of the long curved steel branch, visibly connected to its steel face; selected in source PNG. Not a target-fit coordinate.',
  'working_polygon':[],
  'tail_last_opaque_row':max(y for x,y in pts),'tail_rows_after_primary':2,
  'wood_tail_projection_past_primary_pixels':extension_wood,
  'whole_silhouette_projection_past_primary_pixels':extension_rgba,
  'tail_measurement_note':'Two raster rows after P; oblique axis projection includes raster thickness, so not asserted as exactly two Euclidean/axial pixels.',
  'crop_padding_RGBA_clear':True,'fixed_equipment_metadata':e,
  'body_frame_metadata_literal':frame['frame_literal']})

# Same registration and slot widths; enlarged output is documentary only.
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',10)
refs=constraints['source_refs'][1:5]
comparison=Image.new('RGBA',(260,5*92),(31,39,43,255));d=ImageDraw.Draw(comparison)
for i,(label,imagepath) in enumerate([('NW native02',source)]+[(r['path'].split('/')[3],ROOT/r['path']) for r in refs]):
 own=Image.open(imagepath).convert('RGBA')
 assert own.size==((240,64) if i==1 else (200,56))
 comparison.alpha_composite(own,(10,i*92+20));d.text((5,i*92+3),label+' '+str(own.size),font=font,fill='#e8eeee')
comparison.save(T/'identity_comparison02_1x.png')
comparison.resize((1040,1840),Image.Resampling.NEAREST).save(T/'identity_comparison02_4x.png')
# The source sheet itself remains byte-identical; no source01 convenience copy.
assert sha(source)=='b17b0e62732ba2e138b5cd5afb3bfb5c9d74a0b32354094112723287984b15ed'
for r in constraints['source_refs']:assert sha(ROOT/r['path'])==r['sha256']
refs_files=[source,T/'layers_native02.npz',T/'recipe_native02.json',T/'request01.json',T/'request02.json',T/'service_refusal01.json',T/'manual_recipe01.json',HERE/'constraints01.json']
out={'scope':'Actual first native NW source integrity and per-key witnesses, not independent artistic/bench/Main acceptance',
 'drawing_id_reported_by_root':'f23794ad-23c8-4d62-8731-f03e8abf6425',
 'source02_sha256':sha(source),'source01_absent_refusal_not_disguised':True,
 'native_transport_ms':[100,40,40,220,80],'native_transport_total_ms':480,
 'gameplay_duration_contact_literal_ms':[475,140],'transport_last75_to80_only':True,
 'native_scene_commands_exact':True,'native_job_defaults_explicitly_checked':True,
 'opaque_palette_exact_own_seven':True,'palette_RGBA':[list(p) for p in sorted(actual_palette)],
 'NPZ_tool_layer_shape':[5,56,40,4],'NPZ_RGBA_exact_to_every_slot':True,
 'unique_literal_tool_drawings':4,'K2_K3_literal_RGBA_equal':True,
 'source_refs':constraints['source_refs'],'artifact_refs':[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in refs_files],
 'keys':rows,'successful_native_NW_renders':1,'prior_timing_refusals_no_render':1,
 'native_operation_execution':'Root session; this agent only read actual assets and wrote documentary boards/JSON.',
 'AI_included':0,'USD':0,'cost_basis':'Native drawing operation coordinated by root, no AI generation; failed timing operation rendered nothing.',
 'independent_visual_QA_pending':True,'engine_calls_by_agent':0,'game_PNGs_locally_painted_or_renamed':0,
 'coverage_added':0,'publication':False}
(T/'source_receipt02.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'receipt02_sha256':sha(T/'source_receipt02.json'),'source02_sha256':sha(source),'edges':tips,'palette':7,'literal_drawings':4,'source01_absent':True,'all_grips_in_wood':True,'all_tail_opaque_rows_past_P':2,'NPZ_RGBA_exact':True,'independent_art_approval':False}))
