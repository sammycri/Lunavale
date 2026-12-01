import json,copy,pathlib,base64,hashlib
P=pathlib.Path(__file__).parent; OLD=P.parent
def write(n,x): (P/n).write_text(json.dumps(x,indent=2)+'\n',encoding='utf-8')
def poly(points,color,outline=True):
 d=dict(op='polygon',points=points,color=color)
 if outline:d['outline']='ink'
 return d
def line(points,color):return dict(op='path',points=points,color=color,stroke_width=1)
base=json.loads((OLD/'sword_s_stills01/body_recipe02.json').read_text())
template=base['scene']['views']['sword-s-prepare-body01']
# Explicitly authored shoulder/elbow/palm shapes; no resampling of old limbs.
shapes={
 'load':([[22,28],[25,30],[23,34],[20,37],[16,37],[15,34],[18,31]],[[16,34],[19,34],[21,36],[21,38],[18,40],[16,38]],[[17,35],[20,35],[22,37],[21,39],[18,40],[16,38]],[44,39],[19,37]),
 'wind':([[22,28],[25,30],[22,33],[18,36],[15,36],[14,34],[16,31],[20,29]],[[15,31],[18,30],[21,28],[23,28],[24,30],[21,33],[18,35],[15,34]],[[20,27],[23,27],[25,29],[24,31],[21,32],[19,30]],[49,35],[22,29]),
 'follow':([[22,28],[26,30],[24,36],[23,40],[19,41],[16,38],[18,33]],[[19,38],[22,38],[25,41],[28,44],[28,47],[25,48],[21,44],[18,41]],[[24,43],[27,43],[30,45],[30,47],[28,48],[25,48],[23,46]],[48,33],[27,46]),
 'brake':([[22,28],[25,30],[23,35],[21,39],[17,40],[15,37],[18,32]],[[18,36],[21,36],[24,39],[26,42],[25,45],[22,46],[18,42],[16,39]],[[22,41],[25,41],[27,43],[26,46],[23,46],[21,44]],[46,37],[24,44]),
 'recover':([[22,28],[25,30],[23,35],[21,38],[17,38],[15,35],[18,31]],[[17,36],[20,36],[22,39],[22,43],[19,45],[17,42]],[[18,40],[21,40],[23,42],[22,45],[19,45],[17,43]],[45,40],[20,42])}
views={};jviews=[]; rig=[]
for name,(sleeve,forearm,palm,free,grip) in shapes.items():
 vid='sword-s-cycle-'+name+'-body01';v=copy.deepcopy(template);n=v['nodes'];fx,fy=free
 n['primary_arm']['draw']=[poly(sleeve,'shirt'),line([[21,30],sleeve[-1]],'shirtLight'),poly(forearm,'skinShade'),line([forearm[0],forearm[1]],'trim')]
 n['primary_hand']['draw']=[poly(palm,'skin'),line([[grip[0]-1,grip[1]-1],[grip[0]+1,grip[1]-1]],'skinLight'),line([[grip[0]-1,grip[1]+1],[grip[0]+1,grip[1]+1]],'skinDark')]
 n['counter_arm']['draw']=[poly([[40,29],[43,28],[fx-1,fy-5],[fx+1,fy-3],[fx-1,fy],[fx-4,fy-1],[40,33]],'shirt'),line([[42,30],[fx-2,fy-3]],'shirtLight'),poly([[fx-2,fy-2],[fx+1,fy-2],[fx+3,fy],[fx+2,fy+2],[fx-1,fy+3],[fx-3,fy+1]],'skinShade'),line([[fx-1,fy-1],[fx+1,fy]],'skinLight')]
 if name in ['follow','brake']: n['torso']=copy.deepcopy(base['scene']['views']['sword-s-impact-body01']['nodes']['torso'])
 views[vid]=v;jviews.append(dict(id=vid,offset=[0,0],protected_regions=[dict(name='literal_upper_head',region=[0,0,63,25],mode='exact'),dict(name='same_boots',region=[0,50,63,63],mode='exact')]))
 rig.append(dict(id=name,body_view=vid,primary_hand=grip,free_hand=free))
