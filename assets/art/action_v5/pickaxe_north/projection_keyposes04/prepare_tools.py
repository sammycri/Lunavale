"""Two original exact Workbench tool recipes; no source PNG painting or warping."""
from pathlib import Path
import json,hashlib,math
HERE=Path(__file__).resolve().parent;BASE=HERE.parent;ROOT=HERE.parents[4]
palette={'ink':'#242a2a','wood_dark':'#593b29','wood':'#8b5b34','wood_light':'#bd8a4e','steel_dark':'#49585d','steel':'#788c8f','steel_light':'#b9c8bd'}
def poly(points,c):return {'op':'polygon','points':points,'color':c}
def line(points,c):return {'op':'path','points':points,'color':c,'stroke_width':1}
def pixels(points,c):return {'op':'pixels','pixels':[[x,y,c] for x,y in points]}
specs={
 'long':{'canvas':[40,48],'grip_primary':[18,35],'grip_secondary':[20,28],'working_edge':[17,10],
  'shaft':[
   poly([[24,8],[27,9],[19,43],[16,46],[13,44],[13,42]],'ink'),
   poly([[24,11],[25,11],[18,42],[16,44],[15,43],[16,40]],'wood'),
   line([[24,12],[22,21],[19,33],[16,42]],'wood_light'),
   line([[25,13],[23,22],[20,34],[18,42]],'wood_dark'),
   pixels([[21,24],[22,24],[18,36],[19,36],[16,43]],'wood_dark')],
  'head':[
   poly([[17,10],[18,7],[21,5],[25,4],[29,5],[32,7],[34,10],[37,13],[38,16],[35,15],[32,13],[28,11],[25,10],[22,10],[19,11]],'ink'),
   poly([[18,9],[20,7],[23,5],[26,5],[29,6],[31,8],[33,10],[36,13],[36,14],[32,12],[28,10],[24,9],[21,9],[19,10]],'steel_dark'),
   poly([[20,7],[23,6],[26,5],[29,6],[31,8],[32,10],[29,8],[26,7],[23,7],[20,9]],'steel'),
   line([[20,7],[23,5],[26,5],[29,6],[31,8]],'steel_light'),
   line([[28,10],[32,12],[35,14]],'steel'),
   pixels([[18,9],[19,8],[33,11]],'steel_light'),
   poly([[23,7],[26,7],[27,9],[26,11],[23,10]],'steel_dark'),
   line([[24,7],[26,8],[26,9]],'steel_light'),pixels([[24,10]],'wood_dark')],
  'notes':'New near-vertical projection on blank canvas, not transformedE/N. Same bowed two-point steel crown, shallow top bevel, dark socket, left wood light and wood knots. P18,35/edge17,10 retained; S20,28 is authored in the oblique real shaft, not proposed18,28 left of it. This anchor change is explicit and pending coordination.'},
 'middle':{'canvas':[40,44],'grip_primary':[17,29],'grip_secondary':[20,23],'working_edge':[16,11],
  'shaft':[
   poly([[25,8],[28,10],[15,38],[12,41],[10,39],[11,36]],'ink'),
   poly([[25,11],[26,11],[14,37],[12,39],[12,37]],'wood'),
   line([[24,13],[21,21],[17,29],[13,37]],'wood_light'),
   line([[26,12],[23,20],[19,29],[15,37]],'wood_dark'),
   pixels([[20,24],[21,24],[14,36],[15,36]],'wood_dark')],
  'head':[
   poly([[16,11],[17,8],[20,6],[24,5],[28,5],[31,7],[34,10],[37,14],[38,17],[35,16],[32,14],[28,12],[25,11],[22,10],[19,11],[17,12]],'ink'),
   poly([[17,10],[20,7],[24,6],[28,6],[31,8],[33,10],[36,14],[36,15],[32,13],[28,11],[24,10],[21,9],[18,11]],'steel_dark'),
   poly([[19,8],[23,6],[27,6],[30,7],[32,9],[33,11],[29,9],[26,8],[23,8],[20,9]],'steel'),
   line([[19,8],[23,6],[27,6],[30,7],[32,9]],'steel_light'),
   line([[28,11],[32,13],[35,15]],'steel'),
   pixels([[17,10],[18,9],[34,12]],'steel_light'),
   poly([[24,8],[27,8],[28,10],[26,12],[24,11]],'steel_dark'),
   line([[25,8],[27,9],[27,10]],'steel_light'),pixels([[25,11]],'wood_dark')],
  'notes':'Own oblique bridge projection on blank canvas; middle projected grip-to-edge18.03native vs long25.02 and literalshort11.05. Not a scaled/rotatedbitmap; geometry and shading authored pervisibleplane. No physical interpolation/canonical transition approval.'}}
for name,s in specs.items():
    folder=HERE/name;folder.mkdir(parents=True,exist_ok=True)
    if (folder/'receipt.json').exists():raise RuntimeError('Existing job; recover, do not submit '+name)
    view='north-'+name+'-tool'
    recipe={'job':{'canvas':s['canvas'],'frame_count':1,'durations_ms':[100],'views':[{'id':view,'offset':[0,0]}],'source_bookends_exact':False,'body_palette_exact':False,'require_clear_border':True,'overview_scale':4},'scene':{'palette':palette,'layers':[{'id':'shaft','name':'Body - rigid wood shaft '+name},{'id':'head','name':'Body - same steel head '+name+' projection'}],'views':{view:{'nodes':{'shaft':{'layer':'shaft','draw':s['shaft']},'head':{'layer':'head','draw':s['head']}}}}}}
    contract={'scope':'Static tool projection art only; no body/currentclip/runtime/solver/GPU/canonical transition approval.','view':view,'canvas':s['canvas'],'scale_height':56,'scale_world':47/56,'grip_primary':s['grip_primary'],'grip_secondary':s['grip_secondary'],'working_edge':s['working_edge'],'projected_primary_to_edge_native':math.dist(s['grip_primary'],s['working_edge']),'palette':palette,'source_authorship':s['notes'],'references_unchanged':{'short_N_sha256':hashlib.sha256((BASE/'static_01/pickaxe_starter_north.png').read_bytes()).hexdigest(),'E_sha256':hashlib.sha256((ROOT/'assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png').read_bytes()).hexdigest()},'cost':{'included':0,'usd':0},'reference_composition_if_long':{'primary_world':[12,-28],'rotation_degrees':0,'body':'literal original idleN reference, not newbodyapproved'} if name=='long' else None}
    (folder/'recipe.json').write_text(json.dumps(recipe,indent=2)+'\n');(folder/'contract.json').write_text(json.dumps(contract,indent=2)+'\n');(folder/'request.json').write_text(json.dumps({'status':'prepared_not_sent','tool':'PixelLab Workbench free exactdraw','recipe':'recipe.json','sources':None,'canvas':s['canvas'],'cost':{'included':0,'usd':0}},indent=2)+'\n')
print('2 original tool recipes prepared, no PNGs or body drawn')
