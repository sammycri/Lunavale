"""Download original Workbench exports, inspect and make documentary montages.

The candidate PNG is only downloaded verbatim. Pillow writes ONLY explicitly
labelled analytical comparison boards, never a game sprite or source texture.
"""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import hashlib,json,urllib.request,numpy as np,math
HERE=Path(__file__).resolve().parent
PROJECT=next(p for p in HERE.parents if (p/'project.godot').is_file())
ID='ac62fd49-6b42-4ed0-8a9a-8b8598ea3fa7'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    t=json.dumps(v,indent=2,ensure_ascii=False)+'\n'
    if p.exists():assert p.read_text(encoding='utf-8')==t,p
    else:p.write_text(t,encoding='utf-8')
ledger_path=HERE/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
op={'kind':'free_exact_one_W0_whole_body_bridge_candidate','drawing_id':ID,
    'request':res(HERE/'executed_request01.json'),'request_sha256':sha(HERE/'executed_request01.json'),
    'receipt':res(HERE/'receipt01.json'),'receipt_sha256':sha(HERE/'receipt01.json'),
    'server_state':'needs_visual_review','AI_included':0,'USD':0}
existing=[p for p in ledger['operations']if p.get('drawing_id')==ID]
if existing:assert existing==[op]
else:ledger['operations'].append(op)
ledger['operations_used']=len(ledger['operations']);ledger['candidates_sent']=1
ledger['stage']='unique_candidate_ID_and_receipt_saved_recovering_exports'
ledger_path.write_text(json.dumps(ledger,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
files={}
for name,route in [('candidate_original.png','assets/south/full.png'),('layers_original.npz','assets/south/layers.npz'),('recipe_server01.json','recipe.json')]:
    p=HERE/name;url='https://api.pixellab.ai/mcp/pixel-tools/'+ID+'/'+route
    if not p.exists():
        temp=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,temp);temp.replace(p)
    files[name]={'path':res(p),'sha256':sha(p),'url':url}
pre=json.loads((HERE/'source_preflight01.json').read_text(encoding='utf-8'))
for path,h in pre['source_and_plan_references'].items():assert sha(PROJECT/path)==h,path
proposal=json.loads((HERE.parent/'whole_body_bridge_plan01/proposal.json').read_text(encoding='utf-8'))
manual=json.loads((HERE/'manual_recipe01.json').read_text(encoding='utf-8'))
source_path=PROJECT/proposal['source']['path'];idle_path=PROJECT/proposal['references'][1]['path']
old=Image.open(source_path).convert('RGBA');im=Image.open(HERE/'candidate_original.png').convert('RGBA');idle=Image.open(idle_path).convert('RGBA')
assert im.size==(64,64)
allowed={tuple(p['native'])for p in manual['allowed_all_desired_RGBA']}
protected={(x,y)for y in range(64)for x in range(64)}-allowed
assert len(allowed)==1130 and len(protected)==2966
expected={tuple(p['native']):tuple(bytes.fromhex(p['rgba'][1:]))for p in manual['allowed_all_desired_RGBA']}
outside=[list(p)for p in sorted(protected)if im.getpixel(p)!=old.getpixel(p)]
recipe_mismatch=[list(p)for p in sorted(allowed)if im.getpixel(p)!=expected[p]]
assert not outside and not recipe_mismatch
pins=[]
for p in proposal['literal_nearsole_patch']:
    q=p['x'],p['y'];c=im.getpixel(q);assert c==tuple(p['RGBA'])==old.getpixel(q)
    pins.append({'native':list(q),'actual_RGBA':list(c),'source_exact':True})
assert not any(im.getpixel((x,y))[3]for y in range(59,64)for x in range(64))
assert set(im.get_flattened_data()).issubset(set(old.get_flattened_data()))
compound=np.zeros((64,64,4),dtype=np.uint8);npz_stats=[]
with np.load(HERE/'layers_original.npz',allow_pickle=False)as data:
    for key in data.files:
        a=data[key][0];assert a.shape==(64,64,4)
        compound[a[:,:,3]>0]=a[a[:,:,3]>0]
        npz_stats.append({'layer':key,'opaque':int(np.count_nonzero(a[:,:,3]))})
    assert np.array_equal(compound,np.asarray(im))
deltas=[{'native':[x,y],'before':'#'+bytes(old.getpixel((x,y))).hex(),'after':'#'+bytes(im.getpixel((x,y))).hex()}
    for y in range(64)for x in range(64)if im.getpixel((x,y))!=old.getpixel((x,y))]
regions={'head_y4to24':0,'neck_shoulders_y25to29':0,'chest_arms_y30to40':0,'cuff_palm_pelvis_y41to46':0,'knees_farboot_y47to51':0,'nearboot_y52to58':0}
for p in deltas:
    y=p['native'][1]
    name=next(k for k,lo,hi in [('head_y4to24',4,24),('neck_shoulders_y25to29',25,29),('chest_arms_y30to40',30,40),('cuff_palm_pelvis_y41to46',41,46),('knees_farboot_y47to51',47,51),('nearboot_y52to58',52,58)]if lo<=y<=hi)
    regions[name]+=1
witness={'scope':'Actual source recipe/protection/palette/NPZ inspection, not anatomy or temporal approval',
    'drawing_id':ID,'files':files,'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,1],'scale_height':56,
    'allowed_count':1130,'protected_count':2966,'protected_RGBA_mismatch':outside,'recipe_RGBA_mismatch':recipe_mismatch,
    'five_sole_pins':pins,'source_alpha_below_y58_clear':True,'actual_alpha_bbox_exclusive':list(im.getbbox()),
    'opaque_pixels':sum(c[3]>0 for c in im.get_flattened_data()),'actual_palette_colors_including_transparent':len(set(im.get_flattened_data())),
    'palette_source_W0_subset':True,'NPZ_layer_stats':npz_stats,'NPZ_compound_RGBA_exact':True,
    'changed_pixels':len(deltas),'delta_by_anatomical_design_band_not_joint_certification':regions,'all_pixel_deltas':deltas,
    'source172refs_unchanged':True,'source_W0_sha256':sha(source_path),'current_idle_sha256':sha(idle_path),
    'candidate_is_not_source_or_idle':im.tobytes()!=old.tobytes()and im.tobytes()!=idle.tobytes(),
    'no_bitmaps_rotated_mirrored_resized_for_asset':True,'export_static100ms_not_animation_timing':True,
    'native_anatomy_QA_approved':False,'no_run_stop_W4_controller_or_runtime_changes':True,'AI_included':0,'USD':0}
save(HERE/'source_witness01.json',witness)

# Documentary-only registered montage. No game/source texture is overwritten.
images=[old,im,idle];registrations=[(0,1),(0,1),(0,0)];labels=['W0 literal reg0,1','W0 bridge reg0,1','Idle literal reg0,0']
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',10)
board=Image.new('RGBA',(312,104),(31,39,43,255));draw=ImageDraw.Draw(board)
for i,(image,reg,label)in enumerate(zip(images,registrations,labels)):
    ox=i*104+20;oy=22
    draw.text((i*104+2,3),label,font=font,fill=(240,240,240,255))
    board.alpha_composite(image,(ox+reg[0],oy+reg[1]))
    draw.line((i*104+5,82,i*104+99,82),fill=(75,110,92,255))
    draw.text((i*104+8,92),'Static / no timing',font=font,fill=(215,220,220,255))
    for y in range(64):
        for x in range(64):
            c=image.getpixel((x,y))
            if c[3]:assert board.getpixel((ox+reg[0]+x,oy+reg[1]+y))==c
board.save(HERE/'comparison_native_1x.png')
board.resize((936,312),Image.Resampling.NEAREST).save(HERE/'comparison_native_3x.png')

# Optional CPU47 witness is a documentary inverse pixel-centre SAMPLE, not a
# transformed game asset or Godot-raster equivalence. Original sprites unchanged.
cpu=Image.new('RGBA',(312,104),(31,39,43,255));cd=ImageDraw.Draw(cpu);scale=47/56
for i,(image,reg,label)in enumerate(zip(images,registrations,labels)):
    feet=(i*104+52.25,88.25)
    for y in range(20,91):
        for x in range(i*104,(i+1)*104):
            sx=math.floor((x+.5-feet[0])/scale+32-reg[0]);sy=math.floor((y+.5-feet[1])/scale+60-reg[1])
            if 0<=sx<64 and 0<=sy<64:
                c=image.getpixel((sx,sy))
                if c[3]:cpu.putpixel((x,y),c)
    cd.text((i*104+2,3),label,font=font,fill=(240,240,240,255))
    cd.line((i*104+5,89,i*104+99,89),fill=(75,110,92,255))
    cd.text((i*104+5,94),'CPU47 / no engine',font=font,fill=(215,220,220,255))
cpu.save(HERE/'comparison_CPU47_1x.png');cpu.resize((936,312),Image.Resampling.NEAREST).save(HERE/'comparison_CPU47_3x.png')
guard={'native_order':['W0 literal','new whole-body bridge','current idle literal'],'native_registrations':[[0,1],[0,1],[0,0]],
    'native_foreground_RGBA_integer_copy_exact':True,'native_montage_source_canvas64_not_moved':True,
    'three_times_nearest_analysis_only':True,'floor_line_outside_visible_source_sole':True,
    'CPU47':'Inverse software pixel-centre sampling,47/56, fractional presentation feet52.25,88.25; not Godot/Main/GPU/render-equivalent',
    'asset_PNGs_not_written_by_Pillow':True,'only_documentary_montages_written':True,'no_timing_or_playback':True}
save(HERE/'comparison_guard01.json',guard)
assert all(sha(PROJECT/path)==h for path,h in pre['source_and_plan_references'].items())
ledger['stage']='one_source_and_registered_documentary_comparisons_frozen_for_independent_QA'
ledger['exports']=files;ledger_path.write_text(json.dumps(ledger,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
snapshot=HERE/'ledger_source01.json'
if snapshot.exists():assert snapshot.read_bytes()==ledger_path.read_bytes()
else:snapshot.write_bytes(ledger_path.read_bytes())
names=['candidate_original.png','layers_original.npz','recipe_authored01.json','recipe_server01.json','manual_recipe01.json',
    'executed_request01.json','receipt01.json','source_witness01.json','comparison_native_1x.png','comparison_native_3x.png',
    'comparison_CPU47_1x.png','comparison_CPU47_3x.png','comparison_guard01.json','authorization01.json','source_preflight01.json']
handoff={'scope':'ONE W0 whole-body intermediate native static pilot; no idle/dash/W4/timing/run_stop/runtime integration',
    'drawing_id':ID,'files':[{'path':res(HERE/n),'sha256':sha(HERE/n)}for n in names],
    'immutable_ledger':{'path':res(snapshot),'sha256':sha(snapshot),'operations_used':1,'operation_limit':6,'AI_included':0,'USD':0},
    'technical_source_guards_exact':True,'independent_native_anatomy_QA_approved':False,'timing_or_controller_approved':False,
    'source_plan_only_references_preserved':True,'no_automatic_retry':True,'AI_included':0,'USD':0}
save(HERE/'source_handoff01.json',handoff)
print(json.dumps({'source_sha256':sha(HERE/'candidate_original.png'),'NPZ_sha256':sha(HERE/'layers_original.npz'),
    'source_witness_sha256':sha(HERE/'source_witness01.json'),'handoff_sha256':sha(HERE/'source_handoff01.json'),
    'protected_mismatch':len(outside),'recipe_mismatch':len(recipe_mismatch),'soles':5,'changed_pixels':len(deltas),
    'anatomical_bands':regions,'ops':1,'AI':0,'USD':0}))
