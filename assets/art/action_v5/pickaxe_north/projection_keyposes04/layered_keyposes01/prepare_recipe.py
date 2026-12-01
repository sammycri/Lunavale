"""Explicit author decisions for three static bodies. Rendering is PixelLab only.
Python packages a recipe/copies references; it never paints a game PNG.
"""
from pathlib import Path
from copy import deepcopy
from PIL import Image
import json, hashlib, base64
HERE=Path(__file__).resolve().parent; ROOT=HERE.parents[5]; BASE=HERE.parent
SOURCE=ROOT/'assets/art/motion_v3/hero/idle/up/00.png'
plan=json.loads((BASE/'layered_keypose_proposal01/anatomical_plan.json').read_text())
palette=json.loads((BASE.parent/'cycle_pilot01/poses/phase008/recipe.json').read_text())['scene']['palette']
palette.update({'pants_deep':'#44291b','pants_shadow':'#624127','pants':'#6b4829',
 'pants_mid':'#754f2a','pants_light':'#7e572e','pants_edge':'#4b3020',
 'boot_deep':'#25110d','boot_shadow':'#3d1e17','boot':'#62321f','boot_light':'#7c3c20'})
source_colors=set(Image.open(SOURCE).convert('RGBA').getdata())
assert all(tuple(bytes.fromhex(c[1:]))+(255,) in source_colors for c in palette.values())

def poly(points,color):return {'op':'polygon','points':points,'color':color}
def path(points,color,width=1):return {'op':'path','points':points,'color':color,'stroke_width':width}
def pixels(points,color):return {'op':'pixels','pixels':[[x,y,color] for x,y in points]}
def grid(at,rows,legend):return {'op':'grid','at':at,'rows':rows,'legend':legend,'mode':'stamp'}

