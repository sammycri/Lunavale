"""Authorial scene decisions only; draws no local image or source pixels."""
from pathlib import Path
from PIL import Image
import json,hashlib,base64,shutil

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[4]
source=ROOT/'assets/art/motion_v3/hero/idle/up/00.png'
shutil.copyfile(source,HERE/'source_idle.png')
im=Image.open(source).convert('RGBA')
colors={p[:3] for p in im.get_flattened_data() if p[3]}
palette={
 'ink':'#060303','ink_cloth':'#0c1418','hair_deep':'#331b15','hair_shadow':'#3d1e17',
 'hair_mid':'#5a2e20','hair_warm':'#62321f','hair_light':'#99532f','hair_edge':'#46231b',
 'cloth_deep':'#143337','cloth_shadow':'#1b3e3e','cloth_mid':'#1c4949','cloth':'#255650','cloth_blue':'#1e5151','cloth_light':'#305b4e',
 'leather_deep':'#34251c','leather_shadow':'#533623','leather':'#8f4824','leather_light':'#994a1e',
 'cuff_dark':'#7e572e','cuff':'#b9994c','cuff_light':'#d5b363',
 'skin_dark':'#ad5a2c','skin_shadow':'#e37a40','skin':'#f39050','skin_light':'#fdb77d','skin_high':'#f8c17d'}
assert all(tuple(bytes.fromhex(c[1:])) in colors for c in palette.values())
def poly(points,color):return {'op':'polygon','points':points,'color':color}
def path(points,color,width=1):return {'op':'path','points':points,'color':color,'stroke_width':width}
def pixels(points,color):return {'op':'pixels','pixels':[[x,y,color] for x,y in points]}

# All torso/hair pixels are new art. Only the exact lower reference is copied.
# This is not a source-image rotation, shear, pixel-row shift or global offset.
core=[{'op':'copy','part':'legs','region':[0,44,63,63]},
 poly([[29,27],[36,25],[43,26],[46,29],[47,33],[44,37],[40,41],[39,43],[22,43],[23,38],[24,33],[27,30]],'ink'),
 poly([[30,28],[36,27],[42,28],[44,30],[45,33],[42,37],[38,41],[24,42],[25,37],[26,33],[28,31]],'cloth_deep'),
 poly([[29,29],[35,28],[41,29],[43,32],[41,36],[37,40],[25,40],[27,35]],'cloth'),
 poly([[30,29],[35,29],[38,31],[35,35],[28,39],[26,39],[28,34]],'cloth_light'),
 poly([[39,29],[43,31],[44,33],[41,37],[38,40],[34,41],[36,37],[39,34]],'cloth_mid'),
 poly([[25,38],[29,38],[33,40],[38,39],[38,41],[25,42]],'cloth_shadow'),
 path([[29,30],[28,33],[27,35]],'cloth_blue'),
 path([[39,38],[41,35],[42,33]],'cloth_blue'),
 # Waist and existing left-hip bag connect to literal protected lower pixels.
 poly([[23,40],[31,41],[39,40],[40,42],[38,43],[23,43]],'cuff_dark'),
 path([[25,41],[31,42],[38,41]],'cuff'),
 pixels([[28,41],[29,41],[36,41]],'cuff_light'),
 poly([[18,39],[22,38],[26,40],[26,43],[18,43]],'leather_deep'),
 poly([[19,40],[22,39],[25,41],[24,43],[19,43]],'leather'),
 path([[20,40],[22,40],[24,41]],'leather_light'),
 # Oblique back strap follows the new lean: same diagonal family identity.
 poly([[42,26],[46,28],[42,33],[36,37],[31,41],[27,42],[25,39],[31,35],[37,31]],'leather_shadow'),
 poly([[42,27],[44,28],[40,33],[35,36],[29,40],[27,40],[31,36],[37,32]],'leather'),
 path([[41,28],[39,31],[34,35],[29,38]],'leather_light'),
 # Collar and nape are solid cloth below the hair; no alpha opening for grips.
 poly([[33,25],[40,25],[44,28],[42,31],[35,32],[30,30]],'cloth_deep'),
 path([[33,29],[37,30],[41,29]],'cloth_mid'),
 # Ears remain rear-view slivers, not a face turned to E.
 poly([[26,18],[28,17],[30,19],[29,22],[27,22]],'hair_shadow'),
 poly([[27,18],[29,19],[28,21],[27,20]],'skin_shadow'),
 pixels([[27,19]],'skin'),
 poly([[49,18],[51,19],[51,22],[49,23],[48,21]],'hair_shadow'),
 poly([[49,19],[50,20],[50,21],[49,22]],'skin_shadow'),
 pixels([[50,20]],'skin'),
 # Authored tilted rear hair silhouette, preserving shaggy brown tufts/palette.
 poly([[36,4],[39,5],[41,7],[45,7],[46,9],[49,10],[48,12],[51,14],[50,17],[51,19],[50,23],[48,25],[46,26],[44,28],[40,28],[38,30],[36,28],[33,28],[32,26],[30,25],[28,22],[28,19],[26,17],[27,14],[26,12],[29,10],[29,7],[32,8],[33,5]],'ink'),
 poly([[35,6],[38,6],[40,8],[44,8],[45,10],[48,11],[47,13],[49,15],[49,20],[48,23],[45,25],[43,27],[40,26],[38,28],[36,26],[33,26],[32,24],[30,23],[29,19],[28,17],[29,14],[28,12],[31,11],[31,9],[33,9],[34,7]],'hair_shadow'),
 poly([[35,6],[38,7],[40,9],[44,9],[44,11],[47,12],[46,14],[48,15],[47,19],[45,21],[44,24],[41,23],[39,26],[36,24],[33,24],[32,21],[30,19],[30,16],[29,14],[31,12],[32,10],[35,10]],'hair_mid'),
 poly([[33,8],[35,7],[36,9],[35,12],[32,13],[31,15],[30,14],[31,12]],'hair_light'),
 poly([[38,8],[40,10],[43,10],[43,12],[40,12],[38,10]],'hair_light'),
 poly([[34,13],[36,11],[39,12],[41,14],[44,14],[45,17],[42,17],[40,15],[37,15],[36,17],[33,17],[32,15]],'hair_warm'),
 poly([[31,16],[32,18],[35,18],[36,21],[35,24],[33,22],[32,20],[30,20]],'hair_edge'),
 poly([[37,18],[40,17],[42,19],[42,22],[40,24],[38,23],[38,20]],'hair_edge'),
 poly([[45,16],[47,15],[47,19],[46,22],[44,24],[43,23],[44,20]],'hair_edge'),
 path([[32,11],[34,10],[35,11]],'hair_warm'),
 pixels([[36,8],[37,8],[43,11],[44,12]],'hair_light')]

