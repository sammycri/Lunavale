"""Check the painted road networks against real door and route geometry."""
import gzip,json,argparse
from pathlib import Path
import numpy as np
from scipy.ndimage import label,distance_transform_edt
from mascaras import paint_map,PAD

HERE=Path(__file__).resolve().parent

def check(source,observed):
    result={}
    errors=[]
    for region,area in source.items():
        actual=observed[region]
        if area['water']!=actual['water'] or area['decks']!=actual['decks']:
            errors.append(region+' changed wharf or deep water')
        marks=paint_map(region,area)
        roads=np.isin(marks,[1,2,3,4,7,8,9])
        components,_=label(roads)
        margins=distance_transform_edt(roads)
        checks=[]
        def point(spot,x,y):
            col,row=round(x)+PAD,round(y)+PAD
            component=int(components[row,col])
            checks.append(dict(landmark=spot,x=round(x,3),y=round(y,3),
                               network=component,ground_margin=round(float(margins[row,col]),2)))
            if not component:errors.append(region+' '+spot)
        for d in actual['portals']:
            x,y,w,h=d['trigger']
            point('threshold/'+d['id'],x+w/2,y+h+5)
        for d in actual['exits']:
            point('lane/'+d['target'],*d['pos'])
            point('edge/'+d['target'],*d['contact'])
        for other,plan in observed.items():
            for d in plan['exits']:
                if d['target']==region:point('arrival/'+other,*d['arrival'])
        if len(set(item['network'] for item in checks))!=1:errors.append(region+' disconnected')
        result[region]=checks
    return {'points':sum(len(rows) for rows in result.values()),'errors':errors,'sites':result}

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--observed',type=Path)
    ap.add_argument('--report',type=Path)
    args=ap.parse_args()
    source=json.load(gzip.open(HERE/'levantamento.json.gz','rt',encoding='utf8'))
    other=json.loads(args.observed.read_text(encoding='utf8')) if args.observed else source
    report=check(source,other)
    if args.report:args.report.write_text(json.dumps(report,indent=2)+'\n',encoding='utf8',newline='\n')
    print(report['points'],'points',report['errors'])
    raise SystemExit(1 if report['errors'] else 0)

if __name__=='__main__':main()