# Torso, pelvic compression and knee/bootshaft contours are hand-authored per pose.
# Soles are copied only after all newly authored leg pixels (none extend below55).
cores={}
cores['A_load']=[
 poly([[26,42],[33,43],[33,47],[30,50],[29,53],[30,55],[24,55],[22,52],[22,49],[24,45]],'ink'),
 poly([[26,44],[31,44],[31,47],[28,50],[27,53],[24,53],[23,50],[24,47]],'pants'),
 poly([[26,44],[29,44],[28,48],[25,50],[24,49]],'pants_light'),
 poly([[29,46],[31,45],[31,48],[28,51],[27,53],[26,53]],'pants_shadow'),
 path([[23,50],[25,51],[28,50]],'pants_edge'),
 poly([[33,43],[40,42],[41,46],[43,49],[42,52],[39,54],[38,55],[33,55],[33,52],[35,49],[34,47]],'ink'),
 poly([[35,44],[39,44],[39,47],[41,50],[39,52],[36,53],[34,53],[36,49]],'pants_mid'),
 poly([[35,44],[38,44],[38,47],[40,49],[39,50],[37,49]],'pants_light'),
 poly([[40,46],[42,49],[41,51],[38,53],[36,53],[38,50]],'pants_shadow'),
 path([[37,50],[40,51]],'pants_edge'),
 poly([[24,52],[28,52],[30,55],[24,55],[23,54]],'boot_deep'),
 poly([[24,53],[27,53],[28,55],[24,55]],'boot'),
 pixels([[24,53],[25,53],[27,54]],'boot_light'),
 poly([[35,52],[40,51],[40,53],[38,55],[33,55],[33,54]],'boot_deep'),
 poly([[35,53],[39,52],[38,54],[37,55],[34,55]],'boot'),
 path([[35,53],[38,52]],'boot_light'),
 poly([[29,26],[35,24],[40,25],[43,27],[44,30],[43,34],[42,39],[41,43],[38,45],[27,45],[25,42],[25,36],[23,32],[24,29]],'ink_cloth'),
 poly([[29,27],[35,26],[40,26],[42,28],[42,33],[40,38],[40,42],[37,44],[28,44],[27,41],[27,35],[25,32],[26,29]],'cloth_deep'),
 poly([[29,28],[34,27],[39,27],[41,29],[40,34],[38,39],[38,42],[28,43],[28,39],[27,34],[26,31]],'cloth'),
 poly([[28,29],[31,28],[33,29],[31,33],[29,35],[27,32]],'cloth_light'),
 poly([[32,33],[38,30],[40,30],[39,35],[36,39],[30,41],[29,38]],'cloth_mid'),
 poly([[40,33],[42,30],[41,37],[40,41],[37,43],[34,43],[37,39]],'cloth_shadow'),
 path([[28,39],[31,40],[35,39]],'cloth_blue'),
 path([[27,34],[28,37]],'cloth_shadow'),
 poly([[30,26],[33,25],[37,25],[39,27],[36,29],[31,28]],'leather_deep'),
 poly([[31,27],[36,26],[37,27],[35,28],[32,28]],'cloth_shadow'),
 poly([[27,42],[34,42],[40,40],[40,43],[35,45],[27,45]],'cuff_dark'),
 poly([[28,42],[34,43],[39,41],[39,43],[34,44],[28,44]],'cuff'),
 pixels([[29,42],[30,42],[36,42],[38,41]],'cuff_light'),
 poly([[40,27],[42,28],[29,41],[27,43],[25,42],[29,38]],'leather_deep'),
 poly([[40,28],[41,28],[28,41],[26,42],[27,40]],'leather'),
 path([[39,29],[29,39]],'leather_light'),
 poly([[23,40],[27,40],[28,42],[28,46],[26,48],[22,47],[22,42]],'leather_deep'),
 poly([[24,41],[27,41],[27,46],[25,47],[23,46],[23,42]],'leather'),
 path([[24,41],[26,41],[26,43]],'leather_light'),
 pixels([[24,44]],'skin_high'),
]
cores['B_bridge_inert']=[
 poly([[25,43],[32,44],[32,48],[29,51],[28,53],[30,55],[24,55],[22,53],[21,50],[23,47]],'ink'),
 poly([[26,45],[30,45],[30,48],[27,51],[26,53],[23,52],[23,50],[24,47]],'pants'),
 poly([[26,45],[28,45],[28,48],[25,50],[24,49]],'pants_light'),
 poly([[29,47],[30,48],[27,52],[25,53],[24,52]],'pants_shadow'),
 path([[23,51],[25,52],[27,51]],'pants_edge'),
 poly([[33,44],[39,43],[41,47],[42,50],[40,53],[38,55],[33,55],[32,52],[34,49]],'ink'),
 poly([[34,45],[38,45],[39,48],[40,50],[38,52],[35,53],[34,52],[36,49]],'pants_mid'),
 poly([[35,45],[37,45],[38,48],[39,49],[37,49]],'pants_light'),
 poly([[40,48],[41,50],[39,53],[36,53],[37,51]],'pants_shadow'),
 poly([[23,53],[28,52],[30,55],[24,55]],'boot_deep'),
 poly([[24,53],[27,53],[28,55],[24,55]],'boot'),
 path([[24,53],[26,53]],'boot_light'),
 poly([[34,52],[39,52],[39,54],[38,55],[33,55],[33,54]],'boot_deep'),
 poly([[35,53],[38,53],[37,55],[34,55]],'boot'),
 pixels([[35,53],[36,53]],'boot_light'),
 poly([[29,26],[34,26],[39,28],[42,29],[44,32],[43,36],[41,40],[40,44],[36,46],[26,46],[24,43],[24,38],[23,33],[25,29]],'ink_cloth'),
 poly([[29,28],[34,27],[39,29],[41,30],[42,33],[41,37],[39,41],[39,43],[35,45],[27,45],[26,42],[26,37],[25,33],[26,30]],'cloth_deep'),
 poly([[29,29],[34,28],[39,30],[40,32],[39,36],[36,39],[34,43],[27,44],[27,40],[26,35],[26,32]],'cloth'),
 poly([[28,29],[30,29],[31,31],[29,34],[27,34],[26,32]],'cloth_light'),
 poly([[30,34],[35,32],[39,31],[39,35],[35,39],[29,42],[28,39]],'cloth_mid'),
 poly([[41,33],[42,34],[40,39],[39,43],[36,45],[33,45],[36,41]],'cloth_shadow'),
 path([[28,39],[30,40],[33,39]],'cloth_blue'),
 poly([[30,26],[34,26],[37,28],[35,30],[31,29]],'leather_deep'),
 path([[31,28],[34,28]],'cloth_shadow'),
 poly([[26,43],[32,43],[39,42],[39,45],[34,46],[26,46]],'cuff_dark'),
 poly([[27,43],[32,44],[38,43],[38,44],[33,45],[27,45]],'cuff'),
 pixels([[28,43],[29,43],[36,43]],'cuff_light'),
 poly([[40,29],[42,30],[28,43],[25,44],[24,42],[28,39]],'leather_deep'),
 poly([[40,30],[41,30],[27,43],[25,43],[28,40]],'leather'),
 path([[38,32],[28,40]],'leather_light'),
 poly([[22,42],[26,41],[28,43],[27,47],[25,49],[21,48],[21,44]],'leather_deep'),
 poly([[23,43],[26,42],[27,44],[26,47],[24,48],[22,47],[22,44]],'leather'),
 path([[23,43],[25,43],[25,44]],'leather_light'),
 pixels([[23,46]],'skin_high'),
]
cores['C_drive']=[
 poly([[25,44],[32,46],[32,49],[28,52],[29,55],[24,55],[21,53],[21,51],[23,47]],'ink'),
 poly([[26,46],[30,47],[30,49],[27,51],[26,53],[23,53],[23,51],[24,48]],'pants'),
 poly([[26,46],[28,47],[27,49],[24,51],[23,51]],'pants_light'),
 path([[23,52],[25,53],[27,52]],'pants_edge'),
 poly([[33,46],[39,45],[41,48],[42,51],[40,54],[38,55],[33,55],[32,52],[34,49]],'ink'),
 poly([[35,47],[38,47],[39,49],[40,51],[38,53],[35,54],[34,52],[36,49]],'pants_mid'),
 poly([[35,47],[37,47],[38,49],[39,50],[37,50]],'pants_light'),
 poly([[40,49],[41,51],[39,54],[36,54],[37,52]],'pants_shadow'),
 poly([[23,53],[27,53],[29,55],[24,55],[23,54]],'boot_deep'),
 poly([[24,54],[27,54],[28,55],[24,55]],'boot'),
 pixels([[24,54],[25,54]],'boot_light'),
 poly([[34,53],[39,53],[39,54],[38,55],[33,55]],'boot_deep'),
 poly([[35,54],[38,54],[37,55],[34,55]],'boot'),
 poly([[25,30],[30,28],[35,30],[39,32],[41,36],[41,39],[40,43],[39,46],[35,48],[25,48],[23,45],[22,41],[20,37],[20,34],[22,32]],'ink_cloth'),
 poly([[25,32],[30,30],[35,31],[38,33],[39,36],[39,40],[38,44],[37,46],[34,47],[26,47],[25,44],[24,40],[22,37],[22,35]],'cloth_deep'),
 poly([[25,33],[29,31],[34,32],[37,34],[37,38],[35,42],[33,45],[26,46],[26,42],[24,39],[23,35]],'cloth'),
 poly([[24,33],[27,32],[29,33],[27,36],[24,37],[23,35]],'cloth_light'),
 poly([[29,36],[34,34],[37,35],[36,40],[32,43],[27,44],[27,41]],'cloth_mid'),
 poly([[38,35],[39,37],[39,41],[37,45],[34,47],[31,47],[34,44],[36,40]],'cloth_shadow'),
 path([[26,42],[29,43],[32,42]],'cloth_blue'),
 path([[25,39],[27,41],[30,41]],'cloth_shadow'),
 poly([[27,29],[31,29],[34,31],[32,33],[28,32]],'leather_deep'),
 path([[28,31],[31,31]],'cloth_shadow'),
 poly([[25,45],[31,45],[38,43],[38,46],[33,48],[25,48]],'cuff_dark'),
 poly([[26,45],[31,46],[37,44],[37,46],[32,47],[26,47]],'cuff'),
 pixels([[27,45],[28,45],[35,45]],'cuff_light'),
 poly([[37,32],[39,33],[28,44],[24,46],[22,44],[27,40]],'leather_deep'),
 poly([[37,33],[38,33],[27,44],[24,45],[24,44],[28,41]],'leather'),
 path([[36,34],[28,42]],'leather_light'),
 poly([[22,44],[26,43],[28,45],[27,49],[25,51],[21,50],[20,47]],'leather_deep'),
 poly([[23,45],[26,44],[27,46],[26,49],[24,50],[22,49],[21,47]],'leather'),
 path([[23,45],[25,45],[25,46]],'leather_light'),
 pixels([[23,48]],'skin_high'),
]

