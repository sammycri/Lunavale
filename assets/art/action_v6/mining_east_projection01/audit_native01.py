"""Read actual E source/NPZ and emit witnesses plus documentary boards only."""
from pathlib import Path
from copy import deepcopy
import hashlib,json,math
import numpy as np
from PIL import Image,ImageDraw,ImageFont
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
T=HERE/'tool01';sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (T/'source_receipt01.json').exists()
m=json.loads((T/'manual_recipe01.json').read_text(encoding='utf-8'))
for r in m['source_refs']:assert sha(ROOT/r['path'])==r['sha256']
assert sha(T/'source01.png')=='2747b36c27e895ccdd0572be11bcd7b3d68d3708981dd45e916195a6faa25820'
im=Image.open(T/'source01.png');assert im.mode=='RGBA' and im.size==(200,56)
request=json.loads((T/'request01.json').read_text(encoding='utf-8'))
native=json.loads((T/'recipe_native01.json').read_text(encoding='utf-8'))
assert native['scene']==request['scene']
job=deepcopy(native['job'])
assert job.pop('version')==1 and job.pop('backend')=='python-drawing' and job.pop('name')=='drawing'
assert job['views'][0].pop('master')=='assets/east-lunavale/layers.npz'
assert job==request['job'] and job['durations_ms']==[100,40,40,220,80]
constraints=json.loads((HERE/'constraints01.json').read_text(encoding='utf-8'))
assert constraints['gameplay_duration_contact_ms']==[475,140]
colors={tuple(bytes.fromhex(v[1:]))+(255,) for v in m['palette'].values()}
wood={tuple(bytes.fromhex(v[1:]))+(255,) for k,v in m['palette'].items() if k.startswith('wood_')}
steel={tuple(bytes.fromhex(v[1:]))+(255,) for k,v in m['palette'].items() if k.startswith('steel_')}
assert {p for p in im.get_flattened_data() if p[3]}==colors
assert all(p[3] in [0,255] for p in im.get_flattened_data())
slots=[im.crop((i*40,0,i*40+40,56)) for i in range(5)]
with np.load(T/'layers_native01.npz',allow_pickle=False) as n:
 assert n.files==['tool'] and n['tool'].shape==(5,56,40,4)
 arrays=n['tool'].copy();assert all(np.array_equal(arrays[i],np.asarray(slots[i])) for i in range(5))
