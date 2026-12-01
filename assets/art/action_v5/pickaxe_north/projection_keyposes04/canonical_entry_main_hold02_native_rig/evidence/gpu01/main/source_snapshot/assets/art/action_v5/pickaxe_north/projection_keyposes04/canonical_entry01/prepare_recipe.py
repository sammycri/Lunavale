"""Explicit D arm artwork commands. PixelLab renders all game pixels."""
from pathlib import Path
from copy import deepcopy
from PIL import Image
import json,hashlib,base64
HERE=Path(__file__).resolve().parent;BASE=HERE.parent;ROOT=HERE.parents[5]
proposal=json.loads((BASE/'canonical_entry_proposal01/proposal.json').read_text())
CORE=ROOT/proposal['source_core']['path']
IDLE=ROOT/'assets/art/motion_v3/hero/idle/up/00.png'
assert hashlib.sha256(CORE.read_bytes()).hexdigest()==proposal['source_core']['sha256']
palette=json.loads((BASE/'layered_keyposes01/A_load/recipe.json').read_text())['scene']['palette']
colors=set(Image.open(IDLE).convert('RGBA').getdata())
assert all(tuple(bytes.fromhex(v[1:]))+(255,) in colors for v in palette.values())
def polygon(points,color):return {'op':'polygon','points':points,'color':color}
def path(points,color):return {'op':'path','points':points,'color':color,'stroke_width':1}
def pixels(points,color):return {'op':'pixels','pixels':[[x,y,color] for x,y in points]}

# Whole left arm: fixed shoulder(27,28), raised elbow~(26.5,21), S~(35.37,21.24).
left=[
 polygon([[25,29],[28,29],[29,27],[28,24],[28,21],[27,19],[25,19],[24,21],[25,24]],'ink_cloth'),
 polygon([[26,28],[27,28],[28,26],[27,23],[27,20],[26,20],[25,21],[26,24]],'cloth'),
 path([[25,22],[26,25],[26,27]],'cloth_light'),
 path([[27,24],[28,26],[27,28]],'cloth_shadow'),
 polygon([[25,20],[28,20],[29,21],[28,23],[25,23],[24,22]],'cuff_dark'),
 polygon([[25,21],[28,21],[28,22],[25,22]],'cuff'),
 pixels([[26,21],[27,21]],'cuff_light'),
 polygon([[28,19],[32,19],[34,19],[35,18],[37,19],[38,21],[37,23],[35,24],[33,23],[29,23],[27,22]],'skin_dark'),
 polygon([[28,20],[32,20],[34,20],[35,19],[36,20],[37,21],[36,23],[34,22],[30,22],[28,22]],'skin'),
 path([[29,20],[32,20],[34,20]],'skin_light'),
 pixels([[35,20],[35,21],[36,21],[35,22]],'skin_light'),
 pixels([[37,21],[36,23]],'skin_shadow'),
]
# Whole right arm: fixed shoulder(41,30), elbow~(38.8,22.24), P~(32.04,24.96).
right=[
 polygon([[39,32],[42,32],[43,30],[42,27],[41,25],[41,22],[40,20],[38,20],[37,22],[38,25],[39,28]],'ink_cloth'),
 polygon([[40,31],[41,31],[42,30],[41,27],[40,25],[40,22],[39,21],[38,22],[39,25],[40,28]],'cloth'),
 path([[39,22],[40,25],[40,27]],'cloth_light'),
 path([[41,28],[42,30],[41,31]],'cloth_shadow'),
 polygon([[37,21],[40,21],[41,23],[40,25],[38,25],[36,24],[36,22]],'cuff_dark'),
 polygon([[37,22],[39,22],[40,23],[39,24],[37,24],[36,23]],'cuff'),
 pixels([[38,22],[39,23]],'cuff_light'),
 polygon([[37,22],[39,23],[38,25],[35,27],[33,28],[31,28],[30,26],[30,24],[31,23],[34,23],[35,23]],'skin_dark'),
 polygon([[37,23],[38,23],[37,25],[34,26],[33,27],[31,27],[31,24],[33,24],[35,24]],'skin'),
 path([[37,23],[35,24],[33,24]],'skin_light'),
 pixels([[32,25],[33,25],[32,26]],'skin_light'),
 pixels([[31,24],[34,26]],'skin_shadow'),
]
layers=[{'id':'left_arm','name':'Body - whole left arm cuff forearm palm'},
        {'id':'right_arm','name':'Body - whole right arm cuff forearm palm'},
        {'id':'core','name':'Body - B literal core EXACT'}]
parts={'literal_core':{'include':[[[0,0],[64,0],[64,64],[0,64]]]}}
views={};jobviews=[];sources={}
url='data:image/png;base64,'+base64.b64encode(CORE.read_bytes()).decode()
for output in ['core','left-arm','right-arm','arms','body']:
    name='d-canonical-entry-'+output;nodes={}
    if output in ['left-arm','arms','body']:nodes['left_complete']={'layer':'left_arm','draw':deepcopy(left)}
    if output in ['right-arm','arms','body']:nodes['right_complete']={'layer':'right_arm','draw':deepcopy(right)}
    if output in ['core','body']:nodes['literal_b_core']={'layer':'core','draw':[{'op':'copy','part':'literal_core'}]}
    views[name]={'parts':deepcopy(parts),'nodes':nodes};sources[name]=url
    jv={'id':name,'offset':[0,0]}
    if output=='core':jv['protected_regions']=[{'name':'literal_B_core_fullRGBA','region':[0,0,63,63],'mode':'exact'}]
    if output=='body':jv['protected_regions']=[{'name':'literal_B_core_visible_source','region':[0,0,63,63],'mode':'source_pixels'}]
    jobviews.append(jv)
recipe={'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],'views':jobviews,'columns':1,
    'source_bookends_exact':False,'body_palette_exact':False,'require_clear_border':True,'overview_scale':4},
    'scene':{'palette':palette,'layers':layers,'views':views}}
HERE.mkdir(exist_ok=True)
(HERE/'source_B_core_literal.png').write_bytes(CORE.read_bytes())
(HERE/'recipe.json').write_text(json.dumps(recipe,indent=2)+'\n')
(HERE/'sources.json').write_text(json.dumps(sources)+'\n')
(HERE/'authoring_contract.json').write_text(json.dumps({'source_core':proposal['source_core'],
 'core_entire_RGBA_protected':True,'masks':proposal['proposed_masks'],
 'target_primary_native':proposal['derived']['primary_native'],'target_secondary_native':proposal['derived']['secondary_native'],
 'palette_note':'All declared colors are literal idle-N colors. Workbench per-source palette check disabled because B core contains no palm highlight colors; independent audit must verify all arm colors against idle source.',
 'actual_palm_measurement_required':True,'core_or_shoulder_translation':False,'tool_in_body_png':False,
 'source_renderer':'PixelLab Workbench only; Python packages explicit commands and source copies, no painted game raster.',
 'included':0,'usd':0,'generation_jobs':0,'scope':'Only one D static endpoint, no middle-short continuity/curve/interval/Main/catalog.'},indent=2)+'\n')
print(json.dumps({'ready':True,'views':5,'game_pose_count':1,'source_core_sha256':hashlib.sha256(CORE.read_bytes()).hexdigest(),'source_pixels_painted_by_python':False}))