# Each list is the WHOLE arm, including real skin, cuff and shoulder sleeve.
# No automatic capsules/IK renderer, no source rescale; all contour decisions below.
arms={}
arms['A_load']={
'L':[
 poly([[26,29],[25,32],[23,31],[21,28],[19,25],[19,22],[21,20],[23,22],[25,25],[28,28]],'ink_cloth'),
 poly([[25,29],[24,30],[22,28],[20,25],[20,23],[21,22],[23,24],[24,27],[26,28]],'cloth'),
 poly([[21,22],[23,24],[23,26],[22,26],[20,24]],'cloth_light'),
 path([[23,28],[25,30]],'cloth_shadow'),
 poly([[19,24],[22,24],[23,26],[22,28],[19,28],[18,26]],'cuff_dark'),
 poly([[19,25],[22,25],[22,27],[19,27]],'cuff'),
 path([[19,25],[21,25]],'cuff_light'),
 poly([[19,27],[22,27],[22,30],[22,33],[20,35],[18,33],[18,30]],'skin_dark'),
 poly([[19,28],[21,28],[21,32],[20,33],[19,32]],'skin'),
 path([[19,28],[19,31]],'skin_light'),
 pixels([[20,32],[21,31]],'skin_light'),
],
'R':[
 poly([[39,26],[42,25],[45,27],[49,30],[50,32],[48,35],[45,34],[43,31],[40,30]],'ink_cloth'),
 poly([[40,27],[42,26],[44,28],[48,30],[49,32],[47,33],[45,32],[43,29],[41,29]],'cloth'),
 poly([[41,27],[43,27],[46,29],[45,30],[42,29]],'cloth_light'),
 path([[47,31],[48,32],[46,33]],'cloth_shadow'),
 poly([[45,29],[48,29],[49,31],[48,33],[45,33],[44,31]],'cuff_dark'),
 poly([[45,30],[48,30],[48,32],[45,32]],'cuff'),
 path([[46,30],[48,30]],'cuff_light'),
 poly([[45,30],[44,28],[44,25],[45,23],[48,23],[49,25],[48,28],[48,30]],'skin_dark'),
 poly([[45,29],[45,26],[46,24],[47,24],[48,25],[47,28],[47,30]],'skin'),
 path([[45,25],[46,24],[47,24]],'skin_light'),
 pixels([[46,25],[47,25],[46,26]],'skin_light'),
 pixels([[48,26]],'skin_shadow'),
]}
arms['B_bridge_inert']={
'L':[
 poly([[25,29],[25,26],[28,22],[30,20],[33,20],[34,22],[33,25],[30,28],[29,31]],'ink_cloth'),
 poly([[26,28],[27,25],[30,22],[32,21],[33,22],[32,24],[29,27],[28,30]],'cloth'),
 path([[27,25],[30,22],[31,22]],'cloth_light'),
 poly([[31,20],[34,20],[35,22],[34,24],[31,24],[30,22]],'cuff_dark'),
 poly([[31,21],[34,21],[34,23],[31,23]],'cuff'),
 path([[32,21],[34,21]],'cuff_light'),
 poly([[34,20],[37,19],[40,19],[42,20],[42,22],[40,23],[36,24],[33,24],[32,22]],'skin_dark'),
 poly([[34,21],[38,20],[40,20],[41,21],[40,22],[36,23],[34,23]],'skin'),
 path([[35,21],[38,20],[40,20]],'skin_light'),
 pixels([[40,21],[39,21]],'skin_light'),
 pixels([[41,22]],'skin_shadow'),
],
'R':[
 poly([[39,30],[39,27],[41,22],[43,20],[45,20],[47,22],[46,25],[44,28],[43,32],[41,33]],'ink_cloth'),
 poly([[40,30],[40,27],[42,23],[44,21],[45,22],[45,24],[43,27],[42,31],[41,31]],'cloth'),
 path([[42,24],[43,22],[44,22]],'cloth_light'),
 poly([[42,22],[45,22],[46,24],[44,26],[41,25],[41,23]],'cuff_dark'),
 poly([[42,23],[44,23],[45,24],[43,25],[42,24]],'cuff'),
 pixels([[43,23],[44,24]],'cuff_light'),
 poly([[42,24],[44,25],[42,28],[40,29],[37,30],[35,28],[36,25],[39,25]],'skin_dark'),
 poly([[41,25],[43,25],[41,27],[39,28],[37,29],[36,28],[37,26],[39,26]],'skin'),
 path([[38,26],[40,26],[41,25]],'skin_light'),
 pixels([[38,27],[37,27]],'skin_light'),
]}
arms['C_drive']={
'L':[
 poly([[21,32],[24,33],[26,35],[30,37],[31,39],[29,41],[26,40],[23,38],[20,36],[19,34]],'ink_cloth'),
 poly([[22,33],[24,34],[25,36],[29,38],[29,39],[27,39],[24,37],[21,35],[20,34]],'cloth'),
 path([[22,33],[24,35],[25,36]],'cloth_light'),
 poly([[26,36],[29,37],[30,39],[29,40],[26,39],[25,38]],'cuff_dark'),
 poly([[26,37],[29,38],[29,39],[27,39]],'cuff'),
 pixels([[27,37],[28,38]],'cuff_light'),
 poly([[29,37],[33,36],[36,36],[38,37],[38,39],[36,41],[33,40],[30,40],[28,39]],'skin_dark'),
 poly([[30,38],[33,37],[36,37],[37,38],[36,40],[33,39],[30,39]],'skin'),
 path([[31,38],[34,37],[36,37]],'skin_light'),
 pixels([[36,38],[35,38]],'skin_light'),
],
'R':[
 poly([[36,32],[39,32],[41,35],[43,38],[44,41],[42,44],[39,43],[38,40],[36,36],[35,34]],'ink_cloth'),
 poly([[37,33],[39,33],[40,36],[42,39],[42,41],[40,42],[39,39],[37,36],[36,34]],'cloth'),
 path([[37,33],[39,35],[40,37]],'cloth_light'),
 path([[41,40],[42,41],[40,42]],'cloth_shadow'),
 poly([[39,39],[42,39],[43,41],[42,43],[39,43],[38,41]],'cuff_dark'),
 poly([[39,40],[42,40],[42,42],[39,42]],'cuff'),
 path([[40,40],[42,40]],'cuff_light'),
 poly([[39,41],[40,43],[37,44],[34,44],[32,45],[30,43],[31,40],[34,40],[36,41]],'skin_dark'),
 poly([[39,42],[38,43],[34,43],[32,44],[31,43],[32,41],[34,41],[36,42]],'skin'),
 path([[32,41],[34,41],[36,42],[38,42]],'skin_light'),
 pixels([[33,42],[34,42]],'skin_light'),
]}