# Same fixed IK branches as N02. These are actual sleeve/cuff/palm shapes,
# not markers. In N they sit behind the solid back/head, never skin on hair.
left=[
 poly([[28,29],[31,29],[33,32],[32,36],[31,39],[35,40],[38,39],[40,42],[37,44],[32,42],[27,41],[25,38],[26,34]],'ink_cloth'),
 poly([[29,30],[31,31],[31,35],[29,38],[28,39],[27,37],[27,34]],'cloth_mid'),
 path([[29,31],[28,34],[28,36]],'cloth_light'),
 poly([[28,37],[30,37],[34,39],[36,39],[37,41],[34,42],[30,40],[28,40]],'cloth_blue'),
 path([[29,38],[32,39],[34,40]],'cloth'),
 poly([[33,38],[35,38],[37,39],[37,42],[35,43],[33,41]],'cuff_dark'),
 poly([[34,39],[35,39],[36,40],[36,42],[35,42],[34,41]],'cuff'),
 pixels([[34,39],[35,39]],'cuff_light'),
 poly([[36,38],[38,38],[40,40],[39,43],[37,44],[35,42],[35,40]],'hair_shadow'),
 poly([[36,39],[38,39],[39,40],[38,42],[37,43],[36,42]],'skin_shadow'),
 poly([[36,40],[38,39],[39,40],[38,41],[38,42],[36,42]],'skin'),
 pixels([[36,40],[37,40],[37,41]],'skin_light'),
 pixels([[38,40]],'skin_high'),
 path([[37,42],[38,41]],'skin_dark')]
