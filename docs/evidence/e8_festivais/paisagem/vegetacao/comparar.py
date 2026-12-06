"""Compare two Godot surveys. Geometry observes the scene, and opacity
is reconstructed from its PNGs independently of the runtime matte."""
from pathlib import Path
from PIL import Image
import json,sys,math
import numpy as np
from scipy.ndimage import label
from functools import lru_cache

ROOT=Path(__file__).resolve().parents[5]
if not (ROOT/'project.godot').is_file():ROOT=Path.cwd()
SCALE=47/56
issues=[]

@lru_cache(maxsize=400)
def fragments(path,w,h):
    native=ROOT/path[6:]
    img=Image.open(native).convert('RGBA')
    a=np.asarray(img)[:,:,-1]
    y=((np.arange(h)+.5)*a.shape[0]/h).astype(int)
    x=((np.arange(w)+.5)*a.shape[1]/w).astype(int)
    return a[y[:,None],x[None,:]]>25

def r(x):return math.floor(x+.5)
def opaque(t,model):
    w,h=[r(q*SCALE) for q in model['native_canvas']]
    ox,oy=[r(at-p*SCALE) for at,p in zip(t['pos'],model['pivot_native'])]
    return ox,oy,fragments(t['art'],w,h)

def place(mask,piece):
    x,y,area=piece
    h,w=area.shape
    bottom,right=mask.shape
    left=max(0,x);top=max(0,y)
    right=min(right,x+w);bottom=min(bottom,y+h)
    if right>left and bottom>top:
        mask[top:bottom,left:right]|=area[top-y:bottom-y,left-x:right-x]

def shade(d,models):
    w,h=map(round,d['bounds'])
    all_mask=np.zeros((h,w),bool)
    doors={}
    pieces=[]
    for t in d['trees']:
        piece=opaque(t,models[t['art']])
        place(all_mask,piece)
        pieces.append((t['pos'][1],piece))
    for p in d['portals']:
        x,y,rw,rh=map(round,p['trigger'])
        tile=np.zeros((rh+20,rw+8),bool)
        for sy,(ax,ay,mask) in pieces:
            if sy<y+rh*.5:continue
            place(tile,(ax-x+4,ay-y+20,mask))
        doors[p['id']]=round(tile.mean(),3)
    return {'canopies_pct':round(100*float(all_mask.mean()),1),'door_covered_fraction':{k:v for k,v in doors.items() if v>0}}

def connected(d):
    mask=np.array([[c in '+.' for c in row] for row in d['grid']],bool)
    graph,n=label(mask)
    counts=np.bincount(graph.reshape(-1))
    counts[0]=0
    main=graph==np.argmax(counts)
    coords=(np.transpose(np.nonzero(main))[:,::-1]+.5)*d['spacing']
    return round(float(main.sum())/float(mask.sum())*100,3),coords

def goals(d):
    for i,r in enumerate(d['portals']):
        x,y,w,h=r['trigger']
        yield 'door.'+r['id'], (x+w*.5,y+h*.5),16
    for r in d['exits']:
        yield 'exit.'+r['target'],r.get('contact',r['pos']),12
    for r in d['actions']:
        if 'pos' in r:
            yield 'action.'+r['id'],r['pos'],28
    for r in d['placed']:
        yield 'resource.'+r['id'],r['pos'],30
    for r in d['trees']:
        if r['wood']:yield 'tree.'+r['wood'],r['pos'],31

def distances(reg):
    coverage,coords=connected(reg)
    result={}
    for key,xy,tol in goals(reg):
        d=coords-xy
        result[key]=(np.sqrt((d*d).sum(axis=1).min()),tol)
    return coverage,result

def verify(ok,msg):
    if not ok:issues.append(msg)

def habitat(a,b,label):
    region=a['exterior'][label];area=b['exterior'][label]
    primary,prior=distances(region)
    reached,current=distances(area)
    paths=[]
    for key in prior.keys()-current.keys():paths.append('missing '+key)
    for key,(dist,radius) in current.items():
        old=prior.get(key,(0,0))[0]
        if dist>max(old+3,radius):paths.append(f'{key} {old:.1f}→{dist:.1f}')
    old=shade(region,a['trees'])
    new=shade(area,b['trees'])
    for k,v in new['door_covered_fraction'].items():
        was=old['door_covered_fraction'].get(k,0.0)
        if v>max(.12,was):issues.append(f'{label} {k} foliage {v}')
    verify(reached>=min(99,primary),f'{label} largest component {primary}%→{reached}%')
    verify(not paths,f'{label} approaches {paths}')
    kept={t['wood'] for t in region['trees'] if t['wood']}
    ids={t['wood'] for t in area['trees'] if t['wood']}
    lost=list(kept-ids)
    verify(not lost,f'{label} existing tree IDs lost: {lost}')
    records=lambda q:{s['id']:(s['kind'],s['pos']) for s in q['placed']}
    q,r=records(region),records(area)
    same=sum(k in r and q[k]==r[k] for k in q)
    moved=[i for i in q if i in r and q[i]!=r[i]]
    verify(all(k in r and q[k][0]==r[k][0] for k in q),f'{label} changed resource ids')
    out={'connected':[primary,reached],'old_targets':len(prior),'new_targets':len(current),'new_issues':paths,
         'trees':[len(region['trees']),len(area['trees'])],'standing_timber':[len(kept),len(ids)],'timber_lost':lost,
         'small':[len(region['flora']),len(area['flora'])],'resources_unchanged':same,'resource_positions_changed':moved,
         'coverage':[old['canopies_pct'],new['canopies_pct']],
         'affected_doors':[old['door_covered_fraction'],new['door_covered_fraction']]}
    if label.startswith('farm'):
        free=lambda reg:{(x,y) for y,row in enumerate(reg['soil']) for x,t in enumerate(row) if t=='.'}
        dirt,fresh=free(region),free(area)
        reclaim=set()
        for key in ids-kept:
            reclaim.add(tuple(map(int,key.split(':')[1].split(','))))
        permanent=sorted(dirt-fresh-reclaim)
        out['soil_before']=len(dirt)
        out['soil_after']=len(fresh)
        out['soil_under_removable_trunks']=len((dirt-fresh)&reclaim)
        out['permanent_loss']=permanent
        verify(not permanent,f'{label} permanently unavailable {len(permanent)} fields')
    return out

def compare(before,after,outfile):
    load=lambda n:json.loads(Path(n).read_text('utf8'))
    a=load(before);b=load(after)
    report={'before':a['mode'],'after':b['mode'],'day':1,'grid_step_px':8}
    for kind in ['rooms','aurora','abyss']:
        values={k:x for k,x in b[kind].items() if k in a[kind] and x==a[kind][k]}
        report[kind]={'sampled':len(a[kind]),'unchanged':len(values),
            'tagged_plants':{k:[v['id'] for v in x['flora']] for k,x in a[kind].items() if x['flora']}}
        verify(len(values)==len(a[kind]) and a[kind],kind+' changed or absent')
    report['habitats']={k:habitat(a,b,k) for k in a['exterior']}
    report['errors']=issues
    Path(outfile).write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    for k,x in report['habitats'].items():print(k, x['coverage'],x['trees'],x['standing_timber'],x['connected'])
    print('\n'.join(issues) if issues else 'PASS')
    return 1 if issues else 0

if __name__=='__main__':sys.exit(compare(*sys.argv[1:]))

