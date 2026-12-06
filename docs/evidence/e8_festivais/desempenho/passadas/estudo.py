"""Compare original and direction-specific optional gait data in private projects."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent))
from laboratorio import REL, BASE, setup, invoke
from resumir import gpu as frame_stats

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("godot",type=Path)
    ap.add_argument("--output",type=Path)
    ap.add_argument("--gpu",type=int,default=0,help="número de pares de medições no Windows")
    args=ap.parse_args()
    godot=args.godot.resolve()
    work=Path(tempfile.mkdtemp(prefix="LunavaleGaitLab")).resolve()
    out=args.output.resolve() if args.output else work/"resultados"
    out.mkdir()
    print(f"Laboratório em {work}, resultados em {out}",flush=True)
    original,experimental=work/"original",work/"experimental"
    for folder in (original,experimental):
        setup(folder,True)
        if (folder/'scripts'/'resident_stride_archive.gd').exists():
            # Recreate the pre-BL-107.02 controller in this historical experiment.
            subprocess.run(["git","apply","--reverse",str(HERE/"correio"/"implantacao.diff")],check=True,cwd=folder)
    shutil.copy2(original/"scripts"/"e3_resident_stride.gd",experimental/"old_stride.gd")
    subprocess.run(["git","apply",str(HERE/"proposta.diff")],check=True,cwd=experimental)
    for f in HERE.glob("*.gd"):
        shutil.copy2(f,experimental)
    def run(f,script,argv=(),gpu=False,tag=None):
        dest=out/f.name
        if tag: dest=dest/tag
        invoke(f,godot,Path(script),dest,arguments=argv,gpu=gpu)
    run(experimental,'build_bands.gd')
    run(experimental,'build_bands.gd',('--check',))
    run(experimental,'band_equality.gd',tag='headless')
    if args.gpu:
        run(experimental,'band_equality.gd',gpu=True,tag='comparacao-grafica')
    run(original,REL/'passadas.gd',gpu=bool(args.gpu))
    run(experimental,'measure_bands.gd',gpu=bool(args.gpu))
    for r in range(args.gpu):
        pair=(original,experimental) if r%2==0 else (experimental,original)
        for f in pair:
            run(f,BASE/'paisagem.gd',('--longo','--medir'),True,f'gpu-{r+1}')
    stats={p.name:frame_stats(out/p.name) for p in (original,experimental)}
    packs=experimental/"runtime_stride_bands"
    stats['file_sizes']={f.name:f.stat().st_size for f in sorted(packs.glob("*.res"))}
    (out/'resumo.json').write_text(json.dumps(stats,indent=2)+'\n',encoding='utf8')

if __name__=='__main__':
    main()