right=[
 poly([[44,29],[47,29],[49,32],[48,36],[47,40],[45,42],[42,40],[38,39],[36,37],[37,34],[40,34],[43,37],[43,33]],'ink_cloth'),
 poly([[45,30],[47,31],[47,35],[46,39],[45,40],[44,38],[45,34]],'cloth_mid'),
 path([[46,31],[46,34],[45,37]],'cloth'),
 poly([[43,37],[45,38],[45,40],[42,39],[39,38],[38,36],[39,35],[41,36]],'cloth_deep'),
 path([[42,37],[43,38],[44,38]],'cloth_blue'),
 poly([[38,34],[41,34],[42,37],[40,39],[38,38],[37,36]],'cuff_dark'),
 poly([[39,35],[40,35],[41,37],[40,38],[39,37],[38,36]],'cuff'),
 pixels([[39,35],[40,36]],'cuff_light'),
 poly([[36,33],[39,33],[41,35],[40,38],[38,39],[36,37],[35,35]],'hair_shadow'),
 poly([[37,34],[39,34],[40,35],[39,37],[38,38],[37,37],[36,35]],'skin_shadow'),
 poly([[37,35],[39,34],[40,35],[39,36],[39,37],[37,37],[36,35]],'skin'),
 pixels([[37,35],[38,35],[38,36]],'skin_light'),
 pixels([[39,35]],'skin_high'),
 path([[37,37],[38,36]],'skin_dark')]

def view(include,protect=False):
    nodes={}
    if 'left' in include:nodes['primary_arm']={'layer':'rear_left','draw':left}
    if 'right' in include:nodes['secondary_arm']={'layer':'rear_right','draw':right}
    if 'core' in include:nodes['leaning_core']={'layer':'base','draw':core}
    return {'parts':{'legs':{'include':[[[0,44],[64,44],[64,64],[0,64]]]}},'nodes':nodes}

ids=['north-body','north-base','north-arms','north-primary','north-secondary']
views={ids[0]:view(['left','right','core']),ids[1]:view(['core']),ids[2]:view(['left','right']),ids[3]:view(['left']),ids[4]:view(['right'])}
jobviews=[]
for name in ids:
    row={'id':name,'offset':[0,0]}
    if name in ids[:2]:row['protected_regions']=[{'name':'literal_lower_body','region':[0,44,63,63],'mode':'exact'}]
    jobviews.append(row)
recipe={'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],'views':jobviews,'source_bookends_exact':False,'body_palette_exact':True,'require_clear_border':True,'overview_scale':8},
        'scene':{'version':1,'template':'layered-drawing-v1','palette':palette,
                 'layers':[{'id':'rear_left','name':'Body - primary arm and palm behind torso'},{'id':'rear_right','name':'Body - secondary arm and palm behind torso'},{'id':'base','name':'Body - authored leaning rear torso hair and fixed lower body'}],
                 'views':views}}
(HERE/'recipe.json').write_text(json.dumps(recipe,indent=2)+'\n',encoding='utf-8')
source_ref='data:image/png;base64,'+base64.b64encode(source.read_bytes()).decode()
sources={name:source_ref for name in ids}
(HERE/'sources.json').write_text(json.dumps(sources)+'\n',encoding='utf-8')
manifest={'source':'res://assets/art/motion_v3/hero/idle/up/00.png','source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),
 'phase':.45,'tool_sample':'pose_sample.json','canvas':[64,64],'authored_pivot':[32,60],'registration_offset':[0,2],
 'lower_body_protected_y44_63':True,'new_body_not_translated_idle':True,'new_hair_and_torso_drawn':True,
 'layer_order':'rigid tool behind primary/secondary arms and real palms, behind solid head/torso base',
 'authoring_views':'Five exact exports of ONE pose: full, core, both rear arms, primary rear arm, secondary rear arm. No extra action frame/view angle.',
 'cost':{'included':0,'usd':0},'scope':'Single phase.45 body candidate. No cycle, normal publication, new tool, physical impact claim or nearest-contact substitute.'}
(HERE/'authoring_contract.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
(HERE/'request.json').write_text(json.dumps({'tool':'PixelLab Workbench draw','recipe_file':'recipe.json','sources_file':'sources.json','mode':'high','cost':{'included':0,'usd':0}},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'views_of_one_pose':len(views),'lower_body_literal':True,'palette_colors':len(palette),'core_commands':len(core),'primary_commands':len(left),'secondary_commands':len(right)}))
