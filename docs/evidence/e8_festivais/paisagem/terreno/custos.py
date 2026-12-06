"""Summarize paired release-campaign GPU runs of tempos.gd."""
from pathlib import Path
from collections import defaultdict
from statistics import median
import json,gzip,argparse,sys

def pick(row,keys):
    p=row
    for key in keys.split('.'):p=p[key]
    return p

def band(xs):
    return dict(min=round(min(xs),4),median=round(median(xs),4),max=round(max(xs),4))

def analyze(groups):
    slots=defaultdict(list)
    micros=defaultdict(list)
    for key,data in groups.items():
        mode='new' if data['is_new'] else 'old'
        for rec in data['shots']:
            slots[(rec['region'],rec['weather'],mode)].append(rec)
        for row in data['micro']:
            micros[row['region']].append(row['mount_ms']['p50'])
    measures=['configure_ms','first_ms','frame_ms.p50','frame_ms.p95','frame_ms.max',
              'update_ms.p95','draw_calls.p50','texture_bytes']
    raw=next(iter(slots.values()))[0]
    gpu=next((k for k in raw if 'gpu' in k),None)
    if gpu:measures.append(gpu+'.p95')
    summaries=defaultdict(dict)
    for (region,weather,mode),rows in slots.items():
        summaries[region+'/'+weather][mode]={k:band([pick(row,k) for row in rows]) for k in measures}
    if any(len(x)!=2 for x in summaries.values()):return None
    medians=[{m:{k:v['median'] for k,v in summary[m].items()} for m in ('new','old')} for summary in summaries.values()]
    overall={}
    for k in measures:
        overall[k]={m:band([r[m][k] for r in medians]) for m in ('new','old')}
        overall[k]['change']=band([r['new'][k]-r['old'][k] for r in medians])
    result={'runs':list(groups),'frames':sum(d['frames']*len(d['shots']) for d in groups.values()),
            'fixture_count':len(summaries),'mount_micro_ms':{k:band(v) for k,v in micros.items()},
            'overall':overall,'per_fixture':dict(summaries)}
    for mode in ('new','old'):
        points=[(r['frame_ms']['p95'],r['frame_ms']['max']) for k,v in slots.items() if k[-1]==mode for r in v]
        result[mode+'_slowest_p95']=max(p[0] for p in points)
        result[mode+'_slowest_frame']=max(p[1] for p in points)
    return result

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('root',type=Path)
    ap.add_argument('--write',type=Path)
    args=ap.parse_args()
    if args.root.is_dir():
        records={p.parent.name:json.loads(p.read_text()) for p in sorted(args.root.glob('*/timings.json'))}
    else:
        records=json.load(gzip.open(args.root,'rt',encoding='utf8'))['raw']
    print('runs',list(records))
    if not records:return
    report=analyze(records)
    if report is None:return
    if args.write:
        args.write.parent.mkdir(exist_ok=True,parents=True)
        b=json.dumps(dict(raw=records,summary=report),separators=(',',':')).encode()
        args.write.write_bytes(gzip.compress(b,mtime=0))
    print('frames',report['frames'],'slowest new',report['new_slowest_p95'],report['new_slowest_frame'])
    for name,v in report['overall'].items():
        print(name,v['old']['median'],'->',v['new']['median'],'max-case medians',v['old']['max'],'->',v['new']['max'])
    print('mount',[(k,v['median']) for k,v in report['mount_micro_ms'].items()])

if __name__=='__main__':main()
