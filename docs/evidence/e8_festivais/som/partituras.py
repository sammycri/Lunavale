"""Render the four festival compositions without any game dependency.
Give the directory of verified CC0 notes and a fresh output directory."""
from pathlib import Path
import argparse, json
from caldos import broth
from remanso import boats
from pedreira import stones
from varal import linen
from tessitura import Ensemble
from ensaio import export

SCORES={
 'linen':(linen,'avesso_da_folha','Avesso da folha'),
 'boats':(boats,'vento_de_traves','Vento de través'),
 'stones':(stones,'a_pedra_rachada','A pedra rachada'),
 'broth':(broth,'a_ultima_concha','A última concha'),
}

def main(notes,out):
    manifest={}
    data={}
    for event,(fn,slug,title) in SCORES.items():
        bank=Ensemble(notes)
        score=fn(bank)
        rep=export(score,out,slug)
        used=bank.receipt()['notes']
        manifest.update({x['local']:x for x in used})
        data[event]=dict(file=slug+'.ogg',title=title,downbeat_offset_s=round(score.rotate/32000,4),sections=score.sections,usage=bank.usage,
                         sources=[x['local'] for x in used],**rep)
        print(event,rep)
        bank.wave.cache_clear()
        bank.prepare.cache_clear()
    sources=dict(libraries=bank.meta['libraries'],notes=[manifest[k] for k in sorted(manifest)])
    for filename,records in [('partituras',data),('origens_estacoes',sources)]:
        (out/(filename+'.json')).write_text(json.dumps(records,ensure_ascii=False,indent=2)+'\n',encoding='utf8')

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('notes',type=Path)
    p.add_argument('out',type=Path)
    args=p.parse_args()
    main(args.notes,args.out)

