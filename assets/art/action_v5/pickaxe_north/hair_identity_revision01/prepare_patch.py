"""Author exact guarded Workbench decisions. No local pixel images are written."""
from pathlib import Path
from PIL import Image
from hashlib import sha256
import json,shutil

HERE=Path(__file__).resolve().parent
OLD=HERE.parent/'cycle_pilot01/poses/phase008'
im=Image.open(OLD/'contact_base.png').convert('RGBA')
palette={'mid':'#5a2e20','shadow':'#3d1e17','deep':'#331b15','light':'#99532f','edge':'#46231b','nape':'#34251c','warmdark':'#4f291e','ink':'#060303'}
rgb=lambda h:tuple(bytes.fromhex(h.removeprefix('#')))+(255,)
hair={rgb(h) for h in ['#5a2e20','#3d1e17','#99532f','#62321f','#46231b','#331b15']}
def allowed(x,y):
    if not (26<=x<=50 and 4<=y<=25):return False
    if 26<=x<=30 and 16<=y<=22:return False # Literal ear/skin/outline protected.
    if 48<=x<=51 and 17<=y<=23:return False
    return im.getpixel((x,y)) in hair
desired={}
decisions=[]
def polygon(points,color,reason):
    decisions.append({'type':'authored_color_cluster','points':points,'color':color,'reason':reason})
    def inside(x,y):
        result=False;j=len(points)-1
        for i in range(len(points)):
            a,b=points[i],points[j]
            if (a[1]>y)!=(b[1]>y) and x<(b[0]-a[0])*(y-a[1])/(b[1]-a[1])+a[0]:result=not result
            j=i
        return result
    for y in range(4,26):
        for x in range(26,51):
            if allowed(x,y) and inside(x+.5,y+.5):desired[(x,y)]=rgb(palette[color])
def points(items,color,reason):
    decisions.append({'type':'authored_strand_pixels','points':items,'color':color,'reason':reason})
    for x,y in items:
        if allowed(x,y):desired[(x,y)]=rgb(palette[color])

# The old round side-whorl is removed only within manually bounded hair color.
# The new locks are independently drawn on the inclined silhouette, not a
# copied/sheared neutral bitmap. Their identity/flow follows neutral landmarks.
for y in range(4,26):
    for x in range(26,51):
        if allowed(x,y):desired[(x,y)]=rgb(palette['mid'])
decisions.append({'type':'base_hair_plane','color':'mid','mask':'Existing hair colors only within26..50x4..25, explicit ear exclusions; opaque ink/skin/collar untouched'})
polygon([[32,5],[35,4],[38,6],[39,8],[37,9],[34,8],[32,7]],'shadow','Crown root groups follow original irregular tuft flow.')
polygon([[29,10],[31,11],[32,14],[33,17],[32,20],[31,19],[29,16],[28,13]],'shadow','Narrow left lock replaces broad circular shading.')
polygon([[45,10],[48,11],[48,15],[47,17],[46,20],[44,22],[43,20],[45,17]],'deep','Broken right lock with original nape direction, not a side swirl.')
polygon([[31,19],[33,19],[34,20],[36,20],[37,21],[39,21],[40,20],[42,20],[43,19],[46,20],[45,22],[43,23],[41,24],[39,24],[38,25],[36,24],[34,23],[32,22]],'nape','Dark jagged nape mass corresponding to neutral hair root.')
points([[34,6],[35,7],[36,7],[36,8],[37,8]],'deep','Crown cleft on same side as neutral reference.')
points([[29,12],[30,13],[30,14],[31,15],[31,16],[32,17],[32,18]],'deep','Left dark striation.')
points([[37,14],[36,15],[36,16],[37,17],[37,18],[36,19]],'shadow','Central strand valley follows neutral lock map.')
points([[42,15],[42,16],[41,17],[41,18],[42,19],[41,20]],'shadow','Right central strand separated from edge lock.')
points([[34,20],[35,21],[36,21],[37,22],[39,23],[41,22],[42,21]],'shadow','Broken nape subdivisions avoid a solid flat band.')
points([[34,18],[35,19],[36,20],[39,20],[40,21],[43,18]],'mid','Maintain real separated lower locks within dark nape.')
points([[38,5],[39,6],[40,7],[41,8],[42,9],[43,10]],'light','Original crown-to-right descending highlight strand, authored on inclined form.')
points([[32,9],[31,10],[31,11],[32,11],[32,12],[33,12],[33,13],[34,13],[35,13],[36,13],[37,13],[38,13],[39,12],[40,12],[41,11],[42,11]],'light','Recognizable broken curved highlight from neutral, no broad blob.')
points([[33,9],[32,10],[33,11],[34,12],[35,12],[36,12],[38,12],[39,11],[40,11]],'warmdark','Thin adjacent lock shade keeps one-pixel highlight coherent.')
points([[38,5],[39,6],[40,7],[41,8],[42,9],[43,10],[32,9],[31,10],[31,11],[32,11],[32,12],[33,12],[33,13],[34,13],[35,13],[36,13],[37,13],[38,13],[39,12],[40,12],[41,11],[42,11]],'light','Restore exact bright ridge after adjacent shading, never recolor edge or skin.')

