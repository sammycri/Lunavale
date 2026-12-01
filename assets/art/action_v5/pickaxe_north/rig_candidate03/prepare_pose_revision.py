"""Single free N.45 rear-arm revision recipe. Does not paint local images."""
from pathlib import Path
import json,base64,shutil,hashlib
HERE=Path(__file__).resolve().parent
OLD=HERE.parent/'contact_phase045'
sample=json.loads((HERE/'pose_sample.json').read_text(encoding='utf-8'))
assert json.loads((HERE/'preflight_result.json').read_text())['failures']==[]
assert json.loads((HERE/'trajectory_audit.json').read_text())['length_failures']==[]
old_recipe=json.loads((OLD/'recipe.json').read_text(encoding='utf-8'))
palette=old_recipe['scene']['palette']
shutil.copyfile(OLD/'contact_base.png',HERE/'source_core.png')
shutil.copyfile(OLD/'contact_body.png',HERE/'source_body_previous.png')
def poly(points,color):return {'op':'polygon','points':points,'color':color}
def path(points,color):return {'op':'path','points':points,'color':color,'stroke_width':1}
def pixels(points,color):return {'op':'pixels','pixels':[[x,y,color] for x,y in points]}

left=[
 poly([[28,29],[31,29],[33,32],[31,36],[29,39],[27,40],[24,38],[24,36],[26,32]],'ink_cloth'),
 poly([[29,30],[31,31],[31,34],[28,38],[26,38],[26,35]],'cloth_mid'),
 path([[29,31],[28,33],[26,36]],'cloth_light'),
 poly([[25,36],[28,36],[31,38],[34,40],[34,43],[32,44],[29,41],[26,40],[24,38]],'ink_cloth'),
 poly([[26,37],[28,37],[30,39],[33,41],[32,42],[29,40],[26,39]],'cloth_blue'),
 path([[27,37],[29,39],[31,40]],'cloth'),
 poly([[29,38],[31,38],[34,40],[34,43],[32,44],[29,42],[28,40]],'cuff_dark'),
 poly([[30,39],[31,39],[33,41],[33,43],[31,42],[30,41]],'cuff'),
 pixels([[30,39],[31,40]],'cuff_light'),
 poly([[32,39],[34,39],[36,41],[35,44],[33,45],[31,43],[31,41]],'hair_shadow'),
 poly([[32,40],[34,40],[35,41],[34,43],[33,44],[32,43]],'skin_shadow'),
 poly([[32,41],[33,40],[35,41],[34,42],[34,43],[32,43]],'skin'),
 pixels([[32,41],[33,41],[33,42]],'skin_light'),
 pixels([[34,41]],'skin_high'),
 path([[32,43],[33,43]],'skin_dark')]
right=[
 poly([[44,29],[47,29],[49,32],[48,36],[46,40],[44,42],[42,40],[42,37],[43,33]],'ink_cloth'),
 poly([[45,30],[47,31],[47,34],[46,37],[44,40],[43,39],[44,35]],'cloth_mid'),
 path([[46,31],[46,34],[44,38]],'cloth'),
 poly([[42,37],[45,38],[45,40],[42,41],[38,40],[36,39],[35,37],[37,35],[40,36]],'ink_cloth'),
 poly([[42,38],[44,39],[43,40],[40,39],[38,38],[37,37],[39,37]],'cloth_deep'),
 path([[40,38],[42,39],[43,39]],'cloth_blue'),
 poly([[36,35],[39,35],[41,37],[40,40],[38,41],[36,39],[35,37]],'cuff_dark'),
 poly([[37,36],[39,36],[40,38],[39,39],[38,39],[36,37]],'cuff'),
 pixels([[38,36],[39,37]],'cuff_light'),
 poly([[34,35],[36,34],[38,35],[39,37],[38,40],[36,41],[34,39],[33,37]],'hair_shadow'),
 poly([[35,36],[36,35],[38,36],[38,38],[37,40],[35,39],[34,37]],'skin_shadow'),
 poly([[35,37],[36,36],[38,37],[37,38],[37,39],[35,39],[34,37]],'skin'),
 pixels([[35,37],[36,37],[36,38]],'skin_light'),
 pixels([[37,37]],'skin_high'),
 path([[35,39],[36,39]],'skin_dark')]
core=[{'op':'copy','part':'original'}]
views={}
ids=['north3-body','north3-base','north3-arms','north3-primary','north3-secondary']
for name,parts in zip(ids,[['left','right','base'],['base'],['left','right'],['left'],['right']]):
 nodes={}
 if 'left' in parts:nodes['primary_arm_revision']={'layer':'rear_left','draw':left}
 if 'right' in parts:nodes['secondary_arm_revision']={'layer':'rear_right','draw':right}
 if 'base' in parts:nodes['literal_old_core']={'layer':'base','draw':core}
 views[name]={'parts':{'original':{}},'nodes':nodes}
jobviews=[]
for name in ids:
 row={'id':name,'offset':[0,0]}
 if name==ids[1]:row['protected_regions']=[{'name':'entire_literal_core','region':[0,0,63,63],'mode':'exact'}]
 elif name==ids[0]:row['protected_regions']=[{'name':'fixed_lower_visible_body','region':[0,44,63,63],'mode':'exact'}]
 jobviews.append(row)
recipe={'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],'views':jobviews,'source_bookends_exact':False,'body_palette_exact':False,'require_clear_border':True,'overview_scale':8},'scene':{'version':1,'template':'layered-drawing-v1','palette':palette,'layers':[{'id':'rear_left','name':'Body - revised primary rear sleeve cuff palm'},{'id':'rear_right','name':'Body - revised secondary rear sleeve cuff palm'},{'id':'base','name':'Body - EXACT previous leaning core hair and boots'}],'views':views}}
(HERE/'pose_recipe.json').write_text(json.dumps(recipe,indent=2)+'\n',encoding='utf-8')
ref='data:image/png;base64,'+base64.b64encode((HERE/'source_core.png').read_bytes()).decode()
(HERE/'pose_sources.json').write_text(json.dumps({name:ref for name in ids})+'\n',encoding='utf-8')
contract={'scope':'ONE phase.45 rear-arm/palm revision only. Core/torso/hair/boots are exact oldN.45 image. No extra lean or new tool/cycle.','phase':.45,'sample':'pose_sample.json','grips_native':[sample['primary_native'],sample['secondary_native']],'core_source':'source_core.png','core_source_sha256':hashlib.sha256((HERE/'source_core.png').read_bytes()).hexdigest(),'lower_body_fixed':True,'layers_order':'tool-30 / revised real reararms-palms-20 / literal oldcore0','palette_note':'Drawsourcecore lacks some palm colors, so serverpalette_exact is false; every declared visible color comes from originalN family and will be independently audited.','free_original_pose_revisions_authorized':1,'included':0,'usd':0}
(HERE/'pose_contract.json').write_text(json.dumps(contract,indent=2)+'\n',encoding='utf-8')
(HERE/'pose_request.json').write_text(json.dumps({'tool':'PixelLab Workbench draw','recipe_file':'pose_recipe.json','sources_file':'pose_sources.json','included':0,'usd':0,'conditional_preflight':'Passed actual shared prefix/reverse and pure IK; no fullcycle/gameplay approval'},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'same_pose_exports':5,'literal_core_sha256':contract['core_source_sha256'],'new_grips':contract['grips_native']}))