headmask=[[[0,0],[64,0],[64,24],[39,24],[39,25],[38,25],[38,26],[35,26],[35,27],[33,27],[33,28],[31,28],[31,27],[28,27],[28,26],[26,26],[26,25],[24,25],[24,24],[0,24]]]
parts={'head':{'include':headmask},'soles':{'include':[[[0,56],[64,56],[64,58],[0,58]]]}}
offsets={'A_load':[3,-1],'B_bridge_inert':[2,0],'C_drive':[-2,3]}
layers=[{'id':'left_arm','name':'Body - complete left arm and real palm'},
 {'id':'right_arm','name':'Body - complete right arm and real palm'},
 {'id':'base','name':'Body - acting legs pelvis torso neck'},
 {'id':'head','name':'Body - literal crown identity cluster'}]
views={};jobviews=[];sources={}
url='data:image/png;base64,'+base64.b64encode(SOURCE.read_bytes()).decode()
for pose in plan['poses']:
    ident=pose['id'];slug={'A_load':'a-load','B_bridge_inert':'b-bridge-inert','C_drive':'c-drive'}[ident]
    for output in ['core','left-arm','right-arm','arms','body']:
        name=f'{slug}-{output}';nodes={}
        if output in ['left-arm','arms','body']:
            nodes['left_complete']={'layer':'left_arm','draw':deepcopy(arms[ident]['L'])}
        if output in ['right-arm','arms','body']:
            nodes['right_complete']={'layer':'right_arm','draw':deepcopy(arms[ident]['R'])}
        if output in ['core','body']:
            nodes['acting_core']={'layer':'base','draw':deepcopy(cores[ident])+[{'op':'copy','part':'soles'}]}
            nodes['identity_head']={'layer':'head','at':offsets[ident],'draw':[{'op':'copy','part':'head'}]}
        views[name]={'parts':deepcopy(parts),'nodes':nodes}
        jv={'id':name,'offset':[0,0]}
        if output in ['core','body']:
            jv['protected_regions']=[{'name':'left_sole_only','region':[23,56,29,57],'mode':'exact'},
                                    {'name':'right_sole_only','region':[32,56,38,57],'mode':'exact'}]
        jobviews.append(jv);sources[name]=url