assert np.array_equal(arrays[2],arrays[3]);assert len({a.tobytes() for a in arrays})==4
tips=[[24,16],[23,17],[20,6],[20,6],[20,12]];rows=[]
for i,(slot,key,tip) in enumerate(zip(slots,m['keys_literal'],tips)):
 e=key['baseline_equipment_literal'];P=e['grip_primary'];S=e['grip_secondary'];h=e['rect'][3]
 assert all(slot.getpixel((x,y))==(0,0,0,0) for y in range(h,56) for x in range(40))
 assert slot.getpixel(tuple(P)) in wood and slot.getpixel(tuple(S)) in wood
 assert slot.getpixel(tuple(tip))==(36,42,42,255)
 pts={(x,y) for y in range(56) for x in range(40) if slot.getpixel((x,y))[3]};remain=set(pts);components=[]
 while remain:
  seen={remain.pop()};todo=list(seen)
  while todo:
   x,y=todo.pop()
   for nx in range(x-1,x+2):
    for ny in range(y-1,y+2):
     if (nx,ny) in remain:remain.remove((nx,ny));seen.add((nx,ny));todo.append((nx,ny))
  components.append(len(seen))
 assert len(components)==1
 frontier={tuple(tip)};visited=set(frontier);distance=0
 while not any(slot.getpixel(p) in steel for p in frontier):
  frontier={(nx,ny) for x,y in frontier for nx in range(x-1,x+2) for ny in range(y-1,y+2) if (nx,ny) in pts and (nx,ny) not in visited}
  assert frontier;visited|=frontier;distance+=1
 assert distance<=2
 last=max(y for x,y in pts);assert last-P[1]==2
 dx,dy=P[0]-S[0],P[1]-S[1];length=math.hypot(dx,dy)
 ext=lambda subset:max(((x-P[0])*dx+(y-P[1])*dy)/length for x,y in subset)
 rows.append({'key':i,'authored_pose':['raised','advance','contact','contact','recover'][i],
 'atlas_slot_rect':[40*i,0,40,56],'equipment_crop_rect':key['equipment_rect'],
 'bbox_RGBA_local_exclusive':list(slot.getbbox()),'opaque_count':len(pts),'opaque_components_8_connected':components,
 'grip_primary':P,'grip_secondary':S,'primary_RGBA':list(slot.getpixel(tuple(P))),
 'secondary_RGBA':list(slot.getpixel(tuple(S))),'both_equipment_guides_in_opaque_wood':True,
 'body_secondary_active_literal':key['baseline_frame_literal']['sockets']['secondary_active'],
 'inactive_secondary_equipment_guide_does_not_certify_body_hand':i==4,
 'working_edge_local_factual':tip,'working_edge_RGBA':[36,42,42,255],
 'working_edge_method':'Visible long curved branch ink endpoint selected in real source, not canonical-target fitting.',
 'working_edge_8connected_distance_to_steel_face':distance,'working_polygon':[],
 'tail_last_opaque_y':last,'tail_rows_after_primary':2,
 'wood_extension_axial_pixels':ext({p for p in pts if slot.getpixel(p) in wood}),
 'whole_outline_extension_axial_pixels':ext(pts),
 'tail_caveat':'Two raster rows, not exactly two Euclidean/axial pixels: diagonal raster thickness is measured separately.',
 'crop_padding_all_RGBA_zero':True,'equipment_literal':e,'body_frame_literal':key['baseline_frame_literal']})
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',10)
board=Image.new('RGBA',(220,170),(31,39,43,255));d=ImageDraw.Draw(board)
east=Image.open(ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/east.png').convert('RGBA')
for i,(label,pixels) in enumerate([('E NEW own four views/five slots',im),('E OLD retained reference only',east)]):
 board.alpha_composite(pixels,(10,i*84+20));d.text((3,i*84+3),label,font=font,fill='#e5eeee')
board.save(T/'lateral_identity01_1x.png');board.resize((880,680),Image.Resampling.NEAREST).save(T/'lateral_identity01_4x.png')
for r in m['source_refs']:assert sha(ROOT/r['path'])==r['sha256']
assert sha(T/'source01.png')=='2747b36c27e895ccdd0572be11bcd7b3d68d3708981dd45e916195a6faa25820'
artifacts=[T/'source01.png',T/'layers_native01.npz',T/'recipe_native01.json',T/'request01.json',T/'manual_recipe01.json',T/'service_call01.json',T/'native_preview01.gif']
out={'scope':'Actual E first native source integrity/edge witnesses; not independent art, cycle, Main or family acceptance',
 'drawing_id_reported_by_root':'3c4dd82f-04ae-4ea3-8ca2-45f3bbdbc71b','source01_sha256':sha(T/'source01.png'),
 'source_refs':m['source_refs'],'artifact_refs':[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in artifacts],
 'native_scene_exact':True,'native_job_known_defaults_checked':True,'native_transport_ms':[100,40,40,220,80],
 'native_total_ms':480,'gameplay_duration_contact_ms':[475,140],
 'palette_exact_own_7_RGBA':True,'palette_RGBA':[list(v) for v in sorted(colors)],'alpha_binary':True,
 'NPZ_RGBA_every_slot_exact':True,'NPZ_layer_shape':[5,56,40,4],'four_literal_drawings_five_slots':True,
 'K2_K3_same_tool_RGBA':True,'keys':rows,'successful_native_E_new_projection_renders':1,
 'native_operations_by_agent':0,'engine_operations_by_agent':0,'local_game_PNGs_written':0,
 'AI_included':0,'USD':0,'cost_basis':'Free native drawing executed by root, no AI generation operation.',
 'independent_QA_pending':True,'coverage_added':0,'publication':False}
(T/'source_receipt01.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'receipt01_sha256':sha(T/'source_receipt01.json'),'edges':tips,'crops':[56,56,56,56,56],
 'grips_in_wood':True,'palette_count':7,'literal_drawings':4,'NPZ_exact':True,'opaque_tail_rows_after_P':2,
 'wood_axial_extensions':[r['wood_extension_axial_pixels'] for r in rows],'artistic_approval':False}))
