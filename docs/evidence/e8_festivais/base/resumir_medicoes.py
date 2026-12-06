"""Summarize consecutive runs of paisagem.gd on one machine."""
import argparse
import json
from pathlib import Path
from statistics import median


def aggregate(files):
    runs=[json.loads(f.read_text(encoding='utf8')) for f in files]
    def settings(x):
        platform={k:x[k] for k in ('engine','platform','processor','display','renderer',
                                    'warmup','samples','day','weather')}
        platform['views']=[(r['view'],r['size'],r['hero']) for r in x['frames']]
        return platform
    if len(runs)<3 or not all(settings(r)==settings(runs[0]) for r in runs):
        raise ValueError("Use pelo menos três rodadas nas mesmas condições.")
    data=settings(runs[0])
    rows=[]
    for index,(view,_,_) in enumerate(data['views']):
        group=[r['frames'][index] for r in runs]
        row={'view':view}
        for field in ('frame_ms','update_ms','render_cpu_ms','render_gpu_ms','draw_calls'):
            row[field]={pct:round(median(d[field][pct] for d in group),3)
                        for pct in group[0][field]}
        row['worst_ms']=round(max(d['frame_ms']['max'] for d in group),3)
        row['texture_mib']=round(median(d['texture_bytes'] for d in group)/2**20,2)
        row['frame_p95_range_ms']=[round(f(d['frame_ms']['p95'] for d in group),3)
                                    for f in (min,max)]
        rows.append(row)
    return dict(settings=data, runs=len(files), medians=rows)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("files",nargs="+",type=Path)
    p.add_argument("--out",type=Path)
    args=p.parse_args()
    data=aggregate(args.files)
    if args.out:
        args.out.write_text(json.dumps(data,indent=2)+'\n',encoding='utf8')
    print('| Região | p50 | p95 | p99 | maior quadro | CPU atualização p95 | GPU p95 | desenhos p50 | texturas MiB |')
    print('| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |')
    for row in data['medians']:
        frame=row['frame_ms']
        cols=[row['view'],*[frame[k] for k in ('p50','p95','p99')],row['worst_ms'],
              row['update_ms']['p95'], row['render_gpu_ms']['p95'],
              int(row['draw_calls']['p50']),row['texture_mib']]
        print('| '+' | '.join(str(a) if isinstance(a,(int,str)) else format(a,'.2f').replace('.',',')
                             for a in cols)+' |')


if __name__=='__main__':
    main()