recipe={'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],
 'views':jobviews,'source_bookends_exact':False,'body_palette_exact':True,
 'require_clear_border':True,'overview_scale':4,'columns':5},
 'scene':{'palette':palette,'layers':layers,'views':views}}
HERE.mkdir(exist_ok=True)
(HERE/'source_idle_literal.png').write_bytes(SOURCE.read_bytes())
(HERE/'recipe.json').write_text(json.dumps(recipe,indent=2)+'\n')
(HERE/'sources.json').write_text(json.dumps(sources)+'\n')
(HERE/'authoring_decisions.json').write_text(json.dumps({'poses':3,'outputs_per_pose':['core','left-arm','right-arm','arms','body'],
 'actual_artwork_renderer':'PixelLab Workbench, free exact draw; script only packages explicit author coordinates and literal source cuts.',
 'source_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest(),'protected':'Only source soles y56..57, all newly drawn commands above y56.',
 'head_cut':'Exact literal crown/hair/ear clusters plus manually segmented nape; excludes diagonal strap/cloth in rows25..28.',
 'head_cluster_offsets':offsets,'body_rebuilt':'All pants/bootshaft, pelvis, torso, shoulder neckline, strap and pouch authored separately for the three anatomies; old y44..63 freeze not reused.',
 'arms':'Each complete arm includes sleeve, elbow, cuff, skin forearm and actual palm; whole limb exists in exported view even where core occludes it in body.',
 'final_depth':'N arms in front of actor in world, hence behind back torso/head on screen. No alpha windows, no skin copied onto core/hair. A left palm is free; B uses middle in inert study; C uses canonical short reference.',
 'tool_bitmap_in_body':False,'normal_runtime_changed':False,'cost':{'generation_jobs':0,'included':0,'usd':0},
 'proposal':'../layered_keypose_proposal01/README.md','gate':'Static art review only. No new curve/canonical bridge/Main/GPU.'},indent=2)+'\n')
print(json.dumps({'poses':3,'views':len(views),'canvas':[64,64],'drawing_submitted':False,'source_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest()}))