# Five explicitly authored boundary decisions, each within one native pixel of
# existing contour. No hole or alpha window inside the head.
micro=[([36,3],[0,0,0,0]),([35,3],list(rgb(palette['ink']))),([25,11],list(rgb(palette['ink']))),([26,12],list(rgb(palette['ink']))),([51,13],list(rgb(palette['ink'])))]
for (x,y),color in micro:desired[(x,y)]=tuple(color)
def rgba(p):return '#'+''.join(f'{v:02x}' for v in p)
patches=[[x,y,rgba(im.getpixel((x,y))),rgba(color)] for (x,y),color in sorted(desired.items(),key=lambda p:(p[0][1],p[0][0])) if im.getpixel((x,y))!=color]
changes=[{'operation':'patch_pixels','view':view,'layer':'Body - acted north core and fixed lower body','frames':[1],'pixels':patches,'reason':'Retained inclined hair changed identity. Re-author same crown, broken curved highlight and nape locks as neutral; only hair colors and five <=1native outer tuft points change. Body/ears/arms/tool/rig fixed.'} for view in ['phase008-body','phase008-base']]
contract={'scope':'Only authorized phase.08 hair identity pilot. No otherpose/cycle/normalpublication.','original_drawing_id':'a0e38011-860e-4819-b934-cd61d6347471','original_base_sha256':sha256((OLD/'contact_base.png').read_bytes()).hexdigest(),'patch_points':len(patches),'manual_landmark_decisions':decisions,'microcontour':micro,'unchanged':'All nonhair RGBA, literal ear boxes, collar/neck/torso, lower body, arms/palms/sockets, rigidtool/trajectory/pivot/reg/lean.','no_neutral_head_copy':True,'cost':{'included':0,'usd':0},'shared_balance_note':'Coordination stop_south independent1included explains847->846; this free patch has no debit.'}
shutil.copyfile(OLD/'contact_base.png',HERE/'source_retained_base.png')
shutil.copyfile(OLD/'contact_body.png',HERE/'source_retained_body.png')
(HERE/'patch_recipe.json').write_text(json.dumps(contract,indent=2)+'\n',encoding='utf-8')
(HERE/'changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf-8')
(HERE/'request.json').write_text(json.dumps({'tool':'PixelLab Workbench draw existing ID with guarded changes','original_id':contract['original_drawing_id'],'changes':'changes.json','phase':.08,'included':0,'usd':0,'status':'prepared_not_sent'},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'prepared_pixel_decisions':len(patches),'views_same_hair':2,'new_pngs_written':0,'jobs_submitted':0}))
