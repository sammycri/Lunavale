"""Prepare an exact free Workbench context diagram; no local raster generation."""
from pathlib import Path
import base64,hashlib,json
R=Path(__file__).resolve().parent;P=R.parents[3];O=R/'rectangular_context01';assert not O.exists();O.mkdir()
spec=[('small',P/'assets/art/tile_resources_v1/pilot_stone01/source.png',[20,26],[1,1]),('large',R/'stone_2x2/take02/source.png',[40,45],[2,2]),('wide',R/'stone_2x1/take01/source.png',[40,26],[2,1]),('deep',R/'stone_1x2/take01/source.png',[20,45],[1,2]),('hero',P/'assets/art/motion_v3/hero/idle/right/00.png',[32,60],[1,1])]
views={};sources={};refs=[]
for name,path,ground,tiles in spec:
 rect=[48-19*tiles[0],64-19*tiles[1],48+19*tiles[0],64+19*tiles[1]];at=[48-ground[0],64-ground[1]]
 shapes=[{'op':'rect','box':rect,'fill':False,'color':'grid','stroke_width':1}]
 if tiles[0]==2:shapes.append({'op':'path','points':[[48,rect[1]],[48,rect[3]]],'color':'grid','stroke_width':1})
 if tiles[1]==2:shapes.append({'op':'path','points':[[rect[0],64],[rect[2],64]],'color':'grid','stroke_width':1})
 views[name]={'selections':{'all':{}},'nodes':{'grid':{'layer':'diagram','draw':shapes},'source':{'layer':'source','at':at,'draw':[{'op':'copy','part':'all'}]}}}
 sources[name]='data:image/png;base64,'+base64.b64encode(path.read_bytes()).decode();refs.append({'view':name,'path':'res://'+path.relative_to(P).as_posix(),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'source_ground_or_actor_pivot':ground,'copy_at':at,'ground_in_card':[48,64],'tile_size':tiles,'diagram_grid_native_cell':38,'grid_note':'Analysis only nearest native approximation to32world at47/56. Not a runtime replacement for raster mapping or proof of contact.'})
recipe={'job':{'canvas':[96,112],'frame_count':1,'durations_ms':[100],'views':[{'id':n,'offset':[0,0]}for n,*_ in spec],'source_bookends_exact':False,'require_clear_border':False,'overview_scale':4,'body_palette_exact':False},'scene':{'palette':{'grid':'#355848'},'layers':[{'id':'diagram','name':'Analysis footprint guide only'},{'id':'source','name':'Body - literal own source no rescale'}],'views':views}}
request={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),'--sources',json.dumps(sources,separators=(',',':'))],'mode':'low','notes':'Five analysis cards: own small,accepted2x2,new2x1,new1x2,ownhero. Exact native original pixel copies, ground/pivot aligned48,64 on96x112 cards. Approximate38native grid only for footprint reading, no resize/rotation/recolor,0AI/0USD. Not runtime or contact approval.'}
(O/'recipe01.json').write_text(json.dumps(recipe,indent=2)+'\n',encoding='utf-8');(O/'sources01.json').write_text(json.dumps(refs,indent=2)+'\n',encoding='utf-8');(O/'request01.json').write_text(json.dumps(request,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'prepared':str(O),'sources':len(refs)}))