body=copy.deepcopy(base);body['job']['views']=jviews;body['job']['columns']=5;body['scene']['views']=views
write('body_recipe01.json',body)
gearbase=json.loads((OLD/'sword_s_stills02/equipment_recipe02.json').read_text());gears={};gv=[]
for name,points,grip,tip in [
 ('draw',[[14,12],[17,15],[18,20],[19,24],[18,27],[14,27],[12,24],[13,18]],[18,32],[15,14]),
 ('brake',[[12,12],[16,12],[18,18],[20,25],[19,31],[17,33],[15,29],[13,20],[11,15]],[12,7],[17,31]),
 ('recover',[[12,12],[16,12],[18,17],[19,22],[18,25],[16,26],[14,23],[12,18],[11,15]],[12,7],[17,24])]:
 source='prepare' if name=='draw' else 'impact';old=gearbase['scene']['views']['sword-s-'+source+'-tool02']['nodes']['sword']['draw'];hilt=copy.deepcopy(old[6:12])
 # Hilt is literal approved drawing. Three independently projected steel planes.
 if name=='draw':facets=[([[15,14],[16,16],[17,21],[17,24],[15,24],[14,20]],'metal_dark'),([[15,14],[16,17],[17,24],[15,24],[14,20]],'metal_mid'),([[15,14],[15,18],[16,23],[15,22],[14,18]],'metal_light')];high=[[15,14],[15,16]];full=[[15,19],[16,23]]
 elif name=='brake':facets=[([[13,14],[16,15],[17,20],[18,27],[17,31],[16,28],[14,20]],'metal_dark'),([[14,14],[16,17],[18,25],[17,31],[16,28],[15,22]],'metal_mid'),([[14,14],[15,15],[16,20],[17,27],[17,30],[16,26],[15,20]],'metal_light')];high=[[15,17],[16,22]];full=[[15,20],[17,28]]
 else:facets=[([[13,14],[16,15],[17,18],[18,22],[17,24],[16,23],[14,19]],'metal_dark'),([[14,14],[16,17],[18,23],[17,24],[15,21]],'metal_mid'),([[14,14],[15,15],[16,18],[17,23],[16,22],[15,18]],'metal_light')];high=[[15,17],[16,20]];full=[[15,19],[16,22]]
 draws=[poly(points,'ink')]+[poly(pts,c,False) for pts,c in facets]+[line(high,'metal_high'),line(full,'fuller')]+hilt+[dict(op='pixels',pixels=[[grip[0],grip[1],'leather'],[tip[0],tip[1],'metal_light']])]
 vid='sword-s-cycle-'+name+'-tool01';gears[vid]={'nodes':{'sword':{'layer':'sword','draw':draws}}};gv.append(dict(id=vid,offset=[0,0]))
gear=copy.deepcopy(gearbase);gear['job']['views']=gv;gear['job']['columns']=3;gear['scene']['views']=gears
write('equipment_recipe01.json',gear)
write('source_plan01.json',dict(duration_ms=340,contact_ms=120,starts_ms=[0,16,40,80,120,160,215,280,330],new_bodies=rig,approved_stills_gate_sha256='1c624c495935b3e691458e0673634720ea4b95f8083ac9495efa6fcc7e011438',approved_stills_literal=[40,120],idle_literal=[0,330],jobs_max=2,paid_jobs=0,no_main_or_logical_sweep=True))
src=pathlib.Path('C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/assets/art/motion_v3/hero/idle/down/00.png');url='data:image/png;base64,'+base64.b64encode(src.read_bytes()).decode();write('body_sources01.json',{v['id']:url for v in jviews})
print('Prepared five body and three gear recipe views; no pixel files painted locally.')
