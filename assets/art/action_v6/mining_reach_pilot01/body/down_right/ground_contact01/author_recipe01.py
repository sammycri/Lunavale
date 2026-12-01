"""Manual free PixelLab recipe. Reads own sprites into literal grid commands;
new anatomy is authored below as polygons. No local bitmap painting/generation.
"""
from pathlib import Path
from copy import deepcopy
import json, math, hashlib
from PIL import Image

ROOT=Path('C:/Users/Sammy/Documents/ChatGPT/Lunavale Game')
OUT=Path(__file__).resolve().parent
IDLE='assets/art/motion_v3/hero/idle/down_right/00.png'
TOOL='assets/art/action_v6/mining_southeast_projection01/tool01/source01.png'
PALETTE={
 'ink':'#141e1fff','cloth':'#1c4949ff','shade':'#1b3e3eff','light':'#2e4f40ff',
 'pants':'#624127ff','pantshade':'#4f291eff','pantlight':'#754f2aff',
 'strap':'#62321fff','strapshade':'#2b1a13ff','straplight':'#844424ff',
 'shirt':'#d9a876ff','shirtshade':'#af9564ff',
 'skinshade':'#dc6c36ff','skinmid':'#ea894fff','skinlight':'#fdb77dff',
 'skinhigh':'#f6a164ff','boot':'#3d1e17ff','bootlight':'#62321fff',
 'bootshine':'#844424ff','sole':'#190a07ff',
 'hairdark':'#190a07ff','hair':'#46231bff','hairmid':'#5a2e20ff',
 'hairlight':'#6c3620ff','hairshine':'#99532fff','facehigh':'#fac891ff',
}
def poly(points,color):return {'op':'polygon','points':points,'color':color}
def node(draw,layer='body'):return {'layer':layer,'at':[0,0],'draw':draw}
def grid(image,at):
    colors=[]
    for c in image.get_flattened_data():
        if c[3] and c not in colors:colors.append(c)
    alphabet='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*()_+-=[]{};:<>/?'
    assert len(colors)<=len(alphabet)
    reverse={c:alphabet[i] for i,c in enumerate(colors)}
    legend={v:'#%02x%02x%02x%02x'%c for c,v in reverse.items()}
    rows=[''.join(reverse.get(image.getpixel((x,y)),'.') if image.getpixel((x,y))[3] else '.' for x in range(image.width)) for y in range(image.height)]
    return {'op':'grid','at':at,'legend':legend,'rows':rows,'mode':'stamp'}

