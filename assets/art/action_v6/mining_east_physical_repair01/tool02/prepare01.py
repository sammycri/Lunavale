"""Prepare a native-only E head surface revision. No raster writing/service/engine."""
from pathlib import Path
from hashlib import sha256
import copy,json
import numpy as np
from PIL import Image
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').exists());BASE=HERE.parent;OLD=BASE/'tool01'
def sha(p):return sha256(p.read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def res(p):return 'res://'+p.relative_to(ROOT).as_posix()
def save(p,v):
    with p.open('x',encoding='utf-8',newline='\n') as f:json.dump(v,f,indent=2,ensure_ascii=False);f.write('\n')
old=load(OLD/'request01.json');new=copy.deepcopy(old);oldview=old['scene']['views']['east-physical01'];view=new['scene']['views'].pop('east-physical01');new['scene']['views']['east-physical02']=view;new['job']['views'][0]['id']='east-physical02'
ops=view['poses']['contact']['tool']['draw'];assert len(ops)==15
# Draw the visible plane deliberately over the old inner ink channels. The outer
# alpha silhouette is not expanded. One final point20,6 stays ink;18/19 become steel.
mid_rows={6:list(range(13,20)),7:list(range(12,18)),8:[12,13,14],9:[11,12],10:[11,12],11:[12,13],12:[12,13]}
plane=[[x,y,'steel_mid']for y,xs in mid_rows.items()for x in xs]
highlight=[[12,8,'steel_light'],[13,7,'steel_light'],[14,6,'steel_light'],[15,6,'steel_light']]
# Replace main highlight with one connected short camera-facing accent. Surface
# pixels are final so the old polygon outline cannot consume the tapered face.
ops[7]['color']='steel_mid'
ops[10]['color']='steel_mid'  # no independent bright counterpoint tooth
ops[13]['color']='steel_dark' # no bright island on the integrated eye
ops.append({'op':'pixels','pixels':plane+highlight})
assert ops[:5]==oldview['poses']['contact']['tool']['draw'][:5]
assert ops[5:7]==oldview['poses']['contact']['tool']['draw'][5:7]
for pose in ['raised','advance','recover']:assert view['poses'][pose]==oldview['poses'][pose]
assert view['nodes']==oldview['nodes'] and view['frames']==oldview['frames']
assert new['job']['canvas']==[40,56] and new['job']['durations_ms']==[100,40,40,220,80]
with Image.open(OLD/'native_sources01/east-physical01/full.png') as im:crop=np.asarray(im.convert('RGBA'))[:,80:120]
assert all(crop[y,x,3]==255 for x,y,_ in plane+highlight)
assert not any(x==20 and y==6 for x,y,_ in plane+highlight)
assert {(x,y)for x,y,_ in plane+highlight}<={(x,y)for y in range(5,13)for x in range(11,20)}
assert all(crop[y,x,3]==255 for x,y in [(18,6),(19,6),(20,6)])
save(HERE/'request01.json',new)
save(HERE/'service_call01.json',{'argv':['draw','--recipe',json.dumps(new,separators=(',',':'),ensure_ascii=False)]})
contract={'scope':'Native E2/E3 continuous steel plane02 preparation, no real raster or artistic approval','native_view_id':'east-physical02','baseline_fixture':res(BASE/'fixture_pending01.json'),'baseline_fixture_sha256':sha(BASE/'fixture_pending01.json'),'baseline_request':res(OLD/'request01.json'),'baseline_request_sha256':sha(OLD/'request01.json'),'baseline_PNG':res(OLD/'native_sources01/east-physical01/full.png'),'baseline_PNG_sha256':sha(OLD/'native_sources01/east-physical01/full.png'),'slot':[40,56],'frame_count':5,'native_transport_ms':[100,40,40,220,80],'gameplay_duration_contact_ms':[475,140],'changed_ops':{'contact2_3':{'op7':'old highlight path steel_light to steel_mid; final connected4pixel accent applied after plane','op10':'opposite-point accent steel_light to steel_mid, same path/geometry','op13':'eye accent steel_light to steel_dark, same path/geometry','op15':'new explicit contiguous mid plane plus short connected highlight; every authored point inside existing real opaque alpha'}},'visible_plane_rows':mid_rows,'plane_and_accent_points':plane+highlight,'mass':'Continuous2px steel face on rows9-12,3px on8,6px on7,7px on6; overlap across the bend, not a terminal recolor only. Last18/19 taper into one final ink point20,6.','expected_alpha_delta':0,'terminal_expected':{'edge':[20,6],'only_final_point_ink':True,'penultimate18_19_mid':True,'actual_raster_not_yet_verified':True},'literal_invariants':['raised/advance/recover all operations','default node and frame schedule','shaft operations0..4','main blade outer polygon and steel_mid base polygon5/6','opposite-point outline/base8/9','eye outline/base11/12 and woodcap14','P14,32 / S14,24 and short butt','40x56 crops and depth segments','current body/rig/gameplay clock/canonical contact_native'],'post_raster_checks':['allRGBA K0/K1/K4 equal real01','alpha mask all5 exactly real01','NPZ recomposition allRGBA','P/S/wood/shaft literal except old two eye-front differences already present in01','only final tip20,6 ink;18/19,y6 continuous steel','no bright independent collar/counterpoint islands','1x/4x composed5poses+idle solid pickaxe volume rather than prongs'],'budget':{'native_operations_max':1,'AI_generations':0,'USD':0,'automatic_retry':False},'PNG_generated_locally':False,'service_called':False,'artistic_approval':False,'publication':False}
save(HERE/'contract01.json',contract)
refs=[HERE/'prepare01.py',HERE/'request01.json',HERE/'service_call01.json',HERE/'contract01.json',BASE/'fixture_pending01.json',BASE/'production_handoff02.json',OLD/'request01.json',OLD/'recipe_native01.json',OLD/'native_sources01/east-physical01/full.png',OLD/'native_sources01/east-physical01/layers.npz',OLD/'native_witness01.json',OLD/'native_witness02.json',OLD/'native_witness03.json',ROOT/'docs/evidence/e1_closure_20261023/E_physical_cycle01_author/review01.json',ROOT/'docs/evidence/e1_closure_20261023/E_physical_cycle01_root/report01.json']
save(HERE/'source_handoff01.json',{'scope':'Frozen E tool02 native recipe only for one root-coordinated operation; no raster/preview/Main/contact/family approval','native_view_id':'east-physical02','metadata_preflight':{'assertions_completed':True,'scope':'assertions on literal recipe, old real alpha and declared changes, not rasterization','guards':['15original contact operations','shaft0..4 literal','outer main polygon5/6 literal','raised/advance/recover literal','default node and frame schedule literal','40x56 and native transport literal','all final authored surface points inside old real alpha','no overwrite of final20,6','all surface points confined to named head region','real old18/19/20,y6 opaque']},'metal_surface_revision':'Continuous mid plane with2px core through the curve; one connected main highlight; dark eye; mid counterpoint. Outer alpha not intentionally changed.','refs':[{'path':res(p),'sha256':sha(p)}for p in refs],'service_executed':False,'PNG_written':False,'publication':False})
print(json.dumps({p.name:sha(p)for p in [HERE/'request01.json',HERE/'service_call01.json',HERE/'contract01.json',HERE/'source_handoff01.json']},indent=2))
