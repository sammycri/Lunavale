"""Keep selected *actual* rendered frames and diagnostics; never decorate or retouch captures."""
import argparse, hashlib, json, shutil
from pathlib import Path
from PIL import Image

HERE=Path(__file__).resolve().parent
def archive(src:Path,dst:Path,prefix:str,names):
    proof=dst/(prefix+'.json')
    shutil.copy(src/(prefix+'.json'),proof)
    integrity={}
    for id in names:
        path=dst/(prefix+'-'+id+'.webp')
        with Image.open(src/(id+'.png')) as png:
            img=png.convert('RGB')
            rgb=img.tobytes()
            img.save(path,lossless=True,method=6)
        with Image.open(path) as chk:
            assert rgb==chk.convert('RGB').tobytes(),id
        integrity[path.name]={'size':img.size,'rgb_sha256':hashlib.sha256(rgb).hexdigest()}
    return integrity

def gather(profiles):
    import statistics
    all=[json.loads(p.read_text(encoding='utf8')) for p in sorted(profiles.glob('*/tempos.json'))]
    assert len(all)==6
    aggregate={}
    for flag in [True, False]:
        samples=[p for p in all if p['control']==flag]
        assert len(samples)==3
        base=samples[0]
        metrics={}
        for i,v in enumerate(base['views']):
            view=v['view']
            assert allsame(view,samples,i)
            rows=[p['views'][i] for p in samples]
            stats={}
            for measurement in ('frame_ms','render_cpu_ms','render_gpu_ms','update_ms','draw_calls'):
                stats[measurement]={k:statistics.median(x[measurement][k] for x in rows)
                    for k in ('p50','p95','p99','max')}
            stats['absolute_worst']=max(x['frame_ms']['max'] for x in rows)
            stats['texture_bytes']=statistics.median(x['texture_bytes'] for x in rows)
            metrics[view]=stats
        aggregate['control' if flag else 'festival']=metrics
    return dict(median_of_percentiles=aggregate, runs=all)
def allsame(view,samples,i):
    return all(p['views'][i]['view']==view for p in samples)

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('trial',type=Path,help='Pasta de fotos de visita.gd')
    ap.add_argument('tests',type=Path,help='Pasta do teste do álbum')
    ap.add_argument('physical',type=Path,help='Pasta dos testes de acesso')
    ap.add_argument('measurements',type=Path,help='Seis pastas de medições')
    args=ap.parse_args()
    out=HERE/'ensaios/post'
    out.mkdir(parents=True,exist_ok=True)
    shots=['post-montagem','post-aberto','post-costas','convite-porta','coreto-palco','coreto-prova','estante-0']
    thumbs=['folha','verso','papeis','primeira','pequeno-reverse']
    kept=archive(args.trial,out,'visita',shots)
    kept.update(archive(args.tests,out,'album',thumbs))
    shutil.copy(args.physical/'acesso.json',out/'acesso.json')
    bench=gather(args.measurements)
    for key,val in [('quadros',kept),('tempos',bench)]:
        (out/f'{key}.json').write_text(json.dumps(val,indent=1,ensure_ascii=False)+'\n',encoding='utf8')
    for key,study in bench['median_of_percentiles'].items():
        for view,r in study.items():
            print(key,view,r['frame_ms'],round(r['render_gpu_ms']['p95'],3),r['absolute_worst'])

if __name__=='__main__': main()