# Original idle soles/feet establish a small braced support around the same
# logical pivot; legs are redrawn bent, not translated with the hand target.
legs=[
 poly([[33,46],[41,46],[46,48],[48,51],[47,54],[44,55],[41,52],[38,51],[35,54],[35,57],[31,58],[29,55],[30,51]],'strapshade'),
 poly([[34,47],[38,48],[37,50],[33,52],[32,55],[34,57],[32,57],[30,54],[32,50]],'pants'),
 poly([[34,48],[36,49],[34,51],[32,53],[31,53],[32,50]],'pantlight'),
 poly([[36,50],[38,50],[36,53],[35,56],[33,57],[33,55],[34,52]],'pantshade'),
 poly([[39,47],[42,48],[45,49],[46,51],[45,53],[43,53],[41,51],[38,50]],'pants'),
 poly([[41,48],[44,49],[45,51],[43,51],[42,50]],'pantlight'),
 poly([[31,55],[34,55],[36,57],[38,58],[38,60],[36,61],[30,61],[29,59],[30,57]],'sole'),
 poly([[31,56],[33,56],[34,58],[37,59],[36,60],[31,60],[30,59]],'bootlight'),
 poly([[31,57],[33,57],[33,58],[35,59],[32,59],[31,58]],'bootshine'),
 poly([[36,59],[37,59],[36,60],[33,60]],'boot'),
 poly([[45,51],[47,51],[48,52],[51,53],[52,55],[50,56],[44,55],[43,53]],'sole'),
 poly([[45,52],[47,52],[48,53],[50,54],[50,55],[45,54],[44,53]],'bootlight'),
 poly([[46,52],[47,53],[49,54],[47,54],[45,53]],'bootshine'),
]
pelvis=[
 poly([[31,45],[38,44],[43,46],[45,49],[43,51],[38,51],[34,50],[30,49],[29,47]],'strapshade'),
 poly([[32,46],[37,46],[41,47],[43,49],[41,50],[37,49],[33,49],[31,48]],'pants'),
 poly([[32,47],[36,47],[37,48],[34,49],[32,48]],'pantlight'),
]
torso=[
 poly([[29,39],[34,37],[40,38],[47,41],[50,44],[49,48],[45,51],[39,52],[33,49],[29,47],[27,43]],'ink'),
 poly([[30,40],[34,39],[37,40],[37,44],[34,47],[31,46],[29,43]],'cloth'),
 poly([[30,41],[33,40],[34,41],[33,43],[31,44],[30,43]],'light'),
 poly([[32,45],[35,44],[36,45],[35,48],[33,48]],'shade'),
 poly([[40,40],[45,42],[48,44],[48,46],[45,49],[41,50],[38,48],[38,44]],'cloth'),
 poly([[44,43],[46,44],[46,46],[44,47],[42,47],[42,44]],'light'),
 poly([[45,48],[47,46],[47,48],[44,50],[40,50],[39,49]],'shade'),
 poly([[36,42],[40,42],[43,45],[42,47],[39,47],[36,45]],'shirtshade'),
 poly([[38,43],[40,44],[41,46],[39,46],[37,44]],'shirt'),
 poly([[32,39],[34,39],[36,42],[39,45],[44,48],[44,50],[41,49],[36,45],[33,42]],'strapshade'),
 poly([[33,40],[34,40],[36,43],[40,46],[43,48],[43,49],[39,47],[35,43]],'strap'),
]
bag=[
 poly([[27,44],[30,43],[32,45],[34,48],[34,52],[32,55],[28,54],[26,51],[26,47]],'strapshade'),
 poly([[28,45],[30,45],[32,48],[32,52],[30,53],[28,52],[27,49]],'strap'),
 poly([[28,46],[30,46],[31,48],[29,49],[28,48]],'straplight'),
 poly([[28,51],[30,52],[32,51],[31,53],[29,53]],'boot'),
]
near=[
 poly([[30,42],[33,43],[35,47],[36,51],[40,54],[40,57],[37,59],[34,56],[32,52],[29,48],[28,45]],'ink'),
 poly([[30,44],[32,44],[33,48],[35,52],[38,54],[39,56],[37,57],[35,54],[33,51],[30,47]],'cloth'),
 poly([[30,44],[31,44],[31,47],[33,50],[34,52],[33,52],[31,49],[29,46]],'light'),
 poly([[35,53],[38,54],[39,56],[38,57],[36,56]],'shade'),
 poly([[38,55],[41,57],[44,59],[48,61],[52,62],[53,65],[51,67],[48,65],[44,63],[40,61],[37,58]],'strapshade'),
 poly([[38,56],[40,57],[44,60],[48,62],[51,63],[52,65],[50,66],[47,64],[43,62],[40,60],[38,58]],'skinmid'),
 poly([[39,57],[42,59],[45,60],[48,62],[50,63],[50,64],[47,63],[43,61],[40,59]],'skinlight'),
 poly([[39,59],[42,61],[45,63],[48,64],[49,65],[47,65],[44,63],[41,62]],'skinshade'),
]
far=[
 poly([[48,43],[51,44],[54,48],[56,51],[59,54],[60,57],[59,61],[56,62],[54,59],[54,55],[51,52],[49,49],[47,46]],'ink'),
 poly([[49,45],[51,46],[53,49],[55,53],[57,55],[58,57],[57,60],[55,60],[55,56],[53,53],[51,50],[48,46]],'cloth'),
 poly([[49,45],[50,46],[52,49],[53,52],[52,51],[50,49],[48,46]],'light'),
 poly([[56,56],[58,56],[58,59],[57,61],[55,61]],'shade'),
 poly([[55,59],[58,59],[60,62],[60,65],[59,69],[57,71],[55,70],[54,67],[55,64]],'strapshade'),
 poly([[55,60],[57,60],[58,62],[59,64],[58,68],[57,70],[56,69],[55,67],[56,64]],'skinmid'),
 poly([[56,61],[57,62],[58,64],[57,67],[57,68],[56,67],[56,65]],'skinlight'),
 poly([[58,64],[59,64],[58,68],[57,70],[56,69],[57,67]],'skinshade'),
]
idle=Image.open(ROOT/IDLE).convert('RGBA')
head=[grid(idle.crop((20,5,45,20)),[30,22]),
 poly([[31,34],[39,34],[44,35],[49,36],[52,38],[53,40],[52,43],[50,44],[49,46],[45,47],[40,44],[37,42],[33,42],[32,39]],'hairdark'),
 poly([[42,36],[46,36],[49,38],[50,40],[52,41],[51,43],[49,44],[48,46],[45,46],[42,44],[40,41],[40,38]],'skinmid'),
 poly([[44,37],[47,38],[49,40],[49,42],[47,44],[45,44],[43,42],[42,39]],'skinlight'),
 poly([[47,39],[49,40],[50,41],[49,42],[48,41]],'facehigh'),
 poly([[42,41],[44,44],[47,45],[48,44],[47,46],[45,46],[42,44],[41,42]],'skinshade'),
 poly([[34,38],[36,37],[38,39],[38,41],[36,41],[34,40]],'skinmid'),
 poly([[35,38],[36,38],[37,39],[36,40],[35,39]],'skinlight'),
 poly([[31,34],[35,33],[40,34],[44,35],[46,36],[44,38],[43,39],[42,41],[40,41],[39,38],[37,39],[35,38],[34,40],[32,39]],'hair'),
 poly([[33,34],[36,34],[39,35],[41,36],[40,38],[39,37],[37,37],[36,36],[34,37]],'hairmid'),
 poly([[40,34],[43,35],[44,36],[43,37],[41,36]],'hairlight'),
 poly([[33,37],[34,37],[34,39],[33,39]],'hairdark'),
 poly([[46,40],[48,41],[48,42],[46,41]],'hairdark'),
 poly([[50,41],[51,41],[51,42],[50,42]],'facehigh'),
 poly([[45,45],[47,45],[47,46],[45,46]],'skinshade'),
]
hands=[
 poly([[49,61],[51,61],[53,63],[53,65],[51,67],[49,66],[48,64]],'strapshade'),
 poly([[49,62],[51,62],[52,63],[52,65],[51,66],[49,65]],'skinmid'),
 poly([[50,62],[51,63],[51,65],[50,65],[49,64]],'skinlight'),
 poly([[55,66],[57,66],[59,68],[59,70],[57,72],[55,71],[54,69]],'strapshade'),
 poly([[55,67],[57,67],[58,68],[58,70],[57,71],[55,70]],'skinmid'),
 poly([[56,67],[57,68],[57,70],[56,70],[55,69]],'skinlight'),
]
rotation=2.2655346029916
q=25/math.sqrt(2)*56/47
contact=[40+q,60+q]
edge=[6*math.cos(rotation)+18*math.sin(rotation),6*math.sin(rotation)-18*math.cos(rotation)]
origin=[contact[0]-edge[0],contact[1]-edge[1]]
tool=Image.open(ROOT/TOOL).convert('RGBA').crop((80,0,120,56))
gear={
 'tail':{'layer':'gear_back','at':[origin[0]-14,origin[1]-32],'pivot':[14,32],'angle':math.degrees(rotation),'draw':[grid(tool.crop((0,33,40,56)),[0,33])]},
 'tool':{'layer':'gear_front','at':[origin[0]-14,origin[1]-32],'pivot':[14,32],'angle':math.degrees(rotation),'draw':[grid(tool.crop((0,0,40,33)),[0,0])]},
}
body={'legs':node(legs),'pelvis':node(pelvis),'torso':node(torso),'bag':node(bag),'far_arm':node(far),'near_arm':node(near),'head':node(head)}
palms={'palms':node(hands,'hands')}
layers=[{'id':'gear_back','name':'Equipment tail behind'},{'id':'body','name':'Body base'},{'id':'gear_front','name':'Equipment working front'},{'id':'hands','name':'Body hands front'}]
recipe={'job':{'canvas':[80,96],'frame_count':1,'durations_ms':[100],'source_bookends_exact':False,'body_palette_exact':False,'require_clear_border':True,'overview_scale':4,'views':[{'id':v,'offset':[0,0]} for v in ['body-base','hands-front','equipped-review']]},'scene':{'palette':PALETTE,'layers':layers,'views':{'body-base':{'nodes':body},'hands-front':{'nodes':palms},'equipped-review':{'nodes':dict(gear,**body,**palms)}}}}
target=OUT/'workbench_recipe01.json'
assert not target.exists()
target.write_text(json.dumps(recipe,indent=2)+'\n',encoding='utf-8')
contract={'status':'source_still_pending_anatomy_and_actual47_review','canvas':[80,96],'pivot':[40,60],'registration':[0,0],'density_reference':56,'display_height':47,'direction':'down_right','family':'pickaxe','projection_basis':'authored_ground_Q25_SE','contact_native':contact,'tool_origin':origin,'rotation':rotation,'primary':[51,65],'secondary':[57,70],'tool_png':TOOL,'tool_file_sha256':hashlib.sha256((ROOT/TOOL).read_bytes()).hexdigest(),'source_idle':IDLE,'source_idle_sha256':hashlib.sha256((ROOT/IDLE).read_bytes()).hexdigest(),'feet_policy':'Logical feet/pivot fixed; knees/soles authored into braced support, no global actor or bbox shift. Sole support near(33,60)/(47,54).','head_policy':'Own SE idle crown grid retained literally; lower fringe/face redrawn bowed down-right, no Stardew pixels.','native_transform_policy':'Origin fractional Y is fixed once by artwork ground projection; runtime only standard nearest raster rounding. Never solves for an ore/hero stance.','scope':'ONE contact still only; no cycle, tiers, Main, range, FX or publication approval.','AI_jobs':0,'usd':0}
(OUT/'artistic_contract01.json').write_text(json.dumps(contract,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'recipe':str(target),'origin':origin,'contact':contact,'nodes':list(body)}))
